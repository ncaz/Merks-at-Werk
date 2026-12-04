class_name UpgradeMove
extends PowerupMove

@export var max_level: int = 3
@export var cost_step: int = 50


func level() -> int:
	return Globals.upgrade_levels.get(id, 0)


func is_maxed() -> bool:
	return level() >= max_level


func current_cost() -> int:
	return cost + cost_step * level()


func apply(player: Node) -> void:
	if id == &"bullet_pattern" and player.has_method("upgrade_weapon"):
		player.upgrade_weapon()
