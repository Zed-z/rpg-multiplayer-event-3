extends Node3D

@export var player : CharacterBody3D
@export var projectile : PackedScene
@export var boxContainer : Node3D


var aggresiveMode = false
#animacje
#Idle
#Move
#Shoot
func play_anim(anim_name):
	if anim_name == "Shoot":
		anim_name ="Shoot_001"
	if anim_name == "Shoot_001":
		show_rifle(true)
	else:
		show_rifle(false)
	$AnimationPlayer.play(anim_name)
	
func show_rifle(vis : bool):
	$Rifle.visible = vis

# Called when the node enters the scene tree for the first time.
func _ready():
	play_anim("Idle")
	turnOnAggresiveMode(false)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	if(player != null):
		lookAt(player.global_position)
	
func lookAt(target : Vector3):
	var direction = target - global_position
	var offset = -130 if aggresiveMode else -90
	rotation.y = atan2(direction.x, direction.z) + deg_to_rad(offset)

func turnOnAggresiveMode(angry: bool):
	aggresiveMode = angry
	if aggresiveMode:
		$OmniLight3D.visible = true
		$OmniLight3D2.visible = true
		$Timer.start()
		$AggroTimer.start(15) # reset time to 15s after each hit
		return
	$OmniLight3D.visible = false
	$OmniLight3D2.visible = false
	$Timer.stop()

func _on_area_3d_body_entered(body):
	if body is Snowball:
		turnOnAggresiveMode(true)
		$HitSound.play()
		play_anim("Shoot")
		
func shoot():
	if boxContainer == null:
		return
	var p = projectile.instantiate()
	p.position = $Rifle/Marker3D.global_position
	#Rotacja pocisku
	var direction = player.position - p.position
	p.rotation.y = atan2(direction.x, direction.z) + deg_to_rad(180)
	#p.rotation = $Rifle/Marker3D.global_rotation
	boxContainer.add_child(p)
	$ShootSound.pitch_scale = randf_range(0.55,0.65)
	$ShootSound.play()

func _on_timer_timeout():
	shoot()


func _on_aggro_timer_timeout() -> void:
	turnOnAggresiveMode(false)
