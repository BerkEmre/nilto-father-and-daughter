class_name Seesaw
extends Node2D

@export var max_angle_deg: float = 15.0
@export var tilt_per_weight: float = 8.0
@export var tilt_speed: float = 28.0

var left_weight: float = 0.0
var right_weight: float = 0.0
var _target_angle: float = 0.0

@onready var beam: AnimatableBody2D = $Beam
@onready var left_sensor: Area2D = $Beam/LeftSensor
@onready var right_sensor: Area2D = $Beam/RightSensor
@onready var balance_label: Label = get_node_or_null("BalanceLabel")


func _ready() -> void:
	if left_sensor:
		left_sensor.body_entered.connect(_on_sensor_changed)
		left_sensor.body_exited.connect(_on_sensor_exited)
	if right_sensor:
		right_sensor.body_entered.connect(_on_sensor_changed)
		right_sensor.body_exited.connect(_on_sensor_exited)
	_recalculate_balance()


func _physics_process(delta: float) -> void:
	if not beam:
		return
	if not is_equal_approx(beam.rotation_degrees, _target_angle):
		beam.rotation_degrees = move_toward(beam.rotation_degrees, _target_angle, tilt_speed * delta)


func _on_sensor_changed(_body: Node2D) -> void:
	_recalculate_balance()


func _on_sensor_exited(_body: Node2D) -> void:
	call_deferred("_recalculate_balance")


func _recalculate_balance() -> void:
	left_weight = _sum_weight(left_sensor)
	right_weight = _sum_weight(right_sensor)
	var diff: float = right_weight - left_weight
	_target_angle = clampf(diff * tilt_per_weight, -max_angle_deg, max_angle_deg)
	if balance_label:
		balance_label.text = "%.1f  |  %.1f" % [left_weight, right_weight]


func _sum_weight(area: Area2D) -> float:
	if not area:
		return 0.0
	var total: float = 0.0
	for body in area.get_overlapping_bodies():
		if body.has_method("get_weight"):
			total += float(body.get_weight())
	return total
