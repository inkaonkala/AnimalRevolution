extends Node

@onready var main = get_parent()
@onready var player = $"../Player"
@onready var floor_container = $"../FloorContainer"
@onready var current_floor = $"../FloorContainer/FifthFloor"

@onready var side_bar = $"../CanvasSideBar"
@onready var elevator_popup = $"../CanvasHints/ElevatorPop"
@onready var hint_e = $"../CanvasHints/HintE"
@onready var elevator_sound = $"../elevatorSound"

var near_elevator := false
var near_stairs := false

var floor_names = {
	"FirstFloor": "1",
	"SecondFloor": "2",
	"ThirdFloor": "3",
	"FourthFloor": "4",
	"FifthFloor": "5",
	"Rooftop": "Roof",
	"Basement": "Basement"
}


func initialize() -> void:
	hint_e.visible = false
	elevator_popup.visible = false

	for floor_node in floor_container.get_children():
		var enabled = floor_node == current_floor
		floor_node.visible = enabled
		set_floor_active(floor_node, enabled)

	setup_elevator(current_floor)
	spawn_player("FirstSpawn")
	update_floor_ui()


func _process(_delta: float) -> void:
	if main.night_open:
		return

	if DialogueManager.dialogue_active:
		return

	if elevator_popup.visible:
		return
	
	if player.is_collapsing:
		return

	if Input.is_action_just_pressed("interact"):
		if near_stairs:
			use_stairs()
		elif near_elevator:	
			open_elevator_popup()


func spawn_player(spawn_name: String) -> void:
	var spawn_point = current_floor.get_node(spawn_name)
	player.global_position = spawn_point.global_position
	
func return_player_home() -> void:
	change_floor("FifthFloor", "FirstSpawn")


func update_floor_ui() -> void:
	var floor_name = current_floor.name
	side_bar.update_floor_label(
		floor_names.get(floor_name, floor_name)
	)


# ELEVATOR

func setup_elevator(floor_node: Node) -> void:
	var elevator_area = floor_node.get_node_or_null("AreaElevator")

	if elevator_area == null:
		return
		
	if not elevator_area.body_entered.is_connected(enter_elevator):
		elevator_area.body_entered.connect(enter_elevator)

	if not elevator_area.body_exited.is_connected(exit_elevator):
		elevator_area.body_exited.connect(exit_elevator)


func enter_elevator(body: Node) -> void:
	if body == player:
		near_elevator = true
		hint_e.visible = true


func exit_elevator(body: Node) -> void:
	if body == player:
		near_elevator = false
		hint_e.visible = false


func open_elevator_popup() -> void:
	hint_e.visible = false
	elevator_popup.visible = true
	player.can_move = false


func _on_roof_top_pressed() -> void:
	change_floor("Rooftop")


func _on_floor_five_pressed() -> void:
	change_floor("FifthFloor")


func _on_floor_four_pressed() -> void:
	change_floor("FourthFloor")


func _on_floor_three_pressed() -> void:
	change_floor("ThirdFloor")


func _on_floor_two_pressed() -> void:
	change_floor("SecondFloor")


func _on_floor_one_pressed() -> void:
	change_floor("FirstFloor")

#BASEMENT 

func use_stairs() -> void:
	if current_floor.name == "FirstFloor":
		change_floor("Basement", "StairsSpawn")

	elif current_floor.name == "Basement":
		change_floor("FirstFloor", "StairsSpawn")

func setup_stairs(floor_node: Node) -> void:
	var stairs_area = floor_node.get_node_or_null("AreaStairs")

	if stairs_area == null:
		return

	if not stairs_area.body_entered.is_connected(enter_stairs):
		stairs_area.body_entered.connect(enter_stairs)

	if not stairs_area.body_exited.is_connected(exit_stairs):
		stairs_area.body_exited.connect(exit_stairs)


func enter_stairs(body: Node) -> void:
	if body == player:
		near_stairs = true
		hint_e.visible = true


func exit_stairs(body: Node) -> void:
	if body == player:
		near_stairs = false
		hint_e.visible = false


# FLOOR MANAGEr

func change_floor(
	floor_name: String,
	spawn_name: String = "ElevatorSpawn"
) -> void:

	elevator_popup.visible = false
	hint_e.visible = false
	near_elevator = false
	near_stairs = false

	current_floor.visible = false
	current_floor.process_mode = Node.PROCESS_MODE_DISABLED
	set_floor_active(current_floor, false)

	current_floor = floor_container.get_node(floor_name)

	current_floor.visible = true
	current_floor.process_mode = Node.PROCESS_MODE_INHERIT
	set_floor_active(current_floor, true)

	setup_elevator(current_floor)
	setup_stairs(current_floor)
	spawn_player(spawn_name)
	update_floor_ui()

	if spawn_name == "ElevatorSpawn":
		elevator_sound.play()

	player.can_move = true


func set_floor_active(node: Node, enabled: bool) -> void:
	if node is AnimalBase:
		node.visible = enabled

	if node.is_in_group("humans"):
		node.set_active(enabled)
		return
		
	if node is CollisionShape2D:
		node.disabled = not enabled

	elif node is CollisionPolygon2D:
		node.disabled = not enabled

	elif node is TileMapLayer:
		node.collision_enabled = enabled

	elif node is TileMap:
		node.collision_enabled = enabled

	elif node is Area2D:
		node.monitoring = enabled
		node.monitorable = enabled

	elif node is AnimatedSprite2D:
		if enabled:
			node.play()
		else:
			node.stop()

	for child in node.get_children():
		set_floor_active(child, enabled)
