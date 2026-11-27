@icon("uid://dmwxijsc0g5jv")
extends Skill


func _on_action_used(_action: Action) -> void:
	var line : ForecastLine = ForecastLine.new()
	var damage : Damage = Damage.new(5, Damage.Type.FIRE, %Action, actor_parent)
	damage.modify_against(combat_object_grandparent)
	line.damage_instances.append(damage)
	Globals.over_room_renders.action_forecast(combat_object_grandparent.tile_position, [line])


func _on_action_tile_position_clicked(_tile_pos: Vector2i) -> void:
	combat_object_grandparent.receive_damage(Damage.new(5, Damage.Type.FIRE, %Action, actor_parent))
	actor_parent.spend_ap(-2)
	%Action.finish()
