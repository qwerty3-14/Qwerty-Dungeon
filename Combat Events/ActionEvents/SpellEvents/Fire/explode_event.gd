extends CombatEvent
class_name ExplodeEvent

const PARTICLES := preload("uid://dqxdsxywdag37")

var particles : GPUParticles2D
var self_damage : Damage 
var other_damage : Damage

func _init(I_go_boom : CombatObject, _self_damage : Damage, _other_damage : Damage) -> void:
	one_shot = true
	wait_time = 1
	dependent_combat_objects.append(I_go_boom)
	timeout.connect(_on_timeout)
	self_damage = _self_damage
	other_damage = _other_damage

func _started():
	particles = PARTICLES.instantiate()
	particles.emitting = true
	Globals.over_room_renders.combat_event_effects.add_child(particles)
	particles.position = Globals.tile_to_pix_pos(dependent_combat_objects[0].tile_position)
	var tiles : Array[Vector2i] = Globals.tiles_in_range(dependent_combat_objects[0].tile_position, 1.5, false)
	for tile : Vector2i in tiles:
		if Globals.combat_main.tile_occupied(tile):
			var combat_object : CombatObject = Globals.combat_main.combat_object_at_tile(tile)
			combat_object.receive_damage(other_damage.clone())
	dependent_combat_objects[0].receive_damage(self_damage)

func _on_timeout():
	particles.queue_free()
