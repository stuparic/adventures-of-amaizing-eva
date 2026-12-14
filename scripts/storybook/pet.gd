extends "res://scripts/storybook/art.gd"

var kind := "maca"


func _draw() -> void:
	var bunny := kind == "zeka"
	var squirrel := kind == "veverica"
	var fur := CREAM if bunny else (Color("dc875e") if squirrel else Color("ffbb75"))
	var edge := fur.darkened(0.16)
	if squirrel:
		oval(Vector2(10, 2), Vector2(7, 11), edge, 0.31)
		dot(Vector2(12, -6), 7, fur)
		draw_arc(Vector2(11, -5), 4, -PI, 1.6, 24, Color("ffd5ab"), 2, true)
	elif not bunny:
		draw_arc(Vector2(-10, 3), 6, 0.4, 3.6, 22, edge, 4, true)
	oval(Vector2(0, 6), Vector2(9.5, 9), edge)
	oval(Vector2(0, 6), Vector2(8.8, 8.4), fur)
	oval(Vector2(0, 8), Vector2(5.5, 5.6), Color.WHITE)
	for s in [-1, 1]:
		var ear := Vector2(7 * s, -12)
		if bunny:
			oval(ear, Vector2(3.8, 9.7), fur, 0.22 * s)
			oval(ear, Vector2(2, 7), Color("ffa2b9"), 0.22 * s)
		elif squirrel:
			dot(ear, 4.3, edge)
			dot(ear, 2.7, Color("ffbac0"))
		else:
			draw_colored_polygon(PackedVector2Array([Vector2(11 * s, -5), Vector2(10 * s, -17),
				Vector2(1 * s, -10)]), fur)
			draw_colored_polygon(PackedVector2Array([Vector2(9 * s, -7), Vector2(9 * s, -14),
				Vector2(4 * s, -10)]), Color("ff94a4"))
		oval(Vector2(s * 5, 13), Vector2(3.7, 2.6), fur)
		oval(Vector2(s * 6, 7), Vector2(2.7, 3.3), CREAM, 0.5 * s)
	oval(Vector2(0, -3), Vector2(12.6, 10), edge)
	oval(Vector2(0, -3.6), Vector2(12.4, 9.85), fur)
	for s in [-1, 1]:
		oval(Vector2(s * 7.7, -0.4), Vector2(2.5, 1.45), Color("ff929d"))
		var eye := Vector2(s * 5.1, -4)
		oval(eye, Vector2(2.35, 2.9), INK)
		dot(eye - Vector2(0.6, 1), 1, Color.WHITE)
		dot(eye + Vector2(0.65, 1.1), 0.48, Color.WHITE)
		oval(Vector2(s * 1.8, 0), Vector2(2.6, 2.1), Color.WHITE)
		draw_arc(Vector2(s * 1.2, -0.45), 1.2, 0, PI, 12, INK, 0.55, true)
	oval(Vector2(0, -1), Vector2(1.25, 0.85), Color("ae5869"))
	flower(Vector2(8, -10), 3.6, ROSE)
