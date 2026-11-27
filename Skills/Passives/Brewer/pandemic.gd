extends Skill


func _on_damage_reciever_object_damaged(_damage: Damage, _combat_object: CombatObject) -> void:
	if _damage.actor_source == actor_parent and _damage.type == Damage.Type.POISON and Globals.rng.randi_range(0, 99) < actor_parent.luck.value:
		CombatEventManager.add_and_start_combat_event(PandemicEvent.new(_combat_object.tile_position, _damage))
