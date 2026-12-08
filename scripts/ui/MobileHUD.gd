class_name MobileHUD
extends CanvasLayer

signal undo_requested()

@export var party_controller: PartyController

var _left_held: bool = false
var _right_held: bool = false
var _connected_char: BaseCharacter = null

@onready var root_control: Control = $Root
@onready var left_button: Button = $Root/BottomLeft/LeftButton
@onready var right_button: Button = $Root/BottomLeft/RightButton
@onready var switch_button: Button = $Root/BottomRight/SwitchButton
@onready var interact_button: Button = $Root/BottomRight/InteractButton
@onready var jump_button: Button = $Root/BottomRight/JumpButton
@onready var undo_button: Button = $Root/TopLeft/UndoButton
@onready var active_label: Label = $Root/TopCenter/ActiveLabel
@onready var hint_label: Label = get_node_or_null("Root/TopCenter/HintLabel")


func _ready() -> void:
	if hint_label:
		hint_label.text = L10n.pick(
			"A/D veya ◀/▶: Hareket  |  W/↑/Boşluk: Zıpla  |  E: Etkileş  |  Q/Tab: Geçiş  |  Z: Geri Al",
			"A/D or ◀/▶: Move  |  W/↑/Space: Jump  |  E: Interact  |  Q/Tab: Switch  |  Z: Undo"
		)
	get_viewport().size_changed.connect(_apply_safe_area_and_scale)
	_apply_safe_area_and_scale()

	left_button.button_down.connect(_on_left_down)
	left_button.button_up.connect(_on_left_up)
	right_button.button_down.connect(_on_right_down)
	right_button.button_up.connect(_on_right_up)
	switch_button.pressed.connect(_on_switch_pressed)
	interact_button.pressed.connect(_on_interact_pressed)
	jump_button.pressed.connect(_on_jump_pressed)
	undo_button.pressed.connect(_on_undo_pressed)

	if party_controller:
		party_controller.active_character_changed.connect(_on_active_character_changed)
		if party_controller.active_character:
			_on_active_character_changed(party_controller.active_character, party_controller.inactive_character)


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
	if not party_controller:
		return
	var dir: float = float(int(_right_held) - int(_left_held))
	party_controller.set_move_input(dir)


func _on_switch_pressed() -> void:
	if party_controller:
		party_controller.switch_character()


func _on_interact_pressed() -> void:
	if party_controller:
		party_controller.trigger_interact()


func _on_jump_pressed() -> void:
	if party_controller:
		party_controller.trigger_jump()


func _on_undo_pressed() -> void:
	undo_requested.emit()


func set_undo_enabled(can_undo: bool, count: int) -> void:
	undo_button.disabled = not can_undo
	undo_button.text = L10n.pick("↺ Geri Al (%d)", "↺ Undo (%d)") % count if can_undo else L10n.pick("↺ Geri Al", "↺ Undo")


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

	var pad_left: float = float(safe_rect.position.x) * scale_x
	var pad_top: float = float(safe_rect.position.y) * scale_y
	var pad_right: float = maxf(0.0, (window_size.x - float(safe_rect.end.x)) * scale_x)
	var pad_bottom: float = maxf(0.0, (window_size.y - float(safe_rect.end.y)) * scale_y)

	root_control.offset_left = pad_left
	root_control.offset_top = pad_top
	root_control.offset_right = -pad_right
	root_control.offset_bottom = -pad_bottom

	# Tablet (4:3) vs Tall Phone (20:9) thumb button ergonomics
	var aspect: float = viewport_size.x / maxf(viewport_size.y, 1.0)
	var thumb_scale: float = clampf(remap(aspect, 1.33, 2.2, 0.9, 1.1), 0.9, 1.15)
	var btn_h: float = 84.0 * thumb_scale
	left_button.custom_minimum_size = Vector2(88.0 * thumb_scale, btn_h)
	right_button.custom_minimum_size = Vector2(88.0 * thumb_scale, btn_h)
	switch_button.custom_minimum_size = Vector2(96.0 * thumb_scale, btn_h)
	interact_button.custom_minimum_size = Vector2(104.0 * thumb_scale, btn_h)
	jump_button.custom_minimum_size = Vector2(88.0 * thumb_scale, btn_h)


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
		switch_button.text = L10n.pick("Geçiş:\n%s", "Switch:\n%s") % inactive_char.display_name


func _on_interaction_changed(available: bool, context_label: String) -> void:
	interact_button.disabled = not available
	interact_button.text = context_label if available else L10n.pick("Etkileş", "Interact")
