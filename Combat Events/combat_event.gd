class_name CombatEvent
extends Timer

var dependent_combat_objects : Array[CombatObject] = []
var refundable_ap : int = 0

func  _ready() -> void:
	pass

func refund_ap():
	if dependent_combat_objects.size() > 0 and refundable_ap > 0:
		dependent_combat_objects[0].get_node("Actor").spend_ap(-1 * refundable_ap)

##virtual method meant to be overwritten. Called immediatly after this combat event starts
func _started():
	pass
