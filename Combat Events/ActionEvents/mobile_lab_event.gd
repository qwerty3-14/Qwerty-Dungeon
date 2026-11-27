extends CombatEvent
class_name MobileLabEvent

const LAB_TEXUTURE := preload("uid://gnrkr5ve2krc")
const CURVE := preload("uid://wd6qx7uq6qyw")
const HOP_CURVE := preload("uid://cukmgafibkmmi")
var lab : Sprite2D

func _init(brewer : CombatObject) -> void:
	one_shot = true
	wait_time = 2
	dependent_combat_objects.append(brewer)
	timeout.connect(_on_timeout)

func _started():
	lab = Sprite2D.new()
	lab.texture = LAB_TEXUTURE
	lab.modulate = Color(Color.WHITE, 0)
	lab.position = Globals.tile_to_pix_pos(dependent_combat_objects[0].tile_position) +  8 * Vector2.UP
	Globals.over_room_renders.combat_event_effects.add_child(lab)

func _process(_delta: float) -> void:
	if not is_stopped():
		var prog = 1 - (time_left / wait_time)
		lab.modulate = Color(Color.WHITE, 1 - CURVE.sample(prog))
		lab.position = Globals.tile_to_pix_pos(dependent_combat_objects[0].tile_position) + CURVE.sample(prog) * 8 * Vector2.UP
		dependent_combat_objects[0].position = Globals.tile_to_pix_pos(dependent_combat_objects[0].tile_position) + HOP_CURVE.sample(prog) * 4 * Vector2.UP 

func _on_timeout():
	dependent_combat_objects[0].position = Globals.tile_to_pix_pos(dependent_combat_objects[0].tile_position)
	if dependent_combat_objects[0].has_node("Actor"):
		var actor : Actor = dependent_combat_objects[0].get_node("Actor")
		for skill : Skill in actor.get_children():
			if skill.has_node("Potion"):
				if skill.has_node("Action"):
					var action : Action = skill.get_node("Action")
					action.reset_cooldown()
	lab.queue_free()
