@icon("uid://dj3cuumu46jjb")
extends Skill

var saved_event : WeaponAttackEvent

func _on_aquired_by_actor():
	CombatEventManager.combat_event_added_to_queue.connect(_on_combat_event_added_to_queue)

func _on_combat_event_added_to_queue(event : CombatEvent):
	if event is WeaponAttackEvent and actor_parent.cur_ap >= %Reaction.ap_cost:
		var wae : WeaponAttackEvent = event
		var target : CombatObject = wae.dependent_combat_objects[1]
		var targetting_ally : bool = target.has_node("Actor") and target.get_node("Actor").alignment == actor_parent.alignment
		if wae.ranged and (target == combat_object_grandparent or (targetting_ally and Vector2(target.tile_position - combat_object_grandparent.tile_position).length_squared() < 2.5*2.5)):
			%Reaction.start_request(actor_parent.character_name + " wants to intercept an arrow that is targetted at " + target.get_node("Actor").character_name)
			saved_event = wae
			#CombatEventManager.replace_in_queue(event, DisintigrateArrowEvent.new(combat_object_grandparent, wae.dependent_combat_objects[0]))

func _on_reaction_request_granted() -> void:
	if saved_event and actor_parent.cur_ap >= %Reaction.ap_cost:
		%Reaction.spend_ap()
		CombatEventManager.replace_in_queue(saved_event, DisintigrateArrowEvent.new(combat_object_grandparent, saved_event.dependent_combat_objects[0]))
