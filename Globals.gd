extends Node

var field_time_left = 0
var player_position = Vector2(0, 0)

var map_bounds: Rect2
var map_size: Vector2
var shop_visits: int = 0
var score: int = 0
var owned_ids: Array[StringName] = []
var upgrade_levels: Dictionary = {}
var dollars: int = 0

var current_level: int

func wrapped_displacement(from: Vector2, to: Vector2) -> Vector2:
	var displacement = to - from
	displacement.x = wrapf(
		displacement.x,
		-map_bounds.size.x / 2.0,
		map_bounds.size.x / 2.0
	)
	displacement.y = wrapf(
		displacement.y,
		-map_bounds.size.y / 2.0,
		map_bounds.size.y / 2.0
	)
	return displacement

func get_vector_to_player(source: Node):
	return wrapped_displacement(source.global_position, player_position)

func get_distance_to_player(source: Node):
	return get_vector_to_player(source).length()
	
const MOVE_SPEED_PER_LEVEL = 0.1
const BULLET_SPEED_PER_LEVEL = 0.15


func upgrade_level(id: StringName) -> int:
	return upgrade_levels.get(id, 0)


func move_speed_mult() -> float:
	return 1.0 + MOVE_SPEED_PER_LEVEL * upgrade_level(&"move_speed")


func bullet_speed_mult() -> float:
	return 1.0 + BULLET_SPEED_PER_LEVEL * upgrade_level(&"bullet_speed")
