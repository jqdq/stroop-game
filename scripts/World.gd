extends Node2D


# Called when the node enters the scene tree for the f idrst time.
func _ready() -> void:
	$Stroop.connect("loseStroop", GameState.lose_life)
	$Stroop.connect("winStroop", GameState.gain_life)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
