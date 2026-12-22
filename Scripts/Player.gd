extends CharacterBody2D

@export var speed := 200.0

@onready var attack_area = $AttackArea
@onready var animated_sprite = $Sprite2D
@onready var walk_sound: AudioStreamPlayer2D = $walkSound
@onready var sleep_spot = $"../FloorContainer/FifthFloor/SleepSpot"
@onready var floor_manager = $"../FloorManager"




var can_move := true
var is_acting := false
var is_collapsing := false
var is_sleeping := false

var attack_power := 1
var hp := 10
var enemies_in_attack_area: Array = []

func _ready() -> void:

	add_to_group("player")
	
	DayCycle.time_changed.connect(on_time_changed)
	DayCycle.time_changed.connect(on_night_expired)
	
	animated_sprite.play("idle")
	attack_area.body_entered.connect(attackarea_entered)
	attack_area.body_exited.connect(attackarea_exited)

func _physics_process(delta: float) -> void:
	if not can_move or (is_acting and animated_sprite.animation == "attack"):
		velocity = Vector2.ZERO
		walk_sound.stop()
		move_and_slide()
		return	
	if not can_move or is_collapsing:
		velocity = Vector2.ZERO
		walk_sound.stop()
		return
	
	if Input.is_action_just_pressed("attack"):
		attack()
	
	if Input.is_action_just_pressed("interact"):
		play_action("interact")
		
	var input_direction := Vector2.ZERO

	input_direction.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	input_direction.y = Input.get_action_strength("move_down") - Input.get_action_strength("move_up")

	input_direction = input_direction.normalized()
	
	
	#ANIMATION
	if not is_acting:
		if input_direction != Vector2.ZERO:
			if animated_sprite.animation != "walk":
				animated_sprite.play("walk")
		else:
			if animated_sprite.animation != "idle":
				animated_sprite.play("idle")
	
			walk_sound.stop()
	
	#SOUND
	if input_direction != Vector2.ZERO:
		if not walk_sound.playing:
			walk_sound.play()
	else:
		walk_sound.stop()
	
	
	#TURN
	if input_direction.x > 0:
		animated_sprite.flip_h = true
	elif input_direction.x < 0:
		animated_sprite.flip_h = false
	velocity = input_direction * speed
	move_and_slide()
	

	#DAYNNIGHT
	
func sleep_until_morning() -> void:
	if is_sleeping:
		return

	is_sleeping = true

	GameState.process_nigt()

	DayCycle.current_time = DayCycle.ToD.MORNING
	DayCycle.day_nmb += 1
	DayCycle.timer = 0.0

	print("It's a Morning! Day number: ", DayCycle.day_nmb)
	print("Meat produced last night: ", GameState.butschered_lastnight)

	DayCycle.new_day.emit(DayCycle.day_nmb)
	DayCycle.time_changed.emit(DayCycle.get_time())

	var main = get_tree().current_scene
	main.show_night_report()

	is_sleeping = false

func collapse() -> void:
	if is_collapsing:
		return

	is_collapsing = true
	can_move = false
	is_acting = true

	velocity = Vector2.ZERO
	walk_sound.stop()

	floor_manager.elevator_popup.visible = false
	floor_manager.hint_e.visible = false

	if animated_sprite.sprite_frames.has_animation("collapse"):
		animated_sprite.play("collapse")
		await animated_sprite.animation_finished
	else:
		await get_tree().create_timer(1.5).timeout

	await get_tree().create_timer(1.0).timeout

	floor_manager.return_player_home()

	animated_sprite.play("idle")

	is_acting = false
	is_collapsing = false
	can_move = true

	sleep_spot.sleep_until_morning(true)
	
func on_night_expired() -> void:
	if is_collapsing:
		return

	if floor_manager.current_floor.name == "FifthFloor" \
	and sleep_spot.player_inside:
		sleep_spot.sleep_until_morning(true)
	else:
		collapse()
	
func on_time_changed(_time) -> void:
	if DayCycle.current_time == DayCycle.ToD.EVENING:
		print("Getting tired")
	elif DayCycle.current_time == DayCycle.ToD.NIGHT:
		if is_collapsing:
			return
		if sleep_spot.player_inside:
			sleep_spot.slee_untill_morning(true)
		else:
			collapse()
			
func play_action(animation_name: String) -> void:
	if is_acting:
		return
	is_acting = true
	animated_sprite.play(animation_name)
	await animated_sprite.animation_finished
	if not is_collapsing:
		is_acting = false

func take_damage(amount: int) -> void:
	hp -= amount
	print("Player hp:", hp)

	if hp <= 0:
		print("PlayerDefeted!")

func attackarea_entered(body: Node) -> void:
	if body == self:
		return
		
	if body.has_method("take_damage"):
		print("Can damage: ", body.name)
		enemies_in_attack_area.append(body)

func attackarea_exited(body: Node) -> void:
	if body in enemies_in_attack_area:
		enemies_in_attack_area.erase(body)

func attack() -> void:
	if is_acting:
		return
	play_action("attack")
	
	print("Player attacks!")

	if enemies_in_attack_area.size() <= 0:
		print("No ENEMY!")
		return

	var target = enemies_in_attack_area[0]
	print("There's an enemy! ")

	if target.has_method("take_damage"):
		target.take_damage(attack_power)
