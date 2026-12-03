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
