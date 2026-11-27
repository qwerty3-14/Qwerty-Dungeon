@icon("uid://dxhn36spai8js")
extends Skill


func _on_early_aquired_by_actor(_actor: Actor) -> void:
	if actor_parent.rune_board:
		actor_parent.rune_board.add_column()
