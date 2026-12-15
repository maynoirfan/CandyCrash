extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	if not OS.get_user_data_dir().begins_with("/tmp/"):
		printerr("Use an isolated HOME under /tmp")
		quit(1)
		return
	var g=load("res://ui/main.tscn").instantiate()
	root.add_child(g)
	g.audio.music.stop()
	g.d.music=false
	g.d.sound=false
	g.d.motion=false
	g.d.stars={}
	g.d.scores={}
	g.d.tutorial=true
	for a in ["home","daily","settings","help","privacy","map","level1","start","resume","pause","resume"]:
		g.activate(a)
		await process_frame
		await process_frame
	var wins=JSON.parse_string(FileAccess.get_file_as_string("res://tools/wins.json"))
	for n in range(1,51):
		if n>1:
			g.activate("next")
			g.activate("start")
		for pair in wins[str(n)]:
			g.perform(int(pair[0]),int(pair[1]))
		if g.screen!="win":
			printerr("Failed to complete level ",n)
			quit(1)
			return
		await process_frame
	var saved=load("res://ui/save.gd").new()
	saved.load_progress()
	if saved.data.stars.size()!=50:
		quit(1)
		return
	g.activate("map")
	g.preview(1)
	g.activate("start")
	g.d.motion=true
	await g.perform(51,59)
	g.queue_free()
	await process_frame
	print("UI campaign + persistence + animation OK")
	quit()
