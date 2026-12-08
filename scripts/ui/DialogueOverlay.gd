class_name DialogueOverlay
extends Control

signal line_started(speaker: String, text: String)
signal queue_finished()

const FADE_IN_SEC := 0.5
const HOLD_SEC := 3.5
const FADE_OUT_SEC := 0.8

const FATHER_COLOR := Color(0.98, 0.82, 0.48, 1.0)
const DAUGHTER_COLOR := Color(0.84, 0.94, 1.0, 1.0)

@onready var whisper_panel: PanelContainer = $WhisperPanel
@onready var speaker_label: Label = $WhisperPanel/Margin/VBox/SpeakerLabel
@onready var dialogue_label: Label = $WhisperPanel/Margin/VBox/DialogueLabel

var _queue: Array[Dictionary] = []
var _is_playing: bool = false
var _tween: Tween = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if whisper_panel:
		whisper_panel.modulate.a = 0.0
		whisper_panel.visible = false


func show_line(speaker: String, text: String) -> void:
	if text.strip_edges() == "":
		return
	_queue.append({"speaker": speaker, "text": text})
	if not _is_playing:
		_play_next()


func queue_dialogue(lines: Array[Dictionary]) -> void:
	var added := false
	for item in lines:
		var t: String = str(item.get("text", "")).strip_edges()
		if t != "":
			_queue.append({"speaker": str(item.get("speaker", "father")), "text": t})
			added = true
	if added and not _is_playing:
		_play_next()


func clear_dialogue() -> void:
	_queue.clear()
	_is_playing = false
	if _tween and _tween.is_valid():
		_tween.kill()
	if whisper_panel:
		whisper_panel.modulate.a = 0.0
		whisper_panel.visible = false


func _play_next() -> void:
	if _queue.is_empty():
		_is_playing = false
		if whisper_panel:
			whisper_panel.visible = false
		queue_finished.emit()
		return

	_is_playing = true
	var entry: Dictionary = _queue.pop_front()
	var speaker: String = str(entry.get("speaker", "father"))
	var text: String = str(entry.get("text", ""))

	_apply_speaker_style(speaker)
	dialogue_label.text = text

	whisper_panel.visible = true
	whisper_panel.modulate.a = 0.0

	line_started.emit(speaker, text)

	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(whisper_panel, "modulate:a", 1.0, FADE_IN_SEC).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(HOLD_SEC)
	_tween.tween_property(whisper_panel, "modulate:a", 0.0, FADE_OUT_SEC).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_tween.tween_callback(_play_next)


func _apply_speaker_style(speaker: String) -> void:
	var is_father: bool = (speaker == "father")
	var accent: Color = FATHER_COLOR if is_father else DAUGHTER_COLOR

	speaker_label.text = L10n.speaker_name(speaker)
	speaker_label.modulate = accent
	speaker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if is_father else HORIZONTAL_ALIGNMENT_RIGHT

	dialogue_label.modulate = accent.lerp(Color.WHITE, 0.25)
	dialogue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if is_father else HORIZONTAL_ALIGNMENT_RIGHT

	# Konuşmacıya göre zarif konumlandırma (alt kontrol butonlarının üzerinde, sol veya sağ)
	if is_father:
		whisper_panel.anchor_left = 0.0
		whisper_panel.anchor_right = 0.0
		whisper_panel.anchor_top = 1.0
		whisper_panel.anchor_bottom = 1.0
		whisper_panel.offset_left = 48.0
		whisper_panel.offset_right = 640.0
		whisper_panel.offset_top = -224.0
		whisper_panel.offset_bottom = -132.0
		whisper_panel.grow_horizontal = Control.GROW_DIRECTION_END
	else:
		whisper_panel.anchor_left = 1.0
		whisper_panel.anchor_right = 1.0
		whisper_panel.anchor_top = 1.0
		whisper_panel.anchor_bottom = 1.0
		whisper_panel.offset_left = -640.0
		whisper_panel.offset_right = -48.0
		whisper_panel.offset_top = -224.0
		whisper_panel.offset_bottom = -132.0
		whisper_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.08, 0.13, 0.56)
	sb.border_color = Color(accent.r, accent.g, accent.b, 0.35)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(14)
	whisper_panel.add_theme_stylebox_override("panel", sb)
