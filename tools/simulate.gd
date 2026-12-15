extends SceneTree

const Board = preload("res://game/engine.gd")
const RECORD = "res://tools/wins.json"

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var record := args.has("record")
	var balance := args.has("balance")
	var wins := {}
	if not (record or balance):
		if not FileAccess.file_exists(RECORD):
			printerr("Generate wins.json with -- record first.")
			quit(1)
			return
		var recorded = JSON.parse_string(FileAccess.get_file_as_string(RECORD))
		if not recorded is Dictionary or recorded.size() != 50:
			printerr("Expected one replay for each of the 50 levels.")
			quit(1)
			return
		wins = recorded
	var failed := []
	for id in range(1, 51):
		var config: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/levels/%02d.json" % id))
		if balance:
			benchmark(config)
			continue
		if record:
			wins[str(id)] = solve(config)
		var game := Board.new(config, config.seed)
		var valid := true
		for pair in wins.get(str(id), []):
			if not game.swap(pair[0], pair[1]):
				valid = false
				break
		if not valid or not game.won():
			failed.append(id)
		elif record:
			print("%02d: %d/%d moves, %d points" % [id, config.moves - game.moves, config.moves, game.score])
	if failed:
		printerr("Missing or invalid wins: ", failed)
		quit(1)
		return
	if record:
		FileAccess.open(RECORD, FileAccess.WRITE).store_line(JSON.stringify(wins))
	if not balance:
		print("Verified 50 wins using ordinary swaps only.")
	quit()

# Try the swap with the greatest immediate objective progress, then score.
# Retry with different tie breaks and occasional exploration on stubborn boards.
func solve(config: Dictionary) -> Array:
	var random := RandomNumberGenerator.new()
	random.seed = config.seed
	for attempt in 8:
		var game := Board.new(config, config.seed)
		var trial := Board.new(config, config.seed)
		var path := []
		while game.moves > 0:
			var choices := game.legal_moves()
			if choices.is_empty():
				break
			var best := choices[0]
			var high := -1
			for pair in choices:
				trial.locks=game.locks.duplicate()
				trial.chocolate=game.chocolate.duplicate()
				trial.delivery=game.delivery
				trial.cells = game.cells.duplicate()
				trial.blocks = game.blocks.duplicate()
				trial.specials = game.specials.duplicate()
				trial.rng.state = game.rng.state
				trial.moves = game.moves
				trial.progress = game.progress
				trial.score = game.score
				if not trial.swap(pair.x, pair.y):
					continue
				var merit := 2000 * (trial.progress - game.progress) + trial.score + random.randi_range(0, 50 + attempt * 100)
				if merit > high:
					high = merit
					best = pair
			if attempt > 0 and random.randf() < 0.12:
				best = choices[random.randi_range(0, choices.size()-1)]
			if not game.swap(best.x, best.y):
				break
			path.append([best.x, best.y])
			if game.won():
				return path
	return []

# Baseline difficulty proxy: random legal swaps on the published starting board.
func benchmark(config: Dictionary) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = config.seed
	var victories := 0
	for run in 10:
		var game := Board.new(config, config.seed)
		while game.moves > 0 and not game.won():
			var choices := game.legal_moves()
			if choices.is_empty():
				break
			var pair := choices[random.randi_range(0, choices.size()-1)]
			if not game.swap(pair.x, pair.y):
				break
		if game.won():
			victories += 1
	print("%02d: %d/10 random wins" % [config.id, victories])
