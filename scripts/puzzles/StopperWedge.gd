class_name StopperWedge
extends Node2D

signal toggled(is_raised: bool)

@export var starts_raised: bool = false

var is_raised: bool = false

@onready var wedge_body: StaticBody2D = $WedgeBody
@onready var wedge_shape: CollisionShape2D = $WedgeBody/CollisionShape2D
@onready var wedge_visual: Polygon2D = $WedgeBody/WedgeVisual


func _ready() -> void:
	set_raised(starts_raised)


func toggle_raised() -> void:
	set_raised(not is_raised)


func set_raised(value: bool) -> void:
	is_raised = value
	if wedge_shape:
		wedge_shape.set_deferred("disabled", not is_raised)
	if wedge_visual:
		wedge_visual.position.y = 0.0 if is_raised else 14.0
		wedge_visual.color = Color(0.82, 0.88, 0.96, 1.0) if is_raised else Color(0.45, 0.5, 0.58, 0.65)
	toggled.emit(is_raised)
