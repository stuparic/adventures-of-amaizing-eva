extends "res://scripts/storybook/toy.gd"
## Redosled je deo karaktera prijatelja. Prva sličica je njegova omiljena užina.
const MENU := {
	"maca":["fish","chicken","salmon"],
	"zeka":["root","leaf","clover"],
	"veverica":["hazelnut","acorn","apple"],
	"delfin":["sardine","squid","fish"],
	"ptica":["cherry","grain","berry"],
	"panda":["shoot","bamboo_leaf","apple"],
	"koala":["eucalyptus","leaf","drop"],
	"kornjaca":["lettuce","clover","leaf"],
	"lisica":["pear","berry","chicken"],
	"sova":["beetle","worm","moth"],
	"pingvin":["squid","fish","shrimp"],
	"jez":["worm","beetle","grub"],
	"macak":["chicken","salmon","sardine"],
	"kuca":["biscuit","chicken","root"],
	"feniks":["ember","sunfruit","flame"],
	"hobotnica":["shrimp","sardine","fish"],
	"morskikonj":["krill","plankton","shrimp"],
	"labud":["pondweed","grain","lettuce"],
	"zmaj":["flame","ember","pepper"],
	"slepimis":["moth","beetle","gnat"],
	"krtica":["grub","worm","beetle"],
	"jelen":["acorn","clover","apple"],
	"vila":["strawberry","nectar","cherry"],
	"medvedic":["honey","berry","salmon"],
	"vevericaB":["walnut","hazelnut","strawberry"],
	"vanzemaljac":["planet","meteor","moon"],
	"robot":["bolt","day","trail"],
	"dabar":["twig","leaf","root"],
	"vidra":["salmon","shrimp","sardine"],
	"crvenapanda":["bamboo_leaf","shoot","berry"],
	"zmajcic":["pepper","sunfruit","ember"],
	"mornarka":["sea_grape","kelp","pearl"],
	"rakic":["kelp","plankton","shrimp"],
	"pile":["grain","grub","leaf"],
	"iskrica":["sunfruit","strawberry","flame"],
	"pahuljica":["sprat","krill","sardine"],
	"pcela":["pollen","nectar","drop"],
	"leptir":["nectar","drop","orange"],
	"zabica":["gnat","worm","moth"],
	"puzic":["leaf","lettuce","root"],
	"jagnje":["clover","grass","leaf"],
	"jednorog":["apple","rainbow","clover"],
	"kit":["plankton","krill","sprat"],
	"skoljka":["algae","plankton","drop"],
	"oblak":["drop","snow","day"],
	"danica":["meteor","moon","trail"],
}


func _draw() -> void:
	var green := Color("68b560")
	var brown := Color("ab6146")
	var sky := Color("53bbdf")
	match kind:
		"salmon","sardine","sprat":
			tint = {"salmon":Color("fd8770"),"sardine":Color("5785bf"),"sprat":Color("69c8ae")}[kind]
			for s in [-1,1]: oval(Vector2(21,7*s),Vector2(8,12),tint,s*-0.67)
			oval(Vector2(-5,0),Vector2(23,14),tint)
			for i in 3: oval(Vector2(i*6-4,0),Vector2(1.4,10-i*2),CREAM,0.18)
			dot(Vector2(-17,-2),3,INK)
		"chicken","biscuit":
			oval(Vector2.ZERO,Vector2(24,10),brown,0.67)
			for s in [-1,1]:
				for j in [-1,1]: dot(Vector2(18*s-5*j,14*s+6*j),9,brown)
			if kind == "chicken": oval(Vector2(-7,-6),Vector2(23,18),Color("eb9253"),0.65)
			else:
				for i in [-1,0,1]: dot(Vector2(i*9,i*7),3,GOLD)
		"hazelnut","acorn","walnut":
			oval(Vector2(0,3),Vector2(20,24),Color("d8914f"))
			if kind == "walnut":
				for s in [-1,1]: oval(Vector2(9*s,2),Vector2(13,24),brown,s*0.13)
				draw_line(Vector2(0,-18),Vector2(0,21),GOLD,3,true)
			else:
				oval(Vector2(0,-12),Vector2(23,11),brown if kind=="acorn" else green)
				oval(Vector2(5,-23),Vector2(4,8),brown,0.52)
				oval(Vector2(-9,6),Vector2(3,8),GOLD)
		"beetle","gnat","moth":
			for s in [-1,1]:
				oval(Vector2(s*14,-5),Vector2(11,17),sky if kind=="gnat" else Color("b37bd7"),0.6*s)
			oval(Vector2(0,5),Vector2(19 if kind=="beetle" else 7,20),ROSE if kind=="beetle" else INK)
			dot(Vector2(0,-14),9,INK)
			if kind != "gnat":
				for s in [-1,1]: dot(Vector2(s*11,0),4,INK if kind=="beetle" else GOLD)
		"worm","grub","krill","shrimp":
			var body: Color = {"worm":ROSE,"grub":green,"shrimp":Color("ef724a"),"krill":Color("c97dc9")}[kind]
			for i in 7:
				var p := Vector2(-21+i*7,10*sin(i*0.85))
				oval(p,Vector2(7,9),body.lightened(0.32*(i%2)))
			if kind in ["krill","shrimp"]:
				for s in [-1,1]: oval(Vector2(-23,s*6),Vector2(6,12),body,s*0.73)
			dot(Vector2(22,-11),2.8,INK)
		"squid":
			for i in 5: oval(Vector2(8*i-16,13),Vector2(4,14),ROSE,(2-i)*0.23)
			oval(Vector2(0,-7),Vector2(19,21),Color("bf83e2"))
			for s in [-1,1]: dot(Vector2(7*s,1),3,INK)
		"grass","kelp":
			for i in range(-2,3):
				var color := green if kind=="grass" else Color("168f87")
				oval(Vector2(i*7,absf(i)*4),Vector2(4 if kind=="grass" else 7,24-absf(i)*2),color.lightened(0.09*(i+2)),i*0.23)
			if kind=="kelp":
				for i in 3: dot(Vector2(6*i-6,17-i*4),3,Color("91efe2"))
		"twig":
			draw_line(Vector2(-16,21),Vector2(13,-22),brown,9,true)
			draw_line(Vector2(-1,1),Vector2(19,5),brown,6,true)
			oval(Vector2(-8,-11),Vector2(7,14),green,-0.64)
			oval(Vector2(16,-16),Vector2(8,13),green.lightened(0.25),0.85)
		"shoot","bamboo_leaf","eucalyptus","pondweed":
			var col := Color("269f9d") if kind in ["pondweed","eucalyptus"] else green
			draw_line(Vector2(0,25),Vector2(0,-25),col,13 if kind=="shoot" else 5,true)
			for i in 3:
				if kind=="shoot": oval(Vector2(0,16-i*15),Vector2(10,3),Color("cddd76"))
				else:
					var side := 1 if i%2 else -1
					oval(Vector2(side*10,10-i*12),Vector2(10 if kind=="eucalyptus" else 6,15),col.lightened(i*0.14),side*0.9)
		"lettuce","clover":
			for j in 4:
				dot(Vector2.UP.rotated(j*PI/2)*13,13,green.lightened(0.08*j))
			dot(Vector2.ZERO,13 if kind=="lettuce" else 6,Color("c7e673") if kind=="lettuce" else GOLD)
		"pear","strawberry","pepper","sunfruit","orange":
			var fruit: Color = {"pear":green,"strawberry":ROSE,"pepper":Color("ed4a45"),"orange":Color("ff8d29"),"sunfruit":GOLD}[kind]
			oval(Vector2(0,4),Vector2(13 if kind=="pepper" else 21,22),fruit)
			if kind=="pear": dot(Vector2(0,-11),14,fruit)
			oval(Vector2(8,-21),Vector2(14,6),green,-0.37)
			if kind=="strawberry":
				for j in 6: dot(Vector2(j%3*10-10,12*floori(j/3.0)-3),2,GOLD)
			elif kind=="sunfruit": sparkle(Vector2.ZERO,13,CREAM)
			else: oval(Vector2(-7,-2),Vector2(3,7),CREAM,0.23)
		"cherry","sea_grape":
			for s in [-1,1]:
				draw_line(Vector2(0,-24),Vector2(13*s,9),green,4,true)
				dot(Vector2(s*13,9),14,ROSE if kind=="cherry" else Color("40c8ab"))
				dot(Vector2(s*13-4,5),4,CREAM)
			oval(Vector2(9,-19),Vector2(13,5),green,0.4)
		"pollen":
			flower(Vector2.ZERO,28,GOLD)
			dot(Vector2.ZERO,11,brown)
			for i in 5: dot(Vector2.UP.rotated(i*TAU/5)*6,2,GOLD)
		"nectar":
			for i in [-1,0,1]:
				oval(Vector2(i*12,5+absf(i)*4),Vector2(10,18),ROSE.lightened(0.12*(i+1)),i*0.81)
			oval(Vector2(0,-12),Vector2(10,13),Color("ff9f27"))
			dot(Vector2(-3,-16),3,CREAM)
		"honey":
			box(Rect2(-21,-15,42,41),12,Color("f5aa37"))
			box(Rect2(-23,-23,46,11),5,brown)
			flower(Vector2(0,5),14,CREAM)
		"plankton","algae":
			for i in 5:
				var p := Vector2.UP.rotated(i*TAU/5)*17
				dot(p,9,green if kind=="algae" else sky)
				dot(p-Vector2(2,3),3,CREAM)
			sparkle(Vector2.ZERO,9,GOLD)
		"drop","ember","flame","pearl":
			var shade := sky if kind=="drop" else (Color("d28fcb") if kind=="pearl" else Color("f36944"))
			if kind!="pearl":
				for i in 6: dot(Vector2(0,4-i*5),18-i*2.8,shade)
			dot(Vector2(0,5),21,shade)
			if kind=="flame": dot(Vector2(0,10),12,GOLD)
			oval(Vector2(-8,2),Vector2(4,7),CREAM,0.3)
		"bolt":
			draw_colored_polygon(PackedVector2Array([Vector2(5,-29),Vector2(-21,4),Vector2(-3,4),Vector2(-8,29),Vector2(21,-7),Vector2(5,-7)]),Color("fba623"))
		"planet","meteor":
			if kind=="meteor":
				for i in 3: draw_line(Vector2(23,9*i-26),Vector2(-11,10),GOLD,6,true)
				sparkle(Vector2(-9,9),21,ROSE)
			else:
				dot(Vector2.ZERO,21,Color("986bd9"))
				oval(Vector2.ZERO,Vector2(31,5),GOLD,-0.42)
		"snow":
			for i in 6:
				var at := Vector2.UP.rotated(i*PI/3)*22
				draw_line(Vector2.ZERO,at,sky,5,true)
				dot(at,5,sky)
		"rainbow":
			for i in 4: draw_arc(Vector2(0,12),27-i*6,PI,TAU,32,[ROSE,GOLD,green,sky][i],6,true)
		_: super()
