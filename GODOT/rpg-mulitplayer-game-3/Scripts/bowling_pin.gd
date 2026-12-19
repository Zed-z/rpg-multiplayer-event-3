extends RigidBody3D
class_name BowlingPin

signal fallen

@export var up_dot_thresh: float = 0.5
@export var fall_settle_time: float = 0.5

var _has_fallen: bool = false
var _fallen_timer: float = 0.0

func _physics_process(delta: float) -> void:
	if _has_fallen:
		return
	
	if absf(global_basis.y.normalized().dot(Vector3.UP)) < up_dot_thresh:
		_fallen_timer += delta
		if _fallen_timer > fall_settle_time:
			_has_fallen = true
			fallen.emit()
	else:
		_fallen_timer = 0.0	
