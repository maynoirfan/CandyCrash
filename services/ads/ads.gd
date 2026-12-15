extends Node

signal changed
signal earned(placement: String)
signal closed

var _bridge: Object
var _used: Dictionary = {}
var _pending := ""
var _ready_ad := false
var _privacy := false
var _ticket := 0

func _ready() -> void:
	if Engine.has_singleton("CandyAds"):
		_bridge = Engine.get_singleton("CandyAds")
		_bridge.connect("ads_event", _event)
		_bridge.begin()

func start_attempt() -> void:
	_used.clear()
	_pending = ""
	changed.emit()

func available(placement: String) -> bool:
	return placement in ["hammer", "moves"] and _ready_ad and _pending.is_empty() and not _used.has(placement)

func show_reward(placement: String) -> bool:
	if not available(placement):
		return false
	_ready_ad = false
	_pending = placement
	_ticket += 1
	_bridge.present(str(_ticket))
	changed.emit()
	return true

func privacy_required() -> bool:
	return _privacy

func show_privacy() -> void:
	if _privacy and _pending.is_empty():
		_bridge.options()

func _event(message: String) -> void:
	match message:
		"ready": _ready_ad = true
		"empty": _ready_ad = false
		"privacy": _privacy = true
		"optional": _privacy = false
		_:
			if _pending.is_empty() or message.get_slice(":", 1) != str(_ticket):
				return
			if message.begins_with("earned:") and not _used.has(_pending):
				_used[_pending] = true
				earned.emit(_pending)
			elif message.begins_with("closed:"):
				_pending = ""
				closed.emit()
	changed.emit()
