extends "res://scripts/storybook/art.gd"
## Aktivnost živi samo dok je otvorena ova stranica u selu.
const PINK := Color("e84784")
const ACCESSORIES := ["bow","garden","trail"]
const HOME := Vector2(600,297)
var host: Control
var mode: String
var friend: Node2D
var heading: Label
var hint: Label
var targets: Array[Node2D] = []
var meter: Array[Node2D] = []
var tool: Node2D
var completed := 0
var busy := false
var tool_motion: Tween
var rinsing := false
var finger := -1
var last := Vector2.ZERO
var side := 1


func setup(village: Control, activity: String) -> void:
	host = village
	mode = activity
	name = "CareActivity"
	heading = host.label("",Vector2(600,55),860,39)
	hint = host.label("",Vector2(600,545),850,32)
	var large: bool = host.selected in ["zeka","jelen","jednorog","robot","vanzemaljac"]
	friend = host.pet(self,host.selected,HOME,8.2 if large else 9.25)
	friend.set_process(false)
	side = 1 if host.selected.hash()%2 == 0 else -1
	for i in 3:
		meter.append(host.icon(self,"heart",Vector2(1084,202+90*i),1.06,Color("e1cce1")))
	var field := Control.new()
	field.name = "PlaySurface"
	field.position = Vector2(104,108)
	field.size = Vector2(900,395)
	host.board.add_child(field)
	field.gui_input.connect(_input_field.bind(field.position))
	match mode:
		"ball":
			heading.text = "Dodaj loptu"
			hint.text = "Dodirni loptu da je baciš"
			_target("ball",_ball_place(0),1.85)
			var designs := ["trail","heart","garden","moon","bow"]
			host.icon(targets[0],designs[host.selected.hash()%designs.size()],Vector2.ZERO,0.45)
		"heart":
			heading.text = "Vreme za maženje"
			hint.text = "Prati srca prstićem"
			_target("heart",_spot(0),1.2)
		"bath","brush":
			var bath := mode == "bath"
			heading.text = "Kupanje" if bath else "Četkanje"
			hint.text = "Nasapunjaj flekice" if bath else "Skini listiće četkom"
			for i in 3:
				_target("smudge" if bath else "leaf",_spot(i),1.2)
			tool = host.icon(self,"bath" if bath else "brush",Vector2(250,314),1.85)
			tool.rotation = 0.35
	for target in targets:
		_pulse(target)


func _draw() -> void:
	oval(Vector2(600,449),Vector2(336,40),Color("4c776733"))
	if mode == "bath":
		oval(Vector2(600,413),Vector2(303,61),Color("4897c4"))
		oval(Vector2(600,402),Vector2(301,56),Color("93e4fa"))
		for i in 9:
			dot(Vector2(368+i*58,407+sin(i*1.9)*15),10+i%3*4,Color("e9ffff"))
	if mode == "ball":
		var p := _ball_place(mini(completed,2))
		oval(p+Vector2(0,52),Vector2(58,11),Color("566d903f"))
	for i in 3:
		dot(Vector2(1084,202+90*i),39,CREAM)


func _spot(i: int) -> Vector2:
	var dx := 0.0
	if host.selected in ["morskikonj","labud","kornjaca","puzic"]: dx = -32.0
	return HOME+Vector2(dx,0)+Vector2([Vector2(-81,-82),Vector2(0,69),Vector2(81,-82)][i])*Vector2(side,1)


func _ball_place(i: int) -> Vector2:
	return Vector2(600+side*[303,-299,265][i], [382,325,238][i])


func _target(key: String, at: Vector2, factor: float) -> void:
	targets.append(host.icon(self,key,at,factor,PINK))


func _pulse(item: Node2D) -> void:
	var size := item.scale
	var tw := item.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	tw.tween_property(item,"scale",size*1.13,0.48)
	tw.tween_property(item,"scale",size,0.48)


func _input_field(event: InputEvent, offset: Vector2) -> void:
	var id := -2
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		id = event.index
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		if event is InputEventMouseButton and event.button_index != MOUSE_BUTTON_LEFT: return
		if not event.pressed:
			if id == finger: finger = -1
			return
		if finger != -1: return
		finger = id
		last = event.position+offset
		_hit(last)
	elif (event is InputEventMouseMotion or event is InputEventScreenDrag) and id == finger:
		var pos: Vector2 = event.position+offset
		if pos.distance_to(last) >= 12:
			last = pos
			_hit(pos)


func _hit(pos: Vector2) -> void:
	if busy or completed >= 3: return
	var nearest := -1
	var radius := 86.0 if mode == "ball" else 70.0
	for i in targets.size():
		var distance := targets[i].position.distance_to(pos)
		if distance < radius:
			nearest = i
			radius = distance
	if nearest < 0: return
	var item := targets[nearest]
	if mode == "ball":
		_throw(item)
		return
	if tool:
		if tool_motion: tool_motion.kill()
		tool_motion = tool.create_tween()
		tool_motion.tween_property(tool,"position",item.position+Vector2(-16,10),0.12)
		tool_motion.tween_property(tool,"position",item.position+Vector2(48,-15),0.12)
		tool_motion.tween_property(tool,"position",Vector2(250,314),0.21)
	if mode == "bath" and not rinsing:
		if item.kind == "bath": return
		item.kind = "bath"
		item.queue_redraw()
		Audio.play("star")
		for spot in targets:
			if spot.kind == "smudge": return
		rinsing = true
		hint.text = "Isperi mehuriće"
		tool.kind = "drop"
		tool.queue_redraw()
		return
	targets.remove_at(nearest)
	if mode == "heart":
		friend.sleepy = true
		friend.queue_redraw()
		if completed < 2:
			_target("heart",_spot(completed+1),1.2)
			_pulse(targets.back())
	if mode == "bath":
		for i in 4:
			var drop: Node2D = host.icon(self,"drop",item.position,0.45)
			var splash := drop.create_tween().set_parallel()
			splash.tween_property(drop,"position",item.position+Vector2(44*i-66,55+30*(i%2)),0.42)
			splash.tween_property(drop,"modulate:a",0,0.42)
			splash.chain().tween_callback(drop.queue_free)
	var tw := item.create_tween().set_parallel()
	tw.tween_property(item,"position",item.position+Vector2(34,-78),0.42)
	tw.tween_property(item,"modulate:a",0.0,0.38)
	tw.chain().tween_callback(item.queue_free)
	_reward()


func _throw(ball: Node2D) -> void:
	busy = true
	var start := ball.position
	var end := HOME+Vector2(0,56)
	var tw := create_tween()
	tw.tween_method(_arc.bind(ball,start,end),0.0,1.0,0.52)
	tw.tween_callback(_reward)
	if completed < 2:
		tw.tween_method(_arc.bind(ball,end,_ball_place(completed+1)),0.0,1.0,0.62)
		tw.tween_callback(func(): busy = false)
	else:
		tw.tween_property(ball,"modulate:a",0,0.2)


func _arc(t: float, ball: Node2D, start: Vector2, end: Vector2) -> void:
	ball.position = start.lerp(end,t)+Vector2.UP*530*t*(1-t)
	ball.rotation = t*TAU


func _reward() -> void:
	meter[completed].tint = PINK
	meter[completed].queue_redraw()
	completed += 1
	queue_redraw()
	Audio.play("heart",0,0.9+completed*0.1)
	var hop := friend.create_tween().set_trans(Tween.TRANS_SINE)
	hop.tween_property(friend,"position:y",HOME.y-24,0.18)
	hop.tween_property(friend,"position:y",HOME.y,0.2)
	if completed != 3: return
	hint.text = "Bravo, Eva!"
	friend.waving = true
	friend.queue_redraw()
	if tool: tool.hide()
	if mode == "brush":
		heading.text = "Izaberi ukras"
		if Game.home.get("decoration_"+host.selected,"") != "":
			host.tool("wipe",Vector2(918,541),_choose.bind(-1),Color("7952ab"))
		hint.hide()
		for i in ACCESSORIES.size():
			host.tool(ACCESSORIES[i],Vector2(442+i*158,541),_choose.bind(i),[PINK,Color("238375"),Color("7952ab")][i])
		return
	_finish()


func _choose(index: int) -> void:
	if busy: return
	busy = true
	for key in ACCESSORIES: host.board.get_node(key).hide()
	if host.board.has_node("wipe"): host.board.get_node("wipe").hide()
	var chosen: String = ACCESSORIES[index] if index >= 0 else ""
	if index >= 0: host.icon(self,chosen,HOME+Vector2(74,-106),1.25)
	Game.remember("decoration_"+host.selected,chosen)
	heading.text = "Bravo, Eva!"
	_finish()


func _finish() -> void:
	host.celebrate()
	var end := create_tween()
	end.tween_interval(1.6)
	end.tween_callback(func():
		host.nap = mode == "heart"
		host.show_page("care")
	)
