extends Control

const APPENDEX := preload("uid://dnephsml5eqwn")
const CREDITS := preload("uid://6op388gnk5m")
const CHAR_SELECT := preload("uid://ds85en0dsintp")
const SAVE_SELECT := preload("uid://drjywpk6mfxqp")
const DEBUG_SAVE := preload("uid://dl75saikdwyv6")

var appendex : SkillAppendex
var save_select : Control
var credits : Control
var char_select : Control

func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_appendex_pressed() -> void:
	if not appendex:
		appendex = APPENDEX.instantiate()
		add_sibling(appendex)
	appendex.previous_scene = self
	appendex.visible = true
	visible = false


func _on_credits_pressed() -> void:
	if not credits:
		credits = CREDITS.instantiate()
		credits.main_menu = self
		add_sibling(credits)
	credits.visible = true
	visible = false


func _on_new_game_pressed() -> void:
	if not char_select:
		char_select = CHAR_SELECT.instantiate()
		char_select.main_menu = self
		add_sibling(char_select)
	char_select.visible = true
	visible = false


func _on_load_game_pressed() -> void:
	if not save_select:
		save_select = SAVE_SELECT.instantiate()
		save_select.main_menu = self
		add_sibling(save_select)
	save_select.visible = true
	visible = false
