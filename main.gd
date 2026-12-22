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
	reversedPipe.position.y =float( y - 250)
	add_child(instance)
	add_child(reversedPipe)
	instance.get_node("boundary").screen_exited.connect(_screen_exited.bind(instance))
	reversedPipe.get_node("boundary").screen_exited.connect(_screen_exited.bind(reversedPipe))
	obstacles.append(instance)
	obstacles.append(reversedPipe)

func _screen_exited(node):
	node.queue_free()
	obstacles.erase(node)
	
	print("Something removed")
	print(obstacles.size())
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if $player.position.y <= 0:
		$player.position.y = 0
	if $player.position.y > 689:
		get_tree().quit()
	if(1150-obstacles[obstacles.size() - 1].position.x > 700):
		var instance = pipe.instantiate()
		var x = randf_range(1200.0,1200 + 100)
		var y = randf_range(344.5 * 0.6,344.5 *1.4)
		instance.position.x = x
		instance.position.y = y
		var reversedPipe = pipe.instantiate()
		reversedPipe.rotation_degrees = 180.0
		reversedPipe.position.x = x + 77
		reversedPipe.position.y =float( y - 250)
		add_child(instance)
		add_child(reversedPipe)
		instance.get_node("boundary").screen_exited.connect(_screen_exited.bind(instance))
		reversedPipe.get_node("boundary").screen_exited.connect(_screen_exited.bind(reversedPipe))
		obstacles.append(instance)
		obstacles.append(reversedPipe)
	for i in obstacles:
		i.position.x -= 5
	player.velocity += player.get_gravity() * delta * 0.8
	if Input.is_action_just_pressed("ui_accept"):
		player.velocity.y = -500
	player.move_and_slide()
