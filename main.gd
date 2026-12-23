extends Node2D
var pipe = preload("res://pipe.tscn")
var character = preload("res://player.tscn")

var obstacles = []
var population = []
var timer = 0.0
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
	for i in range(50):
		var weight = _weights()
		var player = character.instantiate()
		player.position.y = randf_range(100,500)
		add_child(player)
		player.weights = weight
		population.append(player)

func _screen_exited(node):
	node.queue_free()
	obstacles.erase(node)
	print(obstacles.size())

func _physics_process(delta: float) -> void:
	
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

func _weights():
	return{
		"w_h":[
			[randf_range(-1,1),randf_range(-1,1),randf_range(-1,1)],
			[randf_range(-1,1),randf_range(-1,1),randf_range(-1,1)],
			[randf_range(-1,1),randf_range(-1,1),randf_range(-1,1)],
			[randf_range(-1,1),randf_range(-1,1),randf_range(-1,1)]
		],
		"b_h":[randf_range(-1,1),randf_range(-1,1),randf_range(-1,1),randf_range(-1,1)],
		"w_o":[randf_range(-1,1),randf_range(-1,1),randf_range(-1,1),randf_range(-1,1)],
		"b_o":randf_range(-1,1)
	}
func _forward(dic,input):
	var phase1 = []
	for i in range(4):
		var w1 = dic["w_h"][i][0] * input[0]
		var w2 = dic["w_h"][i][1] * input[1]
		var w3 = dic["w_h"][i][2] * input[2]
		phase1.append(tanh(w1+w2+w3+dic["b_h"][i]))
	var w1 = dic["w_o"][0] * phase1[0]
	var w2 = dic["w_o"][1] * phase1[1]
	var w3 = dic["w_o"][2] * phase1[2]
	var w4 = dic["w_o"][3] * phase1[3]
	return tanh(w1+w2+w4+w3+dic["b_o"])
func _mutation(dic):
	var child = _duplicates(dic)
	for i in range(4):
		for z in range(3):
			if randf() < 0.25:
				child["w_h"][i][z] += randf_range(-0.3,0.3)
		if randf() <0.25:
			child["b_h"][i] += randf_range(-0.3,0.3)
		if randf() < 0.25:
			child["w_o"][i] += randf_range(-0.3,0.3)
	if randf() < 0.25:
		child["b_o"] += randf_range(-0.3,0.3)
	return child
func _duplicates(dic):
	return {
		"w_h":dic["w_h"].duplicate(true),
		"b_h":dic["b_h"].duplicate(),
		"w_o":dic["w_o"].duplicate(),
		"b_o":dic["b_o"]
	}
func _crossover(a,b):
	var child = _weights()
	for i in range(4):
		for z in range(3):
			if randf() < 0.5:
				child["w_h"][i][z] = a["w_h"][i][z]
			else:
				child["w_h"][i][z] = b["w_h"][i][z]
		if randf() < 0.5:
			child["b_h"][i] = a["b_h"][i]
		else:
			child["b_h"][i] = b["b_h"][i]
		if randf() < 0.5:
			child["w_o"][i] = a["w_o"][i]
		else:
			child["w_o"][i] = b["w_o"][i]
	if randf() < 0.5:
		child["b_o"] = a["b_o"]
	else:
		child["b_o"] = b["b_o"]
	return child
func sort(a,b):
	return a.fitness > b.fitness
func _spawn():
	for i in population:
		i.queue_free()
	population.queue_free()
func _end_generation():
	population.sort_custom(sort)
	var next_gen = []
	for i in range(5):
		next_gen.append(_duplicates(population[i]))
	for i in range(45):
		var parentA = population[randi_range(0,9)]
		var parentB = population[randi_range(0,9)]
		var child = _crossover(parentA,parentB)
		next_gen.append(_mutation(child))
	return next_gen
