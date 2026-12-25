
#> realistic_explosion:debris/summon
#
# @executed	positioned ~-2 ~-1 ~-1
#
# @within	realistic_explosion:debris/throw with storage realistic_explosion:main debris
#
# @args		x (unknown)
#			z (unknown)
#			state (unknown)
#			block_entity (unknown)
#

# A debris starting inside the blocks around it is not stopped by them
$summon falling_block ~$(x) ~.4 ~$(z) {DropItem:0b,BlockState:$(state),TileEntityData:$(block_entity),Motion:[$(x),0.98,$(z)]}

