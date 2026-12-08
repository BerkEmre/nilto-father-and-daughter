extends Control

const BASE_SIZE := Vector2(1280.0, 720.0)

@onready var artwork: Node2D = $Artwork
@onready var title_label: Label = get_node_or_null("CenterContainer/VBox/TitleLabel")
@onready var subtitle_label: Label = get_node_or_null("CenterContainer/VBox/SubtitleLabel")
@onready var play_button: Button = $CenterContainer/VBox/PlayButton
@onready var tutorial_button: Button = $CenterContainer/VBox/SecondaryRow/TutorialButton
@onready var levels_button: Button = $CenterContainer/VBox/SecondaryRow/LevelsButton
@onready var music_button: Button = $CenterContainer/VBox/AudioRow/MusicButton
@onready var sfx_button: Button = $CenterContainer/VBox/AudioRow/SfxButton
@onready var progress_label: Label = $CenterContainer/VBox/ProgressLabel


func _ready() -> void:
	_update_artwork_layout()
	resized.connect(_update_artwork_layout)

	play_button.pressed.connect(GameManager.start_continue)
	tutorial_button.pressed.connect(GameManager.start_tutorial)
	levels_button.pressed.connect(GameManager.go_to_level_select)

	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_track("menu")
		music_button.pressed.connect(am.toggle_music)
		sfx_button.pressed.connect(am.toggle_sfx)
		am.music_enabled_changed.connect(_refresh_audio_buttons)
		am.sfx_enabled_changed.connect(_refresh_audio_buttons)
	_refresh_audio_buttons()

	if title_label:
		title_label.text = L10n.pick("NİLTO", "NILTO")
	if subtitle_label:
		subtitle_label.text = L10n.pick("Baba ve Kızın Sessiz Yolculuğu", "A Silent Journey of Father and Daughter")

	var play_label: String = "%d" % GameManager.unlocked_level
	var play_tip: String = L10n.pick("Devam Et (Bölüm %d)", "Continue (Level %d)") % GameManager.unlocked_level if GameManager.unlocked_level > 1 else L10n.pick("Oyna (Bölüm 1)", "Play (Level 1)")
	play_button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	UIThemeHelper.style_symbol_button(play_button, play_label, play_tip, 28, true, 20, "play", 28)
	UIThemeHelper.style_symbol_button(tutorial_button, "?", L10n.pick("Eğitim", "Tutorial"), 28, false, 18)
	UIThemeHelper.style_symbol_button(levels_button, "", L10n.pick("Bölümler", "Levels"), 28, false, 18, "levels", 28)

	progress_label.text = L10n.pick("Tamamlanan: %d / %d", "Completed: %d / %d") % [GameManager.completed_levels.size(), LevelsData.get_total_levels()]


func _refresh_audio_buttons(_unused: bool = false) -> void:
	var am := get_node_or_null("/root/AudioManager")
	var music_on: bool = bool(am.music_enabled) if am else true
	var sfx_on: bool = bool(am.sfx_enabled) if am else true
	UIThemeHelper.style_audio_toggle_button(music_button, true, music_on, false)
	UIThemeHelper.style_audio_toggle_button(sfx_button, false, sfx_on, false)


func _update_artwork_layout() -> void:
	if not is_instance_valid(artwork):
		return
	var view_size: Vector2 = size
	if view_size.x <= 0.0 or view_size.y <= 0.0:
		view_size = get_viewport_rect().size
	var scale_factor: float = maxf(view_size.x / BASE_SIZE.x, view_size.y / BASE_SIZE.y)
	artwork.scale = Vector2.ONE * scale_factor
	artwork.position = Vector2(
		(view_size.x - BASE_SIZE.x * scale_factor) * 0.5,
		view_size.y - BASE_SIZE.y * scale_factor
	)
