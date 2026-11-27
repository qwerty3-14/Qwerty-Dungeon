extends CombatEvent
class_name AfterburnerEvent

const DASH_VEL : float = 8
const REST_TIME : float = 0.4
const FIRE_TRAIL := preload("uid://dkk604r4yusqn")

var dash_to : Vector2i
var particles : Node2D

func _init(dasher : CombatObject, _dash_to : Vector2i, burn_tiles : Array[Vector2i], damage : Damage) -> void:
	one_shot = true
	dash_to = _dash_to
	var dash_time = (dash_to - dasher.tile_position).length() / DASH_VEL
	wait_time = dash_time + REST_TIME
	dependent_combat_objects.append(dasher)
	var toward : float = Vector2(dash_to - dasher.tile_position).angle()
	for tile : Vector2i in burn_tiles:
		if Globals.combat_main.tile_occupied(tile):
			var watcher : TimerWatcher = TimerWatcher.new()
			watcher.activation_threshold = (cos(Vector2(tile - dasher.tile_position).angle() - toward) * (tile - dasher.tile_position).length() / (dash_to - dasher.tile_position).length()) * (dash_time / wait_time)
			if watcher.activation_threshold < 0:
				watcher.activation_threshold = 0
			watcher.threshold_reached.connect(burn_tile.bind(tile, damage))
			add_child(watcher)
	var particle_off_watcher : TimerWatcher = TimerWatcher.new()
	particle_off_watcher.activation_threshold = (dash_time / wait_time)
	particle_off_watcher.threshold_reached.connect(_on_dash_end)
	add_child(particle_off_watcher)
	timeout.connect(_on_timeout)

func _started():
	particles = FIRE_TRAIL.instantiate()
	particles.position = dependent_combat_objects[0].position
	particles.rotation = Vector2(dash_to - dependent_combat_objects[0].tile_position).angle()
	Globals.over_room_renders.combat_event_effects.add_child(particles)

func _process(_delta: float) -> void:
	if not is_stopped():
		var dash_time = (dash_to - dependent_combat_objects[0].tile_position).length() / DASH_VEL
		var prog =  min(1, (1 - time_left / wait_time) / (dash_time / wait_time))
		dependent_combat_objects[0].position = lerp(Globals.tile_to_pix_pos(dependent_combat_objects[0].tile_position), Globals.tile_to_pix_pos(dash_to), prog)
		particles.position = dependent_combat_objects[0].position

func burn_tile(tile : Vector2i, damage : Damage):
	var co : CombatObject = Globals.combat_main.combat_object_at_tile(tile)
	co.receive_damage(damage.clone())

func _on_dash_end():
	particles.turn_off()

func _on_timeout():
	dependent_combat_objects[0].move_to(dash_to)
	particles.queue_free()
