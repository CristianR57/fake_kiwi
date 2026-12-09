extends Control

@onready var rich_text_label: RichTextLabel = $RichTextLabel
@onready var skip: Button = $Skip


#SFX--------------------------------------------------
const CLICK = preload("uid://c7bwrufow68w3")
#-------------------------------------------------------

var progress: float = 0


func _ready() -> void:
	skip.pressed.connect(_on_skip_pressed)
	set_process(false)
	await get_tree().create_timer(2).timeout
	set_process(true)


func _process(delta: float) -> void:
	var vscrollbar: VScrollBar = rich_text_label.get_v_scroll_bar()
	progress += delta * 60
	vscrollbar.value = progress
	
	if progress > vscrollbar.value + 10:
		LevelManager.go_to_main_menu()

func _on_skip_pressed() -> void:
	LevelManager.go_to_main_menu()
	AudioManager.play_sfx(CLICK)
