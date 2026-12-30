extends CanvasModulate

@export var morning_color := Color("#ffd0a0")
@export var day_color := Color("#ffffff")
@export var evening_color := Color("#e8b0c9")
@export var night_color := Color("#69749e")

var light_tween: Tween

func _ready() -> void:
	DayCycle.time_changed.connect(on_time_changed)
	on_time_changed(DayCycle.get_time())

func on_time_changed(time: String) -> void:
	var target_color := Color.WHITE

	match time:
		"morning":
			target_color = morning_color
		"day":
			target_color = day_color
		"evening":
			target_color = evening_color
		"night":
			target_color = night_color

	if light_tween and light_tween.is_running():
		light_tween.kill()

	light_tween = create_tween()
	light_tween.tween_property(self, "color", target_color, 3.0)
