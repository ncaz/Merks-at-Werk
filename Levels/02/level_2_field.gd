extends BaseField

const LAUNCHED_GROUP := &"launched_turret"
const LAUNCH_OFFSET := 160.0
const LAUNCH_RANGE := 900.0
const DESPAWN_RANGE := 1500.0

@export_category("Turrets")
@export var turret_scene: PackedScene = preload("res://AirTurret/air_turret.tscn")
@export var turret_interval: float = 8.0
@export var max_turrets: int = 3

@export_category("Alert")
@export var alert_step: float = 0.4
@export var min_missile_interval: float = 1.0

@export_category("Pickups")
@export var pickup_scene: PackedScene = preload("res://Powerups/powerup.tscn")
@export_range(0.0, 1.0) var pickup_chance: float = 0.5


func _ready() -> void:
	super()
	for station in stations.get_children():
		station.destroyed.connect(_on_station_destroyed.bind(station))
	if turret_scene and turret_interval > 0:
		var turret_timer := Timer.new()
		turret_timer.wait_time = turret_interval
		turret_timer.autostart = true
		turret_timer.timeout.connect(_launch_turret)
		add_child(turret_timer)


func _on_field_timer_timeout() -> void:
	while spawn_timer.wait_time > min_missile_interval:
		spawn_timer.wait_time = maxf(min_missile_interval, spawn_timer.wait_time - 1.0)
		await get_tree().create_timer(5.0).timeout


func _launch_turret() -> void:
	var active := 0
	for turret in get_tree().get_nodes_in_group(LAUNCHED_GROUP):
		if Globals.get_distance_to_player(turret) > DESPAWN_RANGE:
			turret.queue_free()
		else:
			active += 1
	if active >= max_turrets:
		return

	var station := _nearest_living_station()
	if station == null or Globals.get_distance_to_player(station) > LAUNCH_RANGE:
		return

	var turret: Node2D = turret_scene.instantiate()
	turret.position = station.position + Vector2.RIGHT.rotated(randf() * TAU) * LAUNCH_OFFSET
	turret.add_to_group(LAUNCHED_GROUP)
	$Enemies.add_child(turret)


func _nearest_living_station() -> Node2D:
	var nearest: Node2D = null
	var nearest_distance := INF
	for station in stations.get_children():
		if station.is_destroyed:
			continue
		var distance: float = Globals.get_distance_to_player(station)
		if distance < nearest_distance:
			nearest = station
			nearest_distance = distance
	return nearest


func _on_station_destroyed(station: Node2D) -> void:
	spawn_timer.wait_time = maxf(min_missile_interval, spawn_timer.wait_time - alert_step)
	if pickup_scene and randf() < pickup_chance:
		var pickup: Node2D = pickup_scene.instantiate()
		pickup.position = station.position
		$Powerups.add_child.call_deferred(pickup)
