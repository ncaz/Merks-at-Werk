extends CanvasLayer

var max_scroll_size: int = 0
var news_scroll_speed: int = 200

@export var ticker_message: String
var ticker_increment: int = 0

var warning_texture: Texture2D = load("res://HUD/assets/warning.png")
var hurry_texture: Texture2D = load("res://HUD/assets/hurry.png")


func _process(_delta: float) -> void:
	# Handle News Ticker
	if ticker_increment < len(ticker_message):
		$"News Ticker2".text += ticker_message.substr(ticker_increment, 1)
		ticker_increment += 1
	else:
		ticker_increment = 0
		$"News Ticker2".text = ""

	$ScoreText.text = "Score: " + str(Globals.score)
	$moneyText.text = "$ " + str(Globals.dollars)
	$TimerText.text = "Time: " + str(int(Globals.field_time_left))


func resume_game():
	StackManager.close_top()


func screen_flash():
	if $"ScreenFlash/AnimationPlayer".is_playing():
		$"ScreenFlash/AnimationPlayer".stop()
	$"ScreenFlash/AnimationPlayer".play("Screen Flash")


func flash_warning():
	if !$"Warning Symbol/AnimationPlayer".is_playing():
		$"Warning Symbol/HBoxContainer/TextureRect2".texture = warning_texture
		$"Warning Symbol/HBoxContainer/Label".text = "WARNING"
		$"Warning Symbol/AnimationPlayer".play("Warning")
	else:
		await $"Warning Symbol/AnimationPlayer".animation_finished
		flash_warning()


func flash_time_warning():
	if !$"Warning Symbol/AnimationPlayer".is_playing():
		$"Warning Symbol/HBoxContainer/TextureRect2".texture = hurry_texture
		$"Warning Symbol/HBoxContainer/Label".text = "HURRY!"
		$"Warning Symbol/AnimationPlayer".play("Warning")
	else:
		await $"Warning Symbol/AnimationPlayer".animation_finished
		flash_time_warning()
