extends CombatEvent
class_name VolcanoDiveEvent

const PARTICLES := preload("uid://t54iuxxf2f6q")
const HOR_VELOCITY : float = 8
const SLAM_DOWN_TIME : float = 0.5
const EXPLODE_TIME : float = 1.0

var dive_to : Vector2i
var exploaded : bool = false
var particles : GPUParticles2D

func _init(diver : CombatObject, _dive_to : Vector2i) -> void:
	one_shot = true
	dive_to = _dive_to
	dependent_combat_objects.append(diver)
	wait_time = Vector2(_dive_to - diver.tile_position).length() / HOR_VELOCITY + SLAM_DOWN_TIME + EXPLODE_TIME
	timeout.connect(_on_timeout)

func _process(_delta: float) -> void:
	if not is_stopped():
		var prog : float = min(1, (1 - (time_left / wait_time)) / (wait_time - SLAM_DOWN_TIME - EXPLODE_TIME))
		if time_left < EXPLODE_TIME:
			if not exploaded:
				explode()
		else:
			dependent_combat_objects[0].position = lerp(Globals.tile_to_pix_pos(dependent_combat_objects[0].tile_position), Globals.tile_to_pix_pos(dive_to), prog)
			if time_left < SLAM_DOWN_TIME + EXPLODE_TIME:
				dependent_combat_objects[0].position.y += -48 * (time_left - EXPLODE_TIME) / SLAM_DOWN_TIME
			else:
				dependent_combat_objects[0].position.y += -48 * sin(prog * PI * 0.5)

func explode():
	particles = PARTICLES.instantiate()
	particles.emitting = true
	particles.position = Globals.tile_to_pix_pos(dive_to)
	Globals.over_room_renders.combat_event_effects.add_child(particles)
	exploaded = true
	dependent_combat_objects[0].move_to(dive_to)
	dependent_combat_objects[0].position_on_tile()
	var dive_actor : Actor = dependent_combat_objects[0].get_node("Actor")
	var aoe : Array[Vector2i] = Globals.tiles_in_range(dive_to, 2.5, false)
	for tile : Vector2i in aoe:
		if Globals.combat_main.tile_occupied(tile):
			var co : CombatObject = Globals.combat_main.combat_object_at_tile(tile)
			if (co.has_node("Actor") and co.get_node("Actor").constitution.value < dive_actor.potency.value):
				var dir_vec : Vector2 = Vector2(tile - dive_to).normalized()
				var crash_to : Vector2i = tile + Vector2i(roundi(dir_vec.x * 3), roundi(dir_vec.y * 3))
				var push : Push = Push.new(co, crash_to, Damage.new(dive_actor.potency.value, Damage.Type.CRUSHING, null, dive_actor))
				add_child(push)
				push.start()
			var damage : Damage = Damage.new(dive_actor.potency.value * 3, Damage.Type.FIRE, null, dive_actor)
			co.receive_damage(damage)

func _on_timeout():
	particles.queue_free()
