extends "res://scripts/storybook/art.gd"

var outfit := "flower"
var actor: CharacterBody2D
var _time := 0.0
var _next_draw := 0.0
var _step := 0.0
var _air := false
var _cycle := 0.0
var _pace := 0.0
var _rise := 0.0
var _landing := 0.0


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time += delta
	if actor != null:
		var airborne := not actor.is_on_floor()
		if _air and not airborne: _landing = 1.0
		_air = airborne
		_landing = move_toward(_landing,0.0,delta*5.8)
		_rise = move_toward(_rise,clampf(-actor.velocity.y/280.0,-1,1) if _air else 0.0,delta*8.0)
		_pace = move_toward(_pace,minf(absf(actor.velocity.x)/153.0,1.0) if not _air else 0.0,delta*9.0)
		_cycle = fmod(_cycle+delta*clampf(absf(actor.velocity.x)*0.105,6.0,19.0),TAU)
		_step = sin(_cycle)*_pace
	if Game.touch_device:
		if _time < _next_draw:
			return
		# Pozicija se pomera punom brzinom. Ređe menjamo samo pozu.
		_next_draw = _time + (0.032 if actor else 0.08)
	queue_redraw()


func _draw() -> void:
	var fairy := outfit == "fairy"
	var bunny := outfit == "bunny"
	var dress := Color("9a72ee") if bunny else (Color("48c7bc") if fairy else ROSE)
	var hair := Color("ff9659") if fairy else Color("ffd665")
	var shadow := Color("cc603b") if fairy else Color("d98b43")
	if not fairy:
		match outfit:
			"unicorn": dress = Color("bf87ed")
			"princess": dress = Color("f26490")
			"pixie": dress = Color("48c99c")
			"mermaid": dress = Color("40bcd2")
		hair = Color(["ffd665", "9c6349", "533d61", "f98dae", "e97146"][int(Game.home.get("hair", 0)) % 5])
		shadow = hair.darkened(0.24)
	var skin := Color("ffe2c9")
	var bob := sin(_time * 3.2)*0.35-absf(_step)*0.85+_landing*1.2
	var head := Vector2(0, -9 + bob)
	for side in [-1, 1]:
		var s := float(side)
		if fairy or outfit == "pixie":
			oval(Vector2(s * 9, 1), Vector2(4, 8), Color("e6fcff"), s * 0.72)
			oval(Vector2(s * 9, 5), Vector2(3, 5), Color("a7eefa"), s * 1.9)
		var tail := head + Vector2(s*9.2-_pace*1.2,1+sin(_time*4+s)*0.7+_rise*1.5+_step*s*0.6)
		var cut := 0 if fairy else int(Game.home.get("cut", 0))
		if cut == 1:
			tail.y -= 8
		elif cut == 2:
			oval(tail + Vector2(0, 5), Vector2(4.4, 11), hair, -s * 0.2)
		oval(tail, Vector2(4.5, 6.4), shadow, -s * 0.35)
		oval(tail + Vector2(0, -0.9), Vector2(4, 5.5), hair, -s * 0.35)
		dot(tail + Vector2(0, -4.5), 2.1, dress)
		var stride := 0.7+0.4*_rise if _air else _step
		var lift := (1.7+s*1.2+_rise) if _air else maxf(0.0,s*cos(_cycle))*_pace*2.9
		var foot := Vector2(s*(3.0+2.35*stride),11-lift)
		if outfit == "mermaid":
			oval(Vector2(0, 6), Vector2(6.6, 7), dress)
			oval(Vector2(s * 3.2, 12), Vector2(4.6, 2.2), Color("71ead8"), -s * 0.5)
		else:
			draw_line(Vector2(s * 2.5, 4), foot, CREAM, 3.5, true)
			oval(foot, Vector2(2.9, 1.85), dress.darkened(0.22))
			oval(foot - Vector2(0, 0.6), Vector2(2.55, 1.25), dress)
		var hand := Vector2(s*(8-1.2*_step), -1.8-_rise*2.3+s if _air else 3+s*_step*2.7)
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
	if outfit == "princess":
		for i in [-1, 0, 1]:
			oval(head + Vector2(i * 3.6, -10), Vector2(2.1, 4 if i else 5), GOLD, i * 0.36)
			dot(head + Vector2(i * 4.6, -13 if i else -15), 1.3, CREAM)
		oval(head + Vector2(0,-8), Vector2(6, 1.7), GOLD)
		dot(head + Vector2(0,-10), 1.7, ROSE)
	elif outfit == "unicorn":
		for s in [-1, 1]:
			oval(head + Vector2(7 * s,-9), Vector2(2.6,5), CREAM, s * 0.55)
		for i in 6:
			dot(head + Vector2(0, -9 - 1.65 * i), 3.1 - 0.42 * i, GOLD if i % 2 else CREAM)
		for i in 4:
			flower(head + Vector2(-5 + i * 3.2,-8), 2.5, Color(["ff91bb","ffcf62","84ebdd","bdb1ff"][i]))
	if not fairy and Game.home.get("bow", false):
		for s in [-1,1]:
			oval(head + Vector2(7 + 2.5*s,-6), Vector2(2.7,3.5), ROSE, -0.3 * s)
		dot(head + Vector2(7,-6), 1.9, CREAM)
		return
	flower(head + Vector2(7.4, -6.8), 3.7, Color.WHITE if fairy else ROSE)
	flower(head + Vector2(9.9, -3.3), 2.0, CREAM)
