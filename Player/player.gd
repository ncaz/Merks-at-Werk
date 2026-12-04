extends CharacterBody2D

const MAX_SPEED = 300
const MAX_DODGE_SPEED = 600
const ACCELERATION = 7200
const DODGE_ACCELERATION = 14400
const DODGE_DURATION = 0.25
const DODGE_COOLDOWN_DURATION = 0.5
const FRICTION = 5400
const EXIT_ACCELERATION = 1200.0
const EXIT_CAMERA_SPEED = 3.0
const FLASHBANG_RADIUS = 500.0
const FLASHBANG_COOLDOWN = 1.0

#const flying_friend = preload("res://Powerups/flying_friend.tscn")

@export var shot_pattern: ShotPattern
@export var back_shot_pattern: ShotPattern
@export var upgrade_tiers: Array[ShotPattern] = []
@export var health: int = 5
var weapon_tier: int = 0

signal weapon_changed(pattern: ShotPattern)
signal screen_flash

@onready var SpawnPos = $SpawnPos
@onready var SpawnPosBehind = $SpawnPosBehind
@onready var input_axis = Vector2.ZERO
@onready var axis = Vector2.UP
@onready var current_acceleration = 0
var dodge: Dodge = null
var dodge_cooldown: float = 0.0
var flashbang_cooldown: float = 0.0

var shooting_enabled = true
var controls_enabled: bool = true
var exiting: bool = false


class Dodge:
	var remaining_duration: float
	var axis: Vector2

	func _init(p_remaining_duration: float, p_axis: Vector2) -> void:
		remaining_duration = p_remaining_duration
		axis = p_axis

	func decay(delta: float) -> Dodge:
		remaining_duration -= delta
		if remaining_duration <= 0:
			return null
		return self

	func is_accelerating() -> bool:
		return remaining_duration / DODGE_DURATION > 0.5


func _ready() -> void:
	weapon_tier = maxi(upgrade_tiers.find(shot_pattern), 0)
	apply_upgrades()

func apply_upgrades() -> void:
	var pattern_level: int = Globals.upgrade_level(&"bullet_pattern")
	print("apply_upgrades level=", pattern_level, " tiers=", upgrade_tiers.size())
	if pattern_level > 0 and not upgrade_tiers.is_empty():
		var index := mini(pattern_level, upgrade_tiers.size() - 1)
		print("switching to tier ", index, ": ", upgrade_tiers[index])
		set_shot_pattern(upgrade_tiers[index])
func _physics_process(delta: float) -> void:
	check_powerups(delta)
	move(delta)
	rotate_default(delta)
	move_and_slide()
	Globals.player_position = global_position
	debug_action()


func _process(_delta: float) -> void:
	if controls_enabled and Input.is_action_pressed("Shoot") and shooting_enabled:
		shoot()


func has_dash() -> bool:
	return &"dash" in Globals.owned_ids


func is_orthogonal(axis_1: Vector2, axis_2: Vector2) -> bool:
	return is_zero_approx(axis_1.dot(axis_2))


func move(delta: float) -> void:
	if exiting:
		move_exit(delta)
		return
	dodge_cooldown = max(0, dodge_cooldown - delta)
	if dodge != null:
		move_dodge(delta)
	else:
		move_default(delta)


func move_dodge(delta: float) -> void:
	if dodge.is_accelerating():
		velocity += dodge.axis * DODGE_ACCELERATION * delta
	else:
		velocity *= clampf(1.0 - delta / 0.15, 0.0, 1.0)
	velocity = velocity.limit_length(MAX_DODGE_SPEED)
	dodge = dodge.decay(delta)


func move_exit(delta: float) -> void:
	dodge = null
	axis = Vector2.UP
	velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)
	velocity.y = minf(velocity.y, 0.0) - EXIT_ACCELERATION * delta


func move_default(delta: float):
	set_collision_layer_value(1, true)

	input_axis = get_input_axis()

	if input_axis != Vector2.ZERO:
		if get_dodge_pressed():
			if has_dash() and is_orthogonal(axis, input_axis) and dodge_cooldown == 0:
				set_collision_layer_value(1, false)
				dodge = Dodge.new(DODGE_DURATION, input_axis)
				dodge_cooldown = DODGE_COOLDOWN_DURATION
		else:
			axis = input_axis
			current_acceleration = ACCELERATION
	if snap_to_tenths(axis) == -snap_to_tenths(velocity.normalized()):
		current_acceleration = ACCELERATION - FRICTION

	velocity += axis * current_acceleration * delta
	velocity = velocity.limit_length(MAX_SPEED * Globals.move_speed_mult()) if not Input.is_action_pressed("DebugStop") else Vector2.ZERO


func check_powerups(delta: float) -> void:
	flashbang_cooldown = maxf(0.0, flashbang_cooldown - delta)
	if Input.is_action_just_pressed("Flashbang") and &"flashbang" in Globals.owned_ids:
		use_flashbang()
	if Input.is_action_just_pressed("Friendship"):
		return
		#fly_above_level()
		#return
		#var friend = flying_friend.instantiate()
		#friend.global_position = global_position
		#get_parent().add_child(friend)


func use_flashbang() -> void:
	if not controls_enabled or flashbang_cooldown > 0.0:
		return
	flashbang_cooldown = FLASHBANG_COOLDOWN
	screen_flash.emit()
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if Globals.wrapped_displacement(enemy.global_position, global_position).length() < FLASHBANG_RADIUS:
			if enemy.has_method("spin_out"):
				enemy.spin_out()


func rotate_default(_delta: float) -> void:
	rotation_degrees = rad_to_deg(atan2(axis.y, axis.x))


func get_dodge_pressed() -> bool:
	return Input.is_action_pressed("Dodge")


func get_input_axis() -> Vector2:
	return Vector2(Input.get_axis("Left", "Right"), Input.get_axis("Up", "Down"))


func apply_friction(amount: float) -> void:
	if velocity.length() > amount:
		velocity -= amount * velocity.normalized()
	else:
		velocity = Vector2.ZERO


func snap_to_tenths(vector: Vector2) -> Vector2:
	return vector.snapped(Vector2(0.1, 0.1))


func _on_ShootSpeed_timeout() -> void:
	shooting_enabled = true


func shoot() -> void:
	var active_pattern: ShotPattern = shot_pattern if shot_pattern else back_shot_pattern
	if active_pattern == null:
		return
	if shot_pattern:
		shot_pattern.fire(SpawnPos.global_position,
			rad_to_deg(axis.angle()),
			get_tree().current_scene)
	if back_shot_pattern:
		back_shot_pattern.fire(SpawnPosBehind.global_position,
			rad_to_deg((-axis).angle()),
			get_tree().current_scene)
	$ShootSpeed.start(active_pattern.firing_rate)
	shooting_enabled = false


func upgrade_weapon() -> void:
	if upgrade_tiers.is_empty():
		return
	weapon_tier = mini(weapon_tier + 1, upgrade_tiers.size() - 1)
	set_shot_pattern(upgrade_tiers[weapon_tier])


func set_shot_pattern(pattern: ShotPattern) -> void:
	if pattern == null:
		return
	shot_pattern = pattern
	var tier := upgrade_tiers.find(pattern)
	if tier != -1:
		weapon_tier = tier
	weapon_changed.emit(pattern)


func set_back_shot_pattern(pattern: ShotPattern) -> void:
	back_shot_pattern = pattern
	weapon_changed.emit(pattern)


func start_exit() -> void:
	exiting = true
	controls_enabled = false
	remove_from_group("looping_entity")
	var cam := get_viewport().get_camera_2d()
	if cam:
		cam.position_smoothing_enabled = true
		cam.position_smoothing_speed = EXIT_CAMERA_SPEED


func finish_exit() -> void:
	exiting = false
	velocity = Vector2.ZERO
	add_to_group("looping_entity")
	var cam := get_viewport().get_camera_2d()
	if cam:
		cam.position_smoothing_enabled = false
		cam.reset_smoothing()
	controls_enabled = true


func hit(damage) -> void:
	if exiting:
		return
	HitAnim.hit_flash(self, 0.3, 0.0)
	health -= damage
	if health <= 0:
		explode()


func explode() -> void:
	pass


func debug_action() -> void:
	if Input.is_action_just_pressed("Debug"):
		print("player gp=", global_position, ", local gp =", position)


func fly_above_level() -> void:
	$HitBox.disabled = true
	z_index = 1
	var tween = get_tree().create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2(5.0, 5.0), 1.0)
	$HangAboveTimer.start()


func _on_hang_above_timer_timeout() -> void:
	var tween = get_tree().create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 1.0)
	$HitBox.disabled = false
	z_index = 0
