class_name PressurePlate
extends Area2D

signal pressed()
signal released()
signal state_changed(is_pressed: bool)
signal weight_changed(current_weight: float, required_weight: float)

@export var required_weight: float = 1.5
@export var stays_pressed: bool = false
@export var idle_color: Color = Color(0.32, 0.31, 0.37, 1.0)
@export var pressed_color: Color = Color(0.95, 0.78, 0.34, 1.0)

var is_pressed: bool = false
var current_weight: float = 0.0

@onready var plate_top: Node2D = get_node_or_null("PlateTop")
@onready var rune_inlay: Polygon2D = get_node_or_null("PlateTop/RuneInlay")
@onready var weight_label: Label = get_node_or_null("WeightLabel")


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_recalculate_weight()


func _on_body_entered(_body: Node2D) -> void:
	_recalculate_weight()


func _on_body_exited(_body: Node2D) -> void:
	call_deferred("_recalculate_weight")


func _recalculate_weight() -> void:
	var total: float = 0.0
	for body in get_overlapping_bodies():
		if body.has_method("get_weight"):
			total += float(body.get_weight())

	current_weight = total
	weight_changed.emit(current_weight, required_weight)

	var should_press: bool = current_weight >= required_weight or (stays_pressed and is_pressed)
	if should_press != is_pressed:
		is_pressed = should_press
		if is_pressed:
			pressed.emit()
		else:
			released.emit()
		state_changed.emit(is_pressed)

	_update_visual()


func _update_visual() -> void:
	if plate_top:
		plate_top.position.y = 4.0 if is_pressed else 0.0
	if rune_inlay:
		rune_inlay.color = pressed_color if is_pressed else idle_color
	if weight_label:
		weight_label.text = "%.1f / %.1f" % [current_weight, required_weight]
