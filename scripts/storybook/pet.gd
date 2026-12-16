extends "res://scripts/storybook/island_friend.gd"

var baby := false
var _next_pose := 2.0


func _ready() -> void:
	if Game.BABIES.has(kind):
		baby = true
		kind = Game.BABIES[kind]
	_next_pose += abs(kind.hash() % 19) * 0.13


func _process(delta: float) -> void:
	_next_pose -= delta
	if _next_pose > 0: return
	if sleepy:
		sleepy = false
		_next_pose = 3.7
	elif waving:
		waving = false
		_next_pose = 2.1
	elif int(Time.get_ticks_msec()/1000.0) % 3 == 1:
		waving = true
		_next_pose = 0.55
	else:
		sleepy = true
		_next_pose = 0.17
	queue_redraw()


func _draw() -> void:
	if kind in KINDS:
		_draw_islander()
		return
	if COATS.has(kind):
		_plush()
		if baby:
			_baby_details()
		return
	var bunny := kind == "zeka"
	var squirrel := kind == "veverica"
	var fur := CREAM if bunny else (Color("dc875e") if squirrel else Color("ffbb75"))
	var edge := fur.darkened(0.16)
	if squirrel:
		oval(Vector2(10, 2), Vector2(7, 11), edge, 0.31)
		dot(Vector2(12+motion*1.5, -6), 7, fur)
		draw_arc(Vector2(11+motion*1.5, -5), 4, -PI, 1.6, 24, Color("ffd5ab"), 2, true)
	elif not bunny:
		var tail := Vector2(-10,3)
		draw_arc(tail,6,0.4,3.6+motion*0.5,22,edge,4,true)
		dot(tail+Vector2.RIGHT.rotated(3.6+motion*0.5)*6,2.1,CREAM)
	oval(Vector2(0, 6), Vector2(9.5, 9), edge)
	oval(Vector2(0, 6), Vector2(8.8, 8.4), fur)
	oval(Vector2(0, 8), Vector2(5.5, 5.6), Color.WHITE)
	for s in [-1, 1]:
		var ear := Vector2(7 * s, -12)
		if bunny:
			oval(ear, Vector2(3.8, 9.7), fur, (0.22 + motion*0.18) * s)
			oval(ear, Vector2(2, 7), Color("ffa2b9"), (0.22 + motion*0.18) * s)
		elif squirrel:
			dot(ear, 4.3, edge)
			dot(ear, 2.7, Color("ffbac0"))
		else:
			draw_colored_polygon(PackedVector2Array([Vector2(11 * s, -5), Vector2(10 * s, -17),
				Vector2(1 * s, -10)]), fur)
			draw_colored_polygon(PackedVector2Array([Vector2(9 * s, -7), Vector2(9 * s, -14),
				Vector2(4 * s, -10)]), Color("ff94a4"))
		oval(Vector2(s * 5, 13), Vector2(3.7, 2.6), fur)
		oval(Vector2(s * 10, 4) if waving and s == 1 else Vector2(s * 6, 7), Vector2(2.7, 3.3), CREAM, 0.5 * s)
	oval(Vector2(0, -3), Vector2(12.6, 10), edge)
	oval(Vector2(0, -3.6), Vector2(12.4, 9.85), fur)
	for s in [-1, 1]:
		oval(Vector2(s * 7.7, -0.4), Vector2(2.5, 1.45), Color("ff929d"))
		var eye := Vector2(s * 5.1, -4)
		if sleepy:
			draw_arc(eye,2,0.1,PI-0.1,12,INK,0.8,true)
		else:
			oval(eye, Vector2(2.35, 2.9), INK)
			dot(eye - Vector2(0.6, 1), 1, Color.WHITE)
			dot(eye + Vector2(0.65, 1.1), 0.48, Color.WHITE)
		oval(Vector2(s * 1.8, 0), Vector2(2.6, 2.1), Color.WHITE)
		if not sleepy: draw_arc(Vector2(s * 1.2, -0.45), 1.2, 0, PI, 12, INK, 0.55, true)
	if not bunny and not squirrel:
		for x in [-3,0,3]:
			oval(Vector2(x,-11.6),Vector2(0.85,2.2),Color("e69252"),-x*0.07)
		for s in [-1,1]:
			for i in 2: draw_line(Vector2(s*8,1+i),Vector2(s*14,0.2+3*i),Color("ad6158"),0.48,true)
	if sleepy: oval(Vector2(0,1),Vector2(1,1.5),INK)
	oval(Vector2(0, -1), Vector2(1.25, 0.85), Color("ae5869"))
	flower(Vector2(8, -10), 3.6, ROSE)


func _baby_details() -> void:
	match kind:
		"ptica":
			# Pile nosi kapicu od ljuske.
			oval(Vector2(0,-13),Vector2(6.8,4.8),CREAM)
			for x in [-4,0,4]:
				oval(Vector2(x,-10),Vector2(2.3,2),CREAM)
				dot(Vector2(x,-13.8),0.95,Color("ffc581"))
		"zmajcic":
			for i in 3:
				sparkle(Vector2(9+i*3,-8-i*3+motion),2+i*0.4,GOLD)
			flower(Vector2(0,8.7),3.4,ROSE)
		"pingvin":
			oval(Vector2(0,6),Vector2(8.6,1.7),Color("54c9df"))
			oval(Vector2(5,9),Vector2(1.8,4),Color("54c9df"),-0.52)
			oval(Vector2(0,-13),Vector2(10,4.6),Color("8bdcf7"))
			oval(Vector2(0,-11.2),Vector2(11.1,1.9),CREAM)
			dot(Vector2(-4,-17),2.8,CREAM)


const COATS := {
	"kuca": "efb077", "macak": "9384ac", "panda": "fff9f1", "koala": "a7b9d9",
	"crvenapanda": "eb805e", "lisica": "ff9857", "jez": "ffd7a1", "krtica": "99839f",
	"medvedic": "d99c71", "jelen": "e6a36e", "dabar": "bf815d", "vidra": "d39977",
	"vevericaB": "f895bb", "ptica": "ffdd68", "sova": "b29ae0", "labud": "fffaff",
	"pingvin": "6175a1", "feniks": "ff875b", "slepimis": "9684cf", "kornjaca": "94dfac",
	"zmaj": "95d4ed", "zmajcic": "9ad785", "hobotnica": "fa91b0", "delfin": "74c8ef",
	"morskikonj": "ffbc62", "rakic": "ff8175", "vanzemaljac": "81ddce", "robot": "94d3f3",
	"vila": "ffd5bb", "mornarka": "ffceb5",
}
const BIRDS := ["ptica", "pingvin", "labud", "sova", "feniks"]
const MAGIC := ["vila", "mornarka", "vanzemaljac", "robot"]
const DARK := Color("554464")


func _plush() -> void:
	var fur := Color(COATS[kind])
	if baby and kind == "zmajcic": fur = Color("72dac4")
	var shade := fur.lerp(INK, 0.26)
	if kind in ["delfin","morskikonj","labud","kornjaca"]:
		_swimmer(fur,shade)
		return
	_back(fur, shade)
	_body(fur, shade)
	_head(fur, shade)
	_expression(fur)


func _back(fur: Color, shade: Color) -> void:
	match kind:
		"kuca":
			var tail := Vector2(8,9)
			var tip := Vector2(17+2.2*motion,1+6.5*motion)
			var bend := Vector2(16,10+motion*2)
			var points := PackedVector2Array()
			for i in 10:
				var f := i/9.0
				points.append(tail.lerp(bend,f).lerp(bend.lerp(tip,f),f))
			draw_polyline(points,Color("ab6548"),4.6,true)
			dot(tip,2.5,CREAM)
		"jez":
			for i in 15:
				var v := Vector2.UP.rotated(TAU * i / 15)
				oval(v * 12, Vector2(3.8, 6), Color("a86a58"), v.angle() + PI / 2)
			dot(Vector2.ZERO, 14, Color("a86a58"))
		"dabar":
			oval(Vector2(12, 3), Vector2(5.8, 10.5), Color("895877"), 0.52)
			for y in [-2, 2, 6]:
				oval(Vector2(12 - y * 0.52, y), Vector2(4.1, 0.7), Color("af7581"), 0.52)
		"lisica", "vevericaB", "crvenapanda", "macak", "vidra":
			var width := 3.0 if kind in ["macak", "vidra"] else 5.5
			oval(Vector2(12, 4), Vector2(width, 11), shade, 0.44)
			oval(Vector2(14, 0), Vector2(width, 6), CREAM if kind == "lisica" else fur, 0.44)
			if kind == "crvenapanda":
				for y in [-2, 3, 8]:
					oval(Vector2(14 - y * 0.42, y), Vector2(5.4, 1.3), Color("a24e51"), 0.44)
			if kind == "vevericaB":
				dot(Vector2(13, -4), 7, fur)
				draw_arc(Vector2(13, -4), 4, -PI, 1.6, 24, CREAM, 1.8, true)
		"feniks":
			for i in 5:
				oval(Vector2(9 + i, 10 - i * 3), Vector2(3, 9), GOLD if i % 2 else fur, 0.9)
		"vila", "slepimis", "zmaj", "zmajcic":
			for s in [-1, 1]:
				var wing := Color("bcf9f9") if kind == "vila" else shade
				for i in 3:
					oval(Vector2(s * (14 - i * 2+motion*1.8), 1 + i * 3-motion*1.4), Vector2(3.6, 8 - i), wing, s * 0.65)
					oval(Vector2(s * (14 - i * 2+motion*1.8), 1 + i * 3-motion*1.4), Vector2(2.5, 6 - i), wing.lightened(0.36), s * 0.65)


func _body(fur: Color, shade: Color) -> void:
	if kind == "hobotnica":
		for i in 8:
			var x := (i - 3.5) * 4
			oval(Vector2(x, 9 - absf(x) * 0.23), Vector2(3, 5.5), shade if i % 2 else fur, x * -0.06+motion*0.24)
			dot(Vector2(x * 1.1, 12 - absf(x) * 0.23), 1.1, CREAM)
		return
	if kind == "rakic":
		for s in [-1, 1]:
			for y in [3, 7, 11]:
				oval(Vector2(10 * s, y), Vector2(5, 1.5), shade, s * 0.48)
			for j in [-1, 1]:
				oval(Vector2(15 * s + j * 1.8, -5), Vector2(2.5, 4.6), fur, j * 0.5)
		return
	var coat := fur
	if kind == "vila": coat = ROSE
	if kind == "mornarka": coat = Color("54cfc2")
	if kind == "panda": coat = DARK
	oval(Vector2(0, 6), Vector2(9, 9.4), coat.lerp(INK, 0.25))
	oval(Vector2(0, 5.6), Vector2(8.5, 9), coat)
	oval(Vector2(0, 8), Vector2(5.7, 5.6), coat.lightened(0.68))
	for s in [-1, 1]:
		if kind == "mornarka":
			oval(Vector2(s * 3, 15), Vector2(5, 2.1), coat, -s * 0.5)
		else:
			oval(Vector2(s * 5, 13), Vector2(3.8, 2.6), GOLD if kind in BIRDS else coat)
		var wing := kind in BIRDS
		oval(Vector2(s * 11, 4) if waving and s == 1 else Vector2(s * 8, 7+motion*s), Vector2(2.9, 5 if wing else 3.5), shade if wing else coat, s * (-0.57 if wing else 0.6))
	if kind == "kuca":
		oval(Vector2(0,5.6),Vector2(7.7,1.35),Color("3eabba"))
		dot(Vector2(0,7.3),2.0,GOLD)
		dot(Vector2(-0.65,6.8),0.58,CREAM)
	if kind == "vidra":
		oval(Vector2(0, 9), Vector2(5, 3.8), Color("ffacd2"))
		for i in [-1, 0, 1]:
			oval(Vector2(i * 2.7, 8), Vector2(1.8, 3.3), Color("ffd9ea"), i * 0.52)
		for s in [-1, 1]:
			dot(Vector2(5 * s, 9), 2.3, fur)
	if kind in MAGIC:
		flower(Vector2(0, 9), 3.2, ROSE if kind != "vila" else Color.WHITE)


func _head(fur: Color, shade: Color) -> void:
	var hair := Color("c882dd") if kind == "mornarka" else Color("f6b65c")
	if kind in ["vila", "mornarka"]:
		oval(Vector2(0, -3), Vector2(14, 13), hair)
		for s in [-1, 1]:
			dot(Vector2(s * 10, 1), 4.5, hair)
	for s in [-1, 1]:
		var ear := Vector2(s * 9, -11)
		match kind:
			"kuca":
				oval(Vector2(11 * s, -5), Vector2(4.5, 9), Color("ad6558"), s * (0.32+motion*0.14))
			"panda", "medvedic", "dabar", "koala", "vidra", "vevericaB", "krtica":
				var r := 7.1 if kind == "koala" else 4.8
				dot(ear, r, DARK if kind == "panda" else shade)
				if kind != "panda": dot(ear, r * 0.69, Color("ffb7b8"))
			"macak", "lisica", "crvenapanda", "slepimis", "sova":
				oval(ear, Vector2(4, 7), shade, s * 0.48)
				oval(ear, Vector2(2.5, 5), Color("ffafbc"), s * 0.48)
			"jelen", "zmaj", "zmajcic":
				oval(ear, Vector2(6.6, 3.2), fur, -s * 0.56)
				if kind == "jelen":
					var antler := Color("aa6652")
					oval(Vector2(5 * s, -15), Vector2(1.5, 6), antler, s * 0.16)
					oval(Vector2(8 * s, -16.7), Vector2(1.25, 4.3), antler, s * 0.88)
					oval(Vector2(4 * s, -17), Vector2(1.1, 2.8), antler, -s * 0.76)
				else:
					oval(Vector2(s * 5, -14), Vector2(1.9, 5.6), GOLD, s * 0.29)
			"robot", "vanzemaljac":
				var tip := Vector2(s * 7, -17)
				draw_line(Vector2(s * 4, -10), tip, shade, 1.5, true)
				dot(tip, 2.6, ROSE)
				if kind == "robot": dot(Vector2(s * 12, -3), 3.6, GOLD)
	if kind in ["ptica", "feniks"]:
		oval(Vector2(-2, -13), Vector2(2.9, 5.2), shade, -0.64)
		oval(Vector2(2, -13), Vector2(2, 4), GOLD, 0.52)
	var center := Vector2(0, -3 if kind != "rakic" else 1)
	oval(center, Vector2(13, 10.6), shade)
	oval(center + Vector2.UP * 0.6, Vector2(12.65, 10.15), fur)
	if kind in ["vila", "mornarka"]:
		for s in [-1, 1]:
			oval(Vector2(s * 6, -11), Vector2(7.4, 3.6), hair, s * 0.37)
		flower(Vector2(9, -10), 4.3, ROSE)
	if kind == "robot": oval(center, Vector2(11.6, 8), Color("433a60"))
	if kind == "sova":
		for i in 3:
			draw_arc(Vector2(0,7+i*2),1.25,0.2,PI-0.2,10,CREAM,0.65,true)
	if kind == "pingvin":
		for s in [-1,1]: oval(Vector2(1.9*s,5),Vector2(2.4,1.5),ROSE,s*0.3)
		dot(Vector2(0,5),1.1,GOLD)
	if kind == "medvedic":
		for s in [-1,1]: dot(Vector2(s*7,1.3),0.6,Color("97526a"))
		oval(Vector2(0,7),Vector2(4,3.2),GOLD)
		oval(Vector2(0,5.2),Vector2(4.2,1.2),Color("c57742"))
		dot(Vector2(1.5,6.5),1,CREAM)
	if kind == "krtica":
		for s in [-1,1]:
			oval(Vector2(8*s,8),Vector2(4,3),Color("f89db1"))
			for i in 3: dot(Vector2((6+i*2)*s,9.8),0.92,CREAM)
	if kind == "macak":
		for x in [-4, 0, 4]:
			oval(Vector2(x, -11), Vector2(1.1, 2.6), shade, -x * 0.05)
	if kind in ["kuca", "vevericaB", "medvedic", "macak", "labud"]:
		flower(Vector2(8, -11), 3.6, ROSE)


func _expression(fur: Color) -> void:
	var y := -2 if kind == "rakic" else -4
	for s in [-1, 1]:
		var eye := Vector2(5.2 * s, y)
		match kind:
			"sova", "pingvin", "lisica", "crvenapanda":
				oval(eye + Vector2.DOWN * 1.5, Vector2(5.9, 6.5), CREAM, s * 0.3)
			"panda":
				oval(eye, Vector2(4, 5.2), DARK, -s * 0.59)
			"kuca":
				if s == -1: dot(eye, 5, Color("ae6753"))
			"jelen", "zmaj", "zmajcic":
				dot(Vector2(s * 8, -8), 1.2, CREAM)
				dot(Vector2(s * 5, -10), 0.8, CREAM)
		oval(eye + Vector2(3 * s, 3.6), Vector2(2.4, 1.4), Color("ff95a6"))
		if sleepy:
			draw_arc(eye, 2, 0.15, PI - 0.15, 12, INK, 0.95, true)
		else:
			var iris := Color("242039") if kind == "panda" else INK
			if kind == "robot": iris = Color("70ebf4")
			oval(eye, Vector2(2.45, 3), iris)
			dot(eye - Vector2(0.65, 1), 1.05, Color.WHITE)
			dot(eye + Vector2(0.7, 1.15), 0.51, Color("ffe5ea"))
	if kind in BIRDS:
		oval(Vector2(0, -0.4), Vector2(3, 1.8), Color("ef8748"))
		oval(Vector2(0, -1), Vector2(3, 1.3), GOLD)
	elif kind in MAGIC or kind in ["hobotnica", "rakic"]:
		draw_arc(Vector2(0, y + 2), 2.1, 0.14, PI - 0.14, 14, CREAM if kind == "robot" else INK, 0.85, true)
	elif kind in ["zmaj", "zmajcic"]:
		oval(Vector2(0, 1), Vector2(6, 3.7), fur.lightened(0.55))
		for s in [-1, 1]: dot(Vector2(s * 2, 0), 0.65, INK)
		draw_arc(Vector2(0, 1), 1.9, 0.2, PI - 0.2, 12, INK, 0.6, true)
	else:
		oval(Vector2(0, 0.7), Vector2(5.3, 3.7), CREAM)
		if kind == "dabar":
			for s in [-1, 1]:
				oval(Vector2(s * 1.25, 3.4), Vector2(1.45, 3), Color("80505c"))
				oval(Vector2(s * 1.25, 3.4), Vector2(1.13, 2.6), Color.WHITE)
		for s in [-1, 1]:
			draw_arc(Vector2(s * 1.28, 0.25), 1.3, 0, PI, 12, INK, 0.6, true)
		oval(Vector2(0, -1), Vector2(1.8, 2.5 if kind == "koala" else 1.2), ROSE if kind == "krtica" else INK)


# Vodeni prijatelji se vide iz profila, sa sopstvenom siluetom i pokretom.
func _profile_eye(at: Vector2) -> void:
	if sleepy:
		draw_arc(at,2,0.15,PI-0.15,14,INK,0.9,true)
	else:
		oval(at,Vector2(2.45,3),INK)
		dot(at-Vector2(0.7,1),1.0,Color.WHITE)
		dot(at+Vector2(0.7,1.1),0.5,CREAM)
	oval(at+Vector2(2,3.6),Vector2(2.5,1.3),Color("ff95a6"))


func _swimmer(fur: Color, shade: Color) -> void:
	var lift := (-3.0 if waving else 0.0)+motion*1.6
	match kind:
		"delfin":
			oval(Vector2(3,-8),Vector2(3.6,7.3),shade,0.7)
			oval(Vector2(7,2),Vector2(9,4),fur,0.53)
			for s in [-1,1]:
				oval(Vector2(15+s*3,6+lift),Vector2(5.4,2.5),shade,-s*0.64)
			oval(Vector2(-3,-1),Vector2(13,10),fur,0.27)
			oval(Vector2(-4,5),Vector2(10,4),Color("d5fbff"),0.23)
			oval(Vector2(-14,2),Vector2(6.8,3),fur)
			oval(Vector2(-14,3.1),Vector2(6.3,1.9),Color("d5fbff"))
			draw_arc(Vector2(-14,-1),4.1,0.5,2.55,18,INK,0.65,true)
			oval(Vector2(2,6),Vector2(3.2,6.5),shade,-0.65+lift*0.24)
			_profile_eye(Vector2(-8,-2.2))
			oval(Vector2(-8,-8),Vector2(3.4,1.3),Color("b7edff"),-0.25)
		"morskikonj":
			draw_arc(Vector2(5,10),5.8,0,PI,28,fur,3.8,true)
			draw_arc(Vector2(7,10),3.8,-PI,0,18,fur,3.6,true)
			dot(Vector2(3.2,10),1.8,fur)
			for i in 3:
				oval(Vector2(6,1+i*3),Vector2(6,2.5),Color("ff8768"),(i-1)*0.47)
				dot(Vector2(6-i,-10+i*4),3.6,Color("ff8768"))
			oval(Vector2(-1,4),Vector2(6.8,9.2),fur,0.35)
			oval(Vector2(-3,4),Vector2(4.4,6),Color("ffe9ab"))
			for i in 3: oval(Vector2(-3,2+i*2),Vector2(3.3,0.42),fur)
			for x in [-6,-2,2]:
				oval(Vector2(x,-14),Vector2(2,4.2),Color("ff8768"),x*0.08)
				dot(Vector2(x,-18),1.3,GOLD)
			oval(Vector2(-3,-7),Vector2(9.3,8.5),fur)
			oval(Vector2(-12,-4),Vector2(6.2,2.4),fur,-0.34)
			oval(Vector2(-16,-2.5),Vector2(1.8,3.2),Color("f28556"),-0.34)
			_profile_eye(Vector2(-6,-7))
		"labud":
			oval(Vector2(12,4),Vector2(8,3.8),Color("e7dbf1"),-0.6)
			oval(Vector2(2,7),Vector2(14,7.8),Color("e7dbf1"))
			oval(Vector2(2,6),Vector2(13.6,7),fur)
			oval(Vector2(-7,0),Vector2(4,10),fur,-0.22)
			for i in 3:
				oval(Vector2(5,4+i*2+lift),Vector2(8-i,2.8),Color("e8e2fa"),-0.36)
				oval(Vector2(5,3+i*2+lift),Vector2(8-i,2.5),fur,-0.36)
			oval(Vector2(-8,-7),Vector2(8.5,8),fur)
			oval(Vector2(-16,-4),Vector2(5,2.2),Color("ff994b"),-0.2)
			_profile_eye(Vector2(-10,-7))
			flower(Vector2(-3,-13),3.9,ROSE)
		"kornjaca":
			for x in [-3,10]:
				oval(Vector2(x,10),Vector2(3.6,4.6),fur,0.24)
			oval(Vector2(4,1),Vector2(13,11.5),Color("398679"))
			for p in [Vector2(4,-5),Vector2(-2,1),Vector2(10,1)]:
				dot(p,4.3,Color("81cd80"))
			oval(Vector2(4,6),Vector2(14.2,2.7),GOLD)
			oval(Vector2(-10,0),Vector2(9.4,8.3),fur)
			draw_arc(Vector2(-15,2),2,0.2,PI-0.2,14,INK,0.75,true)
			_profile_eye(Vector2(-12,-2))
			flower(Vector2(-6,-7),3.2,ROSE)
