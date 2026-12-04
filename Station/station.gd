extends Node2D

const MISSILE_RADIUS = 256
const BULLET_RADIUS = 512

@export var missile_scene: PackedScene = preload("res://Enemy/missile_enemy.tscn")
@export var bullet_scene: PackedScene = preload("res://Station/station_bullet.tscn")

@export_category("Scoring")
@export var score: int = 1250
@export var weak_shader: Shader = preload("res://Station/station.gdshader")
var _hit_tweens := {}
var is_destroyed = false

signal destroyed
func _get_weaks() -> Array[DestructiblePart]:
	var result: Array[DestructiblePart] = []
	for child in get_children():
		if child.is_in_group("weak"):
			result.append(child)
	return result
func _ready():
	$Core.destroyed.connect(destroy_station)
	_setup_part_visuals($Core, false)
	$Core.damaged.connect(_on_part_hit.bind($Core))

	for child in _get_weaks():
		child.destroyed.connect(_check_weaks_destroyed)
		_setup_part_visuals(child, true)
		child.damaged.connect(_on_part_hit.bind(child))

func _check_weaks_destroyed():
	print("checking weaks")
	if _get_weaks().all(
		func(weak):
			return weak.is_destroyed(),
	):
		destroy_station()
		
func destroy_station():
	if is_destroyed:
		return
	is_destroyed = true
	add_to_group("destroyed")
	print("station destroyed")
	if $Core.current_health == 0:
		Globals.score += 1500 - 100 * (4 - len(_get_weaks()))
	else:
		Globals.score += 600
	$Core.destroy_part()
	$Core.disable_part()
	for weak in _get_weaks():
		weak.destroy_part()
		weak.disable_part()
	destroyed.emit()
	
func _on_missle_spawn_timer_timeout() -> void:
	if is_destroyed:
		return
	if Globals.get_distance_to_player(self) > MISSILE_RADIUS:
		print("too far to shoot missile!")
		return
	print("shooting missle")
	if missile_scene == null:
		return
	var missile = missile_scene.instantiate()
	
	missile.global_position = $MissileSpawnPoint.global_position

	get_tree().current_scene.add_child(missile)

func _on_bullet_timer_timeout() -> void:
	
	#print("New station bullet: ", bullet_scene)
	if bullet_scene == null:
		return
		
	var lowest_dist = INF
	var closest_weak = null
	
	for weak in _get_weaks():
		if !weak.is_destroyed():
			
			var dist = weak.global_position.distance_to(Globals.player_position)
			if dist < lowest_dist:
				lowest_dist = dist
				closest_weak = weak
	
	if closest_weak:
		if Globals.get_distance_to_player(closest_weak) <= BULLET_RADIUS:
			var bullet = bullet_scene.instantiate()
			bullet.global_position = closest_weak.global_position
			bullet.axis = (Globals.player_position - bullet.global_position).normalized()
			bullet.look_at(Globals.player_position)

			get_tree().current_scene.add_child(bullet)
		else:
			print("weak too far from player")
		
func _setup_part_visuals(part: Node, is_weak: bool) -> void:
	var sprite := part.get_node_or_null("Sprite2D") as CanvasItem
	if sprite == null:
		return
	var mat := ShaderMaterial.new()
	mat.shader = weak_shader
	mat.set_shader_parameter("weak_strength", 1.0 if is_weak else 0.0)
	sprite.material = mat


func _on_part_hit(part: Node) -> void:
	if is_destroyed:
		return
	var sprite := part.get_node_or_null("Sprite2D") as Node2D
	if sprite == null:
		return
	var mat := sprite.material as ShaderMaterial

	if _hit_tweens.has(part) and _hit_tweens[part].is_valid():
		_hit_tweens[part].kill()

	var tween := create_tween().set_parallel(true)
	_hit_tweens[part] = tween

	mat.set_shader_parameter("flash_amount", 0.3)
	tween.tween_property(mat, "shader_parameter/flash_amount", 0.0, 0.01)

	sprite.scale = Vector2(1.00, 1.00)
	tween.tween_property(sprite, "scale", Vector2.ONE, 0.2)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var shake := create_tween()
	for i in 4:
		shake.tween_property(sprite, "position",
			Vector2(randf_range(-0.5, 0.5), randf_range(-0.5, 0.5)), 0.03)
	shake.tween_property(sprite, "position", Vector2.ZERO, 0.03)
