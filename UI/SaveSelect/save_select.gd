extends Control

const SAVES_PATH := "user://saves/"
const CAMPAIGN_ITEM := preload("uid://cc0alforpr7v")
const STAGES_LIST := preload("uid://mpahn40ievy6")

var saves : Dictionary[String, Array]
var button_group : ButtonGroup = ButtonGroup.new()
var main_menu : Control

func _ready() -> void:
	button_group.allow_unpress = true
	button_group.pressed.connect(_on_button_group_pressed)
	if not DirAccess.dir_exists_absolute(SAVES_PATH):
		return
	for folder_name : String in DirAccess.get_directories_at(SAVES_PATH):
		setup_campaign(folder_name)

func setup_campaign(campaign_name : String):
	var path : String = SAVES_PATH + campaign_name + "/"
	if DirAccess.get_files_at(path).size() == 0:
		return
	var saves_for_this_campaign : Array[GameSave] = []
	saves[campaign_name] = saves_for_this_campaign
	for file_name : String in ResourceLoader.list_directory(path):
		if file_name.ends_with(".tres"):
			var loaded_resource : Resource = load(path + file_name)
			if loaded_resource is GameSave:
				var game_save : GameSave = loaded_resource
				saves_for_this_campaign.append(game_save)
			else:
				push_warning(file_name + " : is not a GameSave")
	var new_item := CAMPAIGN_ITEM.instantiate()
	saves_for_this_campaign.sort_custom(func(should_be_before : GameSave, this : GameSave): return should_be_before.cur_stage > this.cur_stage)
	var top_save : GameSave = saves_for_this_campaign[0]
	new_item.set_decorations(campaign_name, top_save.actor_1, top_save.actor_2, top_save.actor_3, top_save.actor_4)
	var stage_list := STAGES_LIST.instantiate()
	stage_list.load_saves(saves_for_this_campaign)
	stage_list.visible = false
	stage_list.game_loaded.connect(_on_game_loaded)
	%StageSelectRegion.add_child(stage_list)
	var button : BaseButton = new_item.get_button()
	button.button_group = button_group
	button.pressed.connect(_on_button_pressed.bind(button, stage_list))
	%Campaigns.add_child(new_item)

func _on_button_pressed(button : Button, stage_list : Control):
	for child in %StageSelectRegion.get_children():
		if child is Control:
			child.visible = false
	if button.button_pressed:
		stage_list.visible = true

func _on_button_group_pressed(_button : BaseButton):
	pass

func _on_game_loaded():
	visible = false


func _on_return_button_pressed() -> void:
	if main_menu:
		main_menu.visible = true
		visible = false
