extends CharacterBody2D
var weights = { "w_h": [[-0.45707653069437, 0.35969650379221, -0.68018763697417], [-1.07385910711039, -1.21810580082798, -0.18584734449995], [1.23838948106755, -0.97306987472593, -0.32374970132012], [-0.65674031425762, 0.84429604192896, -0.1372302014198]], "b_h": [-0.61086526951586, 0.75408541344678, -0.21733899444682, 0.01572012628396], "w_o": [-0.53919550612236, 0.3224870693551, 0.13988794324029, -0.82323137807715], "b_o": 0.8852548939435 }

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
	if position.x < 0:
		alive = false
	move_and_slide()
