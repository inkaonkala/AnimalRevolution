extends Node

signal time_changed(time_name: String)
signal new_day(day_number: int)
signal night_expired

enum ToD
{
	MORNING,
	DAY,
	EVENING,
	NIGHT
}

@export var cycle_lenght := 60.0 #SECONDS
@export var night_lenght := 180.0


var current_time: ToD = ToD.MORNING
var day_nmb := 1
var timer:= 0.0
var night_finished := false

func _process(delta: float) -> void:
	if night_finished:
		return

	timer += delta

	if current_time == ToD.NIGHT:
		if timer >= night_lenght:
			night_finished = true
			night_expired.emit()
		return

	if timer >= cycle_lenght:
		timer = 0.0
		changeTOD()

func changeTOD() -> void:
	if current_time == ToD.NIGHT:
		return

	current_time += 1
	time_changed.emit(get_time())

func get_time() -> String:
	match current_time:
		ToD.MORNING:
			return "morning"
		ToD.DAY:
			return "day"
		ToD.EVENING:
			return "evening"
		ToD.NIGHT:
			return "night"
			
	return "unknown"
	
func is_night() -> bool:
	return current_time == ToD.NIGHT
