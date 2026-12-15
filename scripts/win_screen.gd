extends CanvasLayer
## Winning screen. Prikazuje se kad Eva spasi macu Carlija.
##
## Sve na srpskom, velikim slovima, sa brojevima koji se animirano
## "namotavaju" - detetu je to nagrada koju gleda, ne tekst koji cita.

signal replay_requested
signal map_requested

@onready var dim: ColorRect = $Dim
@onready var panel: Control = $Center/Panel
@onready var title: Label = $Center/Panel/Rows/Title
@onready var subtitle: Label = $Center/Panel/Rows/Subtitle
@onready var stars_value: Label = $Center/Panel/Rows/Stats/StarsBox/Value
@onready var time_value: Label = $Center/Panel/Rows/Stats/TimeBox/Value
@onready var hint: Label = $Center/Panel/Rows/Hint
@onready var confetti: Node2D = $Confetti
@onready var btn_map: Button = $Center/Panel/Rows/Buttons/Map
@onready var btn_again: Button = $Center/Panel/Rows/Buttons/Again
@onready var star_box: Control = $Center/Panel/Rows/Stats/StarsBox/IconBox
@onready var time_box: Control = $Center/Panel/Rows/Stats/TimeBox/IconBox

## Zvezdica i sat kao poligoni - web font ne sadrzi ★ ◷ (bile bi kockice).
const StarIcon := preload("res://scenes/hud_star.tscn")

var _shown := false
var _panel_scale := 1.0


## Na uskom ekranu panel se skalira da tekst ostane citljiv i da
## panel ne izadje van ekrana.
const PANEL_WIDTH := 560.0
const PANEL_MARGIN := 0.92


func _ready() -> void:
	visible = false
	layer = 10
	# visible=false na CanvasLayer skriva GRAFIKU, ali njegovi Control
	# cvorovi i dalje hvataju misa. Panel je zato jeo klikove u
	# mini-igrama: karte memorija su bile tacno pod njim, pa nisu
	# reagovale (bojenje je radilo jer je skoljka nize, van panela).
	# Zato se obrada ulaza gasi eksplicitno dok ekran nije prikazan.
	_set_input_enabled(false)

	if Game.storybook:
		Game.Style.button(btn_map, Color("8259aa"))
		Game.Style.button(btn_again, Color("ca508c"))
		dim.color = Color("51355f96")
	_build_icons()
	btn_map.pressed.connect(func() -> void:
		Audio.play("star")
		map_requested.emit()
	)
	btn_again.pressed.connect(func() -> void:
		Audio.play("jump")
		replay_requested.emit()
	)

	_fit_panel()
	# Vezi samo jednom: show_result se moze pozvati ponovo (restart nivoa),
	# a dupla veza je ispisivala gresku u konzoli na svaki frejm.
	if not get_viewport().size_changed.is_connected(_fit_panel):
		get_viewport().size_changed.connect(_fit_panel)



## Ukljuci/iskljuci hvatanje misa za CEO ekran, rekurzivno.
##
## Cuva originalni mouse_filter svakog cvora u meta podatku, pa vracanje
## ne pretvori sve u STOP - Rows/Center su namerno IGNORE/PASS.
func _set_input_enabled(on: bool) -> void:
	_apply_filter(self, on)


func _apply_filter(n: Node, on: bool) -> void:
	for c in n.get_children():
		if c is Control:
			var ct := c as Control
			if not ct.has_meta("orig_filter"):
				ct.set_meta("orig_filter", int(ct.mouse_filter))
			if on:
				ct.mouse_filter = int(ct.get_meta("orig_filter")) as Control.MouseFilter
			else:
				ct.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_apply_filter(c, on)



## Uklopi panel u sirinu ekrana (telefon u portretu je uzak).
func _fit_panel() -> void:
	var vp := get_viewport().get_visible_rect().size
	if vp.x <= 0.0:
		return
	# Nikad ne uvecavaj preko 1.0 - samo smanji ako ne staje.
	var s := minf(1.0, (vp.x * PANEL_MARGIN) / PANEL_WIDTH)
	panel.pivot_offset = Vector2(PANEL_WIDTH * 0.5, 170.0)
	panel.scale = Vector2(s, s)
	_panel_scale = s


## Prikazi ekran sa rezultatom.
func show_result(stars: int, total: int, time_text: String) -> void:
	if _shown:
		return
	_shown = true
	visible = true
	_set_input_enabled(true)

	title.text = "BRAVO EVA!"
	subtitle.text = "Spasila si %s" % Game.rescued_friend
	hint.text = "M = mapa   ·   R = ponovo"
	if Game.storybook:
		btn_map.text = "DALJE"
		hint.text = "Vraćamo se na ostrvo…"
		# Dovoljno vremena za nagradu i izbor ponovnog igranja.
		var back := create_tween()
		back.tween_interval(6.0)
		back.tween_callback(map_requested.emit)

	stars_value.text = "0"
	time_value.text = time_text

	# Ulazna animacija: zatamnjenje, pa panel uleti odozgo.
	dim.modulate.a = 0.0
	panel.scale = _panel_scale * Vector2(0.75, 0.75)
	panel.modulate.a = 0.0

	# Konfeti krecu odmah - ne vezuj ih na kraj tween lanca.
	confetti.start()
	if Game.storybook and total > 0 and stars >= total:
		title.text = "SVE ZVEZDICE!"
		for i in 5:
			var prize := Game.Style.Trinket.new()
			prize.position = Vector2(panel.size.x/2.0 + (i-2)*66, -38 + absi(i-2)*8)
			prize.scale = Vector2.ZERO
			panel.add_child(prize)
			var glow := prize.create_tween()
			glow.tween_property(prize,"scale",Vector2.ONE*3.1,0.45).set_delay(0.45+i*0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var tw := create_tween()
	tw.tween_property(dim, "modulate:a", 1.0, 0.4)
	tw.parallel().tween_property(panel, "modulate:a", 1.0, 0.4)
	tw.parallel().tween_property(panel, "scale", _panel_scale * Vector2.ONE, 0.6) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# Brojac zvezdica se "namotava" do konacne cifre.
	tw.tween_method(
		func(v: float) -> void: stars_value.text = "%d / %d" % [int(v), total],
		0.0, float(stars), 0.7
	).set_ease(Tween.EASE_OUT)

	tw.tween_callback(_pulse.bind(stars_value))

## Ikonice u statistici: zvezdica (poligon) i sat (nacrtan poligonima).
func _build_icons() -> void:
	var st: Node2D = StarIcon.instantiate()
	st.position = Vector2(60, 24)
	st.scale = Vector2(1.7, 1.7)
	star_box.add_child(st)

	time_box.add_child(_make_clock())


## Sat od poligona - obod, lice, dve kazaljke.
func _make_clock() -> Node2D:
	var root := Node2D.new()
	root.position = Vector2(60, 24)

	root.add_child(_disc(19.0, Color(0.25, 0.45, 0.7)))
	root.add_child(_disc(15.5, Color(0.45, 0.72, 0.95)))
	root.add_child(_disc(13.0, Color(0.93, 0.97, 1.0)))

	var h := Polygon2D.new()
	h.color = Color(0.2, 0.32, 0.5)
	h.polygon = PackedVector2Array([
		Vector2(-1.4, 1.4), Vector2(1.4, 1.4), Vector2(1.0, -7.5), Vector2(-1.0, -7.5),
	])
	root.add_child(h)

	var m := Polygon2D.new()
	m.color = Color(0.2, 0.32, 0.5)
	m.polygon = PackedVector2Array([
		Vector2(-1.2, -1.2), Vector2(-1.2, 1.2), Vector2(8.0, 0.9), Vector2(8.0, -0.9),
	])
	root.add_child(m)

	return root


func _disc(r: float, col: Color, seg := 22) -> Polygon2D:
	var pts := PackedVector2Array()
	for i in seg:
		var a := TAU * float(i) / float(seg)
		pts.append(Vector2(cos(a), sin(a)) * r)
	var p := Polygon2D.new()
	p.color = col
	p.polygon = pts
	return p


func _pulse(node: Control) -> void:
	var tw := create_tween()
	tw.tween_property(node, "scale", Vector2(1.25, 1.25), 0.12)
	tw.tween_property(node, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_ELASTIC)
