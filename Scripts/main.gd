extends Node2D

@onready var player = $Player
@onready var floor_manager = $FloorManager
@onready var night = $NightManager/Night
@onready var side_bar = $CanvasSideBar
@onready var main_music: AudioStreamPlayer2D = $MainMusic
@onready var talk_box = $TalkBox

var night_open := false

# INVENTORY
var inventory := {}
var invi_order := []

#MINIGAME STUFF
const PIPE_GAMEWIN = preload("res://Scenes/pipe_game_window.tscn")
var pipe_gamewin: CanvasLayer = null
var current_fish: Node = null

func open_pipegame(fish: Node) -> void:
	if is_instance_valid(pipe_gamewin):
		return
	
	current_fish = fish
	pipe_gamewin = PIPE_GAMEWIN.instantiate()
	add_child(pipe_gamewin)
	
	player.can_move = false
	
	pipe_gamewin.game_finished.connect(pipe_game_fin)

func pipe_game_fin(success: bool) -> void:
	pipe_gamewin = null
	
	if is_instance_valid(current_fish):
		var fish = current_fish
		current_fish = null
		fish.complete_minigame(success)
	player.can_move = true

#MINIGAME END

func _ready() -> void:
	floor_manager.initialize()
	update_inventory_ui()

	night.visible = false
	night.continue_pressed.connect(close_night_report)

	main_music.play()
	#Testminigame
	#open_pipegame()


func _process(_delta: float) -> void:
	if night_open:
		if Input.is_action_just_pressed("interact"):
			close_night_report()


# NIGHT

func show_night_report() -> void:
	main_music.stop()
	night.visible = true
	night_open = true
	player.can_move = false

	if night.has_method("update_report"):
		night.update_report()


func close_night_report() -> void:
	night.visible = false
	night_open = false
	player.can_move = true
	main_music.play()


# INVENTORY

func update_inventory_ui() -> void:
	side_bar.update_inventory_ui(inventory, invi_order)


func add_item(item_id: String, amount: int) -> void:
	if not inventory.has(item_id):
		inventory[item_id] = 0

	if inventory[item_id] <= 0 and item_id not in invi_order:
		invi_order.append(item_id)

	inventory[item_id] += amount
	update_inventory_ui()


func remove_item(item_id: String, amount: int = 1) -> bool:
	if inventory.get(item_id, 0) < amount:
		return false

	inventory[item_id] -= amount

	if inventory[item_id] <= 0:
		inventory.erase(item_id)
		invi_order.erase(item_id)

	update_inventory_ui()
	return true


func has_item(item_id: String, amount: int = 1) -> bool:
	return inventory.get(item_id, 0) >= amount


func _on_floor_one_pressed() -> void:
	pass # Replace with function body.
