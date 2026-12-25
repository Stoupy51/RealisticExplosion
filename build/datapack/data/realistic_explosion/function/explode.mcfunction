
#> realistic_explosion:explode
#
# @within	Nothing, this function is manually called by the Library's User
#
# @executed			as unknown entity & at the explosion origin
# 
# @input score		#explosion_power realistic_explosion.data : the power of the explosion
# @input score		#falling_fire realistic_explosion.data : indicates if the explosion should spawn falling block "fire" (default: 0)
# 
# @description		Destroy the blocks around the position, and throw the outer ones
#

# Create the scoreboard objective if it doesn't exist
scoreboard objectives add realistic_explosion.data dummy

# The item display holds what the loot table reads, and debris start from the center of their block
execute align xyz positioned ~.5 ~ ~.5 summon item_display run function realistic_explosion:explosion/main

