class_name ResetZone
extends Area2D

@export var respawn_position: Vector2 = Vector2(180.0, 220.0)
@export var only_daughter: bool = true


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not (body is BaseCharacter):
		return
	if only_daughter and not (body is PlayerDaughter):
		return
	var ch := body as BaseCharacter
	ch.velocity = Vector2.ZERO
	ch.global_position = respawn_position
