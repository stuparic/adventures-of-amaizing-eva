extends "res://scripts/storybook/art.gd"
## Polja su poređana od pozadine ka licu. Iste konture koristimo za dodir.
var shapes: Array[PackedVector2Array] = []
var fills: Array = []
var palette: Array
var kind: String
var baby := false
var eyes := Vector2(600,268)
var spacing := 54.0
const EDGE := Color("785682")
const BIRDS := ["ptica","pingvin","feniks","labud","sova"]


func ellipse(x: float, y: float, rx: float, ry: float, angle := 0.0) -> void:
	var pts := PackedVector2Array()
	for i in 48:
		var v := Vector2.RIGHT.rotated(i*TAU/48)*Vector2(rx,ry)
		pts.append(Vector2(x,y)+v.rotated(angle))
	shapes.append(pts)


func star(at: Vector2, radius: float) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		pts.append(at+Vector2.UP.rotated(i*PI/5)*radius*(1.0 if i%2==0 else 0.55))
	shapes.append(pts)


func find_field(at: Vector2) -> int:
	for i in range(shapes.size()-1,-1,-1):
		if Geometry2D.is_point_in_polygon(at,shapes[i]): return i
	return -1


func prepare(key: String) -> void:
	kind = Game.BABIES.get(key,key)
	baby = kind != key
	# Okvir od balončića, zvezda ili cvetova.
	for s in [-1,1]:
		var x: float = 600+s*336
		if kind in ["kit","skoljka","delfin","morskikonj","rakic","kornjaca","hobotnica","vidra","mornarka","pingvin","zabica","labud"]:
			ellipse(x,190,45,45)
			ellipse(x+s*38,303,33,33)
			ellipse(x-s*26,387,49,49)
		elif kind in ["robot","danica","oblak","vanzemaljac","feniks","slepimis","zmaj","zmajcic","vila","jednorog","sova"]:
			star(Vector2(x,191),64)
			star(Vector2(x+s*46,305),44)
			star(Vector2(x-s*23,390),57)
		else:
			for j in 5:
				var v := Vector2.UP.rotated(j*TAU/5)*54
				ellipse(x+v.x,227+v.y,36,36)
			ellipse(x,227,37,37)
			ellipse(x,378,58,32,s*0.56)
	match kind:
		"danica":
			star(Vector2(600,300),174)
			ellipse(600,291,91,91)
			for s in [-1,1]: star(Vector2(600+s*176,391),53)
		"morskikonj":
			ellipse(707,380,78,71)
			ellipse(731,394,31,30)
			for i in 3: ellipse(663,261+i*45,65,32,0.46)
			ellipse(591,348,79,101,-0.46)
			ellipse(572,377,41,58,-0.5)
			for i in 3: ellipse(549+i*49,171,27,53,(i-1)*0.46)
			ellipse(458,262,78,36)
			ellipse(548,244,100,82)
			eyes = Vector2(520,234)
		"mornarka":
			ellipse(600,253,163,125)
			for s in [-1,1]:
				ellipse(600+s*50,416,65,29,-s*0.44)
				ellipse(600+s*105,346,31,58,s*0.84)
			ellipse(600,361,66,57)
			ellipse(600,262,119,92)
			ellipse(551,194,88,37,-0.4)
			ellipse(681,206,69,33,0.73)
			star(Vector2(697,186),54)
		"oblak":
			for i in 3: ellipse(497+i*103,402,27,41)
			for s in [-1,1]: ellipse(600+117*s,277,85,74)
			ellipse(600,241,116,105)
		"skoljka":
			for i in range(-3,4):
				var center := Vector2(600,356)+Vector2.UP.rotated(i*0.4)*104
				ellipse(center.x,center.y,53,119,i*0.4)
			ellipse(600,298,101,99)
			ellipse(600,395,177,48)
		"kit","delfin":
			for s in [-1,1]: ellipse(767,277+s*48,39,74,s*0.61)
			if kind == "kit":
				for s in [-1,1]: ellipse(542+s*43,166,22,41,s*0.81)
			else:
				ellipse(617,191,40,62,0.65)
				ellipse(428,326,67,34)
			ellipse(568,303,164,113)
			ellipse(556,380,109,42)
			ellipse(677,373,39,70,-0.72)
			eyes = Vector2(533,282)
		"puzic":
			ellipse(676,263,132,130)
			ellipse(676,263,85,85)
			ellipse(676,263,40,40)
			ellipse(580,405,224,44)
			for s in [-1,1]: ellipse(462+s*60,208,23,66,s*0.35)
			ellipse(462,300,106,95)
			eyes = Vector2(462,286)
			spacing = 44
		"pcela","leptir","vila","slepimis":
			for s in [-1,1]:
				ellipse(600+s*127,241,68,110,s*0.59)
				ellipse(600+s*123,366,73,61,s*0.61)
				if kind == "leptir": ellipse(600+s*150,213,35,44,s*0.59)
				if kind == "slepimis": ellipse(600+s*59,191,31,61,s*0.53)
				elif kind != "vila": ellipse(600+s*62,146,27,27)
			ellipse(600,353,75,99)
			if kind == "pcela": ellipse(600,375,73,26)
			ellipse(600,250,102,87)
			eyes.y = 244
			spacing = 43
		"hobotnica","rakic":
			for i in 8:
				var x := (i-3.5)*47
				ellipse(600+x,377-absf(x)*0.24,31,66,-x*0.004)
			if kind == "rakic":
				for s in [-1,1]:
					for n in [-1,1]: ellipse(600+183*s+n*27,224,31,62,n*0.42)
			ellipse(600,255,139,114)
		_:
			_portrait()
	if baby: star(Vector2(478,344),53)


func _portrait() -> void:
	match kind:
		"veverica","vevericaB","lisica","macak","crvenapanda","vidra","dabar":
			ellipse(743,320,61,115,0.48)
			if kind in ["veverica","vevericaB"]: ellipse(767,230,61,63)
			if kind == "lisica": ellipse(775,247,51,56)
		"jez","jagnje":
			for i in 9:
				var a := (i-4)*0.49
				var v := Vector2.UP.rotated(a)*Vector2(145,104)
				ellipse(600+v.x,275+v.y,40,59 if kind=="jez" else 40,a)
		"kornjaca":
			ellipse(600,327,213,119)
			for s in [-1,1]: ellipse(600+s*166,314,27,38)
		"zmaj","zmajcic":
			for s in [-1,1]: ellipse(600+s*144,320,48,100,s*0.65)
		"pingvin":
			for s in [-1,1]: ellipse(600+138*s,336,34,76,s*0.54)
		"feniks","ptica","labud":
			for i in range(-1,2): ellipse(600+i*37,190,26,60,i*0.53)
	for s in [-1,1]:
		var x: float = 600+98*s
		match kind:
			"zeka": ellipse(600+88*s,224,42,112,s*0.43)
			"maca","macak","lisica","crvenapanda","sova","veverica":
				shapes.append(PackedVector2Array([Vector2(x-69*s,233),Vector2(x+29*s,142),Vector2(x+44*s,283)]))
			"kuca": ellipse(600+140*s,282,47,102,-s*0.32)
			"jelen","zmaj","zmajcic":
				ellipse(600+66*s,197,26,69,s*0.38)
				ellipse(600+s*135,225,55,29,-s*0.4)
			"vanzemaljac","robot":
				ellipse(600+s*87,150,31,31)
			"zabica": ellipse(600+s*76,228,60,64)
			"koala","panda","medvedic","krtica","vidra","vevericaB","dabar","jednorog":
				var r := 72 if kind=="koala" else 51
				ellipse(x,219,r,r)
		ellipse(600+s*71,407,59,39,-s*0.18)
	ellipse(600,382,61,55)
	if kind=="robot":
		var rect := PackedVector2Array()
		for i in 48:
			var v := Vector2.RIGHT.rotated((i+0.5)*TAU/48)
			rect.append(Vector2(600,270)+v.sign()*Vector2(107,60)+v*36)
		shapes.append(rect)
	else:
		ellipse(600,277,140,98)
	if kind in ["panda","sova","crvenapanda","pingvin"]:
		for s in [-1,1]: ellipse(600+s*59,265,51,53,s*0.26)
	if kind in ["dabar","medvedic","vidra","kuca","jagnje","lisica","krtica","jednorog"]:
		ellipse(600,323,60,38)
	if kind=="jednorog":
		shapes.append(PackedVector2Array([Vector2(568,211),Vector2(600,125),Vector2(632,211)]))
	if kind in ["vevericaB","zmajcic"]: star(Vector2(600,204),49)
	if kind == "maca":
		for s in [-1,1]: ellipse(600+s*31,193,19,28,-s*0.41)
	if kind == "macak": ellipse(600,202,40,24)
	if kind == "jelen":
		for s in [-1,1]: ellipse(600+s*37,179,21,40,-s*0.6)
	if kind == "feniks": star(Vector2(600,218),43)
	if kind == "jednorog": ellipse(656,212,48,24,0.42)
	if kind == "labud": star(Vector2(709,196),45)
	if kind == "krtica":
		for s in [-1,1]: ellipse(600+s*125,358,40,44)
	if kind == "dabar":
		for s in [-1,1]: ellipse(600+s*22,356,21,30)
	if kind == "zabica":
		spacing = 76
		eyes.y = 227
	if kind == "vanzemaljac": ellipse(600,208,37,25)


func _draw() -> void:
	if kind in ["robot","vanzemaljac","pcela","leptir"]:
		for s in [-1,1]: draw_line(Vector2(600+s*50,235),Vector2(600+s*74,150),EDGE,8,true)
	for i in shapes.size():
		var pts := shapes[i]
		draw_colored_polygon(pts,Color.WHITE if fills[i]<0 else Color(palette[fills[i]]))
		draw_polyline(pts+PackedVector2Array([pts[0]]),EDGE,5,true)
	for s in [-1,1]:
		if kind == "morskikonj" and s == 1: continue
		var eye := eyes+Vector2(0 if kind == "morskikonj" else spacing*s,0)
		oval(eye,Vector2(19,25),INK)
		dot(eye+Vector2(-6,-8),7,Color.WHITE)
		dot(eye+Vector2(7,9),3,Color.WHITE)
		oval(eye+Vector2(18*s,31),Vector2(16,9),Color("ff9dac"))
	if kind in ["maca","macak","kuca","veverica","vevericaB","dabar","vidra"]:
		for s in [-1,1]:
			for i in 2:
				draw_line(Vector2(600+s*96,302+i*12),Vector2(600+s*149,294+i*28),EDGE,4,true)
	if kind == "vila":
		for s in [-1,1]: sparkle(Vector2(600+s*145,202),26,GOLD)
		flower(Vector2(660,178),31,ROSE)
	if kind == "medvedic": flower(Vector2(516,204),24,ROSE)
	if kind == "zmaj":
		for i in 3: dot(Vector2(572+i*28,210-8*(i%2)),8,ROSE)
	if kind == "koala":
		oval(Vector2(600,294),Vector2(24,30),INK)
		return
	var nose := eyes+Vector2(0,29)
	if kind == "zabica":
		draw_arc(Vector2(600,263),49,0.14,PI-0.14,24,INK,6,true)
		for s in [-1,1]: dot(Vector2(600+s*9,264),4,EDGE)
	elif kind in BIRDS:
		oval(nose,Vector2(24,14),GOLD)
	elif kind in ["maca","macak","zeka","veverica","vevericaB","dabar","koala","panda","krtica","lisica","kuca","medvedic","jez","jagnje","crvenapanda","vidra"]:
		oval(nose,Vector2(16,11),INK)
		for s in [-1,1]: draw_arc(nose+Vector2(13*s,7),13,0,PI,14,INK,5,true)
	else: draw_arc(nose,19,0.1,PI-0.1,20,INK,5,true)
