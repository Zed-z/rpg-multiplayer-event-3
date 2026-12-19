extends CharacterBody3D

#Obecnie te projectile to sobie są nie było czasu :(

@export var speed = 3000
@export var knockback: float = 3.0
@export var strength: float = 0.1

# Called when the node enters the scene tree for the first time.
func _ready():
	$Timer.start()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	velocity = -global_transform.basis.z * speed * delta 
	move_and_slide()
	
func remove():
	queue_free()


func _on_timer_timeout():
	remove()


func _on_area_3d_body_entered(body: Node3D):
	if (is_instance_of(body, CharacterBody3D)):
		(body as CharacterBody3D).velocity += velocity.normalized() * knockback
	if (is_instance_of(body, Player)):
		var pl = body as Player
		pl.snowOverlayStr = clampf(pl.snowOverlayStr + strength,0.0,1.0)
	remove()
