extends Control
class_name CombatMain



const CHARACTER_MENUS := preload("uid://bgpbbxceqfsfg")

@export var emergency_load_room : PackedScene

var room : Room
var actor_acted : bool = false

#lists
var playable_actors : Array[Actor] = []
var evil_actors : Array[Actor] = []


#misc
var combat_objects : Array[CombatObject] = []
var temp_preview : bool = false
var battle_finished : bool = false

var action_is_active : bool = false
var active_action : Action

var char_menu : CharacterMenus

##Common Methods
func _ready() -> void:
	if PlayerStorage.players.size() == 0:
		PlayerStorage.emergency_load()
	Globals.combat_main = self
	Globals.cursor_manager = %CursorManager
	Globals.a_star_manager = %AStarManager
	Globals.over_room_renders = %OverRoomRenders
	Globals.actions_menu = %ActionsMenu
	
	if not room:
		room = emergency_load_room.instantiate()
	%SubViewport.add_child(room)
	
	Globals.send_singletons_ready_signal()
	MetaCombat.send_first_stage_loaded_signal(self)
	start_combat()
	
	#should only be used when loading combat main directly
	if not char_menu:
		char_menu = CHARACTER_MENUS.instantiate()
		char_menu.combat_main = self
		char_menu.visible = false
		add_sibling.call_deferred(char_menu)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == 2 and event.is_released():
		#print(action_is_active)
		if action_is_active:
			cancel_action()
	if(event.is_action("Debug Combat End")):
		win()

##Editor connected signals
func _on_end_turn_button_pressed() -> void:
	if actor_acted:
		CombatOrderManager.end_turn()
	else:
		CombatOrderManager.delay_turn()

func _on_room_region_mouse_exited() -> void:
	%CursorManager.disable_cursor()


func _on_cursor_manager_cursor_tile_position_changed(_position: Vector2i, _in_bounds: bool) -> void:
	if _in_bounds:
		move_help_box_away_from(_position)
	if action_is_active:
		%OverRoomRenders.clear_movement()
	elif _in_bounds:
		if tile_occupied(_position):
			var combat_object : CombatObject = combat_object_at_tile(_position)
			if combat_object != CombatOrderManager.current_actor_combat_object: 
				if combat_object.has_node("Actor"):
					%ActionsMenu.load_actor(combat_object.get_node("Actor"))
					%OverRoomRenders.highlight_movement_range(combat_object.get_node("Actor"))
				else:
					%ActionsMenu.load_innannimate(combat_object)
			temp_preview = true
		elif temp_preview:
			if CombatOrderManager.current_actor:
				%ActionsMenu.load_actor(CombatOrderManager.current_actor)
				if CombatOrderManager.current_actor.alignment == Globals.alignment.PLAYABLE:
					%OverRoomRenders.highlight_movement_range(CombatOrderManager.current_actor)
				else:
					%OverRoomRenders.clear_movement()
			temp_preview = false
		if CombatOrderManager.current_actor and CombatOrderManager.current_actor.alignment == Globals.alignment.PLAYABLE and CombatEventManager.combat_event_queue.size() == 0:
			%AStarManager.calculate_path_for_actor(CombatOrderManager.current_actor_combat_object, CombatOrderManager.current_actor, _position, _in_bounds)
	else:
		%AStarManager.empty_path()


func _on_menu_button_pressed() -> void:
	open_char_menu(false)

func _on_combat_end_popup_on_continue() -> void:
	open_char_menu(true)

##Script connected signals
func _on_action_started(action : Action):
	action_is_active = true
	active_action = action
	%CursorManager.tile_position_clicked.connect(active_action._on_tile_position_clicked)
	%CursorManager.cursor_tile_position_changed.connect(active_action._on_cursor_tile_position_changed)
	active_action.finished.connect(finish_action)
	active_action.inputs_done.connect(_on_action_inputs_done)
	%ActionsMenu.disable_all_skills()
	action.emit_post_used_setup()

func _on_action_started_by_AI(action : Action, _steps : Array):
	action_is_active = true
	active_action = action
	active_action.finished.connect(finish_action)

func _on_action_inputs_done():
	if active_action:
		%CursorManager.tile_position_clicked.disconnect(active_action._on_tile_position_clicked)
		%CursorManager.cursor_tile_position_changed.disconnect(active_action._on_cursor_tile_position_changed)
		active_action.inputs_done.disconnect(_on_action_inputs_done)
	%OverRoomRenders.clear_forecast()
	remove_help_text()

##Return Methods
func tile_occupied(location : Vector2i) -> bool:
	return combat_objects.any(func(co : CombatObject): return co.tile_position == location)

func combat_object_at_tile(location : Vector2i) -> CombatObject:
	return combat_objects[combat_objects.find_custom(func(co : CombatObject): return co.tile_position == location)]

##setup Methods
func add_actor_to_lists(actor : Actor):
	match actor.alignment:
		Globals.alignment.PLAYABLE:
			playable_actors.append(actor)
		Globals.alignment.EVIL:
			evil_actors.append(actor)

##Order
func start_combat():
	#print("Combat Started")
	#print(MetaCombat.combat_objet_entered_combat.get_connections())
	CombatOrderManager.current_phase = 0
	
	combat_objects = room.get_combat_objects()
	%GridToggleButton.pressed.connect(room.toggle_grid)
	for co : CombatObject in combat_objects:
		register_combat_object(co)
	if room.start_tip:
		%TipPopup.dialog_text = room.start_tip
		%TipPopup.popup_centered_clamped()
	Globals.over_room_renders.below_combat_objects = room.below_combat_objects
	%AStarManager.astar_update_tiles()
	CombatOrderManager.initiative_list = %InitiativeList
	CombatOrderManager.start_combat()
	MetaCombat.send_combat_started_signal()
	CombatOrderManager.update_current_combatant()

func add_combat_object_during_combat(co : CombatObject):
	combat_objects.append(co)
	register_combat_object(co)
	Globals.a_star_manager.astar_update_tiles()

func register_combat_object(co : CombatObject):
	#print(co.name)
	MetaCombat.send_entered_combat_signal(co)
	if co.has_node("Actor"):
		var actor : Actor = co.get_node("Actor")
		add_actor_to_lists(actor)
		actor.initiative.value_changed.connect(CombatOrderManager._on_initiative_changed.bind(co))
		if actor.alignment == Globals.alignment.PLAYABLE:
			actor.heal_and_reset_cooldowns()

func game_over():
	battle_end()
	%CombatEndPopup.game_over_popup()

func win():
	battle_end()
	%CombatEndPopup.victory_popup()

func battle_end():
	%ActionsMenu.reinable_all_skills()
	battle_finished = true
	CombatOrderManager.end_combat()
	%AStarManager.empty_path()


##Action Methods
func cancel_action():
	active_action.cancel()
	end_action()

func finish_action():
	set_actor_acted(true)
	end_action()

func end_action():
	active_action.finished.disconnect(finish_action)
	
	if %CursorManager.tile_position_clicked.is_connected(active_action._on_tile_position_clicked):
		%CursorManager.tile_position_clicked.disconnect(active_action._on_tile_position_clicked)
		%CursorManager.cursor_tile_position_changed.disconnect(active_action._on_cursor_tile_position_changed)
		active_action.inputs_done.disconnect(_on_action_inputs_done)
	active_action = null
	action_is_active = false
	%ActionsMenu.reinable_all_skills()
	#fix properly later
	if CombatOrderManager.current_actor and CombatOrderManager.current_actor.alignment == Globals.alignment.PLAYABLE:
		%OverRoomRenders.highlight_movement_range(CombatOrderManager.current_actor)

##Button Check
func try_set_disable_turn_button(disable : bool):
	if CombatOrderManager.current_actor and CombatOrderManager.current_actor.alignment != Globals.alignment.PLAYABLE:
		%EndTurnButton.disabled = true
	else:
		%EndTurnButton.disabled = disable

func set_actor_acted(state : bool):
	actor_acted = state
	if state:
		%EndTurnButton.text = "End Turn"
	else:
		%EndTurnButton.text = "Delay Turn"

##Other Methods
func next_stage(uid : String):
	#PlayerStorage.retreive_players()
	while combat_objects.size() > 0:
		remove_combat_object(combat_objects[0])
	%CombatEndPopup.reset()
	room.queue_free()
	room = load(uid).instantiate()
	%SubViewport.add_child(room)
	battle_finished = false
	start_combat()


func open_char_menu(between_battle : bool):
	if not char_menu:
		char_menu = CHARACTER_MENUS.instantiate()
		char_menu.combat_main = self
		add_sibling(char_menu)
	char_menu.visible = true
	if between_battle:
		SaveManager.go_to_next_save_stage()
		char_menu.set_between_battle_mode(room.next_room_path)
	else:
		char_menu.set_middle_of_battle_mode()
	visible = false

func give_help_text(text : String):
	%HelpBox.text = text
	%HelpBox.visible = true

func remove_help_text():
	%HelpBox.visible = false

func remove_combat_object(combat_object : CombatObject):
	if combat_object == CombatOrderManager.current_actor_combat_object:
		end_action()
	CombatOrderManager.remove_my_turns(combat_object)
		
	if combat_object.has_node("Actor"):
		evil_actors.erase(combat_object.get_node("Actor"))
		playable_actors.erase(combat_object.get_node("Actor"))
	combat_objects.erase(combat_object)
	if PlayerStorage.players.has(combat_object):
		PlayerStorage.retreive_player(combat_object)
	else:
		combat_object.queue_free()
	if playable_actors.size() == 0:
		game_over()
	if evil_actors.size() == 0:
		win()

func move_help_box_away_from(tile_pos : Vector2i):
	if tile_pos.y < 8:
		%HelpBoxContainer.position.y = 160
		#%HelpBoxContainer.set_anchors_preset(Control.PRESET_BOTTOM_WIDE, true)
	else:
		%HelpBoxContainer.position.y = 0
		#%HelpBoxContainer.set_anchors_preset(Control.PRESET_TOP_WIDE, true)
