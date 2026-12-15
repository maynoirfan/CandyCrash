extends SceneTree

func board(n):
	var cfg=JSON.parse_string(FileAccess.get_file_as_string("res://data/levels/%02d.json"%n))
	return preload("res://game/engine.gd").new(cfg,int(cfg.seed))

func _initialize():
	var b=board(38)
	assert(b.cells[0]==-1 and not b.hammer(0))
	assert(not b.magic_swap(18,19))
	assert(b.hammer(18) and not b.blocked(18))
	for i in 5:
		b.shuffle()
		for k in b.holes: assert(b.cells[k]==-1)
	b=board(25)
	assert(b.blocked(27))
	b._spread()
	assert(b.chocolate.size()==3)
	assert(b.hammer(27) and not b.blocked(27))
	b=board(41)
	assert(b.lanes[2]==[58,50,42,34,29,21,13,5])
	b.progress=b.level.target
	assert(not b.won())
	b.score=b.score_goal
	assert(b.won())
	b=board(37)
	assert(b.hammer(59) and b.delivery>=27 and b.progress>0)
	print("Terrain tests passed")
	quit()
