@icon("uid://dfjaakurnws")
extends Skill

var missed_target : CombatObject

func _on_aquired_by_actor():
	combat_object_grandparent.queued_weapon_attack.connect(_on_queued_weapon_attack)

func _on_queued_weapon_attack(weapon_attack : WeaponAttackEvent):
	weapon_attack.target_been_missed.connect(_on_miss)

func _on_miss(target : CombatObject):
	if actor_parent.cur_ap >= %Reaction.ap_cost and target.has_node("Actor"):
		var actor : Actor = target.get_node("Actor")
		%Reaction.start_request(actor_parent.character_name + " missed the attack, burn them instead?", actor)
		missed_target = target

func _on_reaction_request_granted() -> void:
	if missed_target:
		%Reaction.spend_ap()
		CombatEventManager.add_and_start_combat_event(MeantToDoThatEvent.new(combat_object_grandparent, missed_target, Damage.new(int(actor_parent.potency.value * 1.5), Damage.Type.FIRE, null, actor_parent)))
