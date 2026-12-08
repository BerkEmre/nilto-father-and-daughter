class_name HiddenPlatform
extends StaticBody2D

signal state_changed(is_revealed: bool)

var is_revealed: bool = false
var time_left: float = 0.0
var _duration: float = 5.0

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var visual: Polygon2D = get_node_or_null("Visual")
@onready var timer_bar: ProgressBar = get_node_or_null("TimerBar")


func _ready() -> void:
	set_revealed(false, 0.0)


func _process(delta: float) -> void:
	if not is_revealed:
		return
	time_left = maxf(0.0, time_left - delta)
	if timer_bar:
		timer_bar.value = (time_left / maxf(_duration, 0.1)) * 100.0
	if visual and time_left < 1.0:
		var pulse: float = 0.55 + 0.45 * sin(time_left * 18.0)
		visual.color = Color(0.38, 0.88, 0.78, pulse)
	if time_left <= 0.0:
		set_revealed(false, 0.0)


func reveal(duration: float = 5.0) -> void:
	_duration = maxf(duration, 0.5)
	set_revealed(true, _duration)


func hide_platform() -> void:
	set_revealed(false, 0.0)


func set_revealed(value: bool, remaining: float = 0.0) -> void:
	is_revealed = value
	time_left = remaining if value else 0.0
	if collision_shape:
		collision_shape.set_deferred("disabled", not is_revealed)
	if visual:
		visual.color = Color(0.38, 0.88, 0.78, 0.92) if is_revealed else Color(0.28, 0.42, 0.56, 0.14)
	if timer_bar:
		timer_bar.visible = is_revealed
		timer_bar.value = (time_left / maxf(_duration, 0.1)) * 100.0 if is_revealed else 0.0
	state_changed.emit(is_revealed)
