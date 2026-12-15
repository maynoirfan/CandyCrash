extends SceneTree

const Board = preload("res://game/engine.gd")
var failed := false

func check(condition: bool, label: String):
	if not condition:
		push_error(label)
		failed = true

func _init():
	var config := {"colors": 5,"objective":"score","moves":12,"target":999999}
	for n in 100:
		var game = Board.new(config,n)
		var twin = Board.new(config,n)
		check(game.cells == twin.cells,"reproducible seed")
		check(not game._has_match(),"clean board")
		var before = game.cells.duplicate()
		check(not game.swap(7,8) and game.cells == before,"no row wrapping")
		check(not game.swap(-1,8),"invalid index")
		while game.moves > 0:
			var legal = game.legal_moves()
			if legal.is_empty():
				check(false,"dead board")
				break
			var pair = legal[n % legal.size()]
			var old = game.score
			if not game.swap(pair.x,pair.y):
				check(false,"rejected move")
				break
			check(game.score > old and game.progress == game.score,"score")
			check(not game._has_match() and -1 not in game.cells,"cascade settled")
		check(not game.swap(0,1),"out of moves")
	var b = Board.new(config,11)
	check(b._kind([0,1,2,3]) == "row","row")
	check(b._kind([0,8,16,24]) == "col","col")
	check(b._kind([0,8,16,24,32]) == "rainbow","rainbow")
	check(b._kind([0,1,8,9]) == "spark","square")
	check(b._kind([0,1,2,9,17]) == "burst","T")
	for first in ["row","col","spark","burst","rainbow"]:
		for second in ["row","col","spark","burst","rainbow"]:
			b = Board.new(config,2)
			b.specials[27] = first
			b.specials[28] = second
			check(b.swap(27,28),"combination")
			check(b.moves == 11 and b.score > 0 and not b._has_match(),"combo settled")
			if first == "rainbow" and second == "rainbow":
				check(b.last_cleared.size() >= 64,"double rainbow")
	var layers := []
	layers.resize(64)
	layers.fill(2)
	b = Board.new({"colors":6,"objective":"clear","moves":20,"blocks":layers,"target":128},1)
	check(b.hammer(7) and b.blocks[7] <= 1 and b.progress >= 1,"hammer")
	check(b.magic_swap(0,1) and b.moves == 20,"free swap")
	check(b.shuffle() and not b._has_match() and not b.legal_moves().is_empty(),"shuffle")
	b = Board.new(config,99)
	var initial_board = b.cells.duplicate()
	var original_rng = b.rng.state
	for i in 56:
		if not b._legal(i,i+8):
			check(not b.swap(i,i+8), "invalid adjacent swap")
			check(b.cells == initial_board and b.moves == 12 and b.rng.state == original_rng, "rollback")
			break
	b = Board.new({"colors":4,"objective":"collect","moves":2,"target":1,"color":0},23)
	check(b.hammer(b.cells.find(0)) and b.won(), "collect")
	check(not b.hammer(0) and not b.swap(0,1), "stop after win")
	b = Board.new({"colors":4,"objective":"special","moves":2,"target":1},23)
	# Force a horizontal line via a single vertical swap.
	b.cells[0] = 1
	b.cells[1] = 1
	b.cells[2] = 2
	b.cells[3] = 1
	b.cells[10] = 1
	check(b.swap(10,2) and b.won(), "special created")
	print("Engine tests: ", "FAIL" if failed else "PASS")
	quit(1 if failed else 0)
