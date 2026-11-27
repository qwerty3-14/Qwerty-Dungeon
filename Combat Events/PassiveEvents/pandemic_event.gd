extends CombatEvent
class_name PandemicEvent

var center : Vector2i
var damage : Damage
var targets : Array[CombatObject] = []
var effect : PandemicEffect

func _init(outbreak_from : Vector2i, _damage : Damage) -> void:
	center = outbreak_from
	damage = _damage
	one_shot = true
	wait_time = 0.2
	var watcher : TimerWatcher = TimerWatcher.new()
	watcher.activation_threshold = 0.75
	watcher.threshold_reached.connect(_on_threashold_reached)
	add_child(watcher)

func _ready() -> void:
	effect = PandemicEffect.new()
	effect.position = Globals.tile_to_pix_pos(center)
	Globals.over_room_renders.combat_event_effects.add_child(effect)

func _started():
	var tiles : Array[Vector2i] = Globals.tiles_in_range(center, 2.9)
	var target_tiles : Array[Vector2i] = []
	for tile : Vector2i in tiles:
		if Globals.combat_main.tile_occupied(tile):
			var target : CombatObject = Globals.combat_main.combat_object_at_tile(tile)
			if target.has_node("Actor") and target.get_node("Actor").alignment == Globals.alignment.PLAYABLE:
				pass
			else:
				targets.append(Globals.combat_main.combat_object_at_tile(tile))
				target_tiles.append(tile)
	effect.start_spread(target_tiles)

func _on_threashold_reached():
	for target : CombatObject in targets:
		target.receive_damage(damage.clone())
