extends Node2D

var enemy_positions = []
var station_positions = []

const RADAR_RANGE = 750000
const RADAR_SCALE = 500.0

const ENEMY_GRAPHIC = preload("res://enemy_radar.png")
const STATION_GRAPHIC = preload("res://station_radar.png")
const PLAYER_GRAPHIC = preload("res://player_radar.png")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	update_positions()
	update_graphics()

func update_positions():
	enemy_positions = []
	station_positions = []
	
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.global_position.distance_squared_to(Globals.player_position) < RADAR_RANGE:
			enemy_positions.append(enemy.global_position)
	for station in get_tree().get_nodes_in_group("station"):
		if station.global_position.distance_squared_to(Globals.player_position) < RADAR_RANGE:
			station_positions.append(station.global_position)
	
func update_graphics():
	for child in $Icons.get_children():
		child.queue_free()
				
	var blip = Sprite2D.new()
	blip.texture = PLAYER_GRAPHIC
	blip.scale = Vector2(0.3, 0.3) * 3.25
	$Icons.add_child(blip)
	
	for pos in enemy_positions:
		var bloop = Sprite2D.new()
		bloop.texture = ENEMY_GRAPHIC
		pos = pos - Globals.player_position
		bloop.global_position += Vector2(pos.x * (RADAR_SCALE / Globals.map_size.x), pos.y * (RADAR_SCALE / Globals.map_size.y))
		bloop.scale = Vector2(0.2, 0.2) * 3
		$Icons.add_child(bloop)
		
	for pos in station_positions:
		var bloop = Sprite2D.new()
		bloop.texture = STATION_GRAPHIC
		pos = pos - Globals.player_position
		bloop.global_position += Vector2(pos.x * (RADAR_SCALE / Globals.map_size.x), pos.y * (RADAR_SCALE / Globals.map_size.y))
		bloop.scale = Vector2(0.2, 0.2) * 3
		$Icons.add_child(bloop)
		
