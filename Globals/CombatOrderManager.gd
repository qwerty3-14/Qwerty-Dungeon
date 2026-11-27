extends Node

signal phase_ending()
##emmitted as soon as the phase counter incriments and before turn order is set up
signal pre_phase_starting()
##emitted after actors get thier resources, and turn order is decided  
signal phase_starting()
signal phase_zero_starting(phase_zero_actor_cos : Array[CombatObject])

var initiative_list : InitiativeList

#current turn
var current_actor_combat_object : CombatObject
var current_actor : Actor

#lists
var actor_combat_object_list : Array[CombatObject]
var delayed_actor_combat_objects : Array[CombatObject]

var current_phase : int = 0
var rearangement_queued : bool = false

##called by CombatMain.start_combat()
func start_combat():
	phase_zero_starting.emit(actor_combat_object_list)
	initiative_list.set_actor_list(actor_combat_object_list)

##called by CombatMain.end_combat()
func end_combat():
	update_current_combatant()
	initiative_list.clear_list()
	actor_combat_object_list.clear()
	delayed_actor_combat_objects.clear()

##called by CombatMain.remove_combat_object
func remove_my_turns(combat_object : CombatObject):
	if current_actor_combat_object == combat_object:
		initiative_list.end_turn()
		actor_combat_object_list.remove_at(0)
		if actor_combat_object_list.size() > 0:
			update_current_combatant()
		else:
			end_current_phase()
			start_next_phase()
	elif actor_combat_object_list.has(combat_object):
		initiative_list.remove_turn(actor_combat_object_list.find(combat_object))
		actor_combat_object_list.erase(combat_object)
	elif delayed_actor_combat_objects.has(combat_object):
		initiative_list.remove_turn(actor_combat_object_list.size() + delayed_actor_combat_objects.find(combat_object))
		delayed_actor_combat_objects.erase(combat_object)

func start_next_phase():
	current_phase += 1
	pre_phase_starting.emit()
	initiative_list.set_phase(current_phase)
	setup_initiative()
	for actor : CombatObject in actor_combat_object_list:
		actor.get_node("Actor").refresh_ap_and_mov()
	update_current_combatant()
	phase_starting.emit()

func end_current_phase():
	phase_ending.emit()

func end_turn():
	initiative_list.end_turn()
	if actor_combat_object_list.size() > 0:
		actor_combat_object_list.remove_at(0)
		var event : CombatEvent = EndTurnEvent.new()
		event.timeout.connect(update_current_combatant)
		CombatEventManager.add_and_start_combat_event(event)
		#update_current_combatant()
	elif delayed_actor_combat_objects.size() > 0:
		delayed_actor_combat_objects.remove_at(0)
		var event : CombatEvent = EndTurnEvent.new()
		event.timeout.connect(update_current_combatant)
		CombatEventManager.add_and_start_combat_event(event)
		#update_current_combatant()

func delay_turn():
	if actor_combat_object_list.size() <= 0:
		printerr("Should not be able to delay if the un delayed actor_combat_object_list is empty")
	delayed_actor_combat_objects.push_front(current_actor_combat_object)
	initiative_list.delay_turn()
	actor_combat_object_list.remove_at(0)
	if CombatEventManager.combat_event_queue_finished.is_connected(current_actor.AI):
		CombatEventManager.combat_event_queue_finished.disconnect(current_actor.AI)



##Turn Management
func setup_initiative():
	for obj : CombatObject in Globals.combat_main.combat_objects:
		if obj.has_node("Actor"):
			actor_combat_object_list.append(obj)
	if actor_combat_object_list.size() > 0:
		actor_combat_object_list.shuffle()
		actor_combat_object_list.sort_custom(func(a : Node2D, b : Node2D): return a.get_node("Actor").initiative.value > b.get_node("Actor").initiative.value)
	initiative_list.set_actor_list(actor_combat_object_list)

func update_current_combatant():
	if current_actor_combat_object:
		if current_actor_combat_object.moved.is_connected(_on_current_co_move):
			current_actor_combat_object.moved.disconnect(_on_current_co_move)
	if current_actor:
		if CombatEventManager.combat_event_queue_finished.is_connected(current_actor.AI):
			CombatEventManager.combat_event_queue_finished.disconnect(current_actor.AI)
	
	if Globals.combat_main.battle_finished:
		current_actor_combat_object = null
		current_actor = null
	else:
		if actor_combat_object_list.size() > 0:
			current_actor_combat_object = actor_combat_object_list[0]
			Globals.combat_main.set_actor_acted(false)
			current_actor_setup()
		elif delayed_actor_combat_objects.size() > 0:
			current_actor_combat_object = delayed_actor_combat_objects[0]
			Globals.combat_main.set_actor_acted(true)
			current_actor_setup()
		else:
			end_current_phase()
			start_next_phase()

func current_actor_setup():
	current_actor = current_actor_combat_object.get_node("Actor")
	Globals.actions_menu.load_actor(current_actor)
	current_actor_combat_object.moved.connect(_on_current_co_move)
	if current_actor.alignment != Globals.alignment.PLAYABLE:
		current_actor.AI()
		if CombatEventManager.combat_event_queue.size() > 0:
			CombatEventManager.combat_event_queue_finished.connect(current_actor.AI)
		Globals.over_room_renders.clear_movement()
	else:
		Globals.over_room_renders.highlight_movement_range(current_actor)
	Globals.combat_main.try_set_disable_turn_button(false)

func queue_intitiative_rearangement():
	if not rearangement_queued:
		var new_event : RecalculateInitiativeEvent = RecalculateInitiativeEvent.new()
		new_event.timeout.connect(recalculate_initiative)
		CombatEventManager.add_and_start_combat_event(new_event)
		rearangement_queued = true

func recalculate_initiative():
	rearangement_queued = false
	var turn_count : int = actor_combat_object_list.size() + delayed_actor_combat_objects.size()
	var delta_indecies : Array[int] = []
	delta_indecies.resize(turn_count)
	delta_indecies.fill(0)
	var old_order : Array[CombatObject]
	old_order.resize(turn_count)
	for i : int in range(turn_count):
		if i < actor_combat_object_list.size():
			old_order[i] = actor_combat_object_list[i]
		else:
			old_order[i] = delayed_actor_combat_objects[i - actor_combat_object_list.size()]
	actor_combat_object_list.sort_custom(func(a : Node2D, b : Node2D): return a.get_node("Actor").initiative.value > b.get_node("Actor").initiative.value)
	delayed_actor_combat_objects.sort_custom(func(a : Node2D, b : Node2D): return a.get_node("Actor").initiative.value < b.get_node("Actor").initiative.value)
	for i : int in range(turn_count):
		if actor_combat_object_list.has(old_order[i]):
			delta_indecies[i] = actor_combat_object_list.find(old_order[i])
		elif delayed_actor_combat_objects.has(old_order[i]):
			delta_indecies[i] = delayed_actor_combat_objects.find(old_order[i]) + actor_combat_object_list.size()
	#print(delta_indecies)
	initiative_list.move_multiple_portraits(delta_indecies)

func _on_current_co_move(_pos : Vector2i):
	Globals.a_star_manager.empty_path()

func _on_initiative_changed(new_initiative : int, combat_object : CombatObject):
	if actor_combat_object_list.has(combat_object):
		#Check the turns before and after ours
		var index : int = actor_combat_object_list.find(combat_object)
		if index > 0:
			var actor : Actor = actor_combat_object_list[index-1].get_node("Actor")
			if new_initiative > actor.initiative.value:
				queue_intitiative_rearangement()
				return
		if index < actor_combat_object_list.size() - 1:
			var actor : Actor = actor_combat_object_list[index+1].get_node("Actor")
			if new_initiative < actor.initiative.value:
				queue_intitiative_rearangement()
				return
	if delayed_actor_combat_objects.has(combat_object):
		var index : int = delayed_actor_combat_objects.find(combat_object)
		if index > 0:
			var actor : Actor = delayed_actor_combat_objects[index-1].get_node("Actor")
			if new_initiative > actor.initiative.value:
				queue_intitiative_rearangement()
				return
		if index < delayed_actor_combat_objects.size() - 1:
			var actor : Actor = delayed_actor_combat_objects[index+1].get_node("Actor")
			if new_initiative > actor.initiative.value:
				queue_intitiative_rearangement()
				return
