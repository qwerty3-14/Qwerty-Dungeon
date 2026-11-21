@icon("uid://ds3ouobwj38kq")
extends Skill

signal toggled(on : bool)

var bonus : AttrBonus = AttrBonus.new(4, "Primordia")

func _on_aquired_by_actor():
	Globals.combat_main.phase_starting.connect(_on_phase_starting)

func _on_phase_starting():
	if Globals.combat_main.current_phase <= 1:
		if not actor_parent.potency.bonuses.has(bonus):
			actor_parent.potency.add_bonus(bonus)
			toggled.emit(true)
	else:
		if actor_parent.potency.bonuses.has(bonus):
			actor_parent.potency.remove_bonus(bonus)
			toggled.emit(false)


func _on_attached_to_hotbar_slot(slot: SkillHotbarSlot) -> void:
	if actor_parent.potency.bonuses.has(bonus):
		slot.set_cycle_visibility(true)
	toggled.connect(slot.set_cycle_visibility)


func _on_removed_from_hotbar_slot(slot: SkillHotbarSlot) -> void:
	slot.set_cycle_visibility(false)
	if toggled.is_connected(slot.set_cycle_visibility):
		toggled.disconnect(slot.set_cycle_visibility)
