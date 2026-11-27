extends StatusEffect




func _on_imbue_about_to_apply_status(_status: StatusEffect, target: CombatObject) -> void:
	target.wipe_status_effects()
