@icon("uid://duibkmi1irphu")
extends Skill

const STATUS_ICON : Texture2D = preload("uid://bhirkq3ao7i07")
const WEAK_ICON : Texture2D = preload("uid://cem8v3uh8ikqn")

var radius : float = 2.9
var potent : bool = false
var weakening : bool = false

func _actor_description(_actor : Actor) -> String:
	var a_desc : String = super._actor_description(_actor)
	if potent:
		a_desc = "Deals [color=" + Damage.color_code[Damage.Type.ELDER] + "] "+ str(_actor.potency.value) +" elder damage[/color] and " + a_desc
	if weakening:
		print(a_desc.find("each."))
		a_desc = a_desc.insert(a_desc.find("each.") + 5, "\nMiasma also applies -2 mgt")
	return a_desc

func _on_need_info_panel_extras(info_panel: InfoPanel) -> void:
	info_panel.load_range(%TargetRange)
	info_panel.load_radius(radius)


func _on_action_cursor_moved(_tile_pos: Vector2i, _in_bounds: bool) -> void:
	if _in_bounds and %TargetRange.tiles.has(_tile_pos):
		var aoe : Array[Vector2i] = Globals.tiles_in_range(_tile_pos, radius, true)
		Globals.over_room_renders.filter_forecast(aoe)
		for tile : Vector2i in aoe:
			if Globals.combat_main.tile_occupied(tile) and not Globals.over_room_renders.has_forecast_at(tile):
				var forecast : ForecastLine = ForecastLine.new()
				forecast.status_icons.append(STATUS_ICON)
				if weakening:
					forecast.status_icons.append(WEAK_ICON)
				forecast.damage_instances.append(Damage.new(actor_parent.potency.value, Damage.Type.ELDER, %Action, actor_parent))
				Globals.over_room_renders.action_forecast(tile, [forecast])


func _on_action_used(_action: Action) -> void:
	%TargetRange.setup_tile_range(combat_object_grandparent.tile_position)
	Globals.cursor_manager.set_cursor_aoe(radius)


func _on_action_tile_position_clicked(_tile_pos: Vector2i) -> void:
	if %TargetRange.tiles.has(_tile_pos):
		var new_event = MiasmaEvent.new(_tile_pos, radius, Damage.new(actor_parent.potency.value, Damage.Type.ELDER, %Action, actor_parent), potent, weakening)
		CombatEventManager.add_and_start_combat_event(new_event)
		%Action.finish()


func _on_action_inputs_done() -> void:
	Globals.cursor_manager.set_cursor_aoe(0)
