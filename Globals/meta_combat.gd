extends Node

const COMBAT_MAIN := preload("uid://boqeoal66gfli")
const STAGE_1 := preload("uid://5olwy38tmsgw")
const CHARACTER_MENUS := preload("uid://bgpbbxceqfsfg")

var combat_main : CombatMain

signal combat_objet_entered_combat(combat_object : CombatObject)
signal first_stage_loaded()
signal combat_started()

func send_combat_started_signal():
	combat_started.emit()

func send_entered_combat_signal(combat_object : CombatObject):
	#print(combat_object.name)
	combat_objet_entered_combat.emit(combat_object)

func send_first_stage_loaded_signal(_combat_main : CombatMain):
	first_stage_loaded.emit()

func load_first_stage():
	var char_menu : CharacterMenus = load("uid://bgpbbxceqfsfg").instantiate()
	add_sibling(char_menu)
	char_menu.visible = false
	load_stage(STAGE_1, char_menu)

func load_stage(pck_scne : PackedScene, char_menu : CharacterMenus) -> CombatMain:
	combat_main = COMBAT_MAIN.instantiate()
	combat_main.char_menu = char_menu
	combat_main.room = pck_scne.instantiate()
	add_sibling(combat_main)
	return combat_main
	

func give_help_text(text : String):
	if combat_main:
		combat_main.give_help_text(text)
