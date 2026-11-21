extends Node

const RUNE_GRABBER := preload("uid://cpdpj3120f68f")

var dragged_rune : Rune
var drag_container : Node2D
var flow_container : HFlowContainer
var can_grab_from_inventory : bool = false
var rune_boards : Array[RuneBoard] = []

func set_rune_boards(_rune_boards : Array[Node]):
	rune_boards.clear()
	for node in _rune_boards:
		var board : RuneBoard = node.get_rune_board()
		rune_boards.append(board)

func set_rune_drag_container(node : Node2D):
	drag_container = node

func set_rune_flow_container(node : HFlowContainer):
	flow_container = node

func register_rune(rune : Rune):
	rune.picked_up.connect(_on_rune_picked_up.bind(rune))
	rune.dropped.connect(_on_rune_dropped.bind(rune))

func grab_rune(rune : Rune):
	if flow_container and not rune.has_grabber:
		var grabber : RuneGrabber = RUNE_GRABBER.instantiate()
		flow_container.add_child(grabber)
		grabber.attach_rune(rune)

func get_runes_in_flow() -> Array[RuneLibrary.all_runes]:
	var out_array : Array[RuneLibrary.all_runes] = []
	for node in flow_container.get_children():
		if node is RuneGrabber:
			var grabber : RuneGrabber = node
			out_array.append(grabber.rune.rune_type)
	return out_array

func _on_rune_picked_up(rune : Rune):
	if drag_container:
		rune.reparent(drag_container)


func _on_rune_dropped(rune : Rune):
	grab_rune(rune)
