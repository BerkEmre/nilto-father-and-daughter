class_name TimedGate
extends Node2D

signal opened()
signal closed()

@export var starts_open: bool = false
@export var open_duration: float = 4.5
@export var closed_duration: float = 0.0
@export var start_delay: float = 0.0
@export var open_height: float = 116.0
@export var move_speed: float = 240.0

var is_open: bool = false
var _time_left: float = 0.0
var _delay_left: float = 0.0

@onready var gate_body: StaticBody2D = $GateBody
@onready var collision_shape: CollisionShape2D = $GateBody/CollisionShape2D
@onready var timer_bar: ProgressBar = get_node_or_null("TimerBar")


func _ready() -> void:
	is_open = starts_open
	_delay_left = maxf(start_delay, 0.0)
	if is_open:
		_time_left = open_duration
	elif closed_duration > 0.0:
		_time_left = closed_duration

	if gate_body:
		gate_body.position.y = -open_height if is_open else 0.0
	if collision_shape:
		collision_shape.disabled = is_open
	if timer_bar:
		timer_bar.visible = is_open


func _physics_process(delta: float) -> void:
	if _delay_left > 0.0:
		_delay_left -= delta
	elif is_open:
		_time_left -= delta
		if timer_bar:
			timer_bar.visible = true
			timer_bar.value = clampf((_time_left / maxf(open_duration, 0.1)) * 100.0, 0.0, 100.0)
		if _time_left <= 0.0:
			close()
	elif closed_duration > 0.0:
		_time_left -= delta
		if _time_left <= 0.0:
			trigger_open()

	if gate_body:
		var target_y: float = -open_height if is_open else 0.0
		if not is_equal_approx(gate_body.position.y, target_y):
			gate_body.position.y = move_toward(gate_body.position.y, target_y, move_speed * delta)


func trigger_open() -> void:
	_time_left = open_duration
	if not is_open:
		is_open = true
		if collision_shape:
			collision_shape.set_deferred("disabled", true)
		opened.emit()


func close() -> void:
	if not is_open:
		return
	is_open = false
	_time_left = closed_duration if closed_duration > 0.0 else 0.0
	if timer_bar:
		timer_bar.visible = false
	if collision_shape:
		collision_shape.set_deferred("disabled", false)
	closed.emit()
