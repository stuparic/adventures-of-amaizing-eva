extends Control
## Aktivna je samo jedna velika figura. Male sličice ne pokreću zvuk ni ovu animaciju.
const PROFILES := {
	"maca":["stretch","purr",1.0], "macak":["stretch","purr",0.82],
	"zeka":["hop","hop",1.05], "kuca":["wag","woof",1.0],
	"veverica":["hop","rustle",1.22], "vevericaB":["hop","chime",1.12],
	"panda":["roll","rumble",1.18], "crvenapanda":["wag","rustle",1.04],
	"koala":["stretch","coo",0.85], "medvedic":["roll","rumble",0.87],
	"lisica":["wag","chirp",0.72], "jez":["roll","rustle",0.94],
	"krtica":["dig","tap",0.77], "dabar":["dig","tap",1.18],
	"jelen":["hop","tap",0.94], "vidra":["swim","bubble",1.17],
	"ptica":["fly","chirp",1.0], "pile":["hop","chirp",1.29],
	"sova":["tilt","coo",1.0], "pingvin":["waddle","tap",1.04],
	"pahuljica":["waddle","chirp",0.88], "labud":["swim","coo",1.21],
	"feniks":["fly","whistle",0.93], "slepimis":["fly","wings",0.84],
	"delfin":["swim","whistle",1.15], "morskikonj":["swim","bubble",1.29],
	"kornjaca":["tilt","bubble",0.73], "hobotnica":["waddle","bubble",0.96],
	"rakic":["scuttle","tap",1.35], "mornarka":["swim","song",1.45],
	"zmaj":["fly","rumble",1.02], "zmajcic":["hop","rumble",1.4],
	"iskrica":["fly","chime",1.29], "vila":["fly","chime",1.0],
	"robot":["waddle","beep",0.93], "vanzemaljac":["float","beep",1.21],
	"pcela":["fly","wings",1.25], "leptir":["fly","wings",1.02],
	"zabica":["hop","croak",1.0], "puzic":["tilt","bubble",0.88],
	"jagnje":["hop","baa",1.0], "jednorog":["hop","chime",0.92],
	"kit":["swim","song",0.86], "skoljka":["tilt","chime",0.78],
	"oblak":["float","wings",0.72], "danica":["float","chime",1.2],
}
const HOME := Vector2(200,175)
const Pet := preload("res://scripts/storybook/pet.gd")
const Toy := preload("res://scripts/storybook/toy.gd")
var model := Pet.new()
var voice := AudioStreamPlayer.new()
var book: Button
var profile: Array
var sleeping := false
var reaction := ""
var age := 0.0
var phase := 0.0
var cooldown := 0.0
var next_pose := 3.0
var next_draw := 0.0
var pointer := -1
var travel := 0.0
var last := Vector2.ZERO
var side := 1.0
var rest_scale := 7.3
var dream := Toy.new()


func setup(key: String, story: Button, nap: bool) -> void:
	name = "pet"
	position = Vector2(400,129)
	size = Vector2(400,346)
	book = story
	profile = PROFILES[key]
	phase = (key.hash()%61)*0.1
	next_pose += phase*0.38
	model.kind = key
	model.position = HOME
	if key in ["zeka","jelen","jednorog"]: rest_scale = 6.65
	if key in Game.BABIES: rest_scale = 6.6
	model.scale = Vector2.ONE*rest_scale
	add_child(model)
	model.set_process(false)
	voice.bus = Audio.BUS_SFX
	voice.volume_db = -14 if profile[1] in ["purr","rustle","wings"] else -19
	voice.stream = load("res://audio/pets/%s.wav" % profile[1])
	Audio._apply_web_playback(voice)
	add_child(voice)
	dream.kind = "moon"
	dream.position = Vector2(318,72)
	add_child(dream)
	_sleep(nap)


func _draw() -> void:
	draw_set_transform(Vector2(200,289),0,Vector2(1,0.16))
	draw_circle(Vector2.ZERO,100,Color("49646035"))
	draw_set_transform(Vector2.ZERO)


func _gui_input(event: InputEvent) -> void:
	var id := -2
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		id = event.index
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		if event is InputEventMouseButton and event.button_index != MOUSE_BUTTON_LEFT: return
		if event.pressed:
			if pointer != -1: return
			pointer = id
			last = event.position
			travel = 0
		elif pointer == id:
			pointer = -1
			if not event.canceled and travel < 34:
				var p: Vector2 = event.position - HOME
				side = -1 if p.x < 0 else 1
				if sleeping:
					_sleep(false)
					_react("wake")
				else:
					_react("head" if p.y < -42 else ("paw" if absf(p.x)>62 or p.y>37 else "nose"))
	elif (event is InputEventMouseMotion or event is InputEventScreenDrag) and pointer == id:
		var at: Vector2 = event.position
		if not sleeping and Rect2(Vector2.ZERO,size).has_point(at):
			var previous := travel
			travel += at.distance_to(last)
			if travel >= 260:
				_sleep(true)
			elif previous < 34 and travel >= 34:
				_react("stroke")
		last = at
	else: return
	accept_event()


func _sleep(value: bool) -> void:
	sleeping = value
	model.sleepy = value
	dream.visible = value
	reaction = ""
	model.waving = false
	model.motion = 0
	model.queue_redraw()


func _react(zone: String) -> void:
	if cooldown > 0 and zone not in ["wake","stroke"]: return
	reaction = zone
	age = 0
	next_pose = 3.8
	cooldown = 0.42
	if not book.reading and not Audio.is_muted() and not Audio.speaking() and not voice.playing:
		voice.pitch_scale = profile[2] * (1.08 if zone == "paw" else 1.0)
		voice.play()
	var token := Toy.new()
	token.kind = "trail" if zone in ["paw","wake"] else "heart"
	token.position = Vector2(200+side*122,107)
	add_child(token)
	var tw := token.create_tween().set_parallel()
	tw.tween_property(token,"position:y",33,0.65)
	tw.tween_property(token,"modulate:a",0,0.35).set_delay(0.3)
	tw.chain().tween_callback(token.queue_free)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_VISIBILITY_CHANGED:
		pointer = -1


func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	if voice.playing and (book.reading or Audio.speaking() or Audio.is_muted()): voice.stop()
	cooldown -= delta
	phase += delta
	next_pose -= delta
	age += delta
	next_draw -= delta
	if next_draw > 0: return
	next_draw = 1.0/30 if reaction != "" else 1.0/15
	var gait: String = profile[0]
	if next_pose <= 0 and not sleeping:
		next_pose = 4.4 / float(profile[2])
		age = 0
		reaction = "idle"
	var t := minf(age / (1.25 if reaction == "stroke" else 0.96),1)
	if t >= 1: reaction = ""
	var pulse := sin(PI*t) if reaction != "" else 0.0
	var strength := pulse*(0.45 if reaction == "idle" else 1.0)
	var sway := sin(phase*2.5)
	var bounce := strength * absf(sin(t*TAU))
	var shift := Vector2.ZERO
	var lean := 0.0
	var stretch := sway*0.014
	model.sleepy = sleeping or reaction == "stroke" or (reaction == "head" and pulse>0.35) or fmod(phase,3.8)<0.13
	model.waving = reaction == "paw" and pulse>0.2
	model.motion = 0 if sleeping else (0.12*sway+strength*sin(t*TAU*3))
	if sleeping:
		lean = -0.12
		stretch = -0.08+0.025*sin(phase*2)
		shift.y = 10
		dream.position.y = 69+sway*7
	elif reaction in ["head","stroke"]:
		lean = side*0.17*pulse
		stretch -= 0.05*pulse
	elif reaction == "paw":
		lean = -side*0.15*pulse
		shift.y = -14*bounce
	else:
		match gait:
			"hop":
				shift.y = -33*bounce
				stretch += 0.065*strength*sin(4*PI*t-1.5)
			"fly","float":
				shift.y = -9*sway-19*strength
				lean = sin(t*TAU)*strength*0.15
			"roll","waddle","scuttle":
				shift.x = strength*sin(t*TAU)*(60 if gait=="scuttle" else 23)
				lean = shift.x*0.008
				shift.y = -10*bounce
			"swim":
				shift = Vector2(33*strength*sin(t*TAU),-18*bounce-5*sway)
				lean = -0.23*strength*cos(t*TAU)
			"stretch","dig":
				stretch += (-0.12*bounce if gait=="dig" else 0.09*strength)
				shift.y = -stretch*84
			"wag": lean = strength*0.08*sin(6*PI*t)
			"tilt": lean = side*strength*0.24
	model.position = HOME+shift
	model.rotation = lean
	model.scale = Vector2(1.0-stretch*0.4,1.0+stretch)*rest_scale
	model.queue_redraw()
