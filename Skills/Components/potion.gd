extends Node
class_name Potion

signal transformed()
signal transformed_imbue()
signal transformed_throw()
signal reverted()
signal imbue_confirmed()
signal throw_selected(index : int, status_icon : Texture2D, enhanced : bool, _futile_stacks : int)
signal any_throw_picked()

enum modes {DRINK, IMBUE, THROW}

@export_category("Status Paths")
@export var drink_path : String = ""
@export var imbue_path : String = ""

@export_category("Status Icons")
@export var drink_icon : Texture2D

@export_category("Alt Icons")
@export var default_icon : Texture2D
@export var imbue_icon : Texture2D
@export var throw_icon : Texture2D

@export_category("Other")
@export var action : Action
@export var throw_index : int = 0
@export var enhanced : bool = false

var skill_parent : Skill
var current_mode : modes = modes.DRINK
var drink_scene : PackedScene 
var imbue_scene : PackedScene 
var selected_for_throw : bool = false
var futile_stacks : int = 0

func _ready() -> void:
	if drink_path:
		drink_scene = load(drink_path)
	if imbue_path:
		imbue_scene = load(imbue_path)
	if action:
		action.used.connect(_on_action_used)
		action.tile_position_clicked.connect(_on_action_tile_position_clicked)
		action.inputs_done.connect(_on_action_inputs_done)
	if get_parent() is Skill:
		skill_parent = get_parent()
		skill_parent.early_aquired_by_actor.connect(_on_aquired_by_actor)
		skill_parent.attached_to_hotbar_slot.connect(_on_skill_parent_attached_to_hotbar_slot)
		skill_parent.removed_from_hotbar_slot.connect(_on_skill_parent_removed_from_hotbar_slot)
		for sibling_skill : Skill in skill_parent.get_parent().get_children().filter(func(node : Node): return node.has_signal("potion_to_imbue_requested")):
			connect_to_imbue(sibling_skill)
		for sibling_skill : Skill in skill_parent.get_parent().get_children().filter(func(node : Node): return node.has_signal("potion_to_throw_requested")):
			connect_to_throw(sibling_skill)
	else:
		printerr("Parent must be skill")

func _on_aquired_by_actor(_actor : Actor):
	_actor.learned_skill.connect(_on_actor_learned_skill)

func connect_to_imbue(_skill : Skill):
	_skill.potion_to_imbue_requested.connect(_on_potion_to_imbue_requested)
	_skill.imbue_action_ended.connect(_on_imbue_action_ended)
	imbue_confirmed.connect(_skill._on_potion_imbue_confirmed)
	
func connect_to_throw(_skill : Skill):
	_skill.potion_to_throw_requested.connect(_on_potion_to_throw_requested)
	_skill.throw_ended.connect(_on_throw_ended)
	_skill.throw_picked.connect(_on_throw_picked)
	_skill.potion_consumed.connect(_on_potion_consumed)
	throw_selected.connect(_skill._on_throw_selected)

func _on_actor_learned_skill(_skill : Skill):
	if _skill.has_signal("potion_to_imbue_requested"):
		connect_to_imbue(_skill)
	if _skill.has_signal("potion_to_throw_requested"):
		connect_to_throw(_skill)

func _on_potion_to_throw_requested():
	if skill_parent.check_playable():
		current_mode = modes.THROW
		transformed.emit()
		transformed_throw.emit()
	
func _on_throw_ended():
	current_mode = modes.DRINK
	reverted.emit()
	selected_for_throw = false

func _on_potion_consumed():
	if selected_for_throw:
		action.start_cooldown()

func _on_potion_to_imbue_requested():
	if skill_parent.check_playable():
		current_mode = modes.IMBUE
		transformed.emit()
		transformed_imbue.emit()

func _on_imbue_action_ended():
	current_mode = modes.DRINK
	reverted.emit()

func _on_skill_parent_attached_to_hotbar_slot(_slot : SkillHotbarSlot):
	transformed.connect(_slot.set_cycle_visibility.bind(true))
	transformed_imbue.connect(_slot.override_icon.bind(imbue_icon))
	transformed_throw.connect(_slot.override_icon.bind(throw_icon))
	transformed.connect(_slot.enable)
	reverted.connect(_slot.set_cycle_visibility.bind(false))
	reverted.connect(_slot.reset_icon)
	_slot.mid_action_button_clicked.connect(_on_slot_mid_action_button_clicked)
	imbue_confirmed.connect(_slot.disable)
	
	any_throw_picked.connect(_slot.set_cycle_visibility.bind(false))
	any_throw_picked.connect(_slot.disable)
	

func _on_skill_parent_removed_from_hotbar_slot(_slot : SkillHotbarSlot):
	if transformed.is_connected(_slot.set_cycle_visibility.bind(true)):
		transformed.disconnect(_slot.set_cycle_visibility.bind(true))
		transformed_imbue.disconnect(_slot.override_icon.bind(imbue_icon))
		transformed_throw.disconnect(_slot.override_icon.bind(throw_icon))
		transformed.disconnect(_slot.enable)
		reverted.disconnect(_slot.set_cycle_visibility.bind(false))
		reverted.disconnect(_slot.reset_icon)
		_slot.mid_action_button_clicked.disconnect(_on_slot_mid_action_button_clicked)
		imbue_confirmed.disconnect(_slot.disable)
		
		any_throw_picked.disconnect(_slot.set_cycle_visibility.bind(false))
		any_throw_picked.disconnect(_slot.disable)

func _on_slot_mid_action_button_clicked():
	match current_mode:
		modes.IMBUE:
			var status := imbue_scene.instantiate()
			if enhanced:
				status.get_node("Imbue").enhanced = true
			if futile_stacks > 0:
				status.get_node("Imbue").futile_stacks = futile_stacks
			skill_parent.combat_object_grandparent.apply_status_effect(status)
			action.start_cooldown()
			imbue_confirmed.emit()
		modes.THROW:
			throw_selected.emit(throw_index, drink_icon, enhanced, futile_stacks)
			selected_for_throw = true

func _on_throw_picked():
	any_throw_picked.emit()

func _on_action_used(_action: Action) -> void:
	var forecast : ForecastLine = ForecastLine.new()
	forecast.status_icons.append(drink_icon)
	Globals.over_room_renders.action_forecast(skill_parent.combat_object_grandparent.tile_position, [forecast])


func _on_action_tile_position_clicked(_tile_pos: Vector2i) -> void:
	if drink_scene:
		var status := drink_scene.instantiate()
		if enhanced:
			status.enhanced = true
		skill_parent.combat_object_grandparent.apply_status_effect(status)
		action.finish()

func _on_action_inputs_done() -> void:
	Globals.over_room_renders.clear_forecast()
