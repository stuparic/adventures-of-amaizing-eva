extends "res://scripts/storybook/art.gd"

var kind := "star"


func _draw() -> void:
	match kind:
		"star":
			var pts := PackedVector2Array()
			for i in 10:
				pts.append(Vector2.UP.rotated(i * PI / 5) * (8.4 if i % 2 == 0 else 5.2))
			draw_colored_polygon(pts, Color("ffdf52"))
			pts.append(pts[0])
			draw_polyline(pts, Color("ed922d"), 1.15, true)
			face(Vector2(0, 0.3), 2.45)
			sparkle(Vector2(-2.7, -3.5), 1.3)
		"flower":
			draw_line(Vector2.ZERO, Vector2(0, 24), Color("51a78b"), 2.8, true)
			for s in [-1, 1]:
				oval(Vector2(s * 4, 14), Vector2(5, 2.5), Color("58c896"), s * -0.55)
			flower(Vector2.ZERO, 11, Color("ff93bc"))
			dot(Vector2.ZERO, 5.6, GOLD)
			face(Vector2.ZERO, 2.6)
		"bubble":
			dot(Vector2.ZERO, 25, Color("b1ebff36"))
			draw_arc(Vector2.ZERO, 25, 0, TAU, 56, Color("fffcff"), 1.5, true)
			draw_arc(Vector2.ZERO, 22, 3.7, 4.28, 16, Color.WHITE, 2.4, true)
			draw_arc(Vector2.ZERO, 23, 0.5, 1.95, 20, Color("ffbede"), 2, true)
			sparkle(Vector2(17, -18), 5)
			flower(Vector2(-17, 18), 5, ROSE)
