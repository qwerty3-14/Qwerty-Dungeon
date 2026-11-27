extends CombatEvent
class_name MeantToDoThatEvent

var damage : Damage

func _init(caster : CombatObject, target : CombatObject, _damage : Damage) -> void:
	one_shot = true
	wait_time = 0.5
	dependent_combat_objects.append(caster)
	dependent_combat_objects.append(target)
	damage = _damage
	refundable_ap = 1

func _started():
	dependent_combat_objects[1].receive_damage(damage)
