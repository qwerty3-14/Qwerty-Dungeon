extends CombatEvent
class_name ThrowPotionEvent

const THROW_TEXTURE := preload("uid://dc0tak7wf2let")
const HOP_CURVE := preload("uid://dt1lqprqd30ju")
const POISON := preload("uid://l2igo7vnudx")
const DEFENSE := preload("uid://b0ptsgat8x7r1")
const WARD := preload("uid://devy7uuxxom8v")
const WEAK := preload("uid://1mb83ep2hq0q")
const SPELLBANE := preload("uid://seqfi3ik4ad4")
const THINNING := preload("uid://ctvpmxvak4tlx")
const SLOTH := preload("uid://b4og875ftb61f")
const STUPID := preload("uid://cqdan6unyxuuj")
const MISFORTUNE := preload("uid://dn73xmigf4sq6")

var throw_index : int
var enhanced : bool
var sprite : Sprite2D
var futile_stacks : int = 0

func _init(thrower : CombatObject, target : CombatObject, _throw_index : int, _enhanced : bool, _futile_stacks : int) -> void:
	one_shot = true
	wait_time = (target.tile_position - thrower.tile_position).length() * 0.125
	dependent_combat_objects.append(thrower)
	dependent_combat_objects.append(target)
	throw_index = _throw_index
	enhanced = _enhanced
	futile_stacks = _futile_stacks
	timeout.connect(_on_timeout)

func _started():
	sprite = Sprite2D.new()
	sprite.texture = THROW_TEXTURE
	sprite.vframes = 10
	sprite.frame = throw_index
	sprite.position = Globals.tile_to_pix_pos(dependent_combat_objects[0].tile_position)
	Globals.over_room_renders.combat_event_effects.add_child(sprite)

func _process(_delta: float) -> void:
	if not is_stopped() and sprite:
		var progress : float = 1.0 - (time_left / wait_time)
		sprite.position = lerp(dependent_combat_objects[0].global_position, dependent_combat_objects[1].global_position, progress)
		sprite.position.y += -16 * HOP_CURVE.sample(progress) 

func _on_timeout():
	var actor : Actor = dependent_combat_objects[0].get_node("Actor")
	match throw_index:
		0:
			var damage : Damage = Damage.new(actor.potency.value, Damage.Type.POISON, null, actor)
			dependent_combat_objects[1].receive_damage(damage)
			var status := POISON.instantiate()
			status.damage = damage
			dependent_combat_objects[1].apply_status_effect(status)
		1:
			var status := DEFENSE.instantiate()
			dependent_combat_objects[1].apply_status_effect(status)
		2:
			var status := WARD.instantiate()
			dependent_combat_objects[1].apply_status_effect(status)
		3:
			var status := WEAK.instantiate()
			if enhanced:
				status.enhanced = true
			dependent_combat_objects[1].apply_status_effect_resistable(status, actor.potency.value + futile_stacks * 3)
		4:
			var status := SPELLBANE.instantiate()
			if enhanced:
				status.enhanced = true
			dependent_combat_objects[1].apply_status_effect_resistable(status, actor.potency.value + futile_stacks * 3)
		5:
			var status := THINNING.instantiate()
			if enhanced:
				status.enhanced = true
			dependent_combat_objects[1].apply_status_effect_resistable(status, actor.potency.value + futile_stacks * 3)
		6:
			var status := SLOTH.instantiate()
			if enhanced:
				status.enhanced = true
			dependent_combat_objects[1].apply_status_effect_resistable(status, actor.potency.value + futile_stacks * 3)
		7:
			var status := STUPID.instantiate()
			if enhanced:
				status.enhanced = true
			dependent_combat_objects[1].apply_status_effect_resistable(status, actor.potency.value + futile_stacks * 3)
		8:
			var status := MISFORTUNE.instantiate()
			if enhanced:
				status.enhanced = true
			dependent_combat_objects[1].apply_status_effect_resistable(status, actor.potency.value + futile_stacks * 3)
		9:
			dependent_combat_objects[1].wipe_status_effects()
	sprite.queue_free()
