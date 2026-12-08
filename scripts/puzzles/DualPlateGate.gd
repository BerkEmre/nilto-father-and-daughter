class_name DualPlateGate
extends Node

@export var plate_a: PressurePlate
@export var plate_b: PressurePlate
@export var target_gate: Gate


var _locked_open: bool = false


func _ready() -> void:
	if plate_a:
		plate_a.state_changed.connect(_on_plate_changed)
	if plate_b:
		plate_b.state_changed.connect(_on_plate_changed)
	_evaluate()


func lock_open() -> void:
	_locked_open = true
	if target_gate:
		target_gate.open()


func _on_plate_changed(_is_pressed: bool) -> void:
	_evaluate()


func _evaluate() -> void:
	if _locked_open:
		return
	if not target_gate or not plate_a or not plate_b:
		return
	target_gate.set_open(plate_a.is_pressed and plate_b.is_pressed)
