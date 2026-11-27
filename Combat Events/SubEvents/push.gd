extends Timer
class_name Push

##pixels per second
const SHOVE_VEL : float = 4 * 16
const DEBUG_TEXTURE := preload("uid://byicgvf6yg5tw")

var damage : Damage
var crashing : bool = false
var shoved : CombatObject
var end_pos : Vector2i
var crash_watcher : TimerWatcher
var crash_point : Vector2
var has_crashed : bool = false

static func render_forecast(calc_out : Dictionary[String, Variant], _tile_pos : Vector2i, _damage : Damage):
	Globals.over_room_renders.line_arrow(_tile_pos, calc_out["end_pos"], "push_forecast")
	if calc_out["crashing"]:
		var line : ForecastLine = ForecastLine.new()
		#var damage : Damage = Damage.new(actor_parent.might.value, Damage.Type.CRUSHING, %Action, actor_parent)
		#_damage.modify_against(Globals.combat_main.combat_object_at_tile(_tile_pos))
		line.damage_instances.append(_damage)
		Globals.over_room_renders.action_forecast(calc_out["end_pos"], [line])

static func calculate_push(_shoved : CombatObject, shove_to : Vector2i) -> Dictionary[String, Variant]:
	var out_wait_time : float = 0
	var out_crashing : bool = false
	var out_crash_point : Vector2 = Vector2.ZERO
	var out_watcher_threashold : float = 0
	var out_end_pos : Vector2i = Vector2i.ZERO
	
	var tiles_between : Array[Vector2i] = Globals.tiles_between(_shoved.tile_position, shove_to)
	tiles_between.sort_custom(func(before_tile : Vector2i, other_tile : Vector2i): return (before_tile - _shoved.tile_position).length_squared() < (other_tile - _shoved.tile_position).length_squared())
	tiles_between.append(shove_to)
	var furthest_tile : Vector2i = _shoved.tile_position
	for tile : Vector2i in tiles_between:
		if Globals.a_star_manager.grid_to_use(_shoved).is_point_solid(tile):
			var data : TileData = Globals.combat_main.room.tilemap.get_cell_tile_data(tile)
			#allow falling into water or chasms
			if (not Globals.combat_main.tile_occupied(tile)) and (data.get_custom_data("Type") == Globals.tile_types.WATER or data.get_custom_data("Type") == Globals.tile_types.CHASM):
				furthest_tile = tile
			break;
		elif not Globals.combat_main.tile_occupied(tile):
			furthest_tile = tile
	
	#no interuptions
	if furthest_tile == tiles_between.back():
		out_wait_time = ((shove_to - _shoved.tile_position).length()  * 16) / SHOVE_VEL
	else:
		out_crashing = true
		var next_tile : Vector2i = tiles_between[tiles_between.find(furthest_tile) + 1]
		#print("next: " + str(next_tile) + ", furthest: " + str(furthest_tile))
		if next_tile.x == furthest_tile.x:
			var inv_slope : float = float(shove_to.x - _shoved.tile_position.x) / (shove_to.y - _shoved.tile_position.y)
			var y : float = furthest_tile.y + 0.5 * sign(next_tile.y - furthest_tile.y)
			var x_at_side = _shoved.tile_position.x + inv_slope * (y - _shoved.tile_position.y)
			out_crash_point = Vector2(x_at_side, y) * 16 + Vector2(8, 8)
		elif next_tile.y == furthest_tile.y:
			var slope : float  = float(shove_to.y - _shoved.tile_position.y) / (shove_to.x - _shoved.tile_position.x)
			#print(slope)
			var x : float = furthest_tile.x + 0.5 * sign(next_tile.x - furthest_tile.x)
			var y_at_side : float  = _shoved.tile_position.y + slope * (x - _shoved.tile_position.x)
			#print(Vector2(x, y_at_side))
			out_crash_point = Vector2(x, y_at_side) * 16 + Vector2(8, 8)
		else:
			out_crash_point = Vector2(furthest_tile.x + 0.5 * sign(next_tile.x - furthest_tile.x), furthest_tile.y + 0.5 * sign(next_tile.y - furthest_tile.y)) * 16 + Vector2(8, 8)
		
		var crash_time : float = (out_crash_point - Globals.tile_to_pix_pos(_shoved.tile_position)).length() / SHOVE_VEL
		var snap_time : float = (Globals.tile_to_pix_pos(furthest_tile) - out_crash_point).length() / SHOVE_VEL
		out_wait_time = crash_time + snap_time
		out_watcher_threashold = crash_time / out_wait_time
	out_end_pos = furthest_tile
	return {
		"wait_time" : out_wait_time,
		"crashing" : out_crashing,
		"crash_point" : out_crash_point,
		"watcher_threashold" : out_watcher_threashold,
		"end_pos" : out_end_pos
	}

func _init(_shoved : CombatObject, shove_to : Vector2i, _damage : Damage) -> void:
	one_shot = true
	shoved = _shoved
	damage = _damage
	timeout.connect(_on_timeout)
	
	var calc_outs : Dictionary[String, Variant] = calculate_push(_shoved, shove_to)
	wait_time = calc_outs["wait_time"]
	end_pos = calc_outs["end_pos"]
	if calc_outs["crashing"]:
		crash_point = calc_outs["crash_point"]
		crash_watcher = TimerWatcher.new()
		crash_watcher.activation_threshold = calc_outs["watcher_threashold"]
		crash_watcher.threshold_reached.connect(_on_crash)
		add_child(crash_watcher)

func _process(_delta: float) -> void:
	if not is_stopped():
		if crashing:
			if has_crashed:
				var prog : float = min(1, ((1 - (time_left / wait_time)) - crash_watcher.activation_threshold) / (1 - crash_watcher.activation_threshold))
				shoved.position = lerp(crash_point, Globals.tile_to_pix_pos(end_pos), prog)
			else:
				var prog : float = min(1, (1 - (time_left / wait_time)) / crash_watcher.activation_threshold)
				shoved.position = lerp(Globals.tile_to_pix_pos(shoved.tile_position), crash_point, prog)
		else:
			var prog : float = 1 - (time_left / wait_time)
			shoved.position = lerp(Globals.tile_to_pix_pos(shoved.tile_position), Globals.tile_to_pix_pos(end_pos), prog)

func _on_crash():
	shoved.move_to(end_pos)
	shoved.receive_damage(damage)
	has_crashed = true

func _on_timeout():
	if not crashing:
		shoved.move_to(end_pos)
	shoved.position_on_tile()
	
