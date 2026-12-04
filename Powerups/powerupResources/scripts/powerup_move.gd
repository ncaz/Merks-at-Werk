class_name PowerupMove
extends Resource

@export var id: StringName
@export var display_name: String
@export_multiline var description: String
@export var cost: int
@export var icon: Texture2D
@export_enum("moves", "powerup") var category: String = "moves"

@export_group("Activation")
@export var input_action: StringName
@export var cooldown: float = 0.0


func apply(player: Node) -> void:
	var manager = player.get_tree().get_first_node_in_group("powerup_manager")
	if manager == null:
		push_warning("PowerupMove.apply: no node in group 'powerup_manager'")
		return
	manager.equip(self)
func on_equip(_player: Node) -> void:
	pass


# Override in subclasses. Fires when input_action is pressed.
func activate(_player: Node) -> void:
	pass
