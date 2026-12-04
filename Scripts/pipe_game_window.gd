extends CanvasLayer

signal game_finished(success: bool)

@onready var viewport: SubViewport = \
	$Panel/PanelContainer/SubViewportContainer/SubViewport

var current_scene: Node

const START_SCENE = preload("res://Minigames/Pipes/Pipe_Scenes/open_scene.tscn")
const MAIN_SCENE = preload("res://Minigames/Pipes/Pipe_Scenes/main.tscn")
const END_SCENE = preload("res://Minigames/Pipes/Pipe_Scenes/end_scene.tscn")


func _ready() -> void:
	game_start()


func activate_miniscreen(scene: PackedScene) -> void:
	if current_scene:
		viewport.remove_child(current_scene)
		current_scene.queue_free()

	current_scene = scene.instantiate()
	viewport.add_child(current_scene)


func game_start() -> void:
	activate_miniscreen(START_SCENE)

	current_scene.start_pressed.connect(
		game_play, CONNECT_DEFERRED
	)
	current_scene.cancel_pressed.connect(game_close)


func game_play() -> void:
	activate_miniscreen(MAIN_SCENE)

	current_scene.get_node("Board").pipes_finished.connect(
		game_end, CONNECT_DEFERRED
	)


func game_end() -> void:
	activate_miniscreen(END_SCENE)
	current_scene.finish_pressed.connect(game_close)


func game_close(success: bool = false) -> void:
	game_finished.emit(success)
	queue_free()
