extends APSpender
class_name Reaction

signal request_granted()
signal request_denied()

var skill : Skill
var actor : Actor

func _ready() -> void:
	if get_parent() is Skill:
		skill = get_parent()
		skill.aquired_by_actor.connect(_on_aquired_by_actor)

func _on_aquired_by_actor(_actor : Actor):
	actor = _actor
	Globals.over_room_renders.get_reaction_panel().yes_pressed.connect(_on_yes)
	Globals.over_room_renders.get_reaction_panel().no_pressed.connect(_on_no)

func start_request(description : String, target : Actor = null):
	if actor.alignment != Globals.alignment.PLAYABLE:
		request_granted.emit()
	else:
		CombatEventManager.pause_current_event()
		Globals.over_room_renders.set_reaction_panel(actor, skill, ap_cost, description, target)
		Globals.cursor_manager.turn_off_cursor()
		Globals.actions_menu.disable_all_skills()

func _on_yes():
	request_granted.emit()
	
func _on_no():
	request_denied.emit()
