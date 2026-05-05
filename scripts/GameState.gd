extends Node2D

var lifes = 3

signal lifes_changed(life_count: int)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func lose_life():
	lifes -= 1
	if lifes <= 0:
		get_tree().change_scene_to_file("res://GameOver.tscn")
	else:
		emit_signal("lifes_changed", lifes)

func gain_life():
	lifes = min(lifes+1, 3)
	emit_signal("lifes_changed", lifes)
