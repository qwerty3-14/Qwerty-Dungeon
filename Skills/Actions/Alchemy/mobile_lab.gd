extends Skill


const LAB_TEXUTURE := preload("uid://gnrkr5ve2krc")


func _on_action_used(_action: Action) -> void:
	var forecast : ForecastLine = ForecastLine.new()
	forecast.status_icons.append(LAB_TEXUTURE)
	Globals.over_room_renders.action_forecast(combat_object_grandparent.tile_position, [forecast])


func _on_action_inputs_done() -> void:
	Globals.over_room_renders.clear_forecast()


func _on_action_tile_position_clicked(_tile_pos: Vector2i) -> void:
	CombatEventManager.add_and_start_combat_event(MobileLabEvent.new(combat_object_grandparent))
	%Action.finish()
