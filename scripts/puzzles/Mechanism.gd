class_name Mechanism
extends Area2D

signal activation_started(by_character: Node2D)
signal activation_progress_changed(progress: float)
signal activated()
signal reset_to_idle()

@export var activation_duration: float = 1.2
@export var idle_color: Color = Color(0.35, 0.42, 0.52, 1.0)
@export var active_color: Color = Color(0.95, 0.78, 0.32, 1.0)

var is_activated: bool = false
var is_activating: bool = false
var progress: float = 0.0

@onready var lever_knob: Polygon2D = get_node_or_null("LeverPivot/LeverKnob")
@onready var core_crystal: Polygon2D = get_node_or_null("CoreCrystal")
@onready var lever_pivot: Node2D = get_node_or_null("LeverPivot")
@onready var progress_bar: ProgressBar = get_node_or_null("ProgressBar")
@onready var status_label: Label = get_node_or_null("StatusLabel")


func _ready() -> void:
	_update_visuals()


func _process(delta: float) -> void:
	if not is_activating or is_activated:
		return
	progress = minf(progress + (delta / maxf(activation_duration, 0.1)), 1.0)
	activation_progress_changed.emit(progress)
	_update_visuals()
	if progress >= 1.0:
		is_activating = false
		is_activated = true
		_update_visuals()
		activated.emit()


func can_activate() -> bool:
	return not is_activated and not is_activating


func trigger_activate(by_character: Node2D = null) -> void:
	if not can_activate():
		return
	is_activating = true
	progress = 0.0
	activation_started.emit(by_character)
	_update_visuals()


func set_activated_state(value: bool) -> void:
	is_activating = false
	is_activated = value
	progress = 1.0 if value else 0.0
	_update_visuals()
	if not value:
		reset_to_idle.emit()


func _update_visuals() -> void:
	if lever_pivot:
		lever_pivot.rotation_degrees = lerpf(-35.0, 35.0, progress)
	if lever_knob:
		lever_knob.color = active_color if is_activated else idle_color
	if core_crystal:
		core_crystal.color = active_color if is_activated else Color(0.28, 0.34, 0.44, 0.85)
	if progress_bar:
		progress_bar.visible = is_activating
		progress_bar.value = progress * 100.0
	if status_label:
		if is_activated:
			status_label.text = L10n.pick("Açık", "Open")
			status_label.modulate = active_color
		elif is_activating:
			status_label.text = L10n.pick("Çalışıyor...", "Activating...")
			status_label.modulate = Color(0.9, 0.9, 0.95)
		else:
			status_label.text = L10n.pick("Mekanizma", "Mechanism")
			status_label.modulate = Color(0.8, 0.84, 0.9)
