extends CharacterBody2D
var weights = null
var fitness = 0.0
var alive = true



func _on_area_2d_body_entered(body: Node2D) -> void:
	alive = false
	
func _physics_process(delta: float) -> void:
	velocity += get_gravity() * delta
	if(position.y > 689):
		alive = false
	if position.y < 0:
		position.y = 0
	if position.x < -19:
		alive = false
		print("faaah")
	move_and_slide()
