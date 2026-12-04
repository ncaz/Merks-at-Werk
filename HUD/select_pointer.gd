extends Control

@export var hover_pointer: TextureRect
@export var buttons: Array[Button] = []

@export var pointer_offset: Vector2 = Vector2(-40, 0)
@export var tween_duration: float = 0.15
@export var pause_menu : Control

var current_tween: Tween
@export var start_button: Button
@export var resume_button: Button
@export var options_button: Button
@export var back_button: Button
@export var quit_button: Button
@export var crt_button: BaseButton

@export_category("Audio")
@export var  bgm: AudioStream
@export var  load_music: bool = true #Set for menus that share music tracks with others

func _ready() -> void:
	if hover_pointer:
		hover_pointer.visible = false
		hover_pointer.modulate.a = 0.0

	for button in buttons:
		button.mouse_entered.connect(_on_button_hover.bind(button))
		button.mouse_exited.connect(_on_button_unhover)

	if start_button: start_button.pressed.connect(_on_start_button_pressed)
	if resume_button: resume_button.pressed.connect(on_resume_button_pressed)
	if options_button: options_button.pressed.connect(_on_options_pressed)
	if back_button: back_button.pressed.connect(on_back_pressed)
	if quit_button: quit_button.pressed.connect(_on_quit_button_pressed)
	if crt_button:
		crt_button.set_pressed_no_signal(CrtSettings.enabled)
		crt_button.toggled.connect(_on_crt_toggled)

	#if !Dialogic.is_node_ready():
		#await Dialogic.ready
	#Dialogic.start("test_timeline")
	if load_music:
		AudioManager.play(bgm)

func _on_button_hover(button: Control) -> void:
	hover_pointer.visible = true
	

	var target_pos = button.global_position + Vector2(0, button.size.y / 2.0) + pointer_offset
	hover_pointer.global_position = target_pos

	if current_tween:
		current_tween.kill()
	current_tween = create_tween()
	current_tween.tween_property(hover_pointer, "modulate:a", 1.0, tween_duration)

func _on_button_unhover() -> void:
	if current_tween:
		current_tween.kill()
	current_tween = create_tween()
	current_tween.tween_property(hover_pointer, "modulate:a", 0.0, tween_duration)
	current_tween.tween_callback(func(): hover_pointer.visible = false)

func _on_start_button_pressed() -> void:
	StackManager.close_top()
	get_tree().change_scene_to_file("res://Main/main.tscn")

func on_resume_button_pressed() -> void: 
	StackManager.close_top()

func _on_quit_button_pressed() -> void:
	CrtSettings.reset_crt()
	get_tree().paused = false
	get_tree().quit()
func _on_crt_toggled(pressed: bool) -> void:
	CrtSettings.set_crt_enabled(pressed)
func _on_options_pressed() -> void:
	StackManager.open_options()

func on_back_pressed() -> void:
	StackManager.close_top()
	
