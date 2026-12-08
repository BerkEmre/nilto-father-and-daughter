class_name GameHUD
extends CanvasLayer

signal undo_requested()
signal restart_requested()
signal dialogue_line_started(speaker: String, text: String)

@export var party_controller: PartyController

var _left_held: bool = false
var _right_held: bool = false
var _connected_char: BaseCharacter = null

@onready var root_control: Control = $Root
@onready var level_title_label: Label = $Root/TopLeft/LevelTitleLabel
@onready var active_label: Label = $Root/TopLeft/ActiveLabel
@onready var tutorial_panel: PanelContainer = $Root/TutorialPanel
@onready var tutorial_label: Label = $Root/TutorialPanel/TutorialLabel
@onready var dialogue_overlay: DialogueOverlay = get_node_or_null("Root/DialogueOverlay")

@onready var undo_button: Button = $Root/TopRight/UndoButton
@onready var restart_button: Button = $Root/TopRight/RestartButton
@onready var levels_button: Button = $Root/TopRight/LevelsButton
@onready var menu_button: Button = $Root/TopRight/MenuButton
@onready var pause_button: Button = $Root/TopRight/PauseButton

@onready var left_button: Button = $Root/BottomLeft/LeftButton
@onready var right_button: Button = $Root/BottomLeft/RightButton
@onready var switch_button: Button = $Root/BottomRight/SwitchButton
@onready var interact_button: Button = $Root/BottomRight/InteractButton
@onready var jump_button: Button = $Root/BottomRight/JumpButton

@onready var completion_panel: PanelContainer = $Root/CompletionPanel
@onready var completion_title: Label = $Root/CompletionPanel/VBox/TitleLabel
@onready var next_button: Button = $Root/CompletionPanel/VBox/Buttons/NextButton
@onready var select_button: Button = $Root/CompletionPanel/VBox/Buttons/SelectButton
@onready var replay_button: Button = $Root/CompletionPanel/VBox/Buttons/ReplayButton
@onready var finish_menu_button: Button = get_node_or_null("Root/CompletionPanel/VBox/Buttons/FinishMenuButton")

@onready var pause_overlay: ColorRect = $PauseOverlay
@onready var pause_panel: PanelContainer = $PauseOverlay/PausePanel
@onready var pause_title_label: Label = get_node_or_null("PauseOverlay/PausePanel/Margin/VBox/TitleLabel")
@onready var resume_button: Button = $PauseOverlay/PausePanel/Margin/VBox/ButtonsGrid/ResumeButton
@onready var pause_restart_button: Button = $PauseOverlay/PausePanel/Margin/VBox/ButtonsGrid/PauseRestartButton
@onready var pause_levels_button: Button = $PauseOverlay/PausePanel/Margin/VBox/ButtonsGrid/PauseLevelsButton
@onready var pause_menu_button: Button = $PauseOverlay/PausePanel/Margin/VBox/ButtonsGrid/PauseMenuButton
@onready var pause_music_button: Button = get_node_or_null("PauseOverlay/PausePanel/Margin/VBox/AudioRow/PauseMusicButton")
@onready var pause_sfx_button: Button = get_node_or_null("PauseOverlay/PausePanel/Margin/VBox/AudioRow/PauseSfxButton")


func _ready() -> void:
	add_to_group("game_hud")
	get_viewport().size_changed.connect(_apply_safe_area_and_scale)
	_apply_safe_area_and_scale()
	if dialogue_overlay:
		dialogue_overlay.line_started.connect(func(speaker: String, text: String): dialogue_line_started.emit(speaker, text))

	left_button.button_down.connect(_on_left_down)
	left_button.button_up.connect(_on_left_up)
	right_button.button_down.connect(_on_right_down)
	right_button.button_up.connect(_on_right_up)
	switch_button.button_down.connect(_on_switch_pressed)
	interact_button.button_down.connect(_on_interact_pressed)
	jump_button.button_down.connect(_on_jump_pressed)

	undo_button.pressed.connect(func(): undo_requested.emit())
	restart_button.pressed.connect(func(): restart_requested.emit())
	levels_button.pressed.connect(GameManager.go_to_level_select)
	menu_button.pressed.connect(GameManager.go_to_main_menu)
	if pause_button:
		pause_button.pressed.connect(toggle_pause)

	next_button.pressed.connect(GameManager.start_next_level)
	select_button.pressed.connect(GameManager.go_to_level_select)
	replay_button.pressed.connect(GameManager.restart_current)
	if finish_menu_button:
		finish_menu_button.pressed.connect(GameManager.go_to_main_menu)

	if resume_button:
		resume_button.pressed.connect(func(): set_paused(false))
	if pause_restart_button:
		pause_restart_button.pressed.connect(_on_pause_restart_pressed)
	if pause_levels_button:
		pause_levels_button.pressed.connect(_on_pause_levels_pressed)
	if pause_menu_button:
		pause_menu_button.pressed.connect(_on_pause_menu_pressed)

	var am := get_node_or_null("/root/AudioManager")
	if am:
		if pause_music_button:
			pause_music_button.pressed.connect(am.toggle_music)
		if pause_sfx_button:
			pause_sfx_button.pressed.connect(am.toggle_sfx)
		am.music_enabled_changed.connect(_refresh_audio_buttons)
		am.sfx_enabled_changed.connect(_refresh_audio_buttons)

	if pause_overlay:
		pause_overlay.visible = false
	if completion_panel:
		completion_panel.visible = false
	if tutorial_panel:
		tutorial_panel.visible = false

	if party_controller:
		party_controller.active_character_changed.connect(_on_active_character_changed)
		if party_controller.active_character:
			_on_active_character_changed(party_controller.active_character, party_controller.inactive_character)

	_apply_symbol_theme()


func _apply_symbol_theme() -> void:
	UIThemeHelper.style_symbol_button(undo_button, "", L10n.pick("Geri Al", "Undo"), 26, false, 14, "undo", 24)
	UIThemeHelper.style_symbol_button(restart_button, "", L10n.pick("Yeniden Başlat", "Restart"), 26, false, 14, "restart", 24)
	UIThemeHelper.style_symbol_button(pause_button, "", L10n.pick("Durdur", "Pause"), 22, false, 14, "pause", 22)

	UIThemeHelper.style_symbol_button(left_button, "", L10n.pick("Sol", "Left"), 30, false, 24, "left", 32)
	UIThemeHelper.style_symbol_button(right_button, "", L10n.pick("Sağ", "Right"), 30, false, 24, "right", 32)
	UIThemeHelper.style_symbol_button(switch_button, "", L10n.pick("Karakter Değiştir", "Switch Character"), 30, false, 24, "switch", 32)
	UIThemeHelper.style_symbol_button(interact_button, "", L10n.pick("Etkileş", "Interact"), 28, false, 24, "interact", 30)
	UIThemeHelper.style_symbol_button(jump_button, "", L10n.pick("Zıpla", "Jump"), 30, false, 24, "jump", 32)

	if pause_title_label:
		pause_title_label.text = L10n.pick("Duraklatıldı", "Paused")
	UIThemeHelper.style_panel(pause_panel, 22)
	UIThemeHelper.style_symbol_button(resume_button, "", L10n.pick("Devam Et", "Resume"), 32, true, 18, "play", 30)
	UIThemeHelper.style_symbol_button(pause_restart_button, "", L10n.pick("Yeniden Başlat", "Restart"), 30, false, 18, "restart", 28)
	UIThemeHelper.style_symbol_button(pause_levels_button, "", L10n.pick("Bölümler", "Levels"), 30, false, 18, "levels", 28)
	UIThemeHelper.style_symbol_button(pause_menu_button, "", L10n.pick("Ana Menü", "Main Menu"), 32, false, 18, "home", 28)
	_refresh_audio_buttons()

	UIThemeHelper.style_panel(completion_panel, 22)
	UIThemeHelper.style_symbol_button(next_button, "", L10n.pick("Sonraki Bölüm", "Next Level"), 30, true, 18, "next", 28)
	UIThemeHelper.style_symbol_button(select_button, "", L10n.pick("Bölümler", "Levels"), 28, false, 18, "levels", 28)
	UIThemeHelper.style_symbol_button(replay_button, "", L10n.pick("Tekrar Oyna", "Replay"), 28, false, 18, "restart", 28)
	if finish_menu_button:
		UIThemeHelper.style_symbol_button(finish_menu_button, "", L10n.pick("Ana Menü", "Main Menu"), 28, false, 18, "home", 28)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_left_held = false
		_right_held = false
		_push_move_input()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if completion_panel and completion_panel.visible:
			return
		toggle_pause()
		get_viewport().set_input_as_handled()


func toggle_pause() -> void:
	set_paused(not get_tree().paused)


func set_paused(paused: bool) -> void:
	if paused and completion_panel and completion_panel.visible:
		return
	get_tree().paused = paused
	if pause_overlay:
		pause_overlay.visible = paused
	if paused:
		_left_held = false
		_right_held = false
		_push_move_input()


func _on_pause_restart_pressed() -> void:
	set_paused(false)
	restart_requested.emit()


func _on_pause_levels_pressed() -> void:
	set_paused(false)
	GameManager.go_to_level_select()


func _on_pause_menu_pressed() -> void:
	set_paused(false)
	GameManager.go_to_main_menu()


func _refresh_audio_buttons(_unused: bool = false) -> void:
	var am := get_node_or_null("/root/AudioManager")
	var music_on: bool = bool(am.music_enabled) if am else true
	var sfx_on: bool = bool(am.sfx_enabled) if am else true
	if pause_music_button:
		UIThemeHelper.style_audio_toggle_button(pause_music_button, true, music_on, false)
	if pause_sfx_button:
		UIThemeHelper.style_audio_toggle_button(pause_sfx_button, false, sfx_on, false)


func set_level_title(title_text: String) -> void:
	if level_title_label:
		level_title_label.text = title_text


func set_tutorial_hint(hint_text: String) -> void:
	if tutorial_panel and tutorial_label:
		tutorial_panel.visible = hint_text != ""
		tutorial_label.text = hint_text


func show_dialogue_line(speaker: String, text: String) -> void:
	if dialogue_overlay:
		dialogue_overlay.show_line(speaker, text)


func queue_dialogue(lines: Array[Dictionary]) -> void:
	if dialogue_overlay:
		dialogue_overlay.queue_dialogue(lines)


func clear_dialogue() -> void:
	if dialogue_overlay:
		dialogue_overlay.clear_dialogue()


func set_undo_enabled(can_undo: bool, count: int) -> void:
	undo_button.disabled = not can_undo
	undo_button.text = ""
	undo_button.tooltip_text = L10n.pick("Geri Al (%d)", "Undo (%d)") % count if can_undo else L10n.pick("Geri Al", "Undo")


func show_completion(message: String, show_next: bool = true) -> void:
	if completion_title:
		completion_title.text = message
	if next_button:
		next_button.visible = show_next
	if completion_panel:
		completion_panel.visible = true


func hide_completion() -> void:
	if completion_panel:
		completion_panel.visible = false


func _on_left_down() -> void:
	_left_held = true
	_push_move_input()


func _on_left_up() -> void:
	_left_held = false
	_push_move_input()


func _on_right_down() -> void:
	_right_held = true
	_push_move_input()


func _on_right_up() -> void:
	_right_held = false
	_push_move_input()


func _push_move_input() -> void:
	if party_controller:
		party_controller.set_move_input(float(int(_right_held) - int(_left_held)))


func _on_switch_pressed() -> void:
	if party_controller:
		party_controller.switch_character()


func _on_interact_pressed() -> void:
	if party_controller:
		party_controller.trigger_interact()


func _on_jump_pressed() -> void:
	if party_controller:
		party_controller.trigger_jump()


func _on_active_character_changed(active_char: BaseCharacter, inactive_char: BaseCharacter) -> void:
	if _connected_char and is_instance_valid(_connected_char):
		if _connected_char.interaction_availability_changed.is_connected(_on_interaction_changed):
			_connected_char.interaction_availability_changed.disconnect(_on_interaction_changed)

	_connected_char = active_char
	if _connected_char:
		_connected_char.interaction_availability_changed.connect(_on_interaction_changed)
		var ctx: String = _connected_char.get_interaction_context()
		_on_interaction_changed(ctx != "", ctx)
		active_label.text = L10n.pick("Aktif: %s", "Active: %s") % _connected_char.display_name

	if inactive_char:
		switch_button.text = ""
		switch_button.tooltip_text = L10n.pick("Geçiş: %s", "Switch: %s") % inactive_char.display_name


func _on_interaction_changed(available: bool, context_label: String) -> void:
	interact_button.disabled = not available
	interact_button.text = ""
	interact_button.tooltip_text = context_label if available else L10n.pick("Etkileş", "Interact")
	if not available:
		UIThemeHelper.set_button_icon(interact_button, "interact", 30)
		return
	match context_label:
		"Bırak", "Drop":
			UIThemeHelper.set_button_icon(interact_button, "drop", 30)
		"İndir", "Put Down":
			UIThemeHelper.set_button_icon(interact_button, "lower", 30)
		"Çalıştır", "Activate":
			UIThemeHelper.set_button_icon(interact_button, "gear", 30)
		"Omuzla", "Carry":
			UIThemeHelper.set_button_icon(interact_button, "lift", 30)
		_:
			UIThemeHelper.set_button_icon(interact_button, "interact", 30)


func _apply_safe_area_and_scale() -> void:
	if not root_control:
		return
	var window_size: Vector2 = Vector2(DisplayServer.window_get_size())
	if window_size.x <= 0.0 or window_size.y <= 0.0:
		return

	var safe_rect: Rect2i = DisplayServer.get_display_safe_area()
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var scale_x: float = viewport_size.x / window_size.x
	var scale_y: float = viewport_size.y / window_size.y

	root_control.offset_left = float(safe_rect.position.x) * scale_x
	root_control.offset_top = float(safe_rect.position.y) * scale_y
	root_control.offset_right = -maxf(0.0, (window_size.x - float(safe_rect.end.x)) * scale_x)
	root_control.offset_bottom = -maxf(0.0, (window_size.y - float(safe_rect.end.y)) * scale_y)

	var aspect: float = viewport_size.x / maxf(viewport_size.y, 1.0)
	var thumb_scale: float = clampf(remap(aspect, 1.33, 2.2, 0.9, 1.1), 0.9, 1.15)
	var btn_h: float = 84.0 * thumb_scale
	left_button.custom_minimum_size = Vector2(88.0 * thumb_scale, btn_h)
	right_button.custom_minimum_size = Vector2(88.0 * thumb_scale, btn_h)
	switch_button.custom_minimum_size = Vector2(96.0 * thumb_scale, btn_h)
	interact_button.custom_minimum_size = Vector2(104.0 * thumb_scale, btn_h)
	jump_button.custom_minimum_size = Vector2(88.0 * thumb_scale, btn_h)
