# Imports
import json
from collections import defaultdict
from itertools import batched, product
from pathlib import Path

import stouputils as stp
from beet import BlockTag, Context, LootTable
from beet.core.utils import JsonDict
from stewbeet import Mem, set_json_encoder, write_function

# Constants
BLAST_RESISTANCE_BLOCKS_FILE: str = "src/blast_resistance_blocks.txt"
BLOCK_STATES_URL: str = "https://raw.githubusercontent.com/misode/mcmeta/{version}-summary/blocks/data.min.json"

WITHOUT_DEBRIS: frozenset[str] = frozenset((
	"air", "cave_air", "void_air", "water", "lava", "bubble_column", "fire", "soul_fire",
	"nether_portal", "end_portal", "end_gateway", "moving_piston", "piston_head",
))
""" Blocks that are destroyed without flying: fluids, fire, portals and halves of pistons. """

MOMENTARY_PROPERTIES: frozenset[str] = frozenset((
	"waterlogged", "powered", "triggered", "extended", "occupied", "has_book", "has_record",
	*(f"slot_{slot}_occupied" for slot in range(6)), *(f"has_bottle_{slot}" for slot in range(3)),
))
""" Properties that describe what the block held or received where it stood, which its debris leaves behind. """

CONTAINERS: tuple[str, ...] = (
	"chest", "trapped_chest", "#copper_chests", "barrel", "#shulker_boxes", "hopper", "dispenser", "dropper", "crafter",
	"furnace", "blast_furnace", "smoker", "brewing_stand", "#campfires", "jukebox", "lectern",
	"chiseled_bookshelf", "#wooden_shelves", "decorated_pot",
)
""" Blocks that hold items, all weak enough for the smallest explosion. """

CONTAINER_KEYS: tuple[str, ...] = ("Items", "LootTable", "RecordItem", "Book", "item", "RecipesUsed")
""" Where containers save what they drop when they break. """

BLOCKS_PER_GROUP: int = 24
""" The loot table looks for the group of a block, then for the block in its group: both lists stay short. """


# Functions
def generate_block_tags(ctx: Context, ns: str, blocks: list[str]) -> None:
	""" Generate one tag per power state of the explosion, each holding the blocks it can destroy. """
	resistances: dict[str, int] = {
		block: int(resistance)
		for block, resistance in (line.split("\t") for line in Path(BLAST_RESISTANCE_BLOCKS_FILE).read_text().splitlines())
	}
	weaker_blocks: list[str] = [block for block in blocks if block not in resistances]

	for tag, lowest, highest in (
		("no_blast_resistance", 0, 0),
		("equal_and_below_1200", 0, 1200),
		("equal_and_below_3600000", 1200, 3600000),
		("all", 3600000, float("inf")),
	):
		weaker_blocks += [block for block, resistance in resistances.items() if lowest < resistance <= highest]
		values: list[JsonDict] = [{"required": False, "id": block} for block in weaker_blocks]
		ctx.data[ns].block_tags[tag] = set_json_encoder(BlockTag({"values": values}))
		weaker_blocks = [f"#{ns}:{tag}"]

	ctx.data[ns].block_tags["containers"] = set_json_encoder(BlockTag({"values": list(CONTAINERS)}))


def generate_block_state_table(ctx: Context, ns: str, states: dict[str, tuple[dict[str, list[str]], dict[str, str]]]) -> None:
	""" Generate the loot table that gives an item whose custom data is the state of the block at the position.

	Args:
		states: For each block, the values of its properties, then their default values.
	"""
	def when(**block: object) -> JsonDict:
		return {"type": "minecraft:location_check", "predicate": {"block": block}}

	def write(**state: object) -> JsonDict:
		return {"type": "minecraft:set_custom_data", "tag": state}

	# Blocks sharing the same properties share the functions that read them, and a default value needs no reading
	groups: defaultdict[tuple[tuple[str, str], ...], list[str]] = defaultdict(list)
	for block, (properties, defaults) in states.items():
		if block not in WITHOUT_DEBRIS:
			groups[tuple(
				(name, value)
				for name, values in properties.items()
				# A half of a double chest lands as a single chest
				if name not in MOMENTARY_PROPERTIES and "single" not in values
				for value in values if value != defaults[name]
			)].append(f"minecraft:{block}")

	ctx.data[ns].loot_tables["block_state"] = set_json_encoder(LootTable({
		"type": "minecraft:command",
		"pools": [{"rolls": 1, "entries": [{"type": "minecraft:alternatives", "children": [
			{
				"type": "minecraft:alternatives",
				"condition": when(blocks=list(blocks)),
				"modifier": [
					{**write(properties={name: value}), "condition": when(state={name: value})}
					for name, value in properties
				],
				"children": [
					{"type": "minecraft:item", "name": "minecraft:stick", "condition": when(blocks=block), "modifier": write(id=block)}
					for block in blocks
				],
			}
			for properties, group in sorted(groups.items(), key=lambda group: -len(group[1]))
			for blocks in batched(group, BLOCKS_PER_GROUP, strict=False)
		]}]}],
	}))


def generate_debris_functions(ns: str) -> None:
	""" Generate the functions that throw a copy of a block. """
	write_function(f"{ns}:debris/throw", f"""
#> {ns}:debris/throw
#
# @executed			as the item display & at the block to throw
#
# @input score		#falling_fire {ns}.data : indicates if the debris should be fire
# @input score		#x, #z {ns}.data : horizontal position of the block from the explosion, in thousandths of a block
#
# @description		Throw a copy of the block away from the explosion
#

# Read the block
data modify storage {ns}:main debris set value {{block_entity:{{}}}}
execute if score #falling_fire {ns}.data matches 1 run data modify storage {ns}:main debris.state set value {{id:"minecraft:fire"}}
execute unless data storage {ns}:main debris.state run function {ns}:debris/read_block
execute unless data storage {ns}:main debris.state run return fail

# Aim away from a point 10 blocks under the explosion, with some randomness
execute store result score #motion {ns}.data run random value -500..500
scoreboard players operation #motion {ns}.data += #x {ns}.data
execute store result storage {ns}:main debris.x double 0.0001 run scoreboard players get #motion {ns}.data
execute store result score #motion {ns}.data run random value -500..500
scoreboard players operation #motion {ns}.data += #z {ns}.data
execute store result storage {ns}:main debris.z double 0.0001 run scoreboard players get #motion {ns}.data

function {ns}:debris/summon with storage {ns}:main debris

""")

	write_function(f"{ns}:debris/read_block", f"""
#> {ns}:debris/read_block
#
# @executed			as the item display & at the block to read
#
# @output storage	{ns}:main debris.state : the block and its properties, absent for a block that does not fly
# @output storage	{ns}:main debris.block_entity : the data of the block, without the items it holds
#

# The count empties the slot when the loot table gives nothing
loot replace entity @s contents 1 loot {ns}:block_state
data modify storage {ns}:main debris.state set from entity @s item.components."minecraft:custom_data"
execute if data block ~ ~ ~ id run function {ns}:debris/read_block_entity

""")

	write_function(f"{ns}:debris/read_block_entity", f"""
#> {ns}:debris/read_block_entity
#
# @executed			at the block to read
#
# @output storage	{ns}:main debris.block_entity : the data of the block, without the items it holds
#

# The items fall on the ground when the block breaks, so the debris keeps none
data modify storage {ns}:main debris.block_entity set from block ~ ~ ~
{"\n".join(f"data remove storage {ns}:main debris.block_entity.{key}" for key in CONTAINER_KEYS)}

""")

	write_function(f"{ns}:debris/summon", """
# A debris starting inside the blocks around it is not stopped by them
$summon falling_block ~$(x) ~.4 ~$(z) {DropItem:0b,BlockState:$(state),TileEntityData:$(block_entity),Motion:[$(x),0.98,$(z)]}

""")


def generate_explosion_functions(ns: str) -> None:
	""" Generate the entry point of the library, and the functions that destroy the blocks. """
	write_function(f"{ns}:explode", f"""
#> {ns}:explode
#
# @within			Nothing, this function is manually called by the Library's User
# @executed			as unknown entity & at the explosion origin
#
# @input score		#explosion_power {ns}.data : the power of the explosion
# @input score		#falling_fire {ns}.data : indicates if the explosion should spawn falling block "fire" (default: 0)
#
# @description		Destroy the blocks around the position, and throw the outer ones
#

# Create the scoreboard objective if it doesn't exist
scoreboard objectives add {ns}.data dummy

# The item display holds what the loot table reads, and debris start from the center of their block
execute align xyz positioned ~.5 ~ ~.5 summon item_display run function {ns}:explosion/main

""")

	power_tags: tuple[str, ...] = ("no_blast_resistance", "equal_and_below_1200", "equal_and_below_3600000", "all")
	destroy_nearest_blocks: str = "\n".join(
		f"execute if score #power_state {ns}.data matches {state} run fill ~-1 ~-1 ~-1 ~1 ~1 ~1 air replace #{ns}:{tag}"
		for state, tag in enumerate(power_tags)
	)

	# A single coordinate at 2 means a block touching a face of the filled zone
	throw_outer_blocks: str = ""
	for x, z in product(range(-2, 3), repeat=2):
		heights: list[int] = [y for y in range(-2, 3) if (abs(x), abs(y), abs(z)).count(2) == 1]
		if heights:
			throw_outer_blocks += f"scoreboard players set #x {ns}.data {x * 1000}\nscoreboard players set #z {ns}.data {z * 1000}\n"
			throw_outer_blocks += "".join(
				f"execute positioned ~{x} ~{y} ~{z} unless block ~ ~ ~ air run function {ns}:explosion/on_block\n"
				for y in heights
			)

	write_function(f"{ns}:explosion/main", f"""
#> {ns}:explosion/main
#
# @within			{ns}:explode
# @executed			as the temporary item display & at the center of the block of the explosion
#
# @input score		#explosion_power {ns}.data : the power of the explosion
# @input score		#falling_fire {ns}.data : indicates if the explosion should spawn falling block "fire" (default: 0)
#
# @output score		#power_state {ns}.data : the power state of the explosion (0, 1, 2 or 3)
#

scoreboard players set #power_state {ns}.data 0
execute if score #explosion_power {ns}.data matches 1200.. run scoreboard players set #power_state {ns}.data 1
execute if score #explosion_power {ns}.data matches 3600000.. run scoreboard players set #power_state {ns}.data 2
execute if score #explosion_power {ns}.data matches 10000000.. run scoreboard players set #power_state {ns}.data 3

# Changing a state of the nearest TNT succeeds only if there is some, so the search costs one command without any
execute store success score #near_tnt {ns}.data run fill ~-1 ~-1 ~-1 ~1 ~1 ~1 tnt[unstable=true] replace tnt[unstable=false] strict
execute if score #near_tnt {ns}.data matches 1 run function {ns}:explosion/light_nearest_tnt

# Destroy the nearest 27 blocks without dropping anything but the containers and what they hold
fill ~-1 ~-1 ~-1 ~1 ~1 ~1 air replace #{ns}:containers destroy
{destroy_nearest_blocks}

# The outer blocks fly instead of dropping their item. The schedule puts the rule back if the chain of commands is cut
execute store result score #block_drops {ns}.data run gamerule block_drops
execute if score #block_drops {ns}.data matches 1 run schedule function {ns}:explosion/restore_block_drops 1t
execute if score #block_drops {ns}.data matches 1 run gamerule block_drops false
{throw_outer_blocks}
execute if score #block_drops {ns}.data matches 1 run gamerule block_drops true
execute if score #block_drops {ns}.data matches 1 run schedule clear {ns}:explosion/restore_block_drops

kill @s

""")
	write_function(f"{ns}:explosion/restore_block_drops", "gamerule block_drops true\n")

	write_function(f"{ns}:explosion/light_nearest_tnt", "".join(
		f"execute positioned ~{x} ~{y} ~{z} if block ~ ~ ~ tnt run function {ns}:explosion/light_tnt\n"
		for x, y, z in product(range(-1, 2), repeat=3)
	))
	write_function(f"{ns}:explosion/light_tnt", """
summon tnt ~ ~ ~ {fuse:10s}
setblock ~ ~ ~ air
""")

	skip_stronger_blocks: str = "\n".join(
		f"execute if score #power_state {ns}.data matches {state} unless block ~ ~ ~ #{ns}:{tag} run return fail"
		for state, tag in enumerate(power_tags)
	)
	write_function(f"{ns}:explosion/on_block", f"""
#> {ns}:explosion/on_block
#
# @executed			as the item display & at the center of the block
#
# @input score		#power_state {ns}.data : the power state of the explosion (0, 1, 2 or 3)
#
# @description		Destroy the block if it can be destroyed by the explosion, and throw its debris
#

# A TNT block is lit instead of destroyed
execute if block ~ ~ ~ tnt run return run function {ns}:explosion/light_tnt

{skip_stronger_blocks}

# A shulker box keeps its items inside, so it falls as an item
execute if block ~ ~ ~ #shulker_boxes run loot spawn ~ ~ ~ mine ~ ~ ~
execute unless block ~ ~ ~ #shulker_boxes run function {ns}:debris/throw
setblock ~ ~ ~ air destroy

""")


# Main entry point (ran just before finalizing the build process)
@stp.measure_time(printer=stp.info, message="Generated Realistic Explosion Library files")
def beet_default(ctx: Context):
	ns: str = Mem.ctx.project_id
	url: str = BLOCK_STATES_URL.format(version=Mem.ctx.minecraft_version)
	states: dict[str, tuple[dict[str, list[str]], dict[str, str]]] = json.loads(ctx.cache[ns].download(url).read_text())

	generate_block_tags(ctx, ns, [f"minecraft:{block}" for block in states])
	generate_block_state_table(ctx, ns, states)
	generate_debris_functions(ns)
	generate_explosion_functions(ns)

