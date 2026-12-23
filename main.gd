extends Node2D
var pipe = preload("res://pipe.tscn")
var character = preload("res://player.tscn")
var generation = 1
var obstacles = []
var weights = { "w_h": [[-0.45707653069437, 0.35969650379221, -0.68018763697417], [-1.07385910711039, -1.21810580082798, -0.18584734449995], [1.23838948106755, -0.97306987472593, -0.32374970132012], [-0.65674031425762, 0.84429604192896, -0.1372302014198]], "b_h": [-0.61086526951586, 0.75408541344678, -0.21733899444682, 0.01572012628396], "w_o": [-0.53919550612236, 0.3224870693551, 0.13988794324029, -0.82323137807715], "b_o": 0.8852548939435 }

var production = true
var population = []
var timer = 0.0
# Called when the node enters the scene tree for the first time.
func _process_loop(delta):
	if generation < 200:
		var any_alive = false
	
		for i in range(50):
			if !population[i].alive or timer > 4:
				continue
			any_alive = true
			var target_obstacle = null
			var closest_distance = INF

			for obstacle in obstacles:
				if !is_instance_valid(obstacle):
					continue

				var distance = obstacle.position.x - population[i].position.x

				if distance >= 0 and distance < closest_distance:
					closest_distance = distance
					target_obstacle = obstacle

			if target_obstacle == null:
				continue

			var relative_x = target_obstacle.position.x - population[i].position.x
			var relative_y = target_obstacle.position.y - population[i].position.y
			var velocity = population[i].velocity.y

			var output = _forward(population[i].weights, [
				relative_x / 1150.0,
				relative_y / 648.0,
				velocity / 600.0
			])
			population[i].fitness += delta
			if output > 0.0:
				population[i].velocity.y = -400
		if any_alive == false:
			var next_gen = _end_generation()
			_spawn(next_gen)
			generation+=1
			print(generation)
			population.sort_custom(sort)
			print(population[0].weights)
	else:
		
		print(population[0].weights)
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
	var player = character.instantiate()
	player.position.y = randf_range(100,500)
	add_child(player)
	population.append(player)
func _screen_exited(node):
	node.queue_free()
	obstacles.erase(node)

func _ready_dev():
	for i in range(50):
		var weight = _weights()
		var player = character.instantiate()
		player.position.y = randf_range(100,500)
		add_child(player)
		player.weights = weight
		population.append(player)

func _physics_process(delta: float) -> void:
	var target_obstacle = null
	var closest_distance = INF
	for obstacle in obstacles:
		if !is_instance_valid(obstacle):
			continue

		var distance = obstacle.position.x - population[0].position.x

		if distance >= 0 and distance < closest_distance:
			closest_distance = distance
			target_obstacle = obstacle
		if( target_obstacle != null):
			var relative_x = target_obstacle.position.x - population[0].position.x
			var relative_y = target_obstacle.position.y - population[0].position.y
			var velocity = population[0].velocity.y

			var output = _forward(population[0].weights, [
				relative_x / 1150.0,
				relative_y / 648.0,
				velocity / 600.0
			])
			if output > 0.0:
				population[0].velocity.y = -400
	
	if obstacles.is_empty() or (1150 - obstacles[obstacles.size() - 1].position.x > 700):
		var instance = pipe.instantiate()
		var x = 1200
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
func _spawn(next_gen):
	for i in population:
		i.queue_free()
	population.clear()
	for i in range(50):
		
		var weight = next_gen[i]
		var player = character.instantiate()
		player.position.y = randf_range(100,500)
		add_child(player)
		player.weights = weight
		population.append(player)
	
func _end_generation():
	timer = 0.0
	population.sort_custom(sort)
	var next_gen = []
	for i in range(1):
		next_gen.append(_duplicates(population[i].weights))
	for i in range(49):
		var parentA = population[randi_range(0,3)].weights
		var parentB = population[randi_range(0,3)].weights
		var child = _crossover(parentA,parentB)
		next_gen.append(_mutation(child))
	return next_gen
