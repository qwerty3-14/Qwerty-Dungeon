extends Node2D
class_name RangedEffect

const GRADIENT := preload("uid://bchmeaflm2707")

var start : Vector2i
var end : Vector2i
var timer : Timer
var burns_up : bool = false

func _init(_start : Vector2i, _end : Vector2i, _timer : Timer, _burns_up : bool = false) -> void:
	start = _start
	end = _end
	timer = _timer
	burns_up = _burns_up

func _process(_delta: float) -> void:
	if burns_up and (1 - timer.time_left / timer.wait_time) > 0.25:
		visible = false
	queue_redraw()

func _draw() -> void:
	var color_prog = 0
	var front_prog = min(1, (1 - timer.time_left / timer.wait_time) / 0.5)
	var back_prog = max(0, min(1, ((1 - timer.time_left / timer.wait_time)  - 0.15) / 0.5))
	if burns_up:
		color_prog = min(1, front_prog * 2)
	#print("front: " + str(front_prog) + ", back: " + str(back_prog))
	var dir_vec : Vector2 = Globals.tile_to_pix_pos(end) - Globals.tile_to_pix_pos(start)
	draw_line(dir_vec * back_prog, dir_vec * front_prog, GRADIENT.sample(color_prog), 2)
	draw_line(dir_vec * back_prog, dir_vec * front_prog, Color(GRADIENT.sample(color_prog), 0.5), 4)
