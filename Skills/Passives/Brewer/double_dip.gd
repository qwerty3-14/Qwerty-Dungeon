extends Skill

var bonus : AttrBonus = AttrBonus.new(0, "Double Dip")

func _on_aquired_by_actor():
	combat_object_grandparent.gained_status.connect(_on_status_count_changed)
	combat_object_grandparent.lost_status.connect(_on_status_count_changed)

func _on_status_count_changed(_status : StatusEffect):
	var count : int = 0
	for child : Node in combat_object_grandparent.get_children():
		if child is StatusEffect:
			count += 1
	bonus.set_value(count)
	if count != 0:
		if not actor_parent.might.bonuses.has(bonus):
			actor_parent.might.add_bonus(bonus)
	else:
		if actor_parent.might.bonuses.has(bonus):
			actor_parent.might.remove_bonus(bonus)
