extends Area2D

var player_inside := false

func _ready() -> void:
	body_entered.connect(body_enter)
	body_exited.connect(body_exit)

func _process(_delta: float) -> void:
	if not player_inside:
		return

	if Input.is_action_just_pressed("interact"):
		sleep_until_morning()

func body_enter(body: Node) -> void:
	if body.name == "Player":
		player_inside = true

func body_exit(body: Node) -> void:
	if body.name == "Player":
		player_inside = false

func sleep_until_morning(collapsed: bool = false) -> void:	
	GameState.process_nigt(collapsed)

	DayCycle.current_time = DayCycle.ToD.MORNING
	DayCycle.day_nmb += 1
	DayCycle.timer = 0.0
	DayCycle.night_finished = false

	print("It's a Morning! Day number: ", DayCycle.day_nmb)

	DayCycle.new_day.emit(DayCycle.day_nmb)
	DayCycle.time_changed.emit(DayCycle.get_time())

	var main = get_tree().current_scene
	main.show_night_report()

#UNCOMMENT FOR NIGHT!
#	get_tree().change_scene_to_file("res://Scenes/Night.tscn")
