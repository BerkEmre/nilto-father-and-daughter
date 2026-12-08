class_name FragileFloor
extends StaticBody2D

signal broken()
signal restored()

@export var break_delay: float = 0.25

var is_broken: bool = false
var _cracking: bool = false

@onready var floor_shape: CollisionShape2D = $CollisionShape2D
@onready var detect_area: Area2D = $WeightDetect
@onready var visual: Polygon2D = $Visual


func _ready() -> void:
	if detect_area:
		detect_area.body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if is_broken or _cracking:
		return
	if body is PlayerFather or body is PushableBlock:
		_cracking = true
		if visual:
			visual.color = Color(0.85, 0.55, 0.48, 0.9)
		await get_tree().create_timer(break_delay).timeout
		if is_instance_valid(self) and _cracking:
			set_broken(true)


func set_broken(value: bool) -> void:
	is_broken = value
	_cracking = false
	if floor_shape:
		floor_shape.set_deferred("disabled", is_broken)
	if visual:
		visual.visible = not is_broken
		visual.color = Color(0.66, 0.78, 0.88, 0.85)
	if is_broken:
		broken.emit()
	else:
		restored.emit()
