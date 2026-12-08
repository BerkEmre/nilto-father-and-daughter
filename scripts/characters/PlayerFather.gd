class_name PlayerFather
extends BaseCharacter


func _ready() -> void:
	character_id = &"father"
	display_name = L10n.speaker_name("father")
	can_push_heavy = true
	can_enter_narrow_gaps = false
	weight = 2.0
	step_distance = 58.0
	jump_velocity = -420.0
	super._ready()
