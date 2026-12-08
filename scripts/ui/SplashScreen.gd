extends Control

@export var display_duration: float = 2.4
@export var next_scene: String = "res://scenes/ui/MainMenu.tscn"

var _transitioning: bool = false

@onready var logo_group: Control = $CenterContainer/VBox
@onready var title_label: Label = get_node_or_null("CenterContainer/VBox/TitleLabel")
@onready var subtitle_label: Label = get_node_or_null("CenterContainer/VBox/SubtitleLabel")
@onready var fade_overlay: ColorRect = $FadeOverlay


func _ready() -> void:
	if title_label:
		title_label.text = L10n.pick("NİLTO", "NILTO")
	if subtitle_label:
		subtitle_label.text = L10n.pick("Işığa Doğru Birlikte", "Together Toward the Light")
	logo_group.modulate.a = 0.0
	fade_overlay.modulate.a = 0.0

	var tween := create_tween()
	tween.tween_property(logo_group, "modulate:a", 1.0, 0.85).set_trans(Tween.TRANS_SINE)
	tween.tween_interval(maxf(display_duration - 1.4, 0.4))
	tween.tween_callback(_go_to_main_menu)


func _unhandled_input(event: InputEvent) -> void:
	if _transitioning:
		return
	if event is InputEventScreenTouch and event.pressed:
		_go_to_main_menu()
	elif event is InputEventMouseButton and event.pressed:
		_go_to_main_menu()
	elif event.is_action_pressed("interact") or event.is_action_pressed("jump"):
		_go_to_main_menu()


func _go_to_main_menu() -> void:
	if _transitioning:
		return
	_transitioning = true
	var tween := create_tween()
	tween.tween_property(fade_overlay, "modulate:a", 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func(): get_tree().change_scene_to_file(next_scene))
