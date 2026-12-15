extends "res://scripts/storybook/art.gd"
## Mali broj ukrasa blizu kamere, bez dodatnih fizičkih tela.
var eva: CharacterBody2D
var sprouts: Array[Vector2] = []
var clock := 0.0
var trail: Array[Vector2] = []
var next_stamp := 0.0
var night := false


func _process(delta: float) -> void:
	clock += delta
	next_stamp -= delta
	var update := next_stamp <= 0
	if update:
		next_stamp = 0.065
		var p := eva.position
		if not trail.is_empty() and p.distance_to(trail[-1]) > 95: trail.clear()
		if Game.home.get("trail",true) and eva.velocity.length() > 35:
			trail.append(p+Vector2(0,6))
		elif not trail.is_empty():
			trail.pop_front()
		if trail.size() > 7: trail.pop_front()
	if not Game.touch_device or update:
		queue_redraw()


func _draw() -> void:
	for i in trail.size():
		var p := trail[i] + Vector2(0,sin(i*2+clock*7)*3)
		sparkle(p,1.6+i*0.45,[CREAM,ROSE,GOLD][i%3])
	for i in sprouts.size():
		var base := sprouts[i]
		if absf(base.x-eva.position.x)>600: continue
		if Game.touch_device and i % 3 == 2: continue
		var bend := clampf(1.0-base.distance_to(eva.position)/45.0,0,1)
		var top := base + Vector2(sin(clock*2+i)+bend*signf(eva.velocity.x)*9,-14+bend*6)
		draw_line(base,top,Color("42a47b"),1.8,true)
		flower(top,5,CREAM if i%2 else ROSE)
		if i%2: continue
		var lift := maxf(0,sin(clock*1.7+i))
		var fly := top + Vector2(cos(clock*2+i)*lift*25,-6-lift*42)
		if night:
			dot(fly,7,Color("fff59559"))
			dot(fly,2.5,Color("fff9ac"))
		else:
			for s in [-1,1]:
				oval(fly+Vector2(s*3,-1),Vector2(1+2.6*absf(sin(clock*9)),4.5),Color("b185ec"),s*0.6)
				dot(fly+Vector2(s*2.6,2),2.4,Color("ff9ccc"))
			oval(fly,Vector2(0.8,3),INK)
