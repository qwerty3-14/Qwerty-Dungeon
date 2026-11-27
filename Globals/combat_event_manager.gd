extends Node

signal combat_event_queue_finished()
signal combat_event_added_to_queue(event : CombatEvent)

#combat events
var curr_combat_event : CombatEvent
var combat_event_queue : Array[CombatEvent] = []
var paused : bool = false


##Combat Event Methods
func remove_dependent_events(combat_object : CombatObject):
	#debug_print_queue()
	for event : CombatEvent in combat_event_queue:
		if event.dependent_combat_objects.has(combat_object):
			event.refund_ap()
			event.queue_free()
	combat_event_queue = combat_event_queue.filter(func(event : CombatEvent): return not event.dependent_combat_objects.has(combat_object))

func pause_current_event():
	paused = true
	if curr_combat_event:
		curr_combat_event.paused = true

func resume_current_event():
	#needed for if we got paused by a reaction
	#print(curr_combat_event.time_left)
	if ((not curr_combat_event) or curr_combat_event.is_queued_for_deletion() or curr_combat_event.time_left < 0.001) and paused:
		start_next_combat_event()
	paused = false
	if curr_combat_event:
		curr_combat_event.paused = false

func cancel_step_queue():
	combat_event_queue.clear()

func start_next_combat_event(end_linked : bool = false):
	print("current event:" + str(curr_combat_event))
	if paused and end_linked:
		return
	if curr_combat_event:
		if curr_combat_event.timeout.is_connected(start_next_combat_event.bind(true)):
			curr_combat_event.timeout.disconnect(start_next_combat_event.bind(true))
		curr_combat_event.queue_free()
	if combat_event_queue.size() > 0:
		Globals.combat_main.try_set_disable_turn_button(true)
		debug_print_queue()
		curr_combat_event = combat_event_queue[0]
		combat_event_queue.remove_at(0)
		curr_combat_event.start()
		curr_combat_event._started()
		curr_combat_event.timeout.connect(start_next_combat_event.bind(true))
	else:
		Globals.combat_main.try_set_disable_turn_button(false)
		combat_event_queue_finished.emit()

func replace_in_queue(this : CombatEvent, that : CombatEvent):
	combat_event_queue.insert(combat_event_queue.find(this), that)
	combat_event_queue.erase(this)
	this.queue_free()
	add_child(that)

func add_and_start_combat_event(combat_event : CombatEvent, immediatly : bool = false):
	add_child(combat_event)
	if immediatly:
		combat_event_queue.push_front(combat_event)
	else:
		combat_event_queue.append(combat_event)
	combat_event_added_to_queue.emit(combat_event)
	#some reactions can set paused from this signal being emmited
	if ((not curr_combat_event) or curr_combat_event.is_queued_for_deletion()) and not paused:
		start_next_combat_event()

func add_and_start_combat_events(combat_events : Array[CombatEvent]):
	#print(combat_events)
	combat_event_queue.append_array(combat_events)
	#print(combat_event_queue)
	if not curr_combat_event or curr_combat_event.is_queued_for_deletion():
		start_next_combat_event()

func debug_print_queue():
	print("Event Queue: ")
	for event : CombatEvent in CombatEventManager.combat_event_queue:
		var print_out : String = ""
		if event is StepEvent:
			print_out += "Step: "
		elif event is WeaponAttackEvent:
			print_out += "Attack: "
		elif event is EndTurnEvent:
			print_out += "End Turn: "
		elif event is DisintigrateArrowEvent:
			print_out += "Disintigrate Arrow: "
		else:
			print_out += "Other: "
		for obj : CombatObject in event.dependent_combat_objects:
			print_out += str(obj.name) + ", "
		print(print_out)
