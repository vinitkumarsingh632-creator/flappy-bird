extends Control

var main = preload("res://main.tscn")
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_pressed() -> void:
	if($main):
		$main.restart()
		$main.player = "user"
		$main.z_index = 10
		$Button.disabled = true
	else:
		var tree = main.instantiate()
		tree.player = "user"
		tree.z_index = 10
		$Button.disabled = true
		add_child(tree)


func _on_button_2_pressed() -> void:
	var tree = main.instantiate()
	tree.player = "bot"
	tree.z_index = 10
	$Button.disabled = true
	add_child(tree)
