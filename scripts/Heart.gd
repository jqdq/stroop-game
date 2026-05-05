extends Area2D

var enabled = true

func _on_body_enter(body: Node2D) :
	if enabled:
		GameState.gain_life()
		enabled = false
		self.hide()
		$RespawnTimer.start( )

func _reenable():
	enabled = true
	self.show()
  
func _ready() -> void:
	body_entered.connect(_on_body_enter)
	$RespawnTimer.timeout.connect(_reenable)

func _process(delta: float) -> void:
	pass
