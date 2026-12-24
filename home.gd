extends Control

var main = preload("res://main.tscn")
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_pressed() -> void:
		var tree = main.instantiate()
		tree.player = "user"
		get_tree().change_scene_to_node(tree)


func _on_button_2_pressed() -> void:
		var tree = main.instantiate()
		tree.player = "bot"
		get_tree().change_scene_to_node(tree)
