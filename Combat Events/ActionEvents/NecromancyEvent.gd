extends CombatEvent
class_name NecromancyEvent

const BONE := preload("uid://dri51rj13q0ol")
const PART_PROCESS := preload("uid://ilrpnci4gubb")
const SKELETON := preload("uid://nre3m4uwy5y5")
const SKELETON_TEXTURE := preload("uid://dwdgf67eshv5")

var tile : Vector2i
var potency : int
var particles : GPUParticles2D 


func _init(caster : CombatObject, _potency : int, _tile : Vector2i) -> void:
	dependent_combat_objects.append(caster)
	one_shot = true
	wait_time = 1
	potency = _potency
	tile = _tile
	timeout.connect(_on_timeout)

func _started():
	particles = GPUParticles2D.new()
	particles.amount = 40
	particles.texture = BONE
	particles.one_shot = true
	particles.explosiveness = 1
	particles.process_material = PART_PROCESS
	particles.position = Globals.tile_to_pix_pos(tile) + Vector2.DOWN * 8
	Globals.over_room_renders.combat_event_effects.add_child(particles)
	var actor_info : ActorInfo = ActorInfo.new()
	@warning_ignore("integer_division")
	actor_info.base_constitution = potency / 4
	@warning_ignore("integer_division")
	actor_info.base_might = potency / 2
	@warning_ignore("integer_division")
	actor_info.base_potency = potency / 2
	@warning_ignore("integer_division")
	actor_info.base_resilience = potency / 4
	@warning_ignore("integer_division")
	actor_info.base_speed = potency / 4
	
	actor_info.base_intelligence = 0
	actor_info.base_luck = 0
	actor_info.icon = SKELETON_TEXTURE
	actor_info.character_name = "John"
	actor_info.combat_class = "Skeleton"
	
	var skeleton : CombatObject = SKELETON.instantiate()
	var actor : Actor = skeleton.get_node("Actor")
	actor.actor_info = actor_info
	Globals.combat_main.room.combat_objects_node.add_child(skeleton)
	skeleton.tile_position = tile
	skeleton.position_on_tile()
	Globals.combat_main.add_combat_object_during_combat(skeleton)

func _on_timeout():
	particles.queue_free()
