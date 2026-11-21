extends Room



func _on_dead_tree_killed() -> void:
	tilemap.set_cell(Vector2i(11, 5), 0, Vector2i.ZERO)
	tilemap.set_cell(Vector2i(12, 5), 0, Vector2i.ZERO)
	Globals.a_star_manager.astar_update_tiles()
	%TwigBridge.visible = true
