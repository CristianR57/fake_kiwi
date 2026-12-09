extends Player

func _ready() -> void:
	camera_arm = %DetachedTorsoCameraArm
	camera = %DetachedTorsoCamera
	super()
