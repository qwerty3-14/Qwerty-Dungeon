@icon("uid://vxmlxr3nov08")
extends Skill




func _on_action_used(_action: Action) -> void:
	var tiles : Array[Vector2i] = Globals.tiles_in_range(combat_object_grandparent.tile_position, 1.5, false)
	for tile : Vector2i in tiles:
		if Globals.combat_main.tile_occupied(tile):
			var co : CombatObject = Globals.combat_main.combat_object_at_tile(tile)
			var damage : Damage = Damage.new(actor_parent.potency.value * 3, Damage.Type.FIRE, %Action, actor_parent)
			damage.modify_against(co)
			var line : ForecastLine = ForecastLine.new()
			line.damage_instances.append(damage)
			Globals.over_room_renders.action_forecast(tile, [line])
	var self_damage : Damage = Damage.new(int(actor_parent.potency.value * 1.5), Damage.Type.FIRE, %Action, actor_parent)
	self_damage.modify_against(combat_object_grandparent)
	var self_line : ForecastLine = ForecastLine.new()
	self_line.damage_instances.append(self_damage)
	Globals.over_room_renders.action_forecast(combat_object_grandparent.tile_position, [self_line])
	tiles.append(combat_object_grandparent.tile_position)
	Globals.over_room_renders.highlight_tiles(tiles, "Explode")

func _on_action_tile_position_clicked(_tile_pos: Vector2i) -> void:
	CombatEventManager.add_and_start_combat_event(ExplodeEvent.new(combat_object_grandparent, Damage.new(int(actor_parent.potency.value * 1.5), Damage.Type.FIRE, %Action, actor_parent), Damage.new(actor_parent.potency.value * 3, Damage.Type.FIRE, %Action, actor_parent)))
	%Action.finish()

func _on_action_inputs_done() -> void:
	Globals.over_room_renders.clear_forecast()
	Globals.over_room_renders.remove_group("Explode")
