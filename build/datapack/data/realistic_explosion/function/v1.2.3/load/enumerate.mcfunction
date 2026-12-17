
#> realistic_explosion:v1.2.3/load/enumerate
#
# @within	#realistic_explosion:enumerate
#

# If current major is too low, take this whole version, so an older version's minor and patch do not stay
execute unless score #realistic_explosion.major load.status matches 1.. run scoreboard players set #realistic_explosion.patch load.status 3
execute unless score #realistic_explosion.major load.status matches 1.. run scoreboard players set #realistic_explosion.minor load.status 2
execute unless score #realistic_explosion.major load.status matches 1.. run scoreboard players set #realistic_explosion.major load.status 1

# If current minor is too low, take this minor and its patch (only if major is correct)
execute if score #realistic_explosion.major load.status matches 1 unless score #realistic_explosion.minor load.status matches 2.. run scoreboard players set #realistic_explosion.patch load.status 3
execute if score #realistic_explosion.major load.status matches 1 unless score #realistic_explosion.minor load.status matches 2.. run scoreboard players set #realistic_explosion.minor load.status 2

# If current patch is too low, set it to the current patch (only if major and minor are correct)
execute if score #realistic_explosion.major load.status matches 1 if score #realistic_explosion.minor load.status matches 2 unless score #realistic_explosion.patch load.status matches 3.. run scoreboard players set #realistic_explosion.patch load.status 3

