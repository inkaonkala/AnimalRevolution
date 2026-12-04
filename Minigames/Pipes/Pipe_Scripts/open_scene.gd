extends Node2D

signal start_pressed
signal cancel_pressed


func _on_start_pressed() -> void:
	start_pressed.emit()


func _on_cancel_pressed() -> void:
	cancel_pressed.emit()
