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
	reversedPipe.rotation_degrees = 180.0
	reversedPipe.position.x = x + 77
	reversedPipe.position.y =float( y - 300)
	add_child(instance)
	add_child(reversedPipe)
	instance.get_node("boundary").screen_exited.connect(_screen_exited.bind(instance))
	reversedPipe.get_node("boundary").screen_exited.connect(_screen_exited.bind(reversedPipe))
	obstacles.append([instance,reversedPipe])

func _screen_exited(node):
	obstacles.erase(node)
	node.queue_free()
	print("Something removed")
	print(obstacles.size())
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if(1150-obstacles[obstacles.size() - 1][0].position.x > 700):
		var instance = pipe.instantiate()
		var x = randf_range(1200.0,1200 + 100)
		var y = randf_range(344.5 * 0.6,344.5 *1.4)
		instance.position.x = x
		instance.position.y = y
		var reversedPipe = pipe.instantiate()
		reversedPipe.rotation_degrees = 180.0
		reversedPipe.position.x = x + 77
		reversedPipe.position.y =float( y - 200)
		add_child(instance)
		add_child(reversedPipe)
		instance.get_node("boundary").screen_exited.connect(_screen_exited.bind(instance))
		reversedPipe.get_node("boundary").screen_exited.connect(_screen_exited.bind(reversedPipe))
		obstacles.append([instance,reversedPipe])
	for i in obstacles:
		i[0].position.x -= 3.33
		i[1].position.x -= 3.33
	player.velocity += player.get_gravity() * delta
	if Input.is_action_just_pressed("ui_accept"):
		player.velocity.y = -600
	player.move_and_slide()
