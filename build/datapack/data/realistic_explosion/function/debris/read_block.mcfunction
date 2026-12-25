
#> realistic_explosion:debris/read_block
#
# @executed	positioned ~-2 ~-1 ~-1
#
# @within	realistic_explosion:debris/throw
#
# @output storage	realistic_explosion:main debris.state : the block and its properties, absent for a block that does not fly
# @output storage	realistic_explosion:main debris.block_entity : the data of the block, without the items it holds
#

# The count empties the slot when the loot table gives nothing
loot replace entity @s contents 1 loot realistic_explosion:block_state
data modify storage realistic_explosion:main debris.state set from entity @s item.components."minecraft:custom_data"
execute if data block ~ ~ ~ id run function realistic_explosion:debris/read_block_entity

