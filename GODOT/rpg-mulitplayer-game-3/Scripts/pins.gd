extends Node3D


var _fallen_pins: int = 0

func _ready() -> void:
	for child in get_children():
		if not is_instance_of(child, BowlingPin):
			continue
		(child as BowlingPin).fallen.connect(_on_pin_fall)

func _on_pin_fall():
	_fallen_pins += 1
	if _fallen_pins >= 10:
		print("STRIKE!")
		$GPUParticles3D.emitting = true
		$PartyTimer.start()


func _on_party_timer_timeout() -> void:
	$GPUParticles3D.emitting = false
