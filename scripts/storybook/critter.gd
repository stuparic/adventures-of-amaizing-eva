extends "res://scripts/storybook/art.gd"
## Mali šetači. Donja ivica crteža prati postojeću koliziju.
var kind := "puz"


func _draw() -> void:
	if kind == "puz":
		oval(Vector2(0, 4), Vector2(9, 2.2), Color("ffd4a1"))
		dot(Vector2(-3, -0.6), 6, ROSE)
		dot(Vector2(-3, -1), 5.4, Color("ffb4cf"))
		draw_arc(Vector2(-3, -1), 3.5, -PI, 2, 20, CREAM, 1.1, true)
		dot(Vector2(-3, -1), 1.7, ROSE)
		for side in [-1, 1]:
			var tip := Vector2(5 + side * 2.8, -5.5)
			draw_line(Vector2(5 + side, 0), tip, Color("f4a560"), 1, true)
			dot(tip, 1.35, GOLD)
		dot(Vector2(5, 0.8), 4.6, Color("ffdeaa"))
		_face_at(Vector2(5, 0.8), 0.68)
		return
	var tint := Color("a9e99b")
	match kind:
		"kornjaca":
			oval(Vector2(-2, 0), Vector2(7, 6), Color("448f7c"))
			for i in 3:
				dot(Vector2(-6 + i * 4, -1 if i != 1 else -3), 2.15, Color("82d6a3"))
			oval(Vector2(-2, 3), Vector2(7.7, 1.6), GOLD)
			for x in [-6, 2]: dot(Vector2(x, 4.3), 1.9, tint)
			dot(Vector2(5, -0.4), 5, tint)
			_face_at(Vector2(5, -0.4), 0.72)
			return
		"rak":
			tint = Color("ff8a80")
			for s in [-1, 1]:
				for i in 3:
					oval(Vector2(7 * s, i * 2 + 1), Vector2(3.2, 0.95), Color("e76470"), s * 0.26)
				for j in [-1, 1]:
					oval(Vector2(s * 8 + j, -3), Vector2(1.5, 3), tint, j * 0.5)
		"zaba":
			for s in [-1, 1]:
				oval(Vector2(s * 6, 4), Vector2(4, 2.7), Color("6dca90"))
				dot(Vector2(s * 3.8, -3.5), 3.9, tint)
		"skarabej":
			tint = Color("a4a0ef")
			for s in [-1, 1]:
				draw_line(Vector2(0, -2), Vector2(s * 4, -7), INK, 0.9, true)
				dot(Vector2(s * 4, -7), 1.3, GOLD)
				oval(Vector2(5 * s, 0), Vector2(4.6, 5.8), Color("6d66bb"))
				dot(Vector2(7 * s, -2), 1.1, CREAM)
		"pingvince":
			tint = Color("6175a1")
			for s in [-1, 1]:
				oval(Vector2(s * 3.7, 5.4), Vector2(2.8, 1.8), GOLD)
				oval(Vector2(s * 6.5, 1), Vector2(2, 4), tint, -s * 0.64)
		"lavaguster":
			tint = Color("ffad73")
			draw_arc(Vector2(-7, -1), 4.5, PI * 0.35, PI, 16, tint, 3.4, true)
			for i in 3: dot(Vector2(i * 3 - 4, -4), 2.2, Color("ff685c"))
	var penguin := kind == "pingvince"
	oval(Vector2.ZERO, Vector2(6.3 if penguin else 7.4, 7 if penguin else 5.9), tint)
	oval(Vector2(0, 3), Vector2(4.5, 2.5), tint.lightened(0.72))
	if penguin:
		for s in [-1, 1]: dot(Vector2(s * 2.1, -1), 3.5, CREAM)
	_face_at(Vector2(0, -1.3), 1)
	if penguin: oval(Vector2(0, 0.5), Vector2(1.7, 1), GOLD)


func _face_at(p: Vector2, size: float) -> void:
	for s in [-1, 1]:
		var eye := p + Vector2(s * 2.8, -0.6) * size
		oval(eye, Vector2(1.25, 1.6) * size, INK)
		dot(eye - Vector2(0.3, 0.55) * size, 0.55 * size, Color.WHITE)
		oval(p + Vector2(s * 4.2, 1.2) * size, Vector2(1.25, 0.75) * size, Color("ff929d"))
	draw_arc(p, size * 1.4, 0.15, PI - 0.15, 12, INK, size * 0.7, true)
