extends Node

const CHARACTER_MENUS := preload("uid://bgpbbxceqfsfg")
const SAVES_PATH := "user://saves/"

enum StageType  {
	BATTLE_START,
	SETUP
}

var loaded_save : GameSave
var cur_campaign : String = ""
var cur_stage : GameSave.Stage = GameSave.Stage.CASTLE_1_START

const STAGE_TO_LOAD : Dictionary[GameSave.Stage, String] = {
	GameSave.Stage.CASTLE_1_START : "uid://5olwy38tmsgw",
	GameSave.Stage.CASTLE_2_SETUP : "uid://ch7jdnbajupct",
	GameSave.Stage.CASTLE_2_START : "uid://ch7jdnbajupct",
	GameSave.Stage.CASTLE_3_SETUP : "uid://dbpjrx421dgib",
	GameSave.Stage.CASTLE_3_START : "uid://dbpjrx421dgib",
	GameSave.Stage.CASTLE_4_SETUP : "uid://vls77m761w2d",
	GameSave.Stage.CASTLE_4_START : "uid://vls77m761w2d",
}

const TREE_POINTS_EARNED : Dictionary[GameSave.Stage, int] = {
	GameSave.Stage.CASTLE_1_START : 0,
	GameSave.Stage.CASTLE_2_SETUP : 0,
	GameSave.Stage.CASTLE_2_START : 1,
	GameSave.Stage.CASTLE_3_SETUP : 1,
	GameSave.Stage.CASTLE_3_START : 2,
	GameSave.Stage.CASTLE_4_SETUP : 2,
	GameSave.Stage.CASTLE_4_START : 3,
	GameSave.Stage.CASTLE_BOSS_SETUP : 3,
}
const STAGE_TYPE : Dictionary[GameSave.Stage, StageType] = {
	GameSave.Stage.CASTLE_1_START : StageType.BATTLE_START,
	GameSave.Stage.CASTLE_2_SETUP : StageType.SETUP,
	GameSave.Stage.CASTLE_2_START : StageType.BATTLE_START,
	GameSave.Stage.CASTLE_3_SETUP : StageType.SETUP,
	GameSave.Stage.CASTLE_3_START : StageType.BATTLE_START,
	GameSave.Stage.CASTLE_4_SETUP : StageType.SETUP,
	GameSave.Stage.CASTLE_4_START : StageType.BATTLE_START,
	GameSave.Stage.CASTLE_BOSS_SETUP : StageType.SETUP,
}
const STAGE_NAME : Dictionary[GameSave.Stage, String] = {
	GameSave.Stage.CASTLE_1_START : "Castle Ruins - 1",
	GameSave.Stage.CASTLE_2_SETUP : "Castle Ruins - 2, Setup",
	GameSave.Stage.CASTLE_2_START : "Castle Ruins - 2",
	GameSave.Stage.CASTLE_3_SETUP : "Castle Ruins - 3, Setup",
	GameSave.Stage.CASTLE_3_START : "Castle Ruins - 3",
	GameSave.Stage.CASTLE_4_SETUP : "Castle Ruins - 4, Setup",
	GameSave.Stage.CASTLE_4_START : "Castle Ruins - 4",
	GameSave.Stage.CASTLE_BOSS_SETUP : "Castle Ruins - Boss, Setup"
}

func go_to_next_save_stage():
	cur_stage = (cur_stage + 1) as GameSave.Stage
	if cur_stage > GameSave.Stage.CASTLE_BOSS_SETUP:
		cur_stage  = GameSave.Stage.CASTLE_1_START
	save_game()


func save_game():
	#if cur_campaign is empty that means we are in no save mode
	if not cur_campaign:
		return
	if PlayerStorage.players.size() != 4:
		push_error("Invalid player count")
	var save : GameSave = GameSave.new()
	#mandatory infromation
	save.campaign_name = cur_campaign
	save.cur_stage = cur_stage
	save.actor_1 = PlayerStorage.players[0].get_node("Actor").character_name
	save.actor_2 = PlayerStorage.players[1].get_node("Actor").character_name
	save.actor_3 = PlayerStorage.players[2].get_node("Actor").character_name
	save.actor_4 = PlayerStorage.players[3].get_node("Actor").character_name
	
	#health
	save.actor_1_health = PlayerStorage.players[0].health.current
	save.actor_2_health = PlayerStorage.players[1].health.current
	save.actor_3_health = PlayerStorage.players[2].health.current
	save.actor_4_health = PlayerStorage.players[3].health.current
	
	#skill trees
	if PlayerStorage.trees.size() > 0:
		save.actor_1_tree_unlocks = PlayerStorage.trees[0].aquired_skills_save.duplicate()
		save.actor_2_tree_unlocks = PlayerStorage.trees[1].aquired_skills_save.duplicate()
		save.actor_3_tree_unlocks = PlayerStorage.trees[2].aquired_skills_save.duplicate()
		save.actor_4_tree_unlocks = PlayerStorage.trees[3].aquired_skills_save.duplicate()
	
	#hotbars
	for i in range(4):
		var actor : Actor = PlayerStorage.players[i].get_node("Actor")
		var save_dict : Dictionary[int, String] = {}
		for key : int in actor.hotbar_skills:
			save_dict[key] = actor.hotbar_skills[key].display_name
		match i:
			0:
				save.actor_1_hotbar = save_dict.duplicate()
			1:
				save.actor_2_hotbar = save_dict.duplicate()
			2:
				save.actor_3_hotbar = save_dict.duplicate()
			3:
				save.actor_4_hotbar = save_dict.duplicate()
	
	if RuneManager.drag_container:
		#rune stuff
		save.runes_in_storage = RuneManager.get_runes_in_flow()
		save.actor_1_runes = RuneManager.rune_boards[0].get_placed_runes()
		save.actor_2_runes = RuneManager.rune_boards[1].get_placed_runes()
		save.actor_3_runes = RuneManager.rune_boards[2].get_placed_runes()
		save.actor_4_runes = RuneManager.rune_boards[3].get_placed_runes()
	
	if not DirAccess.dir_exists_absolute(SAVES_PATH):
		DirAccess.make_dir_absolute(SAVES_PATH)
	if not DirAccess.dir_exists_absolute(SAVES_PATH + "/" + save.campaign_name):
		DirAccess.make_dir_absolute(SAVES_PATH + "/" + save.campaign_name)
	ResourceSaver.save(save, SAVES_PATH + "/" + save.campaign_name + "/" + save.campaign_name +"; " + STAGE_NAME[save.cur_stage] + ".tres")

func load_game(save : GameSave):
	PlayerStorage.clear_players()
	if save.actor_1 and save.actor_2 and save.actor_3 and save.actor_4:
		loaded_save = save
		cur_campaign = save.campaign_name
		cur_stage = save.cur_stage
		PlayerStorage.load_player(save.actor_1)
		PlayerStorage.load_player(save.actor_2)
		PlayerStorage.load_player(save.actor_3)
		PlayerStorage.load_player(save.actor_4)
		var char_menu : CharacterMenus = CHARACTER_MENUS.instantiate()
		add_sibling(char_menu)
		match STAGE_TYPE[save.cur_stage]:
			StageType.BATTLE_START:
				MetaCombat.load_stage(load(STAGE_TO_LOAD[save.cur_stage]), char_menu)
				char_menu.visible = false
				char_menu.combat_main = Globals.combat_main
			StageType.SETUP:
				char_menu.set_between_battle_mode(STAGE_TO_LOAD[save.cur_stage])
		load_storage_runes()
	else:
		push_error("Save is missing 1 or playable characters")

func load_tree_and_hotbar(actor : Actor, index : int, rune_board : RuneBoard):
	if loaded_save:
		match index:
			0:
				setup_health_tree_and_hotbar(actor, loaded_save.actor_1_health, index, loaded_save.actor_1_tree_unlocks, loaded_save.actor_1_hotbar, rune_board)
			1:
				setup_health_tree_and_hotbar(actor, loaded_save.actor_2_health, index, loaded_save.actor_2_tree_unlocks, loaded_save.actor_2_hotbar, rune_board)
			2:
				setup_health_tree_and_hotbar(actor, loaded_save.actor_3_health, index, loaded_save.actor_3_tree_unlocks, loaded_save.actor_3_hotbar, rune_board)
			3:
				setup_health_tree_and_hotbar(actor, loaded_save.actor_4_health, index, loaded_save.actor_4_tree_unlocks, loaded_save.actor_4_hotbar, rune_board)

func setup_health_tree_and_hotbar(actor : Actor, health : int, index : int, tree_unlocks : Array[String], hotbar : Dictionary[int, String], rune_board : RuneBoard):
	#var actor : Actor = player.get_node("Actor")
	if health != -1:
		actor.health.set_health(health)
	var tree : SkillTree = PlayerStorage.trees[index]
	#tree.aquired_skills_save = tree_unlocks.duplicate()
	#load skill tree first, since forbidden knowledge must be loaded before rune boards
	tree.give_points(TREE_POINTS_EARNED[loaded_save.cur_stage])
	for skill_name : String in tree_unlocks:
		tree.slots[skill_name].aquire()
	#then load rune boards, since some of these runes give skills
	load_rune_board(index, rune_board)
	#finall load hotbar, now that all skills ahve been loaded
	if hotbar.size() > 0:
		actor.hotbar_skills.clear()
		var skill_dict : Dictionary[String, Skill]
		for node : Node in actor.get_children():
			if node is Skill:
				var skill : Skill = node
				skill_dict[skill.display_name] = skill
		for key : int in hotbar:
			actor.hotbar_skills[key] = skill_dict[hotbar[key]]

func load_rune_board(index : int, rune_board : RuneBoard):
	if loaded_save:
		match index:
			0:
				setup_board(rune_board, loaded_save.actor_1_runes)
			1:
				setup_board(rune_board, loaded_save.actor_2_runes)
			2:
				setup_board(rune_board, loaded_save.actor_3_runes)
			3:
				setup_board(rune_board, loaded_save.actor_4_runes)

func setup_board(rune_board : RuneBoard, runes_save : Array[PlacedRuneSave]):
	for rune_save : PlacedRuneSave in runes_save:
		var rune : Rune = RuneLibrary.generate_rune(rune_save.rune_type)
		rune_board.load_rune(rune, rune_save.rotate_count, rune_save.board_pos)

func load_storage_runes():
	if loaded_save:
		for rune_key : RuneLibrary.all_runes in loaded_save.runes_in_storage:
			RuneLibrary.generate_and_add_rune(rune_key)
