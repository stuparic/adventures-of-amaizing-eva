extends "res://scripts/storybook/art.gd"

var mode := "sky"
var extent: Vector2
var tint := Color("9be5c7")
var material_kind := "ground"
var variant := 0
var castle := false
var landmark := ""


func _draw() -> void:
	match mode:
		"sky", "puzzle": _sky()
		"island": _island()
		"platform": _platform()
		"garden":
			for x in [20, 312, 478, 834, 1180, 1350, 1570, 1858]:
				_tree(Vector2(x, 4), 36 + x % 15, Color("ffb8d6") if x % 3 else Color("9cddcb"))


func _cloud(p: Vector2, r: float, smile := true) -> void:
	oval(p + Vector2(0, 0.22 * r), Vector2(1.8, 0.64) * r, Color("e5deff"))
	for s in [-1, 1]:
		dot(p + Vector2(s * r, 0), r * 0.79, Color.WHITE)
	dot(p - Vector2(0, 0.38 * r), r * 1.06, Color.WHITE)
	oval(p, Vector2(1.72, 0.68) * r, Color.WHITE)
	if smile:
		face(p, 0.41 * r)


func _rainbow(p: Vector2, r: float) -> void:
	var colors := ["ff97ae", "ffd18b", "fff0a3", "92e9c8", "96d3ff", "c5a8f7"]
	for i in colors.size():
		draw_arc(p, r * (1.0 - i * 0.073), PI, TAU, 56, Color(colors[i]), r * 0.078, true)
	for side in [-1, 1]:
		_cloud(p + Vector2(side * r * 0.85, 0), r * 0.23, false)


func _sky() -> void:
	var w := extent.x
	var h := extent.y
	var end := Color("fff0da")
	if Game.home.get("phase",0) == 1:
		tint = Color("ffb6c1")
		end = Color("ffe2a2")
	elif Game.home.get("phase",0) == 2:
		tint = Color("605698")
		end = Color("bf9bd5")
	for i in 96:
		draw_rect(Rect2(0, i * h / 96.0, w, h / 96.0 + 1), tint.lerp(end, i / 96.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in 36:
		sparkle(Vector2(rng.randf() * w, rng.randf() * h), rng.randf_range(3, 10), Color("ffffffa4"))
	if mode == "puzzle":
		_cloud(Vector2(w * 0.09, h * 0.78), 45)
		_cloud(Vector2(w * 0.91, h * 0.26), 39)
		return
	_rainbow(Vector2(w * 0.76, h * 0.48), h * 0.27)
	_cloud(Vector2(w * 0.18, h * 0.28), h * 0.086)
	_cloud(Vector2(w * 0.51, h * 0.17), h * 0.036, false)
	for row in 2:
		for i in 8:
			var base := Vector2((i - 0.3 * row) * w / 6.0, h * 1.12)
			var hill := Color("b8d7ef") if row == 0 else Color("91ddcb")
			oval(base, Vector2(w * 0.17, h * rng.randf_range(0.4, 0.61) - row * h * 0.18),
				hill.lightened(rng.randf_range(0.05, 0.4)))


func _tree(p: Vector2, r: float, col: Color) -> void:
	oval(p, Vector2(0.94, 0.27) * r, Color("5b779f32"))
	draw_line(p, p - Vector2(0, r), Color("aa7180"), r * 0.24, true)
	var c := p - Vector2(0, r * 1.22)
	for s in [-1, 1]:
		dot(c + Vector2(s * 0.45, 0) * r, 0.6 * r, col.darkened(0.08))
	dot(c - Vector2(0, 0.46 * r), r * 0.79, col)
	dot(c, r * 0.67, col)
	oval(c - Vector2(0.3, 0.83) * r, Vector2(0.32, 0.14) * r, col.lightened(0.38), -0.5)
	flower(c + Vector2(0.45, -0.25) * r, r * 0.23, CREAM)


func _castle(p: Vector2) -> void:
	oval(p, Vector2(83, 17), Color("584a7b32"))
	for s in [-1, 1, 0]:
		var x: float = p.x + s * 43
		var y := p.y - (62 if s != 0 else 92)
		draw_rect(Rect2(x - 21, y, 42, p.y - y), Color("ffe2df") if s else CREAM)
		draw_rect(Rect2(x - 21, y, 42, 7), Color("ecb2cb"))
		var roof := Color("f476a5") if s else Color("ae83eb")
		draw_colored_polygon(PackedVector2Array([Vector2(x - 29, y), Vector2(x, y - 44),
			Vector2(x + 29, y)]), roof)
		dot(Vector2(x, y - 44), 5, GOLD)
		oval(Vector2(x, y + 24), Vector2(7, 10), Color("8872af"))
		oval(Vector2(x - 2, y + 21), Vector2(2, 4), Color("ffe5ad"))
	dot(p - Vector2(0, 21), 13, Color("bb6e91"))
	draw_rect(Rect2(p.x - 13, p.y - 21, 26, 21), Color("bb6e91"))
	flower(p - Vector2(0, 18), 7, CREAM)


func _island() -> void:
	var r := extent * 0.49
	oval(Vector2(0, 10), r * 1.11, Color("d2ffff74"))
	oval(Vector2(0, 12), r * 1.035, Color("82b9cf"))
	oval(Vector2.ZERO, r * 1.036, Color("fff9ef"))
	oval(Vector2.ZERO, r, Color("efb892"))
	oval(Vector2(0, -10), r, Color("ffe2af"))
	oval(Vector2(0, -19), r * 0.95, tint.darkened(0.11))
	oval(Vector2(0, -25), r * 0.95, tint)
	var rng := RandomNumberGenerator.new()
	rng.seed = 100 + variant
	for i in 62:
		var v := Vector2.RIGHT.rotated(rng.randf() * TAU) * sqrt(rng.randf()) * 0.88
		var p := v * r - Vector2(0, 24)
		if i % 3 == 0:
			flower(p, rng.randf_range(5, 11), ROSE if i % 2 == 0 else CREAM)
		else:
			oval(p, Vector2(9, 4), Color("ffffff60"), -0.35)
	if landmark:
		_landmark(Vector2(0,-107))
	elif castle:
		_rainbow(Vector2(r.x * 0.18, -r.y * 0.56), 96)
		_castle(Vector2(-r.x * 0.11, -r.y * 0.23))
	else:
		_cloud(Vector2(-0.18 * r.x, -0.72 * r.y), 34)
	for i in 8:
		var a := i * TAU / 8 + 0.2
		var p := Vector2(cos(a), sin(a)) * r * 0.8
		var colors := ["ff9dc6", "79d7ba", "b9a0f4", "ffbd91"]
		_tree(p, rng.randf_range(21, 39), Color(colors[(variant + i) % 4]))


func _landmark(p: Vector2) -> void:
	match landmark:
		"med":
			for s in [-1,1]:
				flower(p+Vector2(s*114,26),39,ROSE)
			for i in 5:
				oval(p+Vector2(0,50-i*23),Vector2(89-3*i*i,25),Color("e69b48"))
				oval(p+Vector2(0,44-i*23),Vector2(85-3*i*i,20),GOLD)
			dot(p+Vector2(0,28),23,INK)
			flower(p+Vector2(33,-37),19,CREAM)
		"lokvanj":
			oval(p,Vector2(174,68),Color("9fecf2"))
			oval(p,Vector2(161,58),Color("55bacc"))
			for i in 3:
				var pad := p+Vector2((i-1)*99,21 if i%2==0 else -19)
				oval(pad,Vector2(48,23),Color("77da86"))
				for j in range(-2,3):
					oval(pad+Vector2(j*11,-18+abs(j)*4),Vector2(11,23),CREAM if j%2==0 else ROSE,j*0.56)
				dot(pad,9,GOLD)
		"duga":
			_rainbow(p+Vector2(0,46),155)
			_cloud(p+Vector2(0,36),42)
		"biser":
			oval(p+Vector2(0,35),Vector2(126,36),Color("81dde2"))
			for j in range(-3,4):
				var a := j*0.43
				oval(p+Vector2(0,31)+Vector2.UP.rotated(a)*60,Vector2(27,54),ROSE if j%2 else Color("ffb49a"),a)
			oval(p+Vector2(0,37),Vector2(89,22),Color("c070a5"))
			dot(p,44,Color("ebe0ff"))
			dot(p+Vector2(-6,-7),36,CREAM)
			face(p,19)
			sparkle(p+Vector2(33,-36),22)
		"noc":
			dot(p,84,GOLD)
			dot(p+Vector2(35,-27),71,tint)
			_cloud(p+Vector2(28,48),40)
			for i in 5:
				sparkle(p+Vector2((i-2)*68,-73+54*(i%2)),16+i*2,GOLD if i%2 else CREAM)


func _platform() -> void:
	var w := extent.x
	var h := extent.y
	var top := Color("74d9a6")
	var base := Color("dc956f")
	match material_kind:
		"ice": top = Color("ebfaff"); base = Color("8dc9ef")
		"stone": top = Color("cec6fd"); base = Color("988aba")
		"sand": top = Color("ffed9f"); base = Color("eda474")
		"wood": top = Color("ffabc6"); base = Color("b67c73")
		"jungle": top = Color("95df7e"); base = Color("96765f")
		"lava_rock": top = Color("a98bae"); base = Color("645176")
		"honey": top = Color("ffe899"); base = Color("ec9543")
		"lily": top = Color("a8ed7b"); base = Color("48af87")
		"cloud": top = Color("fffaff"); base = Color("aea1ec")
		"fluff": top = Color("ffdeee"); base = Color("d88cbf")
		"coral": top = Color("ffecac"); base = Color("f58a8a")
	if material_kind in ["cloud","fluff"]:
		for x in range(14,int(w)-8,23):
			dot(Vector2(x,h-9),14,base)
			dot(Vector2(x,h-11),12,base.lightened(0.24))
	elif material_kind == "lily":
		oval(Vector2(w*0.5,h-4),Vector2(w*0.46,9),base.darkened(0.15))
		flower(Vector2(w*0.18,-5),11,ROSE)
	var box := StyleBoxFlat.new()
	box.set_corner_radius_all(7)
	box.bg_color = base.darkened(0.18)
	draw_style_box(box, Rect2(Vector2.ZERO, extent))
	box = box.duplicate()
	box.bg_color = base
	draw_style_box(box, Rect2(0, 0, w, maxf(5, h - 4)))
	for x in range(10, int(w - 4), 18):
		dot(Vector2(x, 7), 6, top.darkened(0.13))
		dot(Vector2(x, 6), 6, top)
		if h > 22:
			oval(Vector2(x, 18 + x % int(h - 20)), Vector2(3, 1.45), Color("ffe2b67f"), -0.4)
	box = box.duplicate()
	box.bg_color = top
	draw_style_box(box, Rect2(0, 0, w, 8))
	draw_line(Vector2(4, 1.5), Vector2(w - 4, 1.5), top.lightened(0.48), 2, true)
	if material_kind in ["ground", "jungle", "wood"]:
		for x in range(16, int(w - 6), 67):
			flower(Vector2(x, -1), 3.3, CREAM if x % 2 == 0 else ROSE)
