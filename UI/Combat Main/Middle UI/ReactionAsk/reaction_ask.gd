extends PanelContainer
class_name ReactonAsk

signal yes_pressed()
signal no_pressed()

func setup(actor : Actor, reaction : Skill, cost : int, description : String, target : Actor = null):
	%ApDisplay.set_max_value(actor.max_ap)
	%ApDisplay.set_value(actor.cur_ap)
	%ApDisplay.set_preview(cost)
	var max_hp_ratio =  (float)(actor.health.maximum) / Actor.MAX_MAX_HP
	%HealthDisplay.set_max_value(round(max_hp_ratio * ActionsMenu.MAX_HP_MAX_VALUE))
	var hp_ratio =  (float)(actor.health.current) / Actor.MAX_MAX_HP
	%HealthDisplay.set_value(round(hp_ratio * ActionsMenu.MAX_HP_MAX_VALUE))
	%HPAmount.text = str(actor.health.current)
	%ActorIcon.texture = actor.icon
	%SkillIcon.texture = reaction.icon
	
	%Description.text = description
	
	%TargetInfo.visible = false
	if target:
		%TargetInfo.visible = true
		%TargetApDisplay.set_max_value(target.max_ap)
		%TargetApDisplay.set_value(target.cur_ap)
		max_hp_ratio =  (float)(target.health.maximum) / Actor.MAX_MAX_HP
		%TargetHealthDisplay.set_max_value(round(max_hp_ratio * ActionsMenu.MAX_HP_MAX_VALUE))
		hp_ratio =  (float)(target.health.current) / Actor.MAX_MAX_HP
		%TargetHealthDisplay.set_value(round(hp_ratio * ActionsMenu.MAX_HP_MAX_VALUE))
		%TargetHPAmount.text = str(target.health.current)
		%TargetIcon.texture = target.icon

func close():
	visible = false
	CombatEventManager.resume_current_event()
	Globals.cursor_manager.turn_on_cursor()
	Globals.actions_menu.reinable_all_skills()

func _on_yes_button_pressed() -> void:
	yes_pressed.emit()
	close()


func _on_no_button_pressed() -> void:
	no_pressed.emit()
	close()
