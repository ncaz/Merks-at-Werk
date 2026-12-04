extends Button

@export var hit_offset: Vector2 = Vector2.ZERO


func _has_point(point: Vector2) -> bool:
	return Rect2(Vector2.ZERO, size).has_point(point - hit_offset)
