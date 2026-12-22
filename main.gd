extends Node2D
var pipe = preload("res://pipe.tscn")
@onready var player = $"player"
var obstacles = []
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var x = randf_range(1150/2.0,1150 - 100)
	var y = randf_range(344.5 * 0.6,344.5 *1.4)
	var instance = pipe.instantiate()
	instance.position.x = x
	instance.position.y = y
	var reversedPipe = pipe.instantiate()
	reversedPipe.scale.x = -1
	reversedPipe.position.x = x
	reversedPipe.position.y =float( y - 100)
	add_child(instance)
	add_child(reversedPipe)
	obstacles.append([instance,reversedPipe])


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	#if(1150-obstacles[obstacles.size() - 1].position.x > 400):
	#	var instance = pipe.instantiate()
	#	instance.position.x = randf_range(1150.0,1150 + 100)
	#	instance.position.y = 689/2.0
	#	add_child(instance)
	#	obstacles.append(instance)
	obstacles[0][0].position.x -= 3.33
	
	obstacles[0][1].position.x -=3.33
	player.velocity += player.get_gravity() * delta
	if Input.is_action_just_pressed("ui_accept"):
		player.velocity.y = -600
	player.move_and_slide()
