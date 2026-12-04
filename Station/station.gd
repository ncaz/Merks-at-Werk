extends Node2D

@export var missile_scene: PackedScene = preload("res://Enemy/missile_enemy.tscn")
@export var bullet_scene: PackedScene = preload("res://Station/station_bullet.tscn")

@export_category("Scoring")
@export var score: int = 1250

var is_destroyed = false

signal destroyed

func _get_weaks() -> Array[DestructiblePart]:
	
	return get_children().filter(
		func(child):
			return child.is_in_group("weak"),
	)


func _ready():
	$Core.destroyed.connect(destroy_station)

	for child in _get_weaks():
		child.destroyed.connect(_check_weaks_destroyed)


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
	if Globals.get_distance_to_player(self) > 512:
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
		if Globals.get_distance_to_player(closest_weak) <= 512:
			var bullet = bullet_scene.instantiate()
			bullet.global_position = closest_weak.global_position
			bullet.axis = (Globals.player_position - bullet.global_position).normalized()
			bullet.look_at(Globals.player_position)

			get_tree().current_scene.add_child(bullet)
		else:
			print("weak too far from player")
		
