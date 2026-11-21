extends StatusEffect
class_name WeakeningMiasmaStatus

const ICON := preload("uid://cem8v3uh8ikqn")

var bonus : AttrBonus = AttrBonus.new(-2, "Weakening Miasma")

func _init() -> void:
	icon = ICON
	display_name = "weakening miasma"
	name = "weakening miasma"
	duration = 5
	ready.connect(_on_ready)
	tree_exiting.connect(_on_tree_exiting)


func _on_ready():
	description = "-2 mgt"
	if actor:
		actor.might.add_bonus(bonus)

func _on_tree_exiting():
	if actor:
		actor.might.remove_bonus(bonus)
