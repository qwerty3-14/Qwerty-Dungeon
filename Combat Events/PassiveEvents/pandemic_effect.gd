extends Node2D
class_name PandemicEffect

const PROCESS_MATERIAL := preload("uid://cswon54da2jj3")
const BUBBLE_TEXTURE := preload("uid://wwiw8ula671r")

var particles : GPUParticles2D
var spread_timer : Timer
var spread_to : Array[Vector2i] = []

func _init() -> void:
	particles = GPUParticles2D.new()
	particles.amount = 20
	particles.texture = BUBBLE_TEXTURE
	particles.lifetime = 0.5
	particles.process_material = PROCESS_MATERIAL
	add_child(particles)
	spread_timer = Timer.new()
	spread_timer.one_shot = true
	spread_timer.wait_time = 0.2
	add_child(spread_timer)
	spread_timer.timeout.connect(_on_timeout)

func start_spread(_spread_to : Array[Vector2i]):
	spread_to = _spread_to
	particles.emitting = false
	spread_timer.start()
	queue_redraw()

func _process(_delta: float) -> void:
	if not spread_timer.is_stopped():
		queue_redraw()

func _draw() -> void:
	if spread_to.size() > 0:
		var prog = 1 - spread_timer.time_left / spread_timer.wait_time
		for tile : Vector2i in spread_to:
			draw_line((Globals.tile_to_pix_pos(tile) - position) * max(0, (prog - 0.5) / 0.75), (Globals.tile_to_pix_pos(tile) - position) * min(1, prog / 0.75), Color(Damage.color_code[Damage.Type.POISON]), 1)

func _on_timeout():
	queue_free()
