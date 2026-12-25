
#> realistic_explosion:explosion/on_block
#
# @executed	positioned ~-2 ~-1 ~-1
#
# @within	realistic_explosion:explosion/main [ positioned ~-2 ~-1 ~-1 ]
#			realistic_explosion:explosion/main [ positioned ~-2 ~0 ~-1 ]
#			realistic_explosion:explosion/main [ positioned ~-2 ~1 ~-1 ]
#			realistic_explosion:explosion/main [ positioned ~-2 ~-1 ~0 ]
#			realistic_explosion:explosion/main [ positioned ~-2 ~0 ~0 ]
#			realistic_explosion:explosion/main [ positioned ~-2 ~1 ~0 ]
#			realistic_explosion:explosion/main [ positioned ~-2 ~-1 ~1 ]
#			realistic_explosion:explosion/main [ positioned ~-2 ~0 ~1 ]
#			realistic_explosion:explosion/main [ positioned ~-2 ~1 ~1 ]
#			realistic_explosion:explosion/main [ positioned ~-1 ~-1 ~-2 ]
#			realistic_explosion:explosion/main [ positioned ~-1 ~0 ~-2 ]
#			realistic_explosion:explosion/main [ positioned ~-1 ~1 ~-2 ]
#			realistic_explosion:explosion/main [ positioned ~-1 ~-2 ~-1 ]
#			realistic_explosion:explosion/main [ positioned ~-1 ~2 ~-1 ]
#			realistic_explosion:explosion/main [ positioned ~-1 ~-2 ~0 ]
#			realistic_explosion:explosion/main [ positioned ~-1 ~2 ~0 ]
#			realistic_explosion:explosion/main [ positioned ~-1 ~-2 ~1 ]
#			realistic_explosion:explosion/main [ positioned ~-1 ~2 ~1 ]
#			realistic_explosion:explosion/main [ positioned ~-1 ~-1 ~2 ]
#			realistic_explosion:explosion/main [ positioned ~-1 ~0 ~2 ]
#			realistic_explosion:explosion/main [ positioned ~-1 ~1 ~2 ]
#			realistic_explosion:explosion/main [ positioned ~0 ~-1 ~-2 ]
#			realistic_explosion:explosion/main [ positioned ~0 ~0 ~-2 ]
#			realistic_explosion:explosion/main [ positioned ~0 ~1 ~-2 ]
#			realistic_explosion:explosion/main [ positioned ~0 ~-2 ~-1 ]
#			realistic_explosion:explosion/main [ positioned ~0 ~2 ~-1 ]
#			realistic_explosion:explosion/main [ positioned ~0 ~-2 ~0 ]
#			realistic_explosion:explosion/main [ positioned ~0 ~2 ~0 ]
#			realistic_explosion:explosion/main [ positioned ~0 ~-2 ~1 ]
#			realistic_explosion:explosion/main [ positioned ~0 ~2 ~1 ]
#			realistic_explosion:explosion/main [ positioned ~0 ~-1 ~2 ]
#			realistic_explosion:explosion/main [ positioned ~0 ~0 ~2 ]
#			realistic_explosion:explosion/main [ positioned ~0 ~1 ~2 ]
#			realistic_explosion:explosion/main [ positioned ~1 ~-1 ~-2 ]
#			realistic_explosion:explosion/main [ positioned ~1 ~0 ~-2 ]
#			realistic_explosion:explosion/main [ positioned ~1 ~1 ~-2 ]
#			realistic_explosion:explosion/main [ positioned ~1 ~-2 ~-1 ]
#			realistic_explosion:explosion/main [ positioned ~1 ~2 ~-1 ]
#			realistic_explosion:explosion/main [ positioned ~1 ~-2 ~0 ]
#			realistic_explosion:explosion/main [ positioned ~1 ~2 ~0 ]
#			realistic_explosion:explosion/main [ positioned ~1 ~-2 ~1 ]
#			realistic_explosion:explosion/main [ positioned ~1 ~2 ~1 ]
#			realistic_explosion:explosion/main [ positioned ~1 ~-1 ~2 ]
#			realistic_explosion:explosion/main [ positioned ~1 ~0 ~2 ]
#			realistic_explosion:explosion/main [ positioned ~1 ~1 ~2 ]
#			realistic_explosion:explosion/main [ positioned ~2 ~-1 ~-1 ]
#			realistic_explosion:explosion/main [ positioned ~2 ~0 ~-1 ]
#			realistic_explosion:explosion/main [ positioned ~2 ~1 ~-1 ]
#			realistic_explosion:explosion/main [ positioned ~2 ~-1 ~0 ]
#			realistic_explosion:explosion/main [ positioned ~2 ~0 ~0 ]
#			realistic_explosion:explosion/main [ positioned ~2 ~1 ~0 ]
#			realistic_explosion:explosion/main [ positioned ~2 ~-1 ~1 ]
#			realistic_explosion:explosion/main [ positioned ~2 ~0 ~1 ]
#			realistic_explosion:explosion/main [ positioned ~2 ~1 ~1 ]
#
# @input score		#power_state realistic_explosion.data : the power state of the explosion (0, 1, 2 or 3)
# 
# @description		Destroy the block if it can be destroyed by the explosion, and throw its debris
#

# A TNT block is lit instead of destroyed
execute if block ~ ~ ~ tnt run return run function realistic_explosion:explosion/light_tnt

execute if score #power_state realistic_explosion.data matches 0 unless block ~ ~ ~ #realistic_explosion:no_blast_resistance run return fail
execute if score #power_state realistic_explosion.data matches 1 unless block ~ ~ ~ #realistic_explosion:equal_and_below_1200 run return fail
execute if score #power_state realistic_explosion.data matches 2 unless block ~ ~ ~ #realistic_explosion:equal_and_below_3600000 run return fail
execute if score #power_state realistic_explosion.data matches 3 unless block ~ ~ ~ #realistic_explosion:all run return fail

# A shulker box keeps its items inside, so it falls as an item
execute if block ~ ~ ~ #shulker_boxes run loot spawn ~ ~ ~ mine ~ ~ ~
execute unless block ~ ~ ~ #shulker_boxes run function realistic_explosion:debris/throw
setblock ~ ~ ~ air destroy

