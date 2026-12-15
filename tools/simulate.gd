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
			if not benchmark(config):
				failed.append(id)
			continue
		if record:
			wins[str(id)] = solve(config)
		var game := Board.new(config, config.seed)
		var valid := lanes_valid(game)
		for pair in wins.get(str(id), []):
			if not game.swap(pair[0], pair[1]):
				valid = false
				break
		if not valid or not game.won():
			failed.append(id)
		elif record:
			print("%02d: %d/%d moves, %d points" % [id, config.moves - game.moves, config.moves, game.score])
	if failed:
		printerr("Invalid benchmark states: " if balance else "Missing or invalid wins: ", failed)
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
func benchmark(config: Dictionary) -> bool:
	var random := RandomNumberGenerator.new()
	random.seed = config.seed
	var victories := 0
	var blocked_by_score := 0
	var peak_chocolate := 0
	for run in 10:
		var game := Board.new(config, config.seed)
		var waiting := false
		while game.moves > 0 and not game.won():
			var choices := game.legal_moves()
			if choices.is_empty():
				return false
			var pair := choices[random.randi_range(0, choices.size()-1)]
			if game.blocked(pair.x) or game.blocked(pair.y):
				return false
			var old_delivery: int = game.delivery
			var old_locks: Array = game.locks.duplicate()
			if not game.swap(pair.x, pair.y):
				return false
			if game.chocolate.size() > 8 or game.delivery < old_delivery:
				return false
			for lock in game.locks:
				if not old_locks.has(lock):
					return false
			for i in game.holes:
				if game.cells[i] != -1:
					return false
			if game.delivery >= 0 and game.delivery != config.delivery + 8 * game.progress:
				return false
			peak_chocolate = maxi(peak_chocolate, game.chocolate.size())
			if game.progress >= config.target and game.score < game.score_goal:
				waiting = true
		if game.won():
			victories += 1
		if waiting:
			blocked_by_score += 1
	print("%02d: %d/10 random wins, %d delayed by score, peak chocolate %d" % [
		config.id, victories, blocked_by_score, peak_chocolate])
	return true

# Lanes must partition all playable slots and descend through the portal pair.
func lanes_valid(game: Board) -> bool:
	var seen := {}
	for col in 8:
		var last_row := 8
		for index in game.lanes[col]:
			var row := int(index) >> 3
			if seen.has(index) or index in game.holes or row >= last_row:
				return false
			var expected: int = col
			if row < 4 and col in game.portals:
				expected = game.portals[0] + game.portals[1] - col
			if index % 8 != expected:
				return false
			last_row = row
			seen[index] = true
	return seen.size() + game.holes.size() == 64
