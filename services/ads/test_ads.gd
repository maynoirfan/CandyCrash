extends SceneTree

class FakeBridge extends RefCounted:
	var ticket := ""
	func present(value: String) -> void:
		ticket = value

func _initialize() -> void:
	var ads := preload("res://services/ads/ads.gd").new()
	var rewards := []
	ads.earned.connect(func(p): rewards.append(p))
	assert(not ads.available("hammer"))
	var fake := FakeBridge.new()
	ads._bridge = fake
	ads._event("ready")
	assert(ads.show_reward("hammer"))
	assert(not ads.show_reward("moves"))
	ads._event("earned:1")
	ads._event("earned:1")
	ads._event("closed:1")
	ads._event("ready")
	assert(not ads.available("hammer"))
	assert(ads.show_reward("moves"))
	ads._event("closed:2")
	ads._event("ready")
	assert(ads.show_reward("moves"))
	ads._event("earned:2")
	ads._event("earned:3")
	ads._event("closed:3")
	assert(rewards == ["hammer", "moves"])
	ads.start_attempt()
	ads._event("ready")
	assert(ads.available("moves"))
	ads.free()
	print("Ads callback tests passed")
	quit()
