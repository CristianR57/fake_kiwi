extends CanvasLayer


@onready var resume: Button = %Resume
@onready var retry: Button = %Retry
@onready var main_menu: Button = %MainMenu

@onready var label: Label = $PanelContainer/MarginContainer/VBoxContainer/Label

#SFX--------------------------------------------------
const CLICK = preload("uid://c7bwrufow68w3")
#-------------------------------------------------------
var game_over := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	hide()
	
	label.text = "PAUSE"#"Pause Menu"
	resume.pressed.connect(_on_resume)
	retry.pressed.connect(_on_retry)
	main_menu.pressed.connect(_on_main_menu)


func _input(event: InputEvent) -> void:
	if game_over:
		return
		
	if event.is_action_pressed("menu"):
		get_tree().paused = not get_tree().paused
		visible = get_tree().paused
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if get_tree().paused else Input.MOUSE_MODE_CAPTURED

# Activa el menú en modo derrota.
func show_death_menu() -> void:
	game_over = true
	label.text = "YOU LOST!"
	resume.hide()

	get_tree().paused = true
	show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
func _on_resume() -> void:
	if game_over:
		return
		
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	AudioManager.play_sfx(CLICK)
	hide()

func _on_retry() -> void:
	get_tree().paused = false
	AudioManager.play_sfx(CLICK)
	get_tree().reload_current_scene()

func _on_main_menu() -> void:
	get_tree().paused = false
	AudioManager.play_sfx(CLICK)
	LevelManager.go_to_main_menu()
