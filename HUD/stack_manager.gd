extends CanvasLayer

var ui_stack: Array[Control] = []

const PAUSE_MENU = preload("res://HUD/pause_menu.tscn")
const SHOP_MENU = preload("res://HUD/shop.tscn")
const MAIN_MENU = preload("res://HUD/main_menu.tscn")
const OPTIONS_MENU = preload("res://HUD/options.tscn")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 100


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		var c := get_viewport().gui_get_hovered_control()
		if c:
			print(c.get_path())

	if event.is_action_pressed("Pause"):
		if ui_stack.is_empty():
			open_pause()
		else:
			var top: Control = ui_stack.back()
			if top.scene_file_path != MAIN_MENU.resource_path:
				close_top()
		get_viewport().set_input_as_handled()


func push_ui(scene: PackedScene) -> Control:
	var instance: Control = scene.instantiate() as Control
	if instance == null:
		push_error("Scene root must be a Control")
		return null

	if not ui_stack.is_empty():
		var current_top: Control = ui_stack.back()
		current_top.process_mode = Node.PROCESS_MODE_DISABLED
		current_top.hide()
	
	AudioManager.pause()
	get_tree().paused = true

	var blocker := ColorRect.new()
	blocker.name = "Blocker"
	blocker.color = Color(0, 0, 0, 0.4)
	blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(blocker)
	blocker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	add_child(instance)
	instance.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	instance.mouse_filter = Control.MOUSE_FILTER_STOP
	instance.set_meta("blocker", blocker)
	ui_stack.append(instance)
	return instance


func pop_ui() -> void:
	if ui_stack.is_empty():
		return

	var top_ui: Control = ui_stack.pop_back()
	var blocker = top_ui.get_meta("blocker", null)
	if blocker:
		blocker.queue_free()

	top_ui.process_mode = Node.PROCESS_MODE_DISABLED
	top_ui.hide()
	top_ui.queue_free()

	if not ui_stack.is_empty():
		var new_top: Control = ui_stack.back()
		new_top.process_mode = Node.PROCESS_MODE_INHERIT
		new_top.show()


func open_pause() -> void:
	push_ui(PAUSE_MENU)

func open_shop() -> void:
	push_ui(SHOP_MENU)

func open_main_menu() -> void:
	push_ui(MAIN_MENU)

func open_options() -> void:
	push_ui(OPTIONS_MENU)

func close_top() -> void:
	pop_ui()
	if ui_stack.is_empty():
		get_tree().paused = false
		AudioManager.resume()
