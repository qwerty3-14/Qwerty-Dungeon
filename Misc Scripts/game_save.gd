extends Resource
class_name GameSave

enum Stage {
	CASTLE_1_START,
	CASTLE_2_SETUP,
	CASTLE_2_START,
	CASTLE_3_SETUP,
	CASTLE_3_START,
	CASTLE_4_SETUP,
	CASTLE_4_START,
	CASTLE_BOSS_SETUP,
	CASTLE_BOSS_START,
}

@export var campaign_name : String = ""
@export var cur_stage : Stage 
@export var runes_in_storage : Array[RuneLibrary.all_runes]

@export_category("Actor 1")
@export var actor_1 : String
@export var actor_1_health : int = -1
@export var actor_1_tree_unlocks : Array[String]
@export var actor_1_hotbar : Dictionary[int, String]
@export var actor_1_runes : Array[PlacedRuneSave]

@export_category("Actor 2")
@export var actor_2 : String
@export var actor_2_health : int = -1
@export var actor_2_tree_unlocks : Array[String]
@export var actor_2_hotbar : Dictionary[int, String]
@export var actor_2_runes : Array[PlacedRuneSave]

@export_category("Actor 3")
@export var actor_3 : String
@export var actor_3_health : int = -1
@export var actor_3_tree_unlocks : Array[String]
@export var actor_3_hotbar : Dictionary[int, String]
@export var actor_3_runes : Array[PlacedRuneSave]

@export_category("Actor 4")
@export var actor_4 : String
@export var actor_4_health : int = -1
@export var actor_4_tree_unlocks : Array[String]
@export var actor_4_hotbar : Dictionary[int, String]
@export var actor_4_runes : Array[PlacedRuneSave]

#func _init(_campaign_name : String, _cur_stage : Stage, _actor_1 : String, _actor_2 : String, _actor_3 : String, _actor_4 : String) -> void:
#	cur_stage = _cur_stage
#	campaign_name = _campaign_name
#	actor_1 = _actor_1
#	actor_2 = _actor_2
#	actor_3 = _actor_3
#	actor_4 = _actor_4
	
