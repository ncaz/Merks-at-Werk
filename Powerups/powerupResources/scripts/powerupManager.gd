extends Node

@export var all_moves: Array[PowerupMove] = []

var equipped: Array[PowerupMove] = []
var _cooldowns: Dictionary = {}


func _ready() -> void:
	add_to_group("powerup_manager")
	for move in all_moves:
		if move.id in Globals.owned_ids:
			equip(move)


func _player() -> Node:
	var p = get_tree().get_first_node_in_group("player")
	return p if p else get_parent()


func equip(move: PowerupMove) -> void:
	if move in equipped:
		return
	equipped.append(move)
	move.on_equip(_player())


func _process(delta: float) -> void:
	var player = _player()
	for move in equipped:
		_cooldowns[move.id] = maxf(0.0, _cooldowns.get(move.id, 0.0) - delta)
		if not player.controls_enabled or move.input_action == &"":
			continue
		if not InputMap.has_action(move.input_action):
			continue
		if Input.is_action_just_pressed(move.input_action) and _cooldowns[move.id] == 0.0:
			_cooldowns[move.id] = move.cooldown
			move.activate(player)
