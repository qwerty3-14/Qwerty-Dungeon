extends Node2D
class_name HealNumberPopup

const SHADER := preload("uid://bee3ejpxmkqig")
const CURVE := preload("uid://dvplefdsqnrm8")

var timer : Timer
var start_y : float = 0

func _init(number : int) -> void:
	var label : Label = Label.new()
	label.text = str(number)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size = Vector2(16, 7)
	label.position = Vector2(-8, -4)
	label.add_theme_color_override("font_color", Color("7fd948"))
	label.material = SHADER
	add_child(label)
	timer = Timer.new()
	timer.one_shot = true
	timer.autostart = true
	timer.timeout.connect(_on_timer_timeout)
	add_child(timer)

func _ready() -> void:
	start_y = position.y

func _process(_delta: float) -> void:
	position.y = start_y + -16 * CURVE.sample(1 - (timer.time_left / timer.wait_time))

func _on_timer_timeout() -> void:
	queue_free()
