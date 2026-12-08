class_name PartyController
extends Node

signal active_character_changed(active_char: BaseCharacter, inactive_char: BaseCharacter)

@export var father: BaseCharacter
@export var daughter: BaseCharacter
@export var start_with_father: bool = true

var active_character: BaseCharacter = null
var inactive_character: BaseCharacter = null


func _ready() -> void:
	if father == null or daughter == null:
		push_warning("PartyController: father veya daughter atanmamış.")
		return
	set_active_character(father if start_with_father else daughter)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("switch_character"):
		switch_character()


func switch_character() -> void:
	if father == null or daughter == null:
		return
	var next_char: BaseCharacter = daughter if active_character == father else father
	set_active_character(next_char)


func set_active_character(target: BaseCharacter) -> void:
	if target == null:
		return
	active_character = target
	inactive_character = daughter if target == father else father

	if inactive_character:
		inactive_character.set_active(false)
	active_character.set_active(true)

	active_character_changed.emit(active_character, inactive_character)


func set_move_input(value: float) -> void:
	if active_character:
		active_character.set_external_move_input(value)


func trigger_interact() -> void:
	if active_character:
		active_character.toggle_interact()


func trigger_jump() -> void:
	if active_character:
		active_character.request_jump()
