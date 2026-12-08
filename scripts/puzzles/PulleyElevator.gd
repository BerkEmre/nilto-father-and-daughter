class_name PulleyElevator
extends Node2D

@export var max_travel: float = 120.0
@export var move_speed: float = 95.0

var _offset: float = 0.0

@onready var platform_a: AnimatableBody2D = $PlatformA
@onready var platform_b: AnimatableBody2D = $PlatformB
@onready var sensor_a: Area2D = $PlatformA/WeightSensorA
@onready var sensor_b: Area2D = $PlatformB/WeightSensorB
@onready var rope_line: Line2D = get_node_or_null("RopeLine")
@onready var weight_label: Label = get_node_or_null("WeightLabel")


func _physics_process(delta: float) -> void:
	var wa: float = _sum_weight(sensor_a)
	var wb: float = _sum_weight(sensor_b)

	var target_offset: float = 0.0
	if wa > wb + 0.1:
		target_offset = max_travel
	elif wb > wa + 0.1:
		target_offset = -max_travel

	_offset = move_toward(_offset, target_offset, move_speed * delta)
	platform_a.position.y = _offset
	platform_b.position.y = -_offset

	if rope_line:
		rope_line.points = PackedVector2Array([
			Vector2(platform_a.position.x, platform_a.position.y),
			Vector2(platform_a.position.x, -190.0),
			Vector2(platform_b.position.x, -190.0),
			Vector2(platform_b.position.x, platform_b.position.y),
		])

	if weight_label:
		weight_label.text = L10n.pick("Sol: %.1f  |  Sağ: %.1f", "Left: %.1f  |  Right: %.1f") % [wa, wb]


func _sum_weight(sensor: Area2D) -> float:
	if not sensor:
		return 0.0
	var total: float = 0.0
	for body in sensor.get_overlapping_bodies():
		if body.has_method("get_weight"):
			total += float(body.get_weight())
	return total
