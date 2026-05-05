extends CanvasLayer

const COLOR_NAMES = ["Czerwony", "Zielony", "Niebieski"]
const COLORS = [Color.RED, Color.GREEN, Color.BLUE]
const BUTTONS = [Key.KEY_R, Key.KEY_G, Key.KEY_B]

var rng = RandomNumberGenerator.new()

var required_button = -1

signal winStroop()
signal loseStroop()

func _findMismatchingColorIds():
	var color_id: int = -1
	var color_name_id: int = -1
	while color_id == color_name_id:
		color_id = rng.randi_range(0, 2)
		color_name_id = rng.randi_range(0, 2)
	return [color_id, color_name_id]

func _performStroop():
	%TimeToNext.stop()
	get_tree().paused = true
	var choice = self._findMismatchingColorIds()
	var color = COLORS[choice[0]]
	var color_name = COLOR_NAMES[choice[1]]

	%Text.label_settings.font_color = color
	%Text.text = color_name
	required_button = choice[1]
	
	self.show()
	%TimeLeft.start()

func _scheduleNext():
	var time = rng.randi_range(3,10)
	%TimeToNext.wait_time = time
	%TimeToNext.start()

func _endStroop():
	%TimeLeft.stop()
	self.hide()
	get_tree().paused = false
	_scheduleNext()
	
func _failStroop():
	emit_signal("loseStroop")
	_endStroop()

func _successStroop():
	emit_signal("winStroop")
	_endStroop()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	%TimeToNext.timeout.connect(_performStroop)
	%TimeLeft.timeout.connect(_failStroop)
	_endStroop()
	pass # Replace with function body.

func _input(event: InputEvent) -> void:
	if required_button != -1:
		if event is InputEventKey and event.is_pressed() and event.keycode in BUTTONS:
			if event.keycode == BUTTONS[required_button]:
				_successStroop()
			else:
				_failStroop()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
