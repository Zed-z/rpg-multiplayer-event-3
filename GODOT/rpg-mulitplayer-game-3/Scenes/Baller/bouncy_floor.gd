extends RigidBody3D

@onready var sfx_button_press: AudioStreamPlayer = $SFX_Button_Press

func _on_body_entered(_body: Node) -> void:
	# coś nie działa?
	sfx_button_press.play()
	$Trampoline/AnimationPlayer.play("CubeAction")
