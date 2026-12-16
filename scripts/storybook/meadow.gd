extends "res://scripts/storybook/landscape.gd"

var phase := 0


func _draw() -> void:
	var sky := [Color("9ce2fa"),Color("ffaeba"),Color("534e93")]
	var light := [Color("fff5d4"),Color("ffe4aa"),Color("c492d9")]
	draw_rect(Rect2(-900,-900,3000,885),sky[phase])
	for i in 80:
		draw_rect(Rect2(-900,i*6-20,3000,7),sky[phase].lerp(light[phase],i/80.0))
	if phase == 2:
		for i in 55: sparkle(Vector2((i * 177) % 1200, 13 + i * 73 % 260), 3 + i % 5)
	else:
		_rainbow(Vector2(590,322),234)
		_cloud(Vector2(165,146),49)
		_cloud(Vector2(987,131),43)
	for i in 6:
		oval(Vector2(i*280-90,407),Vector2(280,175-i%2*53),Color("69b9af").lightened(0.12*i/6.0))
	draw_rect(Rect2(-900,365,3000,2600),Color("97d994") if phase != 2 else Color("559698"))
	oval(Vector2(600,555),Vector2(1200,218),Color("b2e599") if phase != 2 else Color("72b3a0"))
	for i in 4: _tree(Vector2([45,400,800,1150][i],350),54 + i%2*14,Color("f6a6c5") if i%2 else Color("85dac2"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 6758
	for i in 38:
		var p := Vector2(rng.randf_range(0,1200),rng.randf_range(375,481))
		flower(p,6+i%5,CREAM if i%2 else ROSE)
