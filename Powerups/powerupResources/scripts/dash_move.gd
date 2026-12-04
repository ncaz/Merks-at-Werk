class_name DashMove
extends PowerupMove

@export var max_speed: float = 600.0
@export var acceleration: float = 14400.0
@export var duration: float = 0.25


class Dodge:
	var remaining_duration: float
	var total_duration: float
	var axis: Vector2

	func _init(p_duration: float, p_axis: Vector2) -> void:
		remaining_duration = p_duration
		total_duration = p_duration
		axis = p_axis

	func decay(delta: float) -> Dodge:
		remaining_duration -= delta
		if remaining_duration <= 0:
			return null
		return self

	func is_accelerating() -> bool:
		return remaining_duration / total_duration > 0.5


func on_equip(player: Node) -> void:
	player.dash = self
	print("dash equipped on ", player.name)


func try_start(player: Node, input_axis: Vector2) -> void:
	if player.dodge != null or player.dodge_cooldown > 0.0:
		return
	if not is_zero_approx(player.axis.dot(input_axis)):
		return
	player.dodge = Dodge.new(duration, input_axis)
	player.dodge_cooldown = cooldown


func step(player: Node, delta: float) -> void:
	var d: Dodge = player.dodge
	if d.is_accelerating():
		player.velocity += d.axis * acceleration * delta
	else:
		player.velocity *= clampf(1.0 - delta / 0.15, 0.0, 1.0)
	player.velocity = player.velocity.limit_length(max_speed)
	player.dodge = d.decay(delta)
