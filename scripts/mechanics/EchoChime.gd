class_name EchoChime
extends Area2D

signal chimed(duration: float)
signal chime_started(by_character: Node2D)
signal chime_expired()

@export var active_duration: float = 5.0
@export var daughter_only: bool = true
@export var target_platforms: Array[NodePath] = []

var is_active: bool = false
var time_left: float = 0.0

@onready var chime_bell: Polygon2D = get_node_or_null("ChimeBell")
@onready var timer_bar: ProgressBar = get_node_or_null("TimerBar")
@onready var status_label: Label = get_node_or_null("StatusLabel")


func _ready() -> void:
	_update_visuals()


func _process(delta: float) -> void:
	if not is_active:
		return
	time_left = maxf(0.0, time_left - delta)
	if chime_bell:
		chime_bell.rotation = sin(time_left * 14.0) * 0.14
	if timer_bar:
		timer_bar.value = (time_left / maxf(active_duration, 0.1)) * 100.0
	if time_left <= 0.0:
		set_chime_state(false, 0.0)
		chime_expired.emit()


func can_activate(by_character: Node2D = null) -> bool:
	if is_active:
		return false
	if daughter_only and by_character != null and not (by_character is PlayerDaughter):
		return false
	return true


func trigger_activate(by_character: Node2D = null) -> void:
	if not can_activate(by_character):
		return
	chime_started.emit(by_character)
	set_chime_state(true, active_duration)
	var sound_ctrl := get_parent().get_node_or_null("SoundController") as SoundController if get_parent() else null
	if sound_ctrl and sound_ctrl.has_method("play_echo_chime"):
		sound_ctrl.play_echo_chime()
	chimed.emit(active_duration)


func set_chime_state(active: bool, remaining: float = 0.0) -> void:
	is_active = active
	time_left = remaining if active else 0.0
	if chime_bell and not active:
		chime_bell.rotation = 0.0
	for path in target_platforms:
		var plat := get_node_or_null(path) as HiddenPlatform
		if plat:
			plat.set_revealed(active, time_left)
	_update_visuals()


func _update_visuals() -> void:
	if chime_bell:
		chime_bell.color = Color(0.45, 0.95, 0.85, 1.0) if is_active else Color(0.70, 0.84, 0.96, 0.88)
	if timer_bar:
		timer_bar.visible = is_active
		timer_bar.value = (time_left / maxf(active_duration, 0.1)) * 100.0 if is_active else 0.0
	if status_label:
		status_label.text = L10n.pick("Yankılanıyor", "Resonating") if is_active else L10n.pick("Yankı Çanı", "Echo Chime")
		status_label.modulate = Color(0.45, 0.95, 0.85, 0.95) if is_active else Color(0.75, 0.88, 0.96, 0.85)
