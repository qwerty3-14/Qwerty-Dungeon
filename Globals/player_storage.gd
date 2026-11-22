extends Node2D

const SCARLET := preload("uid://cmd7nlwoq1fev")

var players : Array[CombatObject] = []
var trees : Array[SkillTree] = []

func _ready() -> void:
	position = Vector2(-400, -400)

func load_player(key : String):
	if CharacterLibrary.packed_scene_dict.has(key):
		players.append(CharacterLibrary.packed_scene_dict[key].instantiate())
		add_child(players.back())
	else:
		push_error("Invalid character name")

func emergency_load():
	load_player("Narine")
	load_player("Bronze")
	load_player("Sydney")
	load_player("Scarlet")
	#players = [CharacterLibrary.packed_scene_dict["Narine"].instantiate(), CharacterLibrary.packed_scene_dict["Bronze"].instantiate(), CharacterLibrary.packed_scene_dict["Sydney"].instantiate(), CharacterLibrary.packed_scene_dict["Scarlet"].instantiate()]
	for player : CombatObject in players:
		player.visible = true
		#add_child(player)

func retreive_player(player : CombatObject):
	player.wipe_status_effects()
	player.reparent(self)
	player.position = Vector2.ZERO
	player.get_node("Actor").cur_ap = 0
	for node : Node in player.get_children():
		if node is StatusEffect:
			node.queue_free()

func clear_players():
	for player : CombatObject in players:
		player.queue_free()
	players.clear()
	trees.clear()
