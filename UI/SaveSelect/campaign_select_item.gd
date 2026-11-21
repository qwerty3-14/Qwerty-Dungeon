extends PanelContainer


func set_decorations(campaign : String, actor_1 : String, actor_2 : String, actor_3 : String, actor_4 : String):
	%Label.text = campaign
	%ActorIcon.texture = CharacterLibrary.actor_info_dict[actor_1].icon
	%ActorIcon2.texture = CharacterLibrary.actor_info_dict[actor_2].icon
	%ActorIcon3.texture = CharacterLibrary.actor_info_dict[actor_3].icon
	%ActorIcon4.texture = CharacterLibrary.actor_info_dict[actor_4].icon

func get_button() -> BaseButton:
	return %Button
