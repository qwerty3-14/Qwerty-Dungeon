extends GPUParticles2D
class_name MicroExplosionEffect

const PROCESS := preload("uid://tqky6qypfjhy")

func _init() -> void:
	one_shot = true
	amount = 40
	lifetime = 0.25
	explosiveness = 1.0
	process_material = PROCESS
