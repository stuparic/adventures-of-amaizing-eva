extends "res://scripts/storybook/art.gd"
## Isti crtež ide na stazu, u selo, album i završnu fotografiju.
const KINDS := ["pcela","leptir","zabica","puzic","jagnje","jednorog","kit","skoljka","oblak","danica"]
var kind := "maca"
var sleepy := false
var waving := false
var motion := 0.0


func _draw() -> void:
	_draw_islander()


func _draw_islander() -> void:
	var center := Vector2.ZERO
	var size := 5.0
	var lift := -2.0 if waving else 0.0
	match kind:
		"pcela", "leptir":
			var bee := kind == "pcela"
			for side in [-1,1]:
				var at := Vector2(side*(11+motion*2),-5+lift-motion*1.6)
				oval(at,Vector2(7,10),Color("aff1fd") if bee else Color("ab73e8"),side*(0.47+motion*0.36))
				oval(at,Vector2(4,6),CREAM if bee else Color("ffd575"),side*(0.47+motion*0.36))
				if not bee:
					dot(Vector2(side*11,7),7,ROSE)
					dot(Vector2(side*12,7),3,CREAM)
				draw_line(Vector2(side*3,-8),Vector2(side*6,-15),INK,1.2,true)
				dot(Vector2(side*6,-15),1.9,INK)
			oval(Vector2(0,6),Vector2(7 if bee else 4,9),GOLD if bee else Color("7557a1"))
			if bee:
				for i in 2: oval(Vector2(0,6+i*5),Vector2(7-i,1.7),INK)
			center = Vector2(0,-4)
			dot(center,9.6,GOLD if bee else Color("ffc7b9"))
		"zabica":
			for s in [-1,1]:
				oval(Vector2(s*9,8),Vector2(6,4),Color("49b187"),-s*0.54)
				oval(Vector2(s*6,12),Vector2(6,2),Color("9edd77"))
				dot(Vector2(s*6,-8),6,Color("78cc72"))
				dot(Vector2(s*6,-8),4.7,CREAM)
			oval(Vector2(0,5),Vector2(9,8),Color("d2ed86"))
			oval(Vector2(0,-1),Vector2(13,7.5),Color("78cc72"))
			for s in [-1,1]:
				_eye(Vector2(s*6,-8))
				oval(Vector2(s*8,-1),Vector2(2.6,1.45),ROSE)
			draw_arc(Vector2(0,-2),4,0.1,PI-0.1,16,INK,0.85,true)
			return
		"puzic":
			dot(Vector2(5,-2),12,Color("b66086"))
			dot(Vector2(5,-2),11,Color("ff9e95"))
			draw_arc(Vector2(5,-2),7.5,0,5.2,28,CREAM,1.8,true)
			draw_arc(Vector2(7,-5),4,3,8.2,24,CREAM,1.8,true)
			oval(Vector2(0,9),Vector2(18,4),Color("f9d282"))
			center = Vector2(-9,1)
			for s in [-1,1]:
				draw_line(center,center+Vector2(s*5+motion*1.6,-14),GOLD,1.4,true)
				dot(center+Vector2(s*5+motion*1.6,-14),2,ROSE)
			dot(center,9,Color("ffe39d"))
			size = 4.4
		"jagnje","jednorog":
			var lamb := kind == "jagnje"
			for s in [-1,1]:
				oval(Vector2(s*5,10),Vector2(3.2,5),Color("a66f87") if lamb else Color("b791da"))
				oval(Vector2(s*11,-6),Vector2(4,6),Color("eaac99"),s*(1.2 if lamb else 0.48))
			dot(Vector2(0,5),8.7,CREAM)
			if lamb:
				for i in 12: dot(Vector2(0,-2)+Vector2.UP.rotated(TAU*i/12)*10,4.7,Color("fffaf2"))
			else:
				for j in 4: dot(Vector2(10,9-j*5),5,[ROSE,GOLD,Color("67e0d1"),Color("ad87e1")][j])
				oval(Vector2(0,-13),Vector2(2.8,7.5),GOLD)
				for j in 3: oval(Vector2(0,-12-j*2.6),Vector2(2.5-j*0.4,0.65),CREAM,-0.35)
			center = Vector2(0,-2)
			oval(center,Vector2(10,9),Color("ffd8bb") if lamb else CREAM)
			oval(center+Vector2(0,4),Vector2(5.1,3.2),Color("ffccd3"))
			for s in [-1,1]: dot(center+Vector2(s*1.7,4),0.58,Color("b76387"))
			if not lamb: oval(Vector2(4,-10),Vector2(7,3.3),ROSE,0.36)
			flower(Vector2(-7,-10),3.5,ROSE)
		"kit":
			for s in [-1,1]:
				oval(Vector2(14+3*s,-4+lift+3*motion),Vector2(5,2.7),Color("569ccf"),s*-0.71)
				oval(Vector2(-4+s*3,-14),Vector2(1.8,4),Color("60d5fa"),s*0.65)
			oval(Vector2(0,2),Vector2(16,11),Color("62b1ef"))
			oval(Vector2(-2,8),Vector2(12,5),CREAM)
			oval(Vector2(8,7),Vector2(3,6),Color("428dd5"),-0.72)
			center = Vector2(-5,1)
		"skoljka":
			for j in range(-3,4):
				var ang := j*0.36
				oval(Vector2(0,7)+Vector2.UP.rotated(ang)*(10+motion),Vector2(5,11),ROSE if j%2 else Color("ffabc3"),ang)
			oval(Vector2(0,8),Vector2(16,6),Color("c36da9"))
			center = Vector2(0,1)
			dot(center,9,CREAM)
			dot(center+Vector2(-3,-5),2,Color.WHITE)
			oval(Vector2(0,10),Vector2(15,3),Color("ffabc3"))
		"oblak":
			for i in 3:
				oval(Vector2(-8+i*8,11+(i%2)*3+lift),Vector2(1.7,3),Color("55b8ef"),0.2)
			for s in [-1,1]: dot(Vector2(s*10,0),7.6,Color("e4efff"))
			dot(Vector2(0,-5),10,Color.WHITE)
			oval(Vector2(0,1),Vector2(14,7),Color.WHITE)
		"danica":
			for i in 5:
				var a := TAU*i/5+motion*0.13
				oval(Vector2.UP.rotated(a)*8,Vector2(6,9),GOLD,a)
			dot(Vector2.ZERO,10,GOLD)
			sparkle(Vector2(-1,-9),3.1,CREAM)
			sparkle(Vector2(14,-10+lift),2.7,GOLD)
	for s in [-1,1]:
		_eye(center+Vector2(s*size*0.87,-1.2))
		oval(center+Vector2(s*size*1.27,1.8),Vector2(1.8,1),Color("ff879c"))
	draw_arc(center+Vector2(0,1.1),1.9,0.08,PI-0.08,14,INK,0.8,true)


func _eye(at: Vector2) -> void:
	if sleepy:
		draw_arc(at,1.6,0.1,PI-0.1,14,INK,0.8,true)
	else:
		oval(at,Vector2(1.8,2.3),INK)
		dot(at-Vector2(0.45,0.8),0.78,Color.WHITE)
