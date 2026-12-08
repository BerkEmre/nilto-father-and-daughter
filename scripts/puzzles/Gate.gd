class_name Gate
extends Node2D

signal opened()
signal closed()
signal state_changed(is_open: bool)

@export var starts_open: bool = false
@export var open_height: float = 116.0
@export var move_speed: float = 240.0

var is_open: bool = false

@onready var gate_body: StaticBody2D = $GateBody
@onready var collision_shape: CollisionShape2D = $GateBody/CollisionShape2D
@onready var gate_rect: ColorRect = get_node_or_null("GateBody/GateRect")


func _ready() -> void:
	is_open = starts_open
	if gate_body:
		gate_body.position.y = -open_height if is_open else 0.0
	if collision_shape:
		collision_shape.disabled = is_open


func _physics_process(delta: float) -> void:
	if not gate_body:
		return
	var target_y: float = -open_height if is_open else 0.0
	if not is_equal_approx(gate_body.position.y, target_y):
		gate_body.position.y = move_toward(gate_body.position.y, target_y, move_speed * delta)


func open() -> void:
	set_open(true)


func close() -> void:
	set_open(false)


func set_open(value: bool) -> void:
	if is_open == value:
		return
	is_open = value
	if collision_shape:
		collision_shape.set_deferred("disabled", is_open)
	if is_open:
		opened.emit()
	else:
		closed.emit()
	state_changed.emit(is_open)


func is_gate_open() -> bool:
	return is_open
