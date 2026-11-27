@icon("uid://cl1mqf86oliw2")
extends Skill

signal potion_to_throw_requested()
signal throw_picked()
signal throw_ended()
signal potion_consumed()

var throw_index : int = -1
var status_icon : Texture2D
var enhanced : bool = false
var futile_stacks : int = 0

func _on_action_post_used_setup() -> void:
	potion_to_throw_requested.emit()


func _on_throw_selected(_index : int, _status_icon : Texture2D, _enhanced : bool, _futile_stacks : int):
	throw_index = _index
	status_icon = _status_icon
	enhanced = _enhanced
	futile_stacks = _futile_stacks
	throw_picked.emit()
	%TargetRange.setup_attack_range(combat_object_grandparent.tile_position)


func _on_action_cursor_moved(_tile_pos: Vector2i, _in_bounds: bool) -> void:
	if _in_bounds and %TargetRange.can_target_position(_tile_pos) and throw_index != -1:
		var forecast : ForecastLine = ForecastLine.new()
		forecast.status_icons.append(status_icon)
		if throw_index == 0:
			forecast.damage_instances.append(Damage.new(actor_parent.potency.value, Damage.Type.POISON, %Action, actor_parent))
		Globals.over_room_renders.create_or_move_action_forecast(_tile_pos, [forecast])
	else:
		Globals.over_room_renders.clear_forecast()

func _on_action_tile_position_clicked(_tile_pos: Vector2i) -> void:
	if throw_index != -1 and %TargetRange.can_target_position(_tile_pos):
		CombatEventManager.add_and_start_combat_event(ThrowPotionEvent.new(combat_object_grandparent, Globals.combat_main.combat_object_at_tile(_tile_pos), throw_index, enhanced, futile_stacks))
		potion_consumed.emit()
		%Action.finish()

func _on_action_inputs_done() -> void:
	throw_index = -1

func _on_action_ended() -> void:
	throw_ended.emit()
