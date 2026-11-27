@icon("uid://glbiq1575frf")
extends Skill


func _on_action_cursor_moved(_tile_pos: Vector2i, _in_bounds: bool) -> void:
	if _in_bounds and %TargetRange.tiles.has(_tile_pos):
		var aoe : Array[Vector2i] = Globals.tiles_in_range(_tile_pos, 2.5, false)
		Globals.over_room_renders.filter_forecast(aoe)
		Globals.over_room_renders.clear_group("push_forecast")
		for tile : Vector2i in aoe:
			if Globals.combat_main.tile_occupied(tile):
				var co : CombatObject = Globals.combat_main.combat_object_at_tile(tile)
				if not Globals.over_room_renders.has_forecast_at(tile):
					var damage : Damage = Damage.new(actor_parent.potency.value * 3, Damage.Type.FIRE, %Action, actor_parent)
					damage.modify_against(co)
					var forecast : ForecastLine = ForecastLine.new()
					forecast.damage_instances.append(damage)
					Globals.over_room_renders.action_forecast(tile, [forecast])
				if (co.has_node("Actor") and co.get_node("Actor").constitution.value < actor_parent.potency.value):
					var dir_vec : Vector2 = Vector2(tile - _tile_pos).normalized()
					var crash_to : Vector2i = tile + Vector2i(roundi(dir_vec.x * 3), roundi(dir_vec.y * 3))
					var crash_damage : Damage = Damage.new(actor_parent.potency.value, Damage.Type.CRUSHING, %Action, actor_parent)
					crash_damage.modify_against(co)
					var calc_out : Dictionary[String, Variant] = Push.calculate_push(co, crash_to)
					Push.render_forecast(calc_out, tile, crash_damage)
	else:
		Globals.over_room_renders.clear_forecast()
		Globals.over_room_renders.remove_group("push_forecast")


func _on_action_inputs_done() -> void:
	Globals.cursor_manager.set_cursor_aoe(0)
	Globals.over_room_renders.clear_forecast()
	Globals.over_room_renders.remove_group("push_forecast")


func _on_action_used(_action: Action) -> void:
	%TargetRange.setup_unoccupied_tile_range(combat_object_grandparent.tile_position)
	Globals.cursor_manager.set_cursor_aoe(2.5)


func _on_need_info_panel_extras(info_panel: InfoPanel) -> void:
	info_panel.load_range(%TargetRange)
	info_panel.load_radius(2.5)


func _on_action_tile_position_clicked(_tile_pos: Vector2i) -> void:
	if %TargetRange.tiles.has(_tile_pos):
		CombatEventManager.add_and_start_combat_event(VolcanoDiveEvent.new(combat_object_grandparent, _tile_pos))
		%Action.finish()
