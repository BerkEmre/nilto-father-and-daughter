class_name IceBridge
extends StaticBody2D

@export var freeze_duration: float = 6.0

var is_frozen: bool = false
var _time_left: float = 0.0

@onready var bridge_shape: CollisionShape2D = $CollisionShape2D
@onready var bridge_visual: Polygon2D = $Visual
@onready var timer_bar: ProgressBar = get_node_or_null("TimerBar")


func _ready() -> void:
	_apply_state(false)


func _process(delta: float) -> void:
	if not is_frozen:
		return
	_time_left -= delta
	if timer_bar:
		timer_bar.value = clampf((_time_left / maxf(freeze_duration, 0.1)) * 100.0, 0.0, 100.0)
	if _time_left <= 0.0:
		_apply_state(false)


func freeze_temporarily() -> void:
	_time_left = freeze_duration
	_apply_state(true)


func _apply_state(frozen: bool) -> void:
	is_frozen = frozen
	if bridge_shape:
		bridge_shape.set_deferred("disabled", not is_frozen)
	if bridge_visual:
		bridge_visual.color = Color(0.76, 0.92, 1.0, 0.92) if is_frozen else Color(0.45, 0.62, 0.78, 0.22)
	if timer_bar:
		timer_bar.visible = is_frozen
