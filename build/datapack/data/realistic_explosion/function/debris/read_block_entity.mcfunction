
#> realistic_explosion:debris/read_block_entity
#
# @executed	positioned ~-2 ~-1 ~-1
#
# @within	realistic_explosion:debris/read_block
#
# @output storage	realistic_explosion:main debris.block_entity : the data of the block, without the items it holds
#

# The items fall on the ground when the block breaks, so the debris keeps none
data modify storage realistic_explosion:main debris.block_entity set from block ~ ~ ~
data remove storage realistic_explosion:main debris.block_entity.Items
data remove storage realistic_explosion:main debris.block_entity.LootTable
data remove storage realistic_explosion:main debris.block_entity.RecordItem
data remove storage realistic_explosion:main debris.block_entity.Book
data remove storage realistic_explosion:main debris.block_entity.item
data remove storage realistic_explosion:main debris.block_entity.RecipesUsed

