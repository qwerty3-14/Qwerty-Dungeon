@icon("uid://dflha4ss0pr6d")
extends Skill




func _on_damage_reciever_object_damaged(_damage: Damage, _combat_object: CombatObject) -> void:
	if _damage.type == Damage.Type.FIRE and _damage.actor_source == actor_parent and Globals.rng.randi_range(0, 99) < actor_parent.luck.value:
		_combat_object.apply_status_effect(BurnStatus.new(_damage))
