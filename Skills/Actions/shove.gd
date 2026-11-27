@icon("uid://d1dsixn7wmu3r")
extends Skill


func _on_action_tile_position_clicked(_tile_pos: Vector2i) -> void:
	if %TargetRange.can_target_position(_tile_pos):
		var dir_vec : Vector2i = _tile_pos - combat_object_grandparent.tile_position
		CombatEventManager.add_and_start_combat_event(ShoveEvent.new(combat_object_grandparent, Globals.combat_main.combat_object_at_tile(_tile_pos), _tile_pos + dir_vec * 2, Damage.new(actor_parent.might.value, Damage.Type.CRUSHING, %Action, actor_parent)))
		%Action.finish()


func _on_action_used(_action: Action) -> void:
	%TargetRange.find_tiles(combat_object_grandparent.tile_position)
	%TargetRange.highlight_tiles()
	%TargetRange.find_targets()
	%TargetRange.targets = %TargetRange.targets.filter(func(combat_object : CombatObject) : return combat_object.weight < actor_parent.might.value)
	%TargetRange.highlight_targets()
	%TargetRange.announce_targets()


func _on_action_cursor_moved(_tile_pos: Vector2i, _in_bounds: bool) -> void:
	if %TargetRange.can_target_position(_tile_pos):
		var dir_vec : Vector2i = _tile_pos - combat_object_grandparent.tile_position
		var calc_out : Dictionary[String, Variant] = Push.calculate_push(Globals.combat_main.combat_object_at_tile(_tile_pos), _tile_pos + dir_vec * 2)
		var damage : Damage = Damage.new(actor_parent.might.value, Damage.Type.CRUSHING, %Action, actor_parent)
		damage.modify_against(Globals.combat_main.combat_object_at_tile(_tile_pos))
		Push.render_forecast(calc_out, _tile_pos, damage)
	else:
		Globals.over_room_renders.remove_group("push_forecast")
		Globals.over_room_renders.clear_forecast()


func _on_action_inputs_done() -> void:
	Globals.over_room_renders.remove_group("push_forecast")
