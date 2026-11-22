extends NinePatchRect
class_name RuneBoard

var hovering_rune : Rune
var tile_bounds : Vector2i
var occupied_tiles : Array[bool] = [false]
var actor : Actor

func _ready():
	update_board_area_size()
	occupied_tiles.resize(tile_bounds.x * tile_bounds.y)


func _on_area_2d_area_entered(area: Area2D) -> void:
	if hovering_rune:
		remove_hovering_rune()
	hovering_rune = area.get_parent()
	add_hovering_rune()


func _on_area_2d_area_exited(_area: Area2D) -> void:
	if hovering_rune:
		remove_hovering_rune()

func add_column():
	custom_minimum_size.x += 8
	size.x += 8
	update_board_area_size()
	for row : int in tile_bounds.y:
		occupied_tiles.insert((row * tile_bounds.x) + (tile_bounds.x - 1), false)

func update_board_area_size():
	%BoardArea.shape.size = size + Vector2(-4, -4)
	%BoardArea.position = %BoardArea.shape.size * 0.5
	tile_bounds = Vector2i((size + Vector2(-5, -5)) * 0.125)
	

func get_placed_runes() -> Array[PlacedRuneSave]:
	var out_array : Array[PlacedRuneSave] = []
	for node in get_children():
		if node is Rune:
			var rune : Rune = node
			var rune_placement : PlacedRuneSave = PlacedRuneSave.new()
			rune_placement.rune_type = rune.rune_type
			rune_placement.board_pos = rune.snap_coord
			rune_placement.rotate_count = rune.rot_count
			out_array.append(rune_placement)
	return out_array

func tile_availible(tile : Vector2i) -> bool:
	if tile.x >= 0 and tile.x < tile_bounds.x and tile.y >= 0 and tile.y < tile_bounds.y:
		var index : int = tile.x + tile.y * tile_bounds.x
		return not occupied_tiles[index]
	return false

func load_rune(rune : Rune, rot_count : int, board_pos : Vector2i):
	add_child(rune)
	rune.snap_coord = board_pos
	for i in range(rot_count):
		rune.rearrange()
	rune.global_position = Vector2(board_pos) * 8 + global_position + Vector2(6, 6)
	for tile : Vector2i in rune.shape:
		var loc : Vector2i = tile + board_pos
		var index : int = loc.x + loc.y * tile_bounds.x
		occupied_tiles[index] = true
	rune.picked_up.connect(_on_rune_picked_up.bind(rune))
	if actor:
		rune.equip(actor)

func _on_rune_placed(rune : Rune):
	rune.reparent(self)
	rune.global_position = rune.snap_position
	for tile : Vector2i in rune.shape:
		var loc : Vector2i = tile + rune.snap_coord
		var index : int = loc.x + loc.y * tile_bounds.x
		occupied_tiles[index] = true
	rune.picked_up.connect(_on_rune_picked_up.bind(rune))
	remove_hovering_rune()
	if actor:
		rune.equip(actor)

func _on_rune_picked_up(rune : Rune):
	if hovering_rune:
		remove_hovering_rune()
	for tile : Vector2i in rune.shape:
		var loc : Vector2i = tile + rune.snap_coord
		var index : int = loc.x + loc.y * tile_bounds.x
		if index < occupied_tiles.size():
			occupied_tiles[index] = false
	rune.picked_up.disconnect(_on_rune_picked_up.bind(rune))
	hovering_rune = rune
	add_hovering_rune()
	if actor:
		rune.unequip(actor)

func add_hovering_rune():
	hovering_rune.hovering_above = self
	hovering_rune.is_hovering_above = true
	hovering_rune.placed.connect(_on_rune_placed.bind(hovering_rune))
	

func remove_hovering_rune():
	hovering_rune.placed.disconnect(_on_rune_placed.bind(hovering_rune))
	hovering_rune.is_hovering_above = false
	hovering_rune.queue_redraw()
	hovering_rune = null
