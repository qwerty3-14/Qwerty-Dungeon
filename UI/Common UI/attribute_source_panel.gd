extends VBoxContainer

func load_attribute(attribute : Attribute):
	%Sources.text = ""
	if attribute.base_value != 0:
		%Sources.text += "Base: " + str(attribute.base_value) 
		if attribute.bonuses.size() > 0:
			%Sources.text += "\n"
	for bonus : AttrBonus in attribute.bonuses:
		if bonus.value != 0:
			%Sources.text += bonus.source + ": " + str(bonus.value)
			if attribute.bonuses.find(bonus) < attribute.bonuses.size() - 1:
				%Sources.text += "\n"
	%Total.text = "Total: " + str(attribute.value)

func set_title(title_text : String):
	%Title.visible = true
	%Title.text = title_text
