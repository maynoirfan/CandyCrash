extends Node2D

const INK = Color("40245f")
const PLUM = Color("542982")
const PINK = Color("de2873")
const MINT = Color("087d74")
const GOLD = Color("ffcd50")
const WHITE = Color.WHITE
const WORLDS = ["Sugar Garden","Jelly Lagoon","Chocolate Canyon","Frosting Peaks","Rainbow Carnival"]
const COLORS = ["red","blue","yellow","purple","green","orange"]
const SPECIAL = {"row":"↔","col":"↕","spark":"★","burst":"✹","rainbow":"✿","":""}
const STOCK = ["Hammer","Swap","Shuffle","Rocket","Rainbow"]
const PUFF = preload("res://assets/puff.svg")
var font = preload("res://ui/title.ttf")
var storage = preload("res://ui/save.gd").new()
var audio = preload("res://ui/sound.gd").new()
var ads = preload("res://services/ads/ads.gd").new()
var d
var screen = "home"
var world = 0
var number = 1
var level
var game
var art = []
var worlds = []
var buttons = []
var picked = -1
var down = -1
var tool = -1
var gift = 0
var start_boost = -1
var phase = 0.0
var particles = []
var busy = false
var hints = []
var idle = 0.0
var sprites = []
var move_t = 0.0
var ad_pending = false

func _ready():
	storage.load_progress()
	d = storage.data
	for i in 6:
		art.append(load("res://assets/%d.svg"%i))
	for i in 5:
		worlds.append(load("res://assets/world%d.svg"%(i+1)))
	add_child(audio)
	if d.music: audio.music.play()
	ads.earned.connect(reward)
	ads.changed.connect(queue_redraw)
	ads.closed.connect(func(): ad_pending=false; queue_redraw())
	add_child(ads)
	world = int((unlocked()-1)/10.0)

func unlocked():
	for i in range(1,51):
		if not d.stars.has(str(i)): return i
	return 50

func box(r:Rect2,c:Color,radius=26,shadow=0):
	var style = StyleBoxFlat.new()
	style.bg_color = c
	style.set_corner_radius_all(radius)
	if shadow:
		style.shadow_size=2
		style.shadow_color=Color(0.19,0.06,0.30,0.25)
		style.shadow_offset=Vector2(0,shadow)
	draw_style_box(style,r)

func label(s,x,y,size=30,col=INK,outline=0):
	var w = font.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var p = Vector2(x-w/2.0,y+size*0.34)
	if outline:
		draw_string_outline(font,p,str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size,outline,INK)
	draw_string(font,p,str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)

func btn(s,y,action,x=360,w=492,c=PINK,h=80,size=30):
	var r = Rect2(x-w/2.0,y-h/2.0,w,h)
	box(Rect2(r.position+Vector2(0,6),r.size),c.darkened(.29),h/2,3)
	box(r,c,h/2)
	box(Rect2(r.position+Vector2(14,5),Vector2(w-28,h*.36)),Color(1,1,1,.10),h/4)
	label(s,x,y,size,WHITE)
	if action!="": buttons.append([r,action])

func card(y,h):
	box(Rect2(48,y,624,h),Color("fff7ed"),44,10)

func candy(i,x,y,s):
	if i>=0: draw_texture_rect(art[i],Rect2(x-s/2.0,y-s/2.0,s,s),false)

func _process(dt):
	phase+=dt
	if screen=="play" and not busy:
		idle+=dt
		if idle>6 and hints.is_empty():
			var legal=game.legal_moves()
			if not legal.is_empty(): hints=[legal[0].x,legal[0].y]
			queue_redraw()
	for p in particles:
		p[0]+=p[1]*dt
		p[1].y+=1150*dt
		p[2]-=dt
	if not particles.is_empty():
		particles=particles.filter(func(p): return p[2]>0)
		queue_redraw()
	if d.motion and (screen in ["home","map"] or busy): queue_redraw()

func puff(x: float, y: float, size: float) -> void:
	var t: float = phase if d.motion else 0.0
	draw_set_transform(Vector2(x,y+6*sin(t*2.4)),sin(t*1.7)*0.08)
	draw_texture_rect(PUFF,Rect2(-size/2,-size*0.46,size,size*0.92),false)
	draw_set_transform(Vector2.ZERO)

func draw_goal(y: int, size: int) -> void:
	var text: String = goal()
	var offset := 26 if level.objective=="collect" else 0
	var width := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	while width+2*offset>556 and size>16:
		size-=1
		width=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	if offset:
		candy(int(level.color),360-width/2,y,42)
	label(text,360+offset,y,size,INK)

func _draw():
	buttons.clear()
	var pan := 0.0
	if d.motion and screen in ["home","map"]:
		pan = 10*sin(phase*0.52)
	draw_texture_rect(worlds[world],Rect2(-10+pan,-18,740,1316),false)
	match screen:
		"home":
			var drift=sin(phase*2)*9 if d.motion else 0.0
			puff(360,171,218)
			for i in 4:
				candy([0,1,2,4][i],[90,194,526,630][i],207+abs(1.5-i)*31+drift,106)
			label("Candy",360,365+drift,132,WHITE,28)
			label("Crash",360,497+drift,142,GOLD,28)
			btn("Play",715,"map",360,400,PINK,110,48)
			btn("Daily gift",868,"daily",360,400,MINT)
			btn("How to play",983,"help",360,400,PLUM)
			btn("Settings",1098,"settings",360,400,PLUM)
		"map":
			puff(584,277,132)
			label(WORLDS[world],360,105,51,WHITE,14)
			label("WORLD  %d  /  5"%(world+1),360,176,24,GOLD,8)
			var last=Vector2.ZERO
			for i in 10:
				var id=world*10+i+1
				var p=Vector2(360+180*sin(i*1.14),1012-i*83)
				if i: draw_line(last,p,Color("fff4cf"),24,true)
				last=p
			for i in 10:
				var id=world*10+i+1
				var p=Vector2(360+180*sin(i*1.14),1012-i*83)
				var open=id<=unlocked()
				btn(str(id),p.y,"level%d"%id if open else "",p.x,112,(PINK if id==unlocked() else MINT) if open else Color("766a90"),74)
				if d.stars.has(str(id)): label("★".repeat(int(d.stars[str(id)])),p.x,p.y+40,24,GOLD,7)
			if world>0: btn("‹",1165,"previous",111,100,PLUM)
			if world<4: btn("›",1165,"nextworld",609,100,PLUM)
			btn("Home",1165,"home",360,310,PLUM)
		"preview":
			card(180,901)
			label("Level %d"%number,360,275,62)
			draw_goal(374,28)
			label(terrain_tip(),360,415,21,MINT)
			label("%d moves   •   Best %d"%[level.moves,d.scores.get(str(number),0)],360,455,26)
			label("Start with a boost",360,570,27)
			for i in [3,4]:
				btn("%s ×%d"%[STOCK[i],d.stock[i]],656,"boost%d"%i,222+(i-3)*276,258,MINT if start_boost==i else PLUM,77,25)
			if gift: label("Bonus hammer ready",360,780,27,MINT)
			elif ads.available("hammer"): btn("Watch ad  +1 hammer",780,"adhammer",360,488,MINT,76,26)
			btn("Play",938,"start",360,426,PINK,100,42)
			btn("Back",1160,"map",360,280,PLUM)
		"play": board()
		"pause","loss","win","guide": dialog()
		_: info()
	for p in particles: draw_circle(p[0],max(2,p[2]*12),p[3])

func terrain_tip():
	if level.delivery>=0: return "Clear below the gold token to drop it."
	if not level.portals.is_empty(): return "Blue portals cross the two falling lanes."
	if not level.chocolate.is_empty(): return "Match on chocolate to stop it spreading."
	if not level.locks.is_empty(): return "Match on locks to free the candy."
	if level.objective=="special": return "Make lines of four, squares or bigger groups."
	if level.objective=="clear": return "Match on ice to break a layer."
	return ""

func goal():
	var extra=" + %d pts"%level.score_goal if level.score_goal else ""
	return primary_goal()+extra

func primary_goal():
	match level.objective:
		"delivery": return "Drop the token 5 rows"
		"collect": return "Collect %d %s"%[level.target,COLORS[int(level.color)]]
		"clear": return "Clear %d layers"%level.target
		"special": return "Make %d specials"%level.target
	return "Score %d points"%level.target

func center(i):
	return Vector2(73+(i%8)*82,327+int(i/8.0)*82)

func tile(p):
	var q=p-Vector2(32,286)
	if q.x<0 or q.y<0 or q.x>=656 or q.y>=656: return -1
	return int(q.x/82)+8*int(q.y/82)

func board():
	box(Rect2(26,59,668,201),Color("fff7ed"),35,8)
	label("Level %d"%number,150,112,34)
	label("%d moves"%game.moves,423,112,33,PINK)
	btn("Ⅱ",111,"pause",627,84,PLUM,68)
	draw_goal(177,26)
	box(Rect2(68,214,584,22),Color("e4d5ee"),11)
	var pct=clampf(float(game.progress)/level.target,0,1)
	if pct>0: box(Rect2(68,214,584*pct,22),MINT,11)
	box(Rect2(20,274,680,680),INK,35,9)
	for i in 64:
		var p=center(i)
		if i in game.holes: continue
		var col=Color("6d4895") if (i+int(i/8.0))%2 else Color("603c86")
		if i in hints: col=MINT
		if i==picked: col=GOLD
		box(Rect2(p-Vector2(39,39),Vector2(78,78)),col,15)
		if not sprites.is_empty(): continue
		piece(i,p,game.cells[i],game.specials[i],game.blocks[i])
	for s in sprites: piece(s[0],s[1].lerp(s[2],move_t),s[3],s[4],s[5])
	for i in game.locks:
		var p=center(i)
		draw_line(p-Vector2(28,28),p+Vector2(28,28),GOLD,8,true)
		draw_line(p-Vector2(-28,28),p+Vector2(-28,28),GOLD,8,true)
	for i in game.chocolate:
		var p=center(i)
		box(Rect2(p-Vector2(37,37),Vector2(74,74)),Color("7a351dbf"),16)
		label("×",p.x,p.y,40,WHITE,6)
	for x in game.portals:
		var p=center(x+24)
		draw_arc(p+Vector2(0,41),16,0,TAU,32,Color.AQUA,8,true)
	if game.delivery>=0:
		var p=center(game.delivery)
		draw_arc(p,33,0,TAU,36,GOLD,9,true)
		label("↓",p.x,p.y,40,GOLD,6)
	label("%d / %d     •     Score %d"%[game.progress,level.target,game.score],360,1007,31,WHITE,9)
	for i in 3:
		btn("%s ×%d"%[STOCK[i],d.stock[i]+(gift if i==0 else 0)],1115,"use%d"%i,137+223*i,208,MINT if tool==i else PLUM,86,24)
	if tool>=0: label(["Tap a candy","Swap neighbors","Shuffle"][tool],360,1210,27,WHITE,7)

func piece(_i,p,color,special,layers):
	candy(color,p.x,p.y,76)
	if special!="": label(SPECIAL.get(special,"★"),p.x,p.y,40,WHITE,8)
	if layers>0:
		box(Rect2(p-Vector2(38,38),Vector2(76,76)),Color(.68,.91,1,.42),13)
		label(str(layers),p.x+21,p.y+19,25,WHITE,6)

func dialog():
	card(228,810)
	var title={"win":"Sweet success!","pause":"Paused","loss":"Out of moves","guide":"First steps"}
	label(title[screen],360,354,54,PINK)
	if screen=="guide":
		for i in 3: candy(0,254+i*106,484,106)
		label("Swap two neighbors to line up",360,601,29)
		label("three candies of the same color.",360,652,29)
		label("Try the highlighted move.",360,752,29,MINT)
		btn("Got it",900,"resume")
		return
	if screen=="win":
		label("★".repeat(int(d.stars[str(number)])),360,490,85,GOLD,9)
		label("%d points"%game.score,360,611,41)
		btn("Next level" if number<50 else "All worlds complete",760,"next" if number<50 else "map")
	else:
		draw_goal(477,30)
		label("%d / %d"%[game.progress,level.target],360,555,40)
		if screen=="pause": btn("Resume",677,"resume")
		elif ads.available("moves"): btn("Watch ad  +5 moves",677,"admoves")
		btn("Try again",805,"retry",360,492,MINT)
	btn("Level map",930,"map",360,492,PLUM)

func info():
	card(120,940)
	label({"settings":"Settings","daily":"Daily gift","help":"How to play","privacy":"Privacy"}[screen],360,225,51)
	match screen:
		"daily":
			candy(2,360,479,271)
			label("One bonus hammer each day",360,723,31)
			if today()>d.day: btn("Collect",888,"claim")
			else: label("Collected today",360,888,34,MINT)
		"settings":
			var i=0
			for k in ["music","sound","motion","vibration"]:
				btn(k.capitalize()+("   On" if d[k] else "   Off"),362+115*i,k,360,470,MINT if d[k] else PLUM)
				i+=1
			btn("Privacy",833,"privacy")
			if ads.privacy_required(): btn("Ad preferences",958,"consent",360,492,PLUM)
		_:
			var lines=["Tap two neighbors or swipe.","Match 3 to clear candies.","Match 4 for a line rocket.","Make a square for a spark.","An L or T creates a burst.","Match 5 for a rainbow.","Swap specials to combine.","Clear ice by matching on it.","Hammer breaks one piece.","Swap costs no move.","Shuffle rearranges candies."]
			if screen=="privacy":
				lines=["Progress stays on this device.","No game account is required.","Optional ads use Google AdMob.","Google may collect identifiers,","IP address and ad interactions.","Use Ad preferences in Settings","where available to review choices.","Tap below for Google's policy."]
				btn("Google privacy policy",922,"policy",360,510,MINT)
			for i in lines.size(): label(lines[i],360,343+60*i,27)
	btn("Back",1161,"settings" if screen=="privacy" else "home",360,310,PLUM)

func today():
	return int(Time.get_unix_time_from_system()/86400.0)

func preview(n):
	number=n
	world=int((n-1)/10.0)
	level=JSON.parse_string(FileAccess.get_file_as_string("res://data/levels/%02d.json"%n))
	start_boost=-1
	gift=0
	screen="preview"
	ads.start_attempt()

func activate(a):
	if d.sound: audio.play_note(.92)
	if a.begins_with("level"): preview(int(a.substr(5)))
	elif a.begins_with("boost"):
		var i=int(a.substr(5))
		if d.stock[i]>0: start_boost=-1 if start_boost==i else i
	elif a.begins_with("use"):
		var i=int(a.substr(3))
		if d.stock[i]+(gift if i==0 else 0)>0:
			picked=-1
			tool=-1 if tool==i else i
			if tool==2: perform(-1,-1)
	else:
		match a:
			"start":
				game=preload("res://game/engine.gd").new(level,int(level.seed))
				if start_boost>=0:
					game.specials[27]="row" if start_boost==3 else "rainbow"
					d.stock[start_boost]-=1
				picked=-1
				tool=-1
				idle=0
				hints=[]
				screen="guide" if d.tutorial else "play"
				d.tutorial=false
				storage.save()
			"music","sound","motion","vibration":
				d[a]=not d[a]
				if a=="music":
					if d.music: audio.music.play()
					else: audio.music.stop()
				storage.save()
			"claim":
				if today()>d.day:
					d.day=today()
					d.stock[0]+=1
					storage.save()
			"nextworld": world+=1
			"previous": world-=1
			"resume":
				if screen=="guide": idle=6
				screen="play"
			"retry": preview(number)
			"next": preview(number+1)
			"adhammer","admoves":
				ad_pending=ads.show_reward(a.substr(2))
			"consent": ads.show_privacy()
			"policy": OS.shell_open("https://policies.google.com/privacy")
			_: screen=a
	queue_redraw()

func reward(which):
	if which=="hammer" and screen=="preview": gift=1
	if which=="moves" and screen=="loss":
		game.moves+=5
		screen="play"
	queue_redraw()

func _notification(what):
	if what==NOTIFICATION_APPLICATION_PAUSED and screen=="play" and not busy:
		screen="pause"
		down=-1
		queue_redraw()

func _input(event):
	if busy or ad_pending: return
	if event.is_action_pressed("ui_cancel"):
		if screen=="play": activate("pause")
		elif screen=="pause": activate("resume")
		elif screen!="home": activate("home")
		return
	if not event is InputEventMouseButton or event.button_index!=MOUSE_BUTTON_LEFT: return
	var p=event.position
	if event.pressed:
		down=-1
		for b in buttons:
			if b[0].has_point(p):
				activate(b[1])
				return
		if screen=="play": down=tile(p)
	elif screen=="play" and down>=0:
		var i=down
		down=-1
		var j=tile(p)
		hints=[]
		idle=0
		if tool==0: perform(i,-1)
		elif j>=0 and j!=i:
			var diff=p-center(i)
			var step=signi(j%8-i%8) if abs(diff.x)>abs(diff.y) else 8*signi(int(j/8.0)-int(i/8.0))
			perform(i,i+step)
		elif picked>=0 and picked!=i: perform(picked,i)
		else: picked=-1 if picked==i else i
		queue_redraw()

func animate(duration):
	move_t=0.0
	var tween=create_tween()
	tween.tween_property(self,"move_t",1.0,duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tween.finished
	sprites.clear()

func perform(i,j):
	busy=true
	picked=-1
	if d.motion and i>=0 and j>=0:
		for k in 64:
			var target=j if k==i else (i if k==j else k)
			sprites.append([k,center(k),center(target),game.cells[k],game.specials[k],game.blocks[k]])
		await animate(.13)
	var valid=false
	match tool:
		0: valid=game.hammer(i)
		1: valid=game.magic_swap(i,j)
		2: valid=game.shuffle()
		_: valid=game.swap(i,j)
	if valid:
		if tool>=0:
			if tool==0 and gift>0: gift-=1
			else: d.stock[tool]-=1
			storage.save()
			tool=-1
		if d.sound: audio.play_note(minf(1.8,1+game.last_combo*.09))
		if d.vibration and OS.get_name()=="Android": Input.vibrate_handheld(25)
		if d.motion:
			for k in game.last_cleared: confetti(center(k),4)
			for k in 64:
				var offset=0
				for l in game.last_cleared:
					if l%8==k%8 and l>=k: offset+=1
				sprites.append([k,center(k)-Vector2(0,min(offset,2)*41),center(k),game.cells[k],game.specials[k],game.blocks[k]])
			await animate(.21)
		if game.won():
			var stars=1+int(game.score>=level.star_scores[1])+int(game.score>=level.star_scores[2])
			var key=str(number)
			if not d.stars.has(key) and number%3==0: d.stock[number%5]+=1
			d.stars[key]=max(stars,d.stars.get(key,0))
			d.scores[key]=max(game.score,d.scores.get(key,0))
			storage.save()
			screen="win"
			if d.motion: confetti(Vector2(360,485),90)
		elif game.moves<=0: screen="loss"
	elif d.motion and i>=0 and j>=0:
		for k in 64:
			var from=j if k==i else (i if k==j else k)
			sprites.append([k,center(from),center(k),game.cells[k],game.specials[k],game.blocks[k]])
		await animate(.13)
	busy=false
	queue_redraw()

func confetti(p,count):
	for k in count:
		particles.append([p,Vector2(randf_range(-340,340),randf_range(-540,50)),randf_range(.35,.86),[GOLD,WHITE,PINK,Color.AQUA].pick_random()])
