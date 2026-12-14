extends "res://scripts/storybook/art.gd"

var outfit := "flower"
var actor: CharacterBody2D
var _time := 0.0
var _step := 0.0
var _air := false


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time += delta
	if actor != null:
		_air = not actor.is_on_floor()
		_step = sin(_time * 17.0) * minf(absf(actor.velocity.x) / 162.0, 1.0)
	queue_redraw()


func _draw() -> void:
	var fairy := outfit == "fairy"
	var bunny := outfit == "bunny"
	var dress := Color("9a72ee") if bunny else (Color("48c7bc") if fairy else ROSE)
	var hair := Color("ff9659") if fairy else Color("ffd665")
	var shadow := Color("cc603b") if fairy else Color("d98b43")
	var skin := Color("ffe2c9")
	var bob := sin(_time * 3.2) * 0.35
	var head := Vector2(0, -9 + bob)
	for side in [-1, 1]:
		var s := float(side)
		if fairy:
			oval(Vector2(s * 9, 1), Vector2(4, 8), Color("e6fcff"), s * 0.72)
			oval(Vector2(s * 9, 5), Vector2(3, 5), Color("a7eefa"), s * 1.9)
		var tail := head + Vector2(s * 9.2, 1 + sin(_time * 4 + s) * 0.7)
		oval(tail, Vector2(4.5, 6.4), shadow, -s * 0.35)
		oval(tail + Vector2(0, -0.9), Vector2(4, 5.5), hair, -s * 0.35)
		dot(tail + Vector2(0, -4.5), 2.1, dress)
		var stride := 1.0 if _air else _step
		var foot := Vector2(s * (3.0 + 1.9 * stride), 11 - maxf(0, s * stride) * 2)
		draw_line(Vector2(s * 2.5, 4), foot, CREAM, 3.5, true)
		oval(foot, Vector2(2.9, 1.85), dress.darkened(0.22))
		oval(foot - Vector2(0, 0.6), Vector2(2.55, 1.25), dress)
		var hand := Vector2(s * 8, -2 if _air else 3 + s * _step * 2)
		draw_line(Vector2(s * 3, 0), hand, skin, 3.2, true)
		dot(hand, 1.85, skin)
		dot(Vector2(s * 5, 0.7), 2.6, dress.lightened(0.38))
	oval(Vector2(0, 6), Vector2(8.1, 2.6), CREAM)
	draw_colored_polygon(PackedVector2Array([Vector2(-4, -2), Vector2(4, -2),
		Vector2(8, 6), Vector2(-8, 6)]), dress)
	for x in [-5, 0, 5]:
		oval(Vector2(x, 5.4), Vector2(3, 2), dress)
		dot(Vector2(x, 5.7), 0.65, CREAM)
	flower(Vector2(0, 2.5), 1.9, Color.WHITE)
	oval(head, Vector2(11.5, 10.6), shadow)
	oval(head - Vector2(0, 0.65), Vector2(11, 10.3), hair)
	oval(head + Vector2(0, 1.6), Vector2(9.9, 8.15), skin)
	for side in [-1, 1]:
		var s := float(side)
		var eye := head + Vector2(s * 4.3, 2.1)
		oval(eye + Vector2(s * 2.5, 2.1), Vector2(2.1, 1.1), Color("ff9e9d"))
		if fmod(_time, 3.8) > 3.66:
			draw_arc(eye, 1.65, PI, TAU, 10, INK, 0.9, true)
		else:
			oval(eye, Vector2(2.08, 2.72), INK)
			oval(eye + Vector2(0, 0.75), Vector2(1.69, 1.68), Color("3d9ac5"))
			dot(eye, 1.28, Color("353055"))
			dot(eye - Vector2(0.62, 1.05), 0.88, Color.WHITE)
			dot(eye + Vector2(0.75, 1.2), 0.44, Color.WHITE)
			draw_line(eye + Vector2(s * 1.2, -1.35), eye + Vector2(s * 2.6, -2.4), INK, 0.75, true)
	draw_arc(head + Vector2(0, 4.1), 1.65, 0.22, PI - 0.22, 12, INK, 0.8, true)
	oval(head + Vector2(-4, -5.2), Vector2(7.2, 3.7), hair, -0.54)
	oval(head + Vector2(5.2, -5.5), Vector2(6, 3.7), hair, 0.67)
	oval(head + Vector2(-4, -7.6), Vector2(3.4, 0.93), hair.lightened(0.55), -0.4)
	if bunny:
		for s in [-1, 1]:
			var ear := head + Vector2(s * 4.7, -12.5)
			oval(ear, Vector2(3.1, 7.3), CREAM, s * 0.29)
			oval(ear, Vector2(1.55, 5.25), Color("ffb3cb"), s * 0.29)
		draw_arc(head, 10.1, PI + 0.44, TAU - 0.44, 30, CREAM, 2.1, true)
	flower(head + Vector2(7.4, -6.8), 3.7, Color.WHITE if fairy else ROSE)
	flower(head + Vector2(9.9, -3.3), 2.0, CREAM)
