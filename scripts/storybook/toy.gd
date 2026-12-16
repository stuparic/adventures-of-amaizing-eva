extends "res://scripts/storybook/art.gd"
## Sličice za velike tastere i predmete u selu.
var kind := ""
var tint := Color("fa88af")


func box(rect: Rect2, radius: int, col: Color) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = col
	style.set_corner_radius_all(radius)
	draw_style_box(style, rect)


func _draw() -> void:
	match kind:
		"back", "next":
			var s := -1 if kind == "back" else 1
			draw_polyline(PackedVector2Array([Vector2(-10*s,-19), Vector2(10*s,0),Vector2(-10*s,19)]), CREAM, 10,true)
		"book":
			box(Rect2(-35,-20,70,48),6,ROSE)
			for side in [-1,1]:
				box(Rect2(-15+side*16,-25,30,47),5,CREAM)
			sparkle(Vector2(-16,-3),11,GOLD)
			for i in 3:
				box(Rect2(7,-12+9*i,18,3),1,Color("ac8abb"))
		"listen":
			draw_colored_polygon(PackedVector2Array([Vector2(-15,-23), Vector2(23,0),Vector2(-15,23)]),CREAM)
		"pause":
			for side in [-1,1]:
				box(Rect2(-6+side*12,-21,12,42),5,CREAM)
		"heart", "buddy":
			for s in [-1,1]:
				oval(Vector2(10*s,0),Vector2(15,26),tint,s*0.69)
			sparkle(Vector2(-12,-10),6)
		"root":
			oval(Vector2(0,5),Vector2(13,23),Color("ff9039"),0.38)
			for i in 3:
				oval(Vector2(6+9*i,-20),Vector2(5,11),Color("54af64"),(i-1)*0.7)
				oval(Vector2(-6+i*4,14-i*10),Vector2(6,1.5),Color("cf5e37"),0.38)
		"leaf":
			for s in [-1,1]:
				oval(Vector2(s*12,-3),Vector2(12,24),Color("56b567"),0.6*s)
				draw_line(Vector2(0,21),Vector2(16*s,-10),Color("c8e683"),3,true)
		"berry":
			for s in [-1,1]:
				oval(Vector2(10*s,-19),Vector2(12,5),Color("58b968"),s*-0.55)
			for p in [Vector2(-11,-3),Vector2(11,-3),Vector2(0,13)]:
				dot(p,13,Color("8058bd"))
				dot(p-Vector2(4,4),3,CREAM)
		"grain":
			oval(Vector2(0,-3),Vector2(25,14),Color("c27352"))
			for i in 7: dot(Vector2(i*6-18,-6-i%2*6),6,GOLD)
			oval(Vector2(0,9),Vector2(25,14),Color("5cbedd"))
			oval(Vector2(0,5),Vector2(24,7),Color("90e7eb"))
		"fish":
			for s in [-1, 1]:
				oval(Vector2(22, 7*s), Vector2(8, 13), Color("498bd9"), s * -0.6)
			oval(Vector2(-5, 0), Vector2(24, 18), Color("52cde2"))
			oval(Vector2(5, 5), Vector2(9, 6), Color("498bd9"), 0.35)
			dot(Vector2(-16, -3), 4, INK)
			dot(Vector2(-17, -4), 1.5, CREAM)
			oval(Vector2(-13, 5), Vector2(4, 2), ROSE)
		"tree":
			box(Rect2(-6, 3, 12, 27), 5, Color("ad6c53"))
			for s in [-1, 1]:
				dot(Vector2(12*s, -3), 17, Color("51ae78"))
			dot(Vector2(0, -14), 18, Color("80ce72"))
			for pos in [Vector2(-14, 0), Vector2(1, -18), Vector2(13, -4)]:
				dot(pos, 4, Color("ef465b"))
		"apple":
			for s in [-1,1]: oval(Vector2(8*s,2),Vector2(17,22),Color("f45b79"),s*0.25)
			oval(Vector2(9,-22),Vector2(13,6), Color("68b876"),-0.5)
			oval(Vector2(-12,-7),Vector2(4,7),CREAM,0.4)
		"ball":
			dot(Vector2.ZERO,27, Color("62d8db"))
			for i in 3: oval(Vector2.UP.rotated(TAU*i/3)*13,Vector2(8,14),CREAM,TAU*i/3)
			dot(Vector2.ZERO,7,ROSE)
		"drop":
			oval(Vector2(0,6),Vector2(19,20),Color("3486d3"))
			draw_colored_polygon(PackedVector2Array([Vector2(-18,0),Vector2(0,-29),Vector2(18,0)]),Color("3486d3"))
			oval(Vector2(-7,7),Vector2(4,7),CREAM)
		"smudge":
			for p in [Vector2(-9,6),Vector2(7,3),Vector2(2,-9)]: dot(p,16,Color("a57059"))
			dot(Vector2(-7,-8),5,Color("e6b583"))
			dot(Vector2(22,-21),5,Color("a57059"))
		"bath":
			for i in 3:
				var p := [Vector2(-14,5),Vector2(10,10),Vector2(2,-15)][i] as Vector2
				dot(p,15,Color("62ccf1"))
				dot(p-Vector2(4,5),5,Color.WHITE)
		"brush", "cut":
			box(Rect2(-5,0,10,30),5, Color("9b678c"))
			oval(Vector2(0,-8), Vector2(18,23), ROSE)
			for i in 9: dot(Vector2(-9 + i%3*9,-19 + floori(i/3.0)*11),3, CREAM)
		"cake":
			box(Rect2(-33,-13,66,37),9,Color("d98968"))
			box(Rect2(-33,3,66,7),3,CREAM)
			box(Rect2(-34,-18,68,15),7,tint)
			for i in 5: dot(Vector2(i*13-26,-6),6, tint)
			dot(Vector2(0,-24),8,ROSE)
		"beads":
			draw_arc(Vector2(0,-3),26,0,PI,32,INK,3,true)
			for i in 9:
				var p := Vector2.RIGHT.rotated(i*PI/8)*26
				dot(p,6.8,[ROSE,GOLD,Color("7cdaca")][i%3])
				dot(p-Vector2(2,2),2,Color.WHITE)
			flower(Vector2(0,26),10,ROSE)
		"garden":
			draw_line(Vector2(0,-6),Vector2(0,30),Color("68b876"),6,true)
			oval(Vector2(10,14),Vector2(15,6),Color("61bb88"),-0.7)
			flower(Vector2(0,-8),24,tint)
		"paint","hair":
			oval(Vector2.ZERO,Vector2(31,25),Color("edbd81"),-0.3)
			for i in 5:
				dot(Vector2.LEFT.rotated(i*0.73)*19,6,[ROSE,GOLD,Color("62c9cf"),Color("9878db"),CREAM][i])
			dot(Vector2(5,10),7,CREAM)
		"chest":
			box(Rect2(-31,-24,62,52),10,Color("a45a48"))
			box(Rect2(-32,-25,64,25),11,Color("df8954"))
			for side in [-1,1]:
				box(Rect2(22*side-3,-23,6,49),3,GOLD)
			box(Rect2(-33,-5,66,7),3,GOLD)
			box(Rect2(-9,-9,18,20),6,CREAM)
			dot(Vector2.ZERO,4,Color("85405a"))
			box(Rect2(-2,1,4,6),2,Color("85405a"))
			sparkle(Vector2(27,-22),10)
		"gift":
			box(Rect2(-29,-10,58,38),8,ROSE)
			box(Rect2(-33,-15,66,12),5,Color("ce5181"))
			draw_rect(Rect2(-5,-14,10,42),GOLD)
			for s in [-1,1]: oval(Vector2(10*s,-21),Vector2(13,7),GOLD,s*-0.6)
		"egg":
			oval(Vector2.ZERO,Vector2(22,29),CREAM)
			for i in 5:
				dot([Vector2(-9,10),Vector2(9,-6),Vector2(-7,-13),Vector2(9,16),Vector2(-1,0)][i],5,tint)
		"trail":
			sparkle(Vector2.ZERO,29,GOLD)
			sparkle(Vector2(-20,-18),11)
			sparkle(Vector2(21,18),10)
		"bow":
			for s in [-1,1]: oval(Vector2(15*s,0), Vector2(15,22), ROSE,s*0.4)
			dot(Vector2.ZERO,11,GOLD)
		"day":
			dot(Vector2.ZERO,24,GOLD)
			for i in 8: dot(Vector2.UP.rotated(TAU*i/8)*31,4,GOLD)
			face(Vector2.ZERO,10)
		"moon":
			dot(Vector2.ZERO,26, GOLD)
			dot(Vector2(11,-9),23, Color("554481"))
			sparkle(Vector2(18,-14),10)
		"wipe":
			box(Rect2(-25,-16,50,32),9,ROSE)
			box(Rect2(-25,-16,25,32),7,Color("9f96e5"))
		"done":
			draw_polyline(PackedVector2Array([Vector2(-23,0),Vector2(-5,18),Vector2(23,-18)]),Color.WHITE,10,true)
		"home":
			box(Rect2(-72,-60,144,110),26,CREAM)
			oval(Vector2(0,-60),Vector2(90,49),tint)
			for i in 6: dot(Vector2(-67.5+i*27,-39),17,tint)
			flower(Vector2(0,-72),20,CREAM)
			box(Rect2(-27,-14,54,64),23, Color("b47b88"))
			for s in [-1,1]:
				dot(Vector2(s*48,2),16, Color("edb77d"))
				dot(Vector2(s*48,2),12,Color("a7e1ef"))
				draw_line(Vector2(s*48,-10),Vector2(s*48,14),CREAM,3)
		"carrot":
			for s in [-1,0,1]: oval(Vector2(s*20,-90),Vector2(13,39),Color("62b57f"),s*0.6)
			oval(Vector2(0,-15),Vector2(66,86),Color("ffac60"))
			for i in 3: oval(Vector2(-25+i*22,-66+i*17),Vector2(23,4),Color("ed8054"))
			box(Rect2(-25,-12,50,70),22,CREAM)
		"pond":
			oval(Vector2(0,32),Vector2(133,54),CREAM)
			oval(Vector2(0,32),Vector2(126,48),Color("71cfee"))
			for s in [-1,1]:
				oval(Vector2(86*s,34),Vector2(26,12),Color("64cda1"))
				flower(Vector2(86*s,28),13,Color("ffb6db"))
		"bamboo":
			for i in 5:
				var x := i*38-76
				var y := -90 if i%2 else -65
				for j in 4: box(Rect2(x-7,y+j*32,14,31),5,Color("65b582"))
				for s in [-1,1]: oval(Vector2(x+s*14,y+10),Vector2(25,9), Color("96d875"),s*0.65)
