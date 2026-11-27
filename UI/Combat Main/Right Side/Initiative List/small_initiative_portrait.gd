extends Control
class_name SmallInitiativePortrait

const ATTRIBUTE_SOURCE_PANEL := preload("uid://dpl2g31j2m8c5")

var max_health : int = 30
var actor : Actor

func update_visuals(new_actor : Actor):
	if actor:
		actor.initiative.value_changed.disconnect(_on_initiative_changed)
		actor.health.health_changed.disconnect(set_hp)
	
	actor = new_actor
	%Icon.texture = actor.icon
	
	%InitiativeLabel.text = str(actor.initiative.value)
	actor.initiative.value_changed.connect(_on_initiative_changed)
	
	max_health = actor.health.maximum
	set_hp(actor.health.current)
	actor.health.health_changed.connect(set_hp)


func _process(_delta: float) -> void:
	if not %FadeTimer.is_stopped():
		modulate = Color(Color.WHITE, %FadeTimer.time_left / %FadeTimer.wait_time)
		position.x -= _delta * 60

func _make_custom_tooltip(_for_text: String) -> Object:
	var panel_contents : VBoxContainer = ATTRIBUTE_SOURCE_PANEL.instantiate()
	panel_contents.load_attribute(actor.initiative)
	panel_contents.set_title("Initiative")
	return panel_contents

func remove():
	_on_mouse_exited()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	%FadeTimer.start()
	reparent(get_parent().get_parent().get_parent())

func set_hp(value : int):
	var bar_fill = floori(37 * float(value) / max_health)
	%HealthBar.value = bar_fill

func _on_fade_timer_timeout() -> void:
	queue_free()

func _on_mouse_entered() -> void:
	Globals.cursor_manager.set_cursor_position(actor.co_parent.tile_position)
	%WoodBorder.position.x = -2

func _on_mouse_exited() -> void:
	%WoodBorder.position.x = 0

func _on_initiative_changed(_amount : int):
	%InitiativeLabel.text = str(_amount)
