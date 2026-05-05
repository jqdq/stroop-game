extends CanvasLayer


func _update_count(count):
	$Label.text = 'Lives: %s' % count

# Called when tdhe node enters the scene tree for the first time.
func _ready() -> void:
	_update_count(GameState.lifes)
	GameState.lifes_changed.connect(_update_count)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
