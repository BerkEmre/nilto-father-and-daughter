class_name UndoManager
extends Node

signal history_changed(can_undo: bool, count: int)

@export var max_history: int = 30

var _history: Array[Dictionary] = []


func push_state(state: Dictionary) -> void:
	if state.is_empty():
		return
	if not _history.is_empty() and _history.back() == state:
		return
	_history.push_back(state.duplicate(true))
	if _history.size() > max_history:
		_history.pop_front()
	history_changed.emit(can_undo(), _history.size())


func pop_state() -> Dictionary:
	if _history.is_empty():
		return {}
	var state: Dictionary = _history.pop_back()
	history_changed.emit(can_undo(), _history.size())
	return state


func can_undo() -> bool:
	return not _history.is_empty()


func clear() -> void:
	_history.clear()
	history_changed.emit(false, 0)
