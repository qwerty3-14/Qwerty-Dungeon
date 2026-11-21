extends Control
class_name SkillTree

signal points_changed(_points : int)
signal actor_loaded(_actor : Actor)

@export var combat_class : String = "Class Name"
@export var actor : Actor

var slots : Dictionary[String, SkillTreeSlot]

var points : int = 0
var aquired_skills_save : Array[String] = []

func _ready() -> void:
	for node : Node in get_children():
		if node is SkillTreeSlot:
			var slot : SkillTreeSlot = node
			slots[slot.library_key] = slot

func _on_skill_aquired(key : String):
	if actor:
		SkillLibrary.give_skill_to_actor(actor, key)
		aquired_skills_save.append(key)
		#skill.duplicate().move_to_actor(actor)
	points -= 1
	points_changed.emit(points)

func load_actor(_actor : Actor):
	actor = _actor
	actor_loaded.emit(actor)

func give_point():
	points += 1
	points_changed.emit(points)

func give_points(amt : int):
	points += amt
	points_changed.emit(points)
	
