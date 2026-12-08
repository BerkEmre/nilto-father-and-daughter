class_name ChapterIntroOutro
extends CanvasLayer

signal closed()

@onready var root_control: Control = $Root
@onready var backdrop: ColorRect = $Root/Backdrop
@onready var badge_label: Label = $Root/Center/VBox/BadgeLabel
@onready var title_label: Label = $Root/Center/VBox/TitleLabel
@onready var quote_label: Label = $Root/Center/VBox/QuoteLabel
@onready var dialogue_vbox: VBoxContainer = $Root/Center/VBox/DialogueVBox
@onready var hint_label: Label = $Root/Center/VBox/HintLabel

var _can_dismiss: bool = false
var _is_closing: bool = false
var _tween: Tween = null


func _ready() -> void:
	visible = false
	if root_control:
		root_control.modulate.a = 0.0


func show_intro(pack_title: String, badge: String, quote: String) -> void:
	_prepare_open(Color(0.05, 0.06, 0.11, 0.94))
	badge_label.text = badge.to_upper()
	badge_label.modulate = Color(0.95, 0.78, 0.42, 0.85)
	title_label.text = pack_title
	title_label.modulate = Color(0.98, 0.94, 0.84, 1.0)

	quote_label.visible = true
	quote_label.text = "“%s”" % quote
	quote_label.modulate = Color(0.88, 0.90, 0.96, 0.92)

	dialogue_vbox.visible = false
	hint_label.text = L10n.pick("Devam etmek için dokunun", "Tap to continue")

	_animate_open(0.6)


func show_outro(pack_title: String, dialogue_lines: Array[Dictionary]) -> void:
	_prepare_open(Color(0.10, 0.16, 0.16, 0.92))
	badge_label.text = L10n.pick("BÖLÜM SONU  •  BAHAR UYANIŞI", "CHAPTER FINALE  •  SPRING AWAKENING")
	badge_label.modulate = Color(0.98, 0.82, 0.62, 0.9)
	title_label.text = pack_title
	title_label.modulate = Color(0.98, 0.95, 0.88, 1.0)

	quote_label.visible = false
	dialogue_vbox.visible = true

	for child in dialogue_vbox.get_children():
		child.queue_free()

	for line in dialogue_lines:
		var speaker: String = str(line.get("speaker", "father"))
		var text: String = str(line.get("text", ""))
		var is_father: bool = (speaker == "father")

		var lbl := Label.new()
		lbl.text = "%s: “%s”" % [L10n.speaker_name(speaker), text]
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 22)
		lbl.modulate = Color(0.98, 0.82, 0.48, 1.0) if is_father else Color(0.86, 0.95, 1.0, 1.0)
		dialogue_vbox.add_child(lbl)

	hint_label.text = L10n.pick("Yolculuğu tamamlamak için dokunun", "Tap to complete the journey")
	_animate_open(0.8)


func _prepare_open(bg_color: Color) -> void:
	_can_dismiss = false
	_is_closing = false
	backdrop.color = bg_color
	visible = true
	root_control.modulate.a = 0.0


func _animate_open(fade_sec: float) -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(root_control, "modulate:a", 1.0, fade_sec).set_trans(Tween.TRANS_SINE)
	_tween.tween_interval(0.35)
	_tween.tween_callback(func(): _can_dismiss = true)


func _input(event: InputEvent) -> void:
	if not visible or not _can_dismiss or _is_closing:
		return
	var should_close := false
	if event is InputEventMouseButton and event.pressed:
		should_close = true
	elif event is InputEventScreenTouch and event.pressed:
		should_close = true
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("interact") or event.is_action_pressed("jump"):
		should_close = true

	if should_close:
		get_viewport().set_input_as_handled()
		_dismiss()


func _dismiss() -> void:
	_is_closing = true
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(root_control, "modulate:a", 0.0, 0.45).set_trans(Tween.TRANS_SINE)
	_tween.tween_callback(func():
		visible = false
		closed.emit()
	)
