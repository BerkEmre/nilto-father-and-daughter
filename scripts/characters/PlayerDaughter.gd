class_name PlayerDaughter
extends BaseCharacter


func _ready() -> void:
	character_id = &"daughter"
	display_name = L10n.speaker_name("daughter")
	can_push_heavy = false
	can_enter_narrow_gaps = true
	weight = 0.5
	step_distance = 34.0
	jump_velocity = -375.0
	super._ready()
