extends "res://scripts/storybook/art.gd"

const PALETTE := ["ed5385","ffac45","53bd88","599eef","a477d5","ffda53","53ddd3","945a54"]
var village: Control
var mode: String
var marks: Array = []
var color := 0
var drawing := false
var coloring := false
var wings := []
var touch_id := -1
var heading: Label
var paper: Control
var swatches: Array[Button] = []
var garden := [0,0,0,0,0]
var pots := [0,1,2,3,4]
const SHEET := Rect2(146,106,908,370)


func setup(host: Control, activity: String) -> void:
	village = host
	mode = activity
	var names := {"cake":"Ukrasi tortu", "beads":"Niži perlice", "garden":"Posadi cvet", "paint":"Crtaj prstom"}
	heading = village.label(names[mode],Vector2(600,57))
	village.tool("wipe",Vector2(1120,58),reset,Color("8569b6"))
	village.tool("done",Vector2(1102,549),finish,Color("178277"))
	paper = Control.new()
	paper.position = SHEET.position
	paper.size = SHEET.size
	village.board.add_child(paper)
	paper.gui_input.connect(_touch)
	var count := PALETTE.size() if mode == "paint" else 5
	for i in count:
		var b: Button = village.button("color"+str(i),Vector2(201+i*112 if mode == "paint" else 315+i*142,548),pick.bind(i),Color(PALETTE[i]),Vector2(99 if mode == "paint" else 121,92))
		b.pivot_offset = b.size/2
		swatches.append(b)
		if mode == "garden":
			village.icon(b,"garden",b.size/2,0.94,CREAM)
		elif mode == "cake":
			village.icon(b,["heart","trail","garden","bow","beads"][i],b.size/2,0.85,CREAM)
		else:
			village.icon(b,"done",b.size/2,0.78)
	pick(0,false)
	if mode == "paint":
		friends = friend_keys()
		marks = village.sketch
		village.tool("book",Vector2(217,58),_gallery,Color("178277"))
		village.tool("back",Vector2(77,281),_turn_sheet.bind(-1))
		village.tool("next",Vector2(1123,281),_toggle_coloring)
	if mode == "garden":
		garden = Game.home.get("garden",garden).duplicate()
		pots = Game.home.get("pots",pots).duplicate()


func pick(i: int, sound := true) -> void:
	color = i
	for j in swatches.size():
		var active := j == color
		swatches[j].scale = Vector2.ONE * (1.1 if active else 0.92)
		if mode in ["paint","beads"]: swatches[j].get_child(0).visible = active
	if sound:
		if mode == "beads": _bead()
		else: Audio.play("star")


const TITLES := ["Crtaj prstom","Oboji leptira","Oboji ribicu","Oboji cvet"]
const SAVES := ["","wings","fish_colors","petals"]
const Portrait := preload("res://scripts/storybook/portrait.gd")
var portrait: Portrait
var friends: Array = []
var save_key := ""
var page := 0
var regions: Array[Rect2] = []


# Svako polje koristi isti centar i poluprečnike za crtanje i dodir.
func _region(x: float, y: float, rx: float, ry: float) -> void:
	regions.append(Rect2(x,y,rx,ry))


static func friend_keys() -> Array:
	var keys := []
	for level in Game.LEVELS: keys.append(level.friend)
	keys.append_array(Game.BABIES.keys())
	return keys


func _gallery() -> void:
	village.sheet = page
	village.gallery_page = page / 10
	village.show_page("gallery")


func open_friend(key: String) -> void:
	var index := friends.find(key)
	if index >= 0: _turn_sheet(TITLES.size()+index-page)


func _turn_sheet(direction: int) -> void:
	if portrait:
		portrait.hide()
		portrait.queue_free()
		portrait = null
	page = posmod(page + direction,TITLES.size()+friends.size())
	coloring = page != 0
	if page < TITLES.size():
		heading.text = TITLES[page]
		save_key = SAVES[page]
	else:
		var key: String = friends[page-TITLES.size()]
		save_key = "paint_"+key
		heading.text = village.FRIENDS[key][0]
		portrait = Portrait.new()
		portrait.palette = PALETTE
		portrait.prepare(key)
		add_child(portrait)
	drawing = false
	touch_id = -1
	regions.clear()
	if page == 1:
		for i in 8:
			regions.append(Rect2(_wing_center(i),_wing_size(i)))
	elif page == 2:
		_region(800,233,87,67)
		_region(800,347,87,67)
		_region(583,187,95,59)
		_region(583,391,95,59)
		_region(558,289,204,115)
		_region(666,289,53,81)
		_region(558,289,44,74)
		_region(309,223,32,32)
		_region(244,305,40,40)
		_region(217,190,28,28)
	elif page == 3:
		for i in 8:
			var p := Vector2(600,290)+Vector2.UP.rotated(i*PI/4)*109
			_region(p.x,p.y,53,53)
		_region(600,290,71,71)
		for x in [314,886]:
			_region(x,258,76,47)
			_region(x,364,58,39)
	if coloring:
		var count := portrait.shapes.size() if portrait else regions.size()
		wings = Game.home.get(save_key,[]).duplicate()
		if wings.size() != count:
			wings.resize(count)
			wings.fill(-1)
		else:
			for i in count: wings[i] = clampi(int(wings[i]),-1,PALETTE.size()-1)
		if portrait: portrait.fills = wings
	Audio.play("star")
	queue_redraw()


func _toggle_coloring() -> void:
	_turn_sheet(1)


func _save_colors() -> void:
	Game.remember(save_key,wings.duplicate())
	if portrait: portrait.queue_redraw()


func reset() -> void:
	if coloring:
		wings.fill(-1)
		_save_colors()
	elif mode == "paint" and not marks.is_empty():
		marks.pop_back()
	elif mode == "garden":
		garden.fill(0)
		Game.remember("garden",garden)
	else:
		marks.clear()
	queue_redraw()


func finish() -> void:
	if mode == "paint": village.back()
	else: village.show_page("village")
	village.celebrate()


func _touch(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		drawing = event.pressed
		if drawing: stamp(event.position + SHEET.position)
	elif event is InputEventScreenTouch:
		if event.pressed and touch_id == -1:
			touch_id = event.index
			stamp(event.position + SHEET.position)
		elif not event.pressed and event.index == touch_id:
			touch_id = -1
	elif mode == "paint" and not coloring and ((event is InputEventMouseMotion and drawing) or (event is InputEventScreenDrag and event.index == touch_id)):
		if not marks.is_empty():
			var pts: PackedVector2Array = marks[-1].points
			var p: Vector2 = (event.position + SHEET.position).clamp(Vector2(174,135),Vector2(1026,448))
			if pts[-1].distance_to(p) > 3 and pts.size() < 3000:
				pts.append(p)
				queue_redraw()
	paper.accept_event()


func stamp(p: Vector2) -> void:
	match mode:
		"beads":
			_bead()
			return
		"garden":
			var i := clampi(floori((p.x-150)/180.0),0,4)
			garden[i] = mini(3,garden[i]+1)
			pots[i] = color
			Game.home.pots = pots
			Game.remember("garden",garden)
			if garden[i] == 3: village.celebrate()
		"paint":
			if coloring:
				var section := _wing_index(p)
				if section < 0: return
				var first: bool = wings[section] == -1
				wings[section] = color
				_save_colors()
				if first and not wings.has(-1): village.celebrate()
				queue_redraw()
				Audio.play("star")
				return
			if marks.size() >= 128: return
			marks.append({"points":PackedVector2Array([p.clamp(Vector2(174,135),Vector2(1026,448))]),"color":color})
		"cake":
			if marks.size() >= 28: marks.pop_front()
			var x := clampf(p.x,365,835)
			var y := clampf(p.y,213,391)
			if y < 277: x = clampf(x,468,732)
			marks.append({"p":Vector2(x,y),"color":color})
	Audio.play("star")
	queue_redraw()


func _bead() -> void:
	if marks.size() == 13: marks.clear()
	marks.append(color)
	Audio.play("star",0.04,0.85+marks.size()*0.035)
	if marks.size() == 13: village.celebrate()
	queue_redraw()


func _box(rect: Rect2, tint: Color, radius: int) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = tint
	box.set_corner_radius_all(radius)
	draw_style_box(box,rect)


func _wing_center(i: int) -> Vector2:
	var side := -1 if i % 2 == 0 else 1
	return Vector2(600 + side*(138 if i%4 < 2 else 107), 221 if i%4 < 2 else 365)


func _wing_size(i: int) -> Vector2:
	var radii := Vector2(142,96) if i%4 < 2 else Vector2(108,82)
	return radii if i < 4 else radii*0.48


func _wing_index(p: Vector2) -> int:
	if portrait: return portrait.find_field(p)
	for i in range(regions.size()-1,-1,-1):
		var region := regions[i]
		if ((p-region.position)/region.size).length() <= 1: return i
	return -1


func _picture() -> void:
	for i in regions.size():
		var r := regions[i]
		oval(r.position,r.size,Color("89669a"))
		oval(r.position,r.size-Vector2.ONE*5,Color("fffefe") if wings[i]<0 else Color(PALETTE[wings[i]]))
	if page == 2:
		dot(Vector2(440,264),18,INK)
		dot(Vector2(435,258),6,Color.WHITE)
		oval(Vector2(455,305),Vector2(22,12),Color("ff9eab"))
		draw_arc(Vector2(397,296),18,0.1,PI-0.1,20,INK,5,true)
		for i in range(7,10):
			dot(regions[i].position-Vector2(10,10),6,Color("abdaee"))
		return
	if page == 3:
		face(Vector2(600,291),36)
		for x in [314,886]:
			sparkle(Vector2(x,170),22,GOLD)
			face(Vector2(x,260),22)
			face(Vector2(x,365),18)
		return
	for s in [-1,1]:
		draw_line(Vector2(600,221),Vector2(600+s*32,168),INK,6,true)
		dot(Vector2(600+s*32,168),10,ROSE)
	oval(Vector2(600,321),Vector2(33,99),Color("8e68b5"))
	dot(Vector2(600,242),48,GOLD)
	face(Vector2(600,245),20)


func _draw() -> void:
	match mode:
		"paint":
			_box(SHEET,CREAM,36)
			if coloring:
				if not portrait: _picture()
				return
			for mark in marks:
				var col := Color(PALETTE[mark.color])
				var pts: PackedVector2Array = mark.points
				if pts.size() > 1: draw_polyline(pts,col,18,true)
				dot(pts[0],9,col)
				dot(pts[-1],9,col)
		"garden":
			for i in 5:
				var pos := Vector2(240+i*180,382)
				var h: float = 52*garden[i]
				draw_line(pos,pos-Vector2(0,h),Color("479975"),12,true)
				if garden[i] > 0:
					for s in [-1,1]: oval(pos+Vector2(25*s,-h*0.55),Vector2(40,17),Color("6bbe72"),-s*0.58)
				if garden[i] >= 2: flower(pos-Vector2(0,h),28 if garden[i]==2 else 66,Color(PALETTE[pots[i]]))
				_box(Rect2(pos-Vector2(55,8),Vector2(110,80)),Color("d78169"),27)
				_box(Rect2(pos-Vector2(67,11),Vector2(134,25)),Color("ffa87e"),12)
				face(pos+Vector2(0,37),17)
				if garden[i] == 0: sparkle(pos-Vector2(0,52),22)
		"cake":
			oval(Vector2(600,418),Vector2(329,41),CREAM)
			for layer in [0,1]:
				var w: int = 282-116*layer
				var y: int = 275-105*layer
				_box(Rect2(600-w,y,w*2,142),Color("f2a879"),31)
				_box(Rect2(600-w,y+76,w*2,22),CREAM,10)
				_box(Rect2(591-w,y,w*2+18,52),Color("fb9fbb"),29)
				for j in 12: dot(Vector2(600-w+(j+0.5)*w/6,y+43),w/12,Color("fb9fbb"))
			for mark in marks:
				var c := Color(PALETTE[mark.color])
				match mark.color:
					0:
						for s in [-1,1]: oval(mark.p+Vector2(8*s,0),Vector2(12,21),c,s*0.69)
					1: sparkle(mark.p,27,c)
					2: flower(mark.p,25,c)
					3:
						for s in [-1,1]: oval(mark.p+Vector2(12*s,0),Vector2(14,17),c,s*0.3)
						dot(mark.p,7,GOLD)
					4:
						for i in 3: dot(mark.p+Vector2((i-1)*17,0),9,c)
		"beads":
			_box(SHEET,CREAM,36)
			var path := PackedVector2Array()
			for i in 13:
				path.append(Vector2(600+(i-6)*64,403-6.45*(i-6)**2))
			draw_polyline(path,Color("e3ac85"),7,true)
			for i in 13:
				var p := path[i]
				dot(p,31,Color(PALETTE[marks[i]]) if i < marks.size() else Color("eedbe1"))
				dot(p-Vector2(9,11),8,Color.WHITE)
				if i == marks.size(): sparkle(p,19,GOLD)
			if marks.size()==13: flower(Vector2(600,387),43,ROSE)
