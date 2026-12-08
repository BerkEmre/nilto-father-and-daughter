class_name ShadowBridge
extends StaticBody2D

signal state_changed(is_solid: bool)

@export var lantern_radius: float = 220.0
@export var block_casts_shadow: bool = true

var is_solid: bool = true
var _father_ref: Node2D = null

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var visual: Polygon2D = get_node_or_null("Visual")
@onready var status_label: Label = get_node_or_null("StatusLabel")


func _ready() -> void:
	if get_parent():
		_father_ref = get_parent().get_node_or_null("PlayerFather")
	set_solid(true)
	if status_label:
		status_label.text = L10n.pick("Gölge Köprü (Katı)", "Shadow Bridge (Solid)") if is_solid else L10n.pick("Işıkta Saydam", "Transparent in Light")


func _physics_process(_delta: float) -> void:
	var lit: bool = _is_lit_by_father()
	set_solid(not lit)


func _is_lit_by_father() -> bool:
	if _father_ref == null or not is_instance_valid(_father_ref):
		return false
	var lantern_pos: Vector2 = _father_ref.global_position + Vector2(0, -48.0)
	if lantern_pos.distance_to(global_position) > lantern_radius:
		return false

	if block_casts_shadow:
		var space := get_world_2d().direct_space_state
		var query := PhysicsRayQueryParameters2D.create(lantern_pos, global_position, 9)
		query.exclude = [get_rid()]
		var hit: Dictionary = space.intersect_ray(query)
		if not hit.is_empty():
			return false

	return true


func set_solid(value: bool) -> void:
	if is_solid == value and collision_shape and collision_shape.disabled == (not value):
		return
	is_solid = value
	if collision_shape:
		collision_shape.set_deferred("disabled", not is_solid)
	if visual:
		visual.color = Color(0.24, 0.22, 0.42, 0.94) if is_solid else Color(0.55, 0.58, 0.82, 0.20)
	if status_label:
		status_label.text = L10n.pick("Gölge Köprü (Katı)", "Shadow Bridge (Solid)") if is_solid else L10n.pick("Işıkta Saydam", "Transparent in Light")
		status_label.modulate = Color(0.68, 0.64, 0.96, 0.9) if is_solid else Color(0.95, 0.78, 0.42, 0.55)
	state_changed.emit(is_solid)
