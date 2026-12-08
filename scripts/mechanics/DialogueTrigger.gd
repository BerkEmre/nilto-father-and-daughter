class_name DialogueTrigger
extends Area2D

signal triggered(speaker: String, dialogue_text: String)

@export_enum("father", "daughter") var speaker: String = "daughter"
@export_multiline var dialogue_text: String = ""
@export var trigger_once: bool = true
@export_enum("any", "father", "daughter") var required_character: String = "any"

var _has_triggered: bool = false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 6
	monitoring = true
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if trigger_once and _has_triggered:
		return
	if not (body is BaseCharacter):
		return

	var char_node := body as BaseCharacter
	if required_character != "any" and String(char_node.character_id) != required_character:
		return

	if dialogue_text.strip_edges() == "":
		return

	_has_triggered = true
	var hud := get_tree().get_first_node_in_group("game_hud") as GameHUD
	if hud and hud.has_method("show_dialogue_line"):
		hud.show_dialogue_line(speaker, dialogue_text)
	triggered.emit(speaker, dialogue_text)
