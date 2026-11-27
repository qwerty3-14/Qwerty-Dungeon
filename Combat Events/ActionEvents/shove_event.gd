extends CombatEvent
class_name ShoveEvent

var shove_to : Vector2i
var damage : Damage
var original_shoved_pos : Vector2i

func _init(shover : CombatObject, shoved : CombatObject, _shove_to : Vector2i, _damage : Damage):
	one_shot = true
	wait_time = 2
	#wait_time = 10
	shove_to = _shove_to
	damage = _damage
	dependent_combat_objects.append(shover)
	dependent_combat_objects.append(shoved)
	timeout.connect(_on_timeout)
	var watcher : TimerWatcher = TimerWatcher.new()
	watcher.activation_threshold = 0.25
	#watcher.activation_threshold = 0
	watcher.threshold_reached.connect(_on_threshold_reached)
	add_child(watcher)

func _started():
	original_shoved_pos = dependent_combat_objects[1].tile_position

func _process(_delta: float) -> void:
	if not is_stopped():
		var prog = min(1, (1 - time_left / wait_time) * 2)
		dependent_combat_objects[0].position = lerp(Globals.tile_to_pix_pos(dependent_combat_objects[0].tile_position), Globals.tile_to_pix_pos(original_shoved_pos), sin(prog * PI))

func _on_timeout():
	dependent_combat_objects[0].position_on_tile()

func _on_threshold_reached():
	var push : Push = Push.new(dependent_combat_objects[1], shove_to, damage)
	add_child(push)
	push.start()
