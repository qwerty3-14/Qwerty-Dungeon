extends Skill


func _on_damage_reciever_object_modifying_damage(_damage: Damage, _combat_object: CombatObject) -> void:
	if _combat_object.has_node("Actor") and _damage.actor_source == actor_parent:
		var target_actor : Actor = _combat_object.get_node("Actor")
		if target_actor.alignment == actor_parent.alignment:
			_damage.type = Damage.Type.DIRECT
			_damage.amount = 1
