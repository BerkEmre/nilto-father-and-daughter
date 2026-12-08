class_name WindTurbine
extends Area2D

signal turbine_started(by_character: Node2D)
signal turbine_activated()
signal turbine_reset()

@export var daughter_only: bool = true
@export var spin_speed: float = 4.5
@export var target_gate: NodePath
@export var target_platform: NodePath

var is_spinning: bool = false

@onready var blades_pivot: Node2D = get_node_or_null("BladesPivot")
@onready var status_label: Label = get_node_or_null("StatusLabel")


func _ready() -> void:
	_update_visuals()


func _process(delta: float) -> void:
	if is_spinning and blades_pivot:
		blades_pivot.rotation += spin_speed * delta


func can_activate(by_character: Node2D = null) -> bool:
	if is_spinning:
		return false
	if daughter_only and by_character != null and not (by_character is PlayerDaughter):
		return false
	return true


func trigger_activate(by_character: Node2D = null) -> void:
	if not can_activate(by_character):
		return
	turbine_started.emit(by_character)
	set_spinning_state(true)
	turbine_activated.emit()


func set_spinning_state(value: bool) -> void:
	if is_spinning == value:
		return
	is_spinning = value
	_update_visuals()

	if target_gate != NodePath():
		var gate := get_node_or_null(target_gate) as Gate
		if gate:
			gate.set_open(is_spinning)

	if target_platform != NodePath():
		var plat := get_node_or_null(target_platform) as MovablePlatform
		if plat:
			plat.set_activated(is_spinning)

	if not is_spinning:
		turbine_reset.emit()


func _update_visuals() -> void:
	if status_label:
		status_label.text = L10n.pick("Dönüyor", "Spinning") if is_spinning else L10n.pick("Rüzgar Yelkeni", "Wind Sail")
		status_label.modulate = Color(0.52, 0.96, 0.88, 0.95) if is_spinning else Color(0.86, 0.90, 0.96, 0.8)
