
#> realistic_explosion:debris/throw
#
# @executed	positioned ~-2 ~-1 ~-1
#
# @within	realistic_explosion:explosion/on_block
#
# @input score		#falling_fire realistic_explosion.data : indicates if the debris should be fire
# @input score		#x, #z realistic_explosion.data : horizontal position of the block from the explosion, in thousandths of a block
# 
# @description		Throw a copy of the block away from the explosion
#

# Read the block
data modify storage realistic_explosion:main debris set value {block_entity:{}}
execute if score #falling_fire realistic_explosion.data matches 1 run data modify storage realistic_explosion:main debris.state set value {id:"minecraft:fire"}
execute unless data storage realistic_explosion:main debris.state run function realistic_explosion:debris/read_block
execute unless data storage realistic_explosion:main debris.state run return fail

# Aim away from a point 10 blocks under the explosion, with some randomness
execute store result score #motion realistic_explosion.data run random value -500..500
scoreboard players operation #motion realistic_explosion.data += #x realistic_explosion.data
execute store result storage realistic_explosion:main debris.x double 0.0001 run scoreboard players get #motion realistic_explosion.data
execute store result score #motion realistic_explosion.data run random value -500..500
scoreboard players operation #motion realistic_explosion.data += #z realistic_explosion.data
execute store result storage realistic_explosion:main debris.z double 0.0001 run scoreboard players get #motion realistic_explosion.data

function realistic_explosion:debris/summon with storage realistic_explosion:main debris

