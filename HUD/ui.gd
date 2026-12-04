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
		$"NewsTicker".text += ticker_message.substr(ticker_increment, 1)
		ticker_increment += 1
	else:
		ticker_increment = 0
		$"NewsTicker".text = ""

	$ScoreText.text = "Score: " + str(Globals.score)
	$moneyText.text = "$ " + str(Globals.dollars)
	$TimerText.text = "Time: " + str(int(Globals.field_time_left))
	$LevelText.text = "Level " + str(Globals.current_level)
	
	$LevelText.global_position.x = 512 - $LevelText.get_rect().size.x

func resume_game():
	StackManager.close_top()


func screen_flash():
	if $"ScreenFlash/AnimationPlayer".is_playing():
		$"ScreenFlash/AnimationPlayer".stop()
	$"ScreenFlash/AnimationPlayer".play("Screen Flash")


func flash_warning():
	if !$"WarningSymbol/AnimationPlayer".is_playing():
		$"WarningSymbol/HBoxContainer/TextureRect2".texture = warning_texture
		$"WarningSymbol/HBoxContainer/Label".text = "WARNING"
		$"WarningSymbol/AnimationPlayer".play("Warning")
	else:
		await $"WarningSymbol/AnimationPlayer".animation_finished
		flash_warning()


func flash_time_warning():
	if !$"WarningSymbol/AnimationPlayer".is_playing():
		$"WarningSymbol/HBoxContainer/TextureRect2".texture = hurry_texture
		$"WarningSymbol/HBoxContainer/Label".text = "HURRY!"
		$"WarningSymbol/AnimationPlayer".play("Warning")
	else:
		await $"WarningSymbol/AnimationPlayer".animation_finished
		flash_time_warning()
