
#> realistic_explosion:explosion/main
#
# @within	realistic_explosion:explode
#			realistic_explosion:explode [ align xyz & positioned ~.5 ~ ~.5 ]
#
# @executed			as the temporary item display & at the center of the block of the explosion
# 
# @input score		#explosion_power realistic_explosion.data : the power of the explosion
# @input score		#falling_fire realistic_explosion.data : indicates if the explosion should spawn falling block "fire" (default: 0)
# 
# @output score		#power_state realistic_explosion.data : the power state of the explosion (0, 1, 2 or 3)
#

scoreboard players set #power_state realistic_explosion.data 0
execute if score #explosion_power realistic_explosion.data matches 1200.. run scoreboard players set #power_state realistic_explosion.data 1
execute if score #explosion_power realistic_explosion.data matches 3600000.. run scoreboard players set #power_state realistic_explosion.data 2
execute if score #explosion_power realistic_explosion.data matches 10000000.. run scoreboard players set #power_state realistic_explosion.data 3

# Changing a state of the nearest TNT succeeds only if there is some, so the search costs one command without any
execute store success score #near_tnt realistic_explosion.data run fill ~-1 ~-1 ~-1 ~1 ~1 ~1 tnt[unstable=true] replace tnt[unstable=false] strict
execute if score #near_tnt realistic_explosion.data matches 1 run function realistic_explosion:explosion/light_nearest_tnt

# Destroy the nearest 27 blocks without dropping anything but the containers and what they hold
fill ~-1 ~-1 ~-1 ~1 ~1 ~1 air replace #realistic_explosion:containers destroy
execute if score #power_state realistic_explosion.data matches 0 run fill ~-1 ~-1 ~-1 ~1 ~1 ~1 air replace #realistic_explosion:no_blast_resistance
execute if score #power_state realistic_explosion.data matches 1 run fill ~-1 ~-1 ~-1 ~1 ~1 ~1 air replace #realistic_explosion:equal_and_below_1200
execute if score #power_state realistic_explosion.data matches 2 run fill ~-1 ~-1 ~-1 ~1 ~1 ~1 air replace #realistic_explosion:equal_and_below_3600000
execute if score #power_state realistic_explosion.data matches 3 run fill ~-1 ~-1 ~-1 ~1 ~1 ~1 air replace #realistic_explosion:all

# The outer blocks fly instead of dropping their item. The schedule puts the rule back if the chain of commands is cut
execute store result score #block_drops realistic_explosion.data run gamerule block_drops
execute if score #block_drops realistic_explosion.data matches 1 run schedule function realistic_explosion:explosion/restore_block_drops 1t
execute if score #block_drops realistic_explosion.data matches 1 run gamerule block_drops false
scoreboard players set #x realistic_explosion.data -2000
scoreboard players set #z realistic_explosion.data -1000
execute positioned ~-2 ~-1 ~-1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~-2 ~0 ~-1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~-2 ~1 ~-1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
scoreboard players set #x realistic_explosion.data -2000
scoreboard players set #z realistic_explosion.data 0
execute positioned ~-2 ~-1 ~0 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~-2 ~0 ~0 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~-2 ~1 ~0 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
scoreboard players set #x realistic_explosion.data -2000
scoreboard players set #z realistic_explosion.data 1000
execute positioned ~-2 ~-1 ~1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~-2 ~0 ~1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~-2 ~1 ~1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
scoreboard players set #x realistic_explosion.data -1000
scoreboard players set #z realistic_explosion.data -2000
execute positioned ~-1 ~-1 ~-2 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~-1 ~0 ~-2 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~-1 ~1 ~-2 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
scoreboard players set #x realistic_explosion.data -1000
scoreboard players set #z realistic_explosion.data -1000
execute positioned ~-1 ~-2 ~-1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~-1 ~2 ~-1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
scoreboard players set #x realistic_explosion.data -1000
scoreboard players set #z realistic_explosion.data 0
execute positioned ~-1 ~-2 ~0 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~-1 ~2 ~0 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
scoreboard players set #x realistic_explosion.data -1000
scoreboard players set #z realistic_explosion.data 1000
execute positioned ~-1 ~-2 ~1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~-1 ~2 ~1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
scoreboard players set #x realistic_explosion.data -1000
scoreboard players set #z realistic_explosion.data 2000
execute positioned ~-1 ~-1 ~2 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~-1 ~0 ~2 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~-1 ~1 ~2 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
scoreboard players set #x realistic_explosion.data 0
scoreboard players set #z realistic_explosion.data -2000
execute positioned ~0 ~-1 ~-2 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~0 ~0 ~-2 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~0 ~1 ~-2 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
scoreboard players set #x realistic_explosion.data 0
scoreboard players set #z realistic_explosion.data -1000
execute positioned ~0 ~-2 ~-1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~0 ~2 ~-1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
scoreboard players set #x realistic_explosion.data 0
scoreboard players set #z realistic_explosion.data 0
execute positioned ~0 ~-2 ~0 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~0 ~2 ~0 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
scoreboard players set #x realistic_explosion.data 0
scoreboard players set #z realistic_explosion.data 1000
execute positioned ~0 ~-2 ~1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~0 ~2 ~1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
scoreboard players set #x realistic_explosion.data 0
scoreboard players set #z realistic_explosion.data 2000
execute positioned ~0 ~-1 ~2 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~0 ~0 ~2 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~0 ~1 ~2 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
scoreboard players set #x realistic_explosion.data 1000
scoreboard players set #z realistic_explosion.data -2000
execute positioned ~1 ~-1 ~-2 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~1 ~0 ~-2 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~1 ~1 ~-2 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
scoreboard players set #x realistic_explosion.data 1000
scoreboard players set #z realistic_explosion.data -1000
execute positioned ~1 ~-2 ~-1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~1 ~2 ~-1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
scoreboard players set #x realistic_explosion.data 1000
scoreboard players set #z realistic_explosion.data 0
execute positioned ~1 ~-2 ~0 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~1 ~2 ~0 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
scoreboard players set #x realistic_explosion.data 1000
scoreboard players set #z realistic_explosion.data 1000
execute positioned ~1 ~-2 ~1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~1 ~2 ~1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
scoreboard players set #x realistic_explosion.data 1000
scoreboard players set #z realistic_explosion.data 2000
execute positioned ~1 ~-1 ~2 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~1 ~0 ~2 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~1 ~1 ~2 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
scoreboard players set #x realistic_explosion.data 2000
scoreboard players set #z realistic_explosion.data -1000
execute positioned ~2 ~-1 ~-1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~2 ~0 ~-1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~2 ~1 ~-1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
scoreboard players set #x realistic_explosion.data 2000
scoreboard players set #z realistic_explosion.data 0
execute positioned ~2 ~-1 ~0 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~2 ~0 ~0 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~2 ~1 ~0 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
scoreboard players set #x realistic_explosion.data 2000
scoreboard players set #z realistic_explosion.data 1000
execute positioned ~2 ~-1 ~1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~2 ~0 ~1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block
execute positioned ~2 ~1 ~1 unless block ~ ~ ~ air run function realistic_explosion:explosion/on_block

execute if score #block_drops realistic_explosion.data matches 1 run gamerule block_drops true
execute if score #block_drops realistic_explosion.data matches 1 run schedule clear realistic_explosion:explosion/restore_block_drops

kill @s

