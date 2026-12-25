
#> realistic_explosion:v1.3.0/load/confirm_load
#
# @within	realistic_explosion:v1.3.0/load/secondary
#

# Confirm load
tellraw @a[tag=convention.debug] {"text":"[Loaded RealisticExplosion v1.3.0]","color":"green"}
scoreboard players set #realistic_explosion.loaded load.status 1

