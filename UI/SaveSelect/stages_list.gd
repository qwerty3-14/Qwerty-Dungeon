extends ScrollContainer

signal game_loaded()

func load_saves(saves : Array[GameSave]):
	for save : GameSave in saves:
		#var new_panel : PanelContainer = PanelContainer.new()
		#new_panel.size_flags_horizontal = Control.SIZE_FILL
		#var new_label : Label = Label.new()
		#new_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		#new_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		#new_label.text = SaveManager.STAGE_NAME[save.cur_stage]
		#new_panel.add_child(new_label)
		#%Stages.add_child(new_panel)
		var load_button : Button = Button.new()
		load_button.size_flags_horizontal = Control.SIZE_FILL
		load_button.text = SaveManager.STAGE_NAME[save.cur_stage]
		load_button.pressed.connect(_on_load_button_pressed.bind(save))
		%Stages.add_child(load_button)

func _on_load_button_pressed(save : GameSave):
	SaveManager.load_game(save)
	game_loaded.emit()
