extends Room

const REANIMATED_NOBLE_M = preload("uid://dhu6god1pg1yd")
const REANIMATED_NOBLE_F = preload("uid://lqy2apjs2vkr")



func _on_tree_entered() -> void:
	for i in range(30):
		var spawn : ReinforcementSpawn = ReinforcementSpawn.new()
		spawn.phase_arriving = i + 2
		if i % 2 == 0:
			spawn.packed_combat_object = REANIMATED_NOBLE_M
			spawn.position = Globals.tile_to_pix_pos(Vector2i(8, 0))
		else:
			spawn.packed_combat_object = REANIMATED_NOBLE_F
			spawn.position = Globals.tile_to_pix_pos(Vector2i(9, 0))
		combat_objects_node.add_child(spawn)
