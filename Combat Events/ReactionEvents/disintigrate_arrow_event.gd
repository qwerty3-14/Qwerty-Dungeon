extends CombatEvent
class_name DisintigrateArrowEvent

var ranged_effect : RangedEffect
var arrow_explosion : MicroExplosionEffect
var fist_explosion : MicroExplosionEffect

func _init(intercepter : CombatObject, attacker : CombatObject) -> void:
	wait_time = 0.5
	one_shot = true
	dependent_combat_objects.append(intercepter)
	dependent_combat_objects.append(attacker)
	timeout.connect(_on_timeout)
	var watcher : TimerWatcher = TimerWatcher.new()
	watcher.activation_threshold = 0.25
	watcher.threshold_reached.connect(_on_threshold_reached)
	add_child(watcher)

func _process(_delta: float) -> void:
	if not is_stopped():
		var prog : float = 1.0 - (time_left / wait_time)
		dependent_combat_objects[1].position = Globals.tile_to_pix_pos(dependent_combat_objects[1].tile_position) + lerp(Vector2.ZERO,  (Globals.tile_to_pix_pos(dependent_combat_objects[0].tile_position) - Globals.tile_to_pix_pos(dependent_combat_objects[1].tile_position)).normalized() * 16, sin(PI * prog))

func _started():
	ranged_effect = RangedEffect.new(dependent_combat_objects[1].tile_position, dependent_combat_objects[0].tile_position, self, true)
	ranged_effect.position = Globals.tile_to_pix_pos(dependent_combat_objects[1].tile_position)
	Globals.over_room_renders.add_child(ranged_effect)

func _on_threshold_reached():
	arrow_explosion = MicroExplosionEffect.new()
	arrow_explosion.position = (Globals.tile_to_pix_pos(dependent_combat_objects[0].tile_position) + Globals.tile_to_pix_pos(dependent_combat_objects[1].tile_position)) / 2
	Globals.over_room_renders.combat_event_effects.add_child(arrow_explosion)
	fist_explosion = MicroExplosionEffect.new()
	fist_explosion.position = Globals.tile_to_pix_pos(dependent_combat_objects[0].tile_position) + Vector2(8, -4)
	Globals.over_room_renders.combat_event_effects.add_child(fist_explosion)
	#add burn up animation here

func _on_timeout() -> void:
	dependent_combat_objects[0].position_on_tile()
	dependent_combat_objects[1].position_on_tile()
	if ranged_effect:
		ranged_effect.queue_free()
		arrow_explosion.queue_free()
		fist_explosion.queue_free()
