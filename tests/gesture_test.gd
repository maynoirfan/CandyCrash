extends SceneTree

func _initialize():
	run.call_deferred()

func pointer(g: Node, pos: Vector2, pressed: bool):
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = pos
	event.pressed = pressed
	g._input(event)

func run():
	if not OS.get_user_data_dir().begins_with("/tmp/"):
		printerr("Use an isolated HOME under /tmp")
		quit(1)
		return
	var g = load("res://ui/main.tscn").instantiate()
	g.storage.data.music = false
	root.add_child(g)
	g.audio.music.stop()
	g.d.motion = false
	g.d.tutorial = false
	g.d.sound = false
	g.preview(1)
	for swipe in [true,false]:
		g.activate("start")
		await process_frame
		await process_frame
		var pair = g.game.legal_moves()[0]
		var a = g.center(pair.x)
		var b = g.center(pair.y)
		var moves = g.game.moves
		pointer(g, Vector2.ZERO, true)
		pointer(g, a, false)
		if g.game.moves != moves or g.picked != -1:
			push_error("Off-board press selected a tile")
			quit(1)
			return
		pointer(g, a, true)
		if not swipe:
			pointer(g, a, false)
			pointer(g, b, true)
		pointer(g, b, false)
		if g.game.moves != moves - 1 or g.picked != -1:
			push_error("Expected one move, swipe=%s" % swipe)
			quit(1)
			return
	g.queue_free()
	await process_frame
	print("Board swipe and tap pair PASS")
	quit()
