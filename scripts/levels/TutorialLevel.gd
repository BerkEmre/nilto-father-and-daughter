extends PuzzleLevelBase

var _step: int = 0
var _start_father_x: float = 0.0


func _ready() -> void:
	level_id = 0
	level_title = L10n.pick("Eğitim: Temel Kontroller", "Tutorial: Basic Controls")
	super._ready()
	if father:
		_start_father_x = father.global_position.x
	_update_hint()


func _process(delta: float) -> void:
	super._process(delta)
	_check_tutorial_progress()


func _check_tutorial_progress() -> void:
	match _step:
		0:
			if father and absf(father.global_position.x - _start_father_x) > 45.0:
				_step = 1
				_update_hint()
		1:
			if party_controller and party_controller.active_character == daughter:
				_step = 2
				_update_hint()
		2:
			if not _blocks.is_empty() and _blocks[0].global_position.x > 380.0:
				_step = 3
				_update_hint()
		3:
			if daughter and daughter.global_position.x > 640.0:
				_step = 4
				_update_hint()
		4:
			if father and father.carried_character != null:
				_step = 5
				_update_hint()


func _update_hint() -> void:
	if not hud:
		return
	match _step:
		0:
			hud.set_tutorial_hint(L10n.pick(
				"1/6: Sağa veya sola yürüyün (Sol / Sağ okları veya A / D).",
				"1/6: Walk left or right (Left / Right arrows or A / D)."
			))
		1:
			hud.set_tutorial_hint(L10n.pick(
				"2/6: Sağ alttan 'Geçiş' (Q / Tab) tuşuyla Kız'a geçin.",
				"2/6: Switch to Daughter using the bottom-right Switch button (Q / Tab)."
			))
		2:
			hud.set_tutorial_hint(L10n.pick(
				"3/6: Baba'ya geçip ağır bloğun yanında 'Tut / İt' (E) ile bloğu sağdaki plakaya itin.",
				"3/6: Switch to Father and press Interact (E) next to the heavy block to push it onto the right plate."
			))
		3:
			hud.set_tutorial_hint(L10n.pick(
				"4/6: Kız'a geçip alçak geçitten sağ tarafa süzülün.",
				"4/6: Switch to Daughter and slip through the low passage to the right."
			))
		4:
			hud.set_tutorial_hint(L10n.pick(
				"5/6: Baba ile Kız'ın yanına gelip 'Omuzla' (E) tuşunu deneyin; gerekirse 'Geri Al' (Z) kullanın.",
				"5/6: Stand next to Daughter as Father and press Carry (E); use Undo (Z) if needed."
			))
		5:
			hud.set_tutorial_hint(L10n.pick(
				"6/6: İndirmek için 'İndir' (E) deyin ve ikisini birlikte Çıkış'a götürün!",
				"6/6: Press Put Down (E) to set her down, then guide both to the Exit!"
			))
