class_name CrystalPad
extends Area2D

signal crystal_activated()

@onready var crystal_poly: Polygon2D = $Crystal


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is PlayerDaughter:
		if crystal_poly:
			crystal_poly.color = Color(0.75, 0.96, 1.0, 1.0)
		crystal_activated.emit()
