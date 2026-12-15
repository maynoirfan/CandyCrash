extends RefCounted

const SIZE = 8
const N = SIZE * SIZE

var cells := []
var specials := []
var blocks := []
var moves: int
var score := 0
var progress := 0
var last_combo := 0
var last_cleared := []
var level: Dictionary
var rng := RandomNumberGenerator.new()
var _colors: int
var holes := []
var locks := []
var chocolate := []
var portals := []
var delivery := -1
var score_goal := 0
var cleared_chocolate := false
var lanes := []

func _terrain(config):
	for key in ["holes","locks","chocolate","portals"]:
		for i in config.get(key,[]): get(key).append(int(i))
	delivery=int(config.get("delivery",-1))
	score_goal=int(config.get("score_goal",0))
	for x in 8:
		var lane=[]
		for y in range(7,-1,-1):
			var i=y*8+x
			if not portals.is_empty() and y<4 and x in portals:
				i=y*8+portals[1-portals.find(x)]
			if i not in holes: lane.append(i)
		lanes.append(lane)

func blocked(i):
	return i in holes or i in chocolate or i in locks

func _spread():
	if cleared_chocolate or chocolate.is_empty() or chocolate.size()>=8: return
	for i in chocolate:
		for j in [i+1,i-1,i+8,i-8]:
			if j>=0 and j<64 and abs(j%8-i%8)<=1 and not blocked(j):
				chocolate.append(j)
				return


func _init(config: Dictionary, initial_seed: int = 1):
	level = config
	_terrain(config)
	moves = int(config.moves)
	_colors = int(config.colors)
	rng.seed = initial_seed
	for i in N:
		cells.append(-1)
		specials.append("")
		blocks.append(int(config.blocks[i]) if config.get("blocks", []).size() == N else 0)
	_generate()

func won() -> bool:
	return progress >= level.target and score>=score_goal

func _generate():
	for attempt in 32:
		cells.fill(-1)
		for i in N:
			if i in holes: continue
			var first := rng.randi_range(0, _colors - 1)
			for n in _colors:
				cells[i] = (first + n) % _colors
				if not _match(i):
					break
		if not legal_moves().is_empty():
			return
	# Forced move in an otherwise alternating, match-free board.
	for i in N:
		cells[i] = (i % SIZE + floori(i / float(SIZE))) % _colors
	cells[0] = 0
	cells[1] = 1
	cells[2] = 0
	cells[9] = 0
	for i in holes: cells[i]=-1

func _match(i: int) -> bool:
	var c: int = cells[i]
	if c<0: return false
	var x := i % SIZE
	for d in [1, SIZE]:
		var k: int = x if d == 1 else i >> 3
		if k >= 2 and cells[i-d] == c and cells[i-2*d] == c:
			return true
		if k <= 5 and cells[i+d] == c and cells[i+2*d] == c:
			return true
		if k >= 1 and k <= 6 and cells[i-d] == c and cells[i+d] == c:
			return true
	for dy in [-8, 8]:
		if i + dy < 0 or i + dy >= N or cells[i+dy] != c:
			continue
		for dx in [-1, 1]:
			if x + dx >= 0 and x + dx < SIZE and cells[i+dx] == c and cells[i+dx+dy] == c:
				return true
	return false

func _exchange(a: int, b: int):
	for data in [cells, specials]:
		var temp = data[a]
		data[a] = data[b]
		data[b] = temp

func _combo(a: int, b: int) -> bool:
	return specials[a] == "rainbow" or specials[b] == "rainbow" or (specials[a] != "" and specials[b] != "")

func _legal(a: int, b: int) -> bool:
	if blocked(a) or blocked(b): return false
	if _combo(a,b):
		return true
	if cells[a] == cells[b]:
		return false
	_exchange(a,b)
	var ok := _match(a) or _match(b)
	_exchange(a,b)
	return ok

func legal_moves() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for i in N:
		if i % SIZE < 7 and _legal(i,i+1):
			out.append(Vector2i(i,i+1))
		if i < 56 and _legal(i,i+8):
			out.append(Vector2i(i,i+8))
	return out

func _reset():
	last_cleared = []
	last_combo = 0
	cleared_chocolate=false

func shuffle() -> bool:
	_reset()
	for attempt in 100:
		for i in range(N-1,0,-1):
			var j=rng.randi_range(0,i)
			if i not in holes and j not in holes: _exchange(i,j)
		if not _has_match() and not legal_moves().is_empty():
			return true
	_generate()
	return true

func _has_match() -> bool:
	for i in N:
		if _match(i):
			return true
	return false

func swap(a: int,b: int) -> bool:
	return _swap(a,b,false)

func magic_swap(a: int,b: int) -> bool:
	return _swap(a,b,true)

func _swap(a: int,b: int,free: bool) -> bool:
	if moves <= 0 or won() or mini(a,b) < 0 or maxi(a,b) >= N:
		return false
	if absi(a-b) != SIZE and (absi(a-b) != 1 or a >> 3 != b >> 3):
		return false
	if blocked(a) or blocked(b): return false
	if not free and not _legal(a,b):
		return false
	_reset()
	_exchange(a,b)
	if not free:
		moves -= 1
	if _combo(a,b):
		_combine(a,b)
	_resolve([b,a])
	return true

func hammer(i: int) -> bool:
	if i in holes or i < 0 or i >= N or won() or moves <= 0:
		return false
	_reset()
	_clear([i])
	_resolve([])
	return true

# Each group contains the complete run, including crossing lines or squares.
func _groups() -> Array:
	var groups := []
	for i in N:
		var c = cells[i]
		if c<0: continue
		for d in [1,8]:
			var k: int = i % SIZE if d == 1 else i >> 3
			if k > 0 and cells[i-d] == c:
				continue
			var run := [i]
			for n in range(1,SIZE-k):
				if cells[i+n*d] != c:
					break
				run.append(i+n*d)
			if run.size() >= 3:
				groups.append(run)
		if i < 56 and i % SIZE < 7 and cells[i+1] == c and cells[i+8] == c and cells[i+9] == c:
			groups.append([i,i+1,i+8,i+9])
	var out := []
	while not groups.is_empty():
		var g: Array = groups.pop_back()
		var j := 0
		while j < groups.size():
			if groups[j].any(func(i): return i in g):
				for i in groups.pop_at(j):
					if not g.has(i):
						g.append(i)
				j = 0
			else:
				j += 1
		out.append(g)
	return out

func _kind(g: Array) -> String:
	if g.size() <= 3:
		return ""
	for i in g:
		for d in [1,8]:
			if d == 1 and i % SIZE > 3:
				continue
			if i+d in g and i+2*d in g and i+3*d in g and i+4*d in g:
				return "rainbow"
	if g.size() > 4:
		return "burst"
	if g[0] >> 3 == g[3] >> 3:
		return "row"
	return "col" if g[0] % SIZE == g[3] % SIZE else "spark"

func _resolve(preferred: Array):
	while _has_match():
		var hit := []
		var created := {}
		for group in _groups():
			var kind := _kind(group)
			hit.append_array(group)
			if kind != "":
				var anchor = group[0]
				for p in preferred:
					if p in group:
						anchor = p
						break
				created[anchor] = kind
		_clear(hit,created)
		preferred = []
	if not preferred.is_empty() or last_combo>0: _spread()
	if legal_moves().is_empty():
		var previous := last_cleared
		var combo := last_combo
		shuffle()
		last_cleared = previous
		last_combo = combo

func _area(i: int,rx: int,ry: int) -> Array:
	var result := []
	for j in N:
		if absi(i%8-j%8) <= rx and absi((i>>3)-(j>>3)) <= ry:
			result.append(j)
	return result

func _target() -> int:
	var best := -1
	var choice := 0
	for i in N:
		if i in holes: continue
		var value := rng.randi_range(0,9)
		if level.objective == "collect" and cells[i] == int(level.color):
			value += 10
		if level.objective == "clear" and blocks[i] > 0:
			value += 10
		if value > best:
			best = value
			choice = i
	return choice

func _effect(i: int,kind: String) -> Array:
	match kind:
		"row": return _area(i,8,0)
		"col": return _area(i,0,8)
		"burst": return _area(i,1,1)
		"spark": return [_target()]
		"rainbow": return range(N).filter(func(j): return cells[j] == cells[i])
	return []

func _combine(a: int,b: int):
	var kinds := [specials[a],specials[b]]
	specials[a] = ""
	specials[b] = ""
	var hit := [a,b]
	if "rainbow" in kinds:
		var other := b if kinds[0] == "rainbow" else a
		var kind = kinds[1] if other == b else kinds[0]
		for i in N:
			if kind == "rainbow" or cells[i] == cells[other]:
				hit.append(i)
				if kind != "rainbow" and kind != "":
					specials[i] = kind
	elif "spark" in kinds:
		var target := _target()
		hit.append(target)
		hit += _effect(target,kinds[1] if kinds[0] == "spark" else kinds[0])
	elif kinds.count("burst") == 2:
		hit += _area(b,2,2)
	else:
		var width := kinds.count("burst")
		hit += _area(b,8,width) + _area(b,width,8)
	_clear(hit)

func _clear(hit: Array, created: Dictionary = {}):
	last_combo += 1
	var seen := {}
	while not hit.is_empty():
		var i = hit.pop_back()
		if i in holes or seen.has(i):
			continue
		seen[i] = true
		hit.append_array(_effect(i,specials[i]))
	for i in seen:
		locks.erase(i)
		if i in chocolate:
			chocolate.erase(i)
			cleared_chocolate=true
		if blocks[i] > 0:
			blocks[i] -= 1
			if level.objective == "clear":
				progress += 1
		if created.has(i):
			specials[i] = created[i]
			if level.objective == "special":
				progress += 1
			continue
		score += 50 * mini(last_combo,5)
		if level.objective == "collect" and cells[i] == int(level.color):
			progress += 1
		last_cleared.append(i)
		cells[i] = -1
		specials[i] = ""
	if level.objective == "score":
		progress = score
	for lane in lanes:
		var dst=0
		var start=delivery
		for i in lane:
			if cells[i] != -1:
				_exchange(i,lane[dst])
				dst+=1
			elif delivery>=0 and delivery<56 and delivery%8==i%8 and i>start:
				delivery+=8
				progress+=1
		while dst<lane.size():
			cells[lane[dst]]=rng.randi_range(0,_colors-1)
			dst+=1
