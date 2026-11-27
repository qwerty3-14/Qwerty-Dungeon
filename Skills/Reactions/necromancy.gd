@icon("uid://dxo087arybw62")
extends Skill

var prev_targets : Array[CombatObject] = []
var saved_loc : Vector2i

func _on_reaction_request_granted() -> void:
	if saved_loc and actor_parent.cur_ap >= %Reaction.ap_cost:
		actor_parent.spend_ap(%Reaction.ap_cost)
		CombatEventManager.add_and_start_combat_event(NecromancyEvent.new(combat_object_grandparent, actor_parent.potency.value, saved_loc), false)


func _on_damage_reciever_object_damaged(_damage: Damage, _combat_object: CombatObject) -> void:
	if _combat_object.health.current <= 0 and actor_parent.cur_ap >= %Reaction.ap_cost:
		if not prev_targets.has(_combat_object) and _combat_object.has_node("Actor"):
			%TargetRange.find_tiles(combat_object_grandparent.tile_position)
			if %TargetRange.tiles.has(_combat_object.tile_position):
				prev_targets.append(_combat_object)
				saved_loc = _combat_object.tile_position
				var actor : Actor = _combat_object.get_node("Actor")
				%Reaction.start_request(actor_parent.character_name + " would like to raise a skeleton where " + actor.combat_class + " has fallen!")


func _on_need_info_panel_extras(info_panel: InfoPanel) -> void:
	info_panel.set_range(6.5)
