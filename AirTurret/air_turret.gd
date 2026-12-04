extends CharacterBody2D

const SHOOT_RADIUS = 512

@export var speed: int = 300
@export var health: int = 5
@export var score: int = 200
var direction: Vector2 = Vector2(1, 0)

@export var bullet_scene: PackedScene
@export var explosion_scene: PackedScene = preload("res://TechArt/explosion_scene.tscn")

func _ready() -> void:
	if speed != 0:
		$DirectionTimer.start()

func _physics_process(delta: float) -> void:

	if speed != 0:
		velocity = direction * speed
		var collision = move_and_collide(velocity * delta)
		if collision:
			var collider = collision.get_collider()
			if collider.is_in_group("player"):
				collider.hit(0)
				explode()

func _on_direction_timer_timeout() -> void:
	direction.x = randi_range(-1, 1)
	direction.y = randi_range(-1, 1)

	if direction.x == 0 and direction.y == 0:
		direction = Vector2(1, 0)

func _on_shoot_timer_timeout() -> void:
	if bullet_scene == null:
		return

	var to_player: Vector2 = Globals.get_vector_to_player(self)
	if to_player.length() > SHOOT_RADIUS:
		return

	var bullet = bullet_scene.instantiate()

	bullet.global_position = global_position
	bullet.axis = to_player.normalized()
	bullet.rotation = bullet.axis.angle()

	get_tree().current_scene.add_child(bullet)

func explode():
	if explosion_scene:
		var explosion = explosion_scene.instantiate()
		explosion.global_position = global_position
		get_tree().current_scene.add_child(explosion)
	queue_free()

func hit(damage = 1):
	if health <= 0:
		return
	HitAnim.hit_flash($Sprite2D)
	health -= damage
	if health <= 0:
		Globals.score += score
		explode()

func get_sprite():
	return $Sprite2D
