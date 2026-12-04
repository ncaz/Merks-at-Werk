class_name FlashbangMove
extends PowerupMove

@export var radius: float = 500.0


func activate(player: Node) -> void:
	print("flashbang activate")
	player.screen_flash.emit()
	for enemy in player.get_tree().get_nodes_in_group("enemies"):
		if Globals.wrapped_displacement(enemy.global_position, player.global_position).length() < radius:
			if enemy.has_method("spin_out"):
				enemy.spin_out()
