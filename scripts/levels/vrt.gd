extends LevelBase
## Prvo se prate zvezdice na ravnom. Gornji put je opcionalan.

func _setup() -> void:
	biome = "livada"
	var garden := Game.Style.Landscape.new()
	garden.mode = "garden"
	garden.z_index = -2
	add_child(garden)
	start = Vector2(48, -40)
	fall_limit = 240
	set_friend(Vector2(1800, -32), "maca")
	for segment in [[-120, 540], [452, 248], [754, 280], [1094, 320], [1480, 430]]:
		add_ground(Rect2(segment[0], 0, segment[1], 52))
	for x in [482, 808, 1140, 1530]:
		add_checkpoint(Vector2(x, -24))
	for p in [Vector2(206, -62), Vector2(530, -68), Vector2(860, -64),
			Vector2(980, -112), Vector2(1220, -70), Vector2(1620, -62)]:
		add_ground(Rect2(p, Vector2(86, 17)), "wood")
		add_star_line(p + Vector2(22, -27), p + Vector2(64, -27), 2)
	add_star_line(Vector2(97, -28), Vector2(175, -28), 3)
	for x in [436, 727, 1064, 1447]:
		add_star(Vector2(x - 52, -40))
		add_star(Vector2(x, -86))
		add_star(Vector2(x + 52, -40))
	add_star(Vector2(1584, -29))
	add_star(Vector2(1740, -29))
	add_animal("puz", Vector2(916, -18))
	add_animal("puz", Vector2(1290, -18))


func intro_text() -> String:
	return "Prati zvezdice!\nSPACE = skok"
