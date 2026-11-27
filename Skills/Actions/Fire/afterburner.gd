@icon("uid://dx3tp2omnh4vp")
extends Skill

var burn_tiles : Array[Vector2i] = []

func _on_action_used(_action: Action) -> void:
	%TargetRange.setup_unoccupied_and_unblocked_tile_range(combat_object_grandparent.tile_position)



func _on_action_cursor_moved(_tile_pos: Vector2i, _in_bounds: bool) -> void:
	Globals.over_room_renders.clear_group("Afterburner")
	if _in_bounds and %TargetRange.tiles.has(_tile_pos):
		var dash_tiles : Array[Vector2i] = Globals.tiles_between(combat_object_grandparent.tile_position, _tile_pos)
		dash_tiles.append(combat_object_grandparent.tile_position)
		dash_tiles.append(_tile_pos)
		burn_tiles.clear()
		for tile : Vector2i in dash_tiles:
			for dir : Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				if not dash_tiles.has(tile + dir) and not burn_tiles.has(tile + dir):
					burn_tiles.append(tile + dir)
		Globals.cursor_manager.set_cursor_extra_tiles(burn_tiles)
		Globals.over_room_renders.line_arrow(combat_object_grandparent.tile_position, _tile_pos, "Afterburner")
		Globals.over_room_renders.filter_forecast(burn_tiles)
		for tile : Vector2i in burn_tiles:
			if Globals.combat_main.tile_occupied(tile):
				var co : CombatObject = Globals.combat_main.combat_object_at_tile(tile)
				var damage : Damage = Damage.new(actor_parent.potency.value, Damage.Type.FIRE, %Action, actor_parent)
				damage.modify_against(co)
				var line : ForecastLine = ForecastLine.new()
				line.damage_instances.append(damage)
				Globals.over_room_renders.action_forecast(tile, [line], false)
	else:
		Globals.over_room_renders.clear_forecast()
		Globals.cursor_manager.set_cursor_extra_tiles([])
		Globals.over_room_renders.remove_group("Afterburner")


func _on_action_inputs_done() -> void:
		Globals.over_room_renders.clear_forecast()
		Globals.cursor_manager.set_cursor_extra_tiles([])
		Globals.over_room_renders.remove_group("Afterburner")


func _on_action_tile_position_clicked(_tile_pos: Vector2i) -> void:
	if %TargetRange.tiles.has(_tile_pos):
		CombatEventManager.add_and_start_combat_event(AfterburnerEvent.new(combat_object_grandparent, _tile_pos, burn_tiles, Damage.new(actor_parent.potency.value, Damage.Type.FIRE, %Action, actor_parent)))
		%Action.finish()
