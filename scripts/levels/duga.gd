extends LevelBase
## Široki stepenici i dva vidikovca. Za svaki uspon dovoljan je običan skok.

func _setup() -> void:
	biome = "livada"
	start = Vector2(48, -40)
	fall_limit = 240
	power = "double_jump"
	set_friend(Vector2(1990, -32), "veverica")
	add_ground(Rect2(-120, 0, 408, 56))
	add_star_line(Vector2(110, -36), Vector2(244, -60), 3)
	for base in [340, 1180]:
		for i in 5:
			var rise := 3 - absi(2 - i)
			var p := Vector2(base + i * 140, -rise * 48)
			add_ground(Rect2(p, Vector2(122, 23)), "wood" if i % 2 == 0 else "ice")
			add_star(p + Vector2(46, -31))
			if i < 3:
				add_star(p + Vector2(108, -75))
			if i == 2:
				add_checkpoint(p + Vector2(76, -24))
	add_ground(Rect2(1030, 0, 112, 54))
	add_checkpoint(Vector2(1082, -24))
	add_ground(Rect2(1878, 0, 254, 54))
	add_star_line(Vector2(1888, -30), Vector2(1946, -30), 2)
