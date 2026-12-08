class_name LightCrystal
extends Area2D

signal crystal_lit()
signal crystal_dimmed()

@export var lantern_radius: float = 210.0
@export var stays_lit: bool = true
@export var target_barrier: NodePath

var is_lit: bool = false
var _father_ref: Node2D = null

@onready var crystal_poly: Polygon2D = get_node_or_null("CrystalPoly")
@onready var glow_light: PointLight2D = get_node_or_null("GlowLight")
@onready var status_label: Label = get_node_or_null("StatusLabel")


func _ready() -> void:
	if get_parent():
		_father_ref = get_parent().get_node_or_null("PlayerFather")
	_update_visuals()


func _physics_process(_delta: float) -> void:
	if _father_ref == null or not is_instance_valid(_father_ref):
		return

	var dist: float = _father_ref.global_position.distance_to(global_position)
	var father_lights_it: bool = dist <= lantern_radius

	if father_lights_it and not is_lit:
		set_lit_state(true)
	elif not father_lights_it and is_lit and not stays_lit:
		set_lit_state(false)


func set_lit_state(value: bool) -> void:
	if is_lit == value:
		return
	is_lit = value
	_update_visuals()

	if target_barrier != NodePath():
		var barrier := get_node_or_null(target_barrier) as ShadowBarrier
		if barrier:
			barrier.set_melted(is_lit)

	if is_lit:
		crystal_lit.emit()
	else:
		crystal_dimmed.emit()


func _update_visuals() -> void:
	if crystal_poly:
		crystal_poly.color = Color(1.0, 0.78, 0.36, 1.0) if is_lit else Color(0.28, 0.36, 0.54, 0.85)
	if glow_light:
		glow_light.energy = 1.45 if is_lit else 0.15
		glow_light.color = Color(1.0, 0.72, 0.32, 1.0) if is_lit else Color(0.4, 0.55, 0.8, 0.6)
	if status_label:
		status_label.text = L10n.pick("Aydınlandı", "Lit") if is_lit else L10n.pick("Odak Kristali", "Focus Crystal")
		status_label.modulate = Color(1.0, 0.82, 0.42, 0.95) if is_lit else Color(0.65, 0.72, 0.88, 0.75)
