extends Node2D
## Osnovni oblici u lokalnim koordinatama, bez dodatnih čvorova za svaki detalj.
const INK := Color("593956")
const ROSE := Color("fa679e")
const CREAM := Color("fff8e8")
const GOLD := Color("ffcd59")


func oval(p: Vector2, radii: Vector2, color: Color, angle := 0.0) -> void:
	draw_set_transform(p, angle, radii / 32.0)
	draw_circle(Vector2.ZERO, 32.0, color, true, -1, true)
	draw_set_transform(Vector2.ZERO)


func dot(p: Vector2, radius: float, color: Color) -> void:
	oval(p, Vector2.ONE * radius, color)


func flower(p: Vector2, r: float, color: Color) -> void:
	for i in 5:
		dot(p + Vector2.UP.rotated(i * TAU / 5) * r * 0.56, r * 0.48, color)
	dot(p, r * 0.38, GOLD)


func sparkle(p: Vector2, r: float, color := Color.WHITE) -> void:
	var pts := PackedVector2Array()
	for i in 8:
		pts.append(p + Vector2.UP.rotated(i * PI / 4) * r * (1.0 if i % 2 == 0 else 0.3))
	draw_colored_polygon(pts, color)


func face(p: Vector2, r: float) -> void:
	for side in [-1, 1]:
		oval(p + Vector2(side * 1.35, 0.35) * r, Vector2(0.48, 0.26) * r, Color("ff9eab"))
		oval(p + Vector2(side * 0.9, -0.15) * r, Vector2(0.19, 0.29) * r, INK)
	draw_arc(p, r * 0.42, 0.25, PI - 0.25, 12, INK, r * 0.15, true)
