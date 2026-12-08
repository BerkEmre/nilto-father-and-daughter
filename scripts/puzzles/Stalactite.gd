class_name Stalactite
extends Node2D

signal dropped()

@export var drop_distance: float = 176.0
@export var drop_speed: float = 380.0

var is_dropped: bool = false

@onready var body: StaticBody2D = $StalactiteBody


func _physics_process(delta: float) -> void:
	if not body:
		return
	var target_y: float = drop_distance if is_dropped else 0.0
	if not is_equal_approx(body.position.y, target_y):
		body.position.y = move_toward(body.position.y, target_y, drop_speed * delta)


func trigger_drop() -> void:
	if is_dropped:
		return
	is_dropped = true
	dropped.emit()
