extends Node2D
## Ikona u tački nivoa: skok sa platforme na platformu ili deo slagalice.
## Crta se poligonima, bez fontova i emodžija.
const PATH := Color("72458d")
var jumping := false


func _draw() -> void:
	if jumping:
		for x in [-15.0, 15.0]:
			_platform(Vector2(x, 13))
		for i in 6:
			draw_circle(_arc(-13.0 + i * 4.2), 2.5, PATH, true, -1, true)
		# Strelica pada na desnu platformu.
		var tip := _arc(13.5)
		var dir := Vector2(1, 40.0 * 13.5 / 169.0).normalized()
		var side := dir.orthogonal()
		draw_colored_polygon(PackedVector2Array([
			tip, tip - dir * 11 + side * 5.5, tip - dir * 11 - side * 5.5]), PATH)
	else:
		var tile := StyleBoxFlat.new()
		tile.set_corner_radius_all(4)
		tile.bg_color = Color("187f94")
		draw_style_box(tile, Rect2(-16, -12, 28, 28))
		draw_circle(Vector2(-2, -15), 6, tile.bg_color, true, -1, true)
		draw_circle(Vector2(14, 2), 6, tile.bg_color, true, -1, true)
		draw_circle(Vector2(-16, 2), 5.5, Color("fff8ea"), true, -1, true)
		draw_circle(Vector2(-2, 16), 5.5, Color("fff8ea"), true, -1, true)


## Parabola skoka od leve do desne platforme, vrh je na sredini.
func _arc(x: float) -> Vector2:
	return Vector2(x, 4.0 - 20.0 * (1.0 - pow(x / 13.0, 2)))


func _platform(center: Vector2) -> void:
	var soil := StyleBoxFlat.new()
	soil.bg_color = Color("c0784a")
	soil.set_corner_radius_all(3)
	draw_style_box(soil, Rect2(center - Vector2(9, 2), Vector2(18, 8)))
	var grass := StyleBoxFlat.new()
	grass.bg_color = Color("62b85a")
	grass.set_corner_radius_all(3)
	draw_style_box(grass, Rect2(center - Vector2(10, 5), Vector2(20, 6)))
