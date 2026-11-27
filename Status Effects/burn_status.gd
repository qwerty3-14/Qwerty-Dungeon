@icon("uid://ctxj6hao0m571")
extends StatusEffect
class_name BurnStatus

const BURN_TEXTURE := preload("uid://ctxj6hao0m571")

var damage : Damage

func _init(_damage : Damage):
	icon = BURN_TEXTURE
	display_name = "Burn"
	duration = 3
	allow_multiple = true
	damage = _damage
	ticked.connect(_on_ticked)
	ready.connect(_on_ready)

func _on_ready():
	description = "Receive " + str(damage) + " at the end of each phase"

func _on_ticked():
	parent.receive_damage(damage)
