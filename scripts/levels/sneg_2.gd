extends MinigameBase
## NIVO 11 — "Prebroj pahulje" (Snežna dolina)
##
## Na ekranu je grupa pahulja. Dete ih prebroji i dodirne pravi broj.
## Sest zadataka sa SLUCAJNIM brojem pahulja - drugi prolaz nije isti.
##
## Prilagodjeno petogodisnjaku:
##  - brojevi idu do 8: preko 5 dete mora da broji jedno po jedno
##  - pahulje su u JASNOM redu, ne razbacane - lakse za brojanje
##  - dodir na pahulju je BROJI naglas (ona poskoci i pobeli) - dete
##    moze da broji prstom, kao na papiru
##  - pogresan odgovor se samo zatrese, bez kazne i bez gubljenja srca
##  - tacan odgovor pokazuje zeleni znak i ide na sledeci zadatak
##
## Eva spasava ježa Bodljka.

## Koliko zadataka u jednom prolazu.
const TASK_COUNT := 6

## Koliko pahulja moze da bude u zadatku.
##
## Islo je do 5, ali je Eva to presla bez greske - prelako. Sada ide do 8:
## preko 5 dete vec mora da broji jedno po jedno, ne da prepozna grupu
## "na prvi pogled" (subitizacija radi do ~4-5). Zato je i dodir na
## pahulju koji je "prebroji" sada vazniji - to je alatka za brojanje.
const MIN_FLAKES := 3
const MAX_FLAKES := 8

## Najvise ovoliko pahulja u jednom redu; ostatak ide u novi red.
## Osam u jednom redu izlazi iz kadra na telefonu, pa 8 daje dva reda po 4.
const FLAKES_PER_ROW := 4

## Brojevi za ovaj prolaz, popunjava se u _ready(). NIJE fiksan niz:
## sa fiksnim redosledom dete zapamti odgovore i drugi put samo ponavlja,
## isto kao memori sa istim rasporedom.
var _tasks: Array[int] = []

## Ponudjeni brojevi - 1..8, pa dete uci da bira, ne da pogadja.
##
## Mereno ranije: 6 dugmadi u JEDNOM redu palo je na 40.2 fizickih px na
## telefonu, ispod cilja od 55px za detinji prst. Zato osam dugmadi ide u
## DVA reda po cetiri (BTN_ROWS) - meta ostaje ista kao sa pet u redu,
## a opseg brojeva je veci.
const CHOICES: Array[int] = [1, 2, 3, 4, 5, 6, 7, 8]

## Dugmadi se slazu u dva reda po cetiri.
const BTN_PER_ROW := 4

## Velicina dugmeta sa brojem. Veliko - telefon je primarni klijent.
##
## Mereno: 170px sa GAP 18 daje 51.8 fizickih px (cilj 55). Suzavanjem
## razmaka na 10 i sirenjem dugmeta na 190px ostaje ukupno 990px u
## viewportu od 1280, pa skala ostaje 1.0 a dugme ide na ~58px.
const BTN_SIZE := 190.0
const BTN_GAP := 10.0

## Pahulje se crtaju u redu; ovo je razmak izmedju njih.
## Pahulje su vece nego pre (40 -> 52): sa 8 pahulja i dva reda
## dugmadi ostaje dosta praznog prostora, a veca pahulja je i lakse
## meta za prst kad je dete "prebrojava" dodirom.
const FLAKE_STEP := 132.0
const FLAKE_R := 52.0

var _task := 0
var _flakes: Array[Node2D] = []
var _buttons: Array[Node2D] = []
var _stage: Node2D
var _flake_holder: Node2D
var _busy := false
## Koje je pahulje dete "prebrojalo" prstom - samo vizualna pomoc.
var _counted: Array[bool] = []


func _setup() -> void:
	friend_kind = "jez"
	biome = "sneg"
	task_text = "Koliko je pahulja? Dodirni broj."
	set_total_steps(3 if Game.storybook else TASK_COUNT)


func _ready() -> void:
	super()
	_stage = Node2D.new()
	add_child(_stage)
	_flake_holder = Node2D.new()
	_stage.add_child(_flake_holder)

	_build_tasks()
	_build_buttons()
	_show_task()
	_fit_stage()
	get_viewport().size_changed.connect(_fit_stage)


## Klik/dodir geometrijski - vidi komentar u ostalim mini-igrama:
## Button je Control (ekranski prostor), Area2D zavisi od physics pickinga.
func _input(event: InputEvent) -> void:
	if _busy or _done:
		return

	var pos := Vector2.ZERO
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT:
			return
		pos = mb.position
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if not st.pressed:
			return
		pos = st.position
	else:
		return

	var world: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * pos
	var local: Vector2 = _stage.to_local(world)

	# Prvo brojevi.
	var half := BTN_SIZE * 0.5
	for i in _buttons.size():
		var d: Vector2 = local - _buttons[i].position
		if absf(d.x) <= half and absf(d.y) <= half:
			_answer(CHOICES[i])
			get_viewport().set_input_as_handled()
			return

	# Pa pahulje - dodir ih "prebroji" (pomoc, ne obaveza).
	for i in _flakes.size():
		if local.distance_to(_flakes[i].position) <= FLAKE_R + 10.0:
			_count_flake(i)
			get_viewport().set_input_as_handled()
			return


## Dete dodirne pahulju - ona pobeli i poskoci, kao da je prebrojana.
##
## Ovo je pomoc za brojanje prstom, kao na papiru. Ne utice na resenje:
## dete moze da odgovori i bez dodirivanja pahulja.
func _count_flake(index: int) -> void:
	if _counted[index]:
		return
	_counted[index] = true
	var f := _flakes[index]
	Audio.play("star", 0.15)

	var tw := create_tween()
	tw.tween_property(f, "scale", Vector2(1.3, 1.3), 0.13).set_trans(Tween.TRANS_BACK)
	tw.tween_property(f, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK)
	# Prebrojana pahulja dobija zlatni sjaj.
	for c in f.get_children():
		if c is Polygon2D:
			var p := c as Polygon2D
			var t2 := create_tween()
			t2.tween_property(p, "color", p.color.lerp(Color(1, 0.9, 0.4), 0.55), 0.2)


func _answer(n: int) -> void:
	var want: int = _tasks[_task]
	var btn_i: int = CHOICES.find(n)

	if n != want:
		# Pogresno - samo zatresi. Bez kazne, bez gubljenja srca.
		if btn_i >= 0:
			_shake(_buttons[btn_i])
			hint(_buttons[want - 1])
		Audio.play("land", 0.15)
		return

	_busy = true
	Audio.play("heart", 0.1)
	if btn_i >= 0:
		_mark_correct(_buttons[btn_i])

	step_done()
	_task += 1

	await get_tree().create_timer(0.8).timeout
	if not is_inside_tree():
		return

	if _task >= _tasks.size():
		win()
		return

	_show_task()
	_busy = false


## Slucajni brojevi za ovaj prolaz.
##
## Dva pravila da zadaci ne budu dosadni ni previse laki:
##  - nikad dva ISTA broja jedan za drugim
##  - u prolazu se pojavi najmanje tri razlicita broja
func _build_tasks() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()

	_tasks.clear()
	if Game.storybook:
		_tasks.assign([2, 3, 4])
		return
	var guard := 0
	while _tasks.size() < TASK_COUNT and guard < 200:
		guard += 1
		var n := rng.randi_range(MIN_FLAKES, MAX_FLAKES)
		# Ne ponavljaj isti broj dva puta zaredom.
		if _tasks.size() > 0 and n == _tasks[_tasks.size() - 1]:
			continue
		_tasks.append(n)

	# Ako je slucajno ispalo previse jednolicno, dopuni raznovrsnost.
	# Indeksi su ogranicena na velicinu niza - TASK_COUNT je promenljiv.
	var unique := {}
	for t in _tasks:
		unique[t] = true
	if unique.size() < 3 and _tasks.size() >= 4:
		_tasks[1] = MIN_FLAKES
		_tasks[2] = MAX_FLAKES
		_tasks[3] = MIN_FLAKES + 1

	# Bar jedan zadatak preko 5 - tu dete mora da broji, ne da prepozna
	# grupu na prvi pogled. To je i poenta ovog nivoa.
	var has_big := false
	for t in _tasks:
		if t > 5:
			has_big = true
			break
	if not has_big and _tasks.size() > 0:
		_tasks[_tasks.size() - 1] = rng.randi_range(6, MAX_FLAKES)


## Nacrtaj pahulje za trenutni zadatak.
func _show_task() -> void:
	# Ubij sway petlju PRE queue_free: tvin vezan za obrisan cvor nastavlja
	# da se vrti u prazno i Godot prijavljuje "Infinite loop detected" za
	# svaku pahulju iz prethodnog zadatka (14 gresaka u logu na 5 zadataka).
	for f in _flakes:
		var t: Variant = f.get_meta("sway", null)
		if t != null and t is Tween and (t as Tween).is_valid():
			(t as Tween).kill()
		f.queue_free()
	_flakes.clear()
	_counted.clear()

	var n: int = _tasks[_task]
	# Pahulje u JASNOM redu, ne razbacane - lakse za brojanje.
	var per_row: int = mini(n, FLAKES_PER_ROW)
	var rows: int = int(ceil(float(n) / float(per_row)))

	for i in n:
		var row := i / per_row
		var col := i % per_row
		var in_row: int = mini(per_row, n - row * per_row)
		var x := (float(col) - float(in_row - 1) * 0.5) * FLAKE_STEP
		var y := -150.0 + (float(row) - float(rows - 1) * 0.5) * 108.0

		var f := Node2D.new()
		f.position = Vector2(x, y)
		_flake_holder.add_child(f)
		_flakes.append(f)
		_counted.append(false)
		_draw_flake(f)

		# Pahulje "sletnu" jedna po jedna - dete ih vidi kako dolaze.
		#
		# tween_interval se dodaje SAMO ako je > 0: za prvu pahulju (i=0)
		# interval bi bio nula, sto Godot prijavljuje kao "Infinite loop
		# detected" (korak trajanja 0). Video u logu.
		f.scale = Vector2.ZERO
		var tw := create_tween()
		if i > 0:
			tw.tween_interval(float(i) * 0.14)
		tw.tween_property(f, "scale", Vector2.ONE, 0.34).set_trans(Tween.TRANS_BACK)

		# Blago se njise - ziva slika, ne statična.
		#
		# set_loops() se poziva POSLE tween_property: ako se pozove pre,
		# petlja je prazna i Godot prijavljuje "Infinite loop detected"
		# na svaku pahulju (video u logu).
		var amp := randf_range(0.06, 0.13)
		var sway := create_tween()
		sway.tween_property(f, "rotation", amp, randf_range(1.4, 2.2)) \
			.set_trans(Tween.TRANS_SINE)
		sway.tween_property(f, "rotation", -amp, randf_range(1.4, 2.2)) \
			.set_trans(Tween.TRANS_SINE)
		sway.set_loops()
		# Zapamti tvin da moze da se ubije kad pahulja nestane.
		f.set_meta("sway", sway)


## Pahulja: sest krakova sa granama, plus sjaj u sredini.
func _draw_flake(p: Node2D) -> void:
	var col := Color(0.98, 0.99, 1.0)
	# Obod je NAMERNO tamniji (0.35): na snimku su pahulje bile skoro
	# nevidljive jer je i nebo i pahulja bilo belo-plavo.
	var edge := Color(0.32, 0.55, 0.78)

	# Obod - malo veci, tamniji, da se pahulja vidi na svetloj pozadini.
	for k in 6:
		var a := TAU * float(k) / 6.0
		var d := Vector2(cos(a), sin(a))
		Draw2D.poly(p, edge, [
			d.rotated(0.14) * 8.0, d * (FLAKE_R + 2.0), d.rotated(-0.14) * 8.0])
		# Grane na kraku.
		for side in [-1.0, 1.0]:
			var base: Vector2 = d * (FLAKE_R * 0.55)
			var tip: Vector2 = base + d.rotated(side * 0.7) * (FLAKE_R * 0.34)
			Draw2D.poly(p, edge, [base, tip, base + d * 5.0])

	# Ispuna.
	for k in 6:
		var a := TAU * float(k) / 6.0
		var d := Vector2(cos(a), sin(a))
		Draw2D.poly(p, col, [
			d.rotated(0.1) * 6.0, d * (FLAKE_R - 3.0), d.rotated(-0.1) * 6.0])
		for side in [-1.0, 1.0]:
			var base: Vector2 = d * (FLAKE_R * 0.55)
			var tip: Vector2 = base + d.rotated(side * 0.7) * (FLAKE_R * 0.28)
			Draw2D.poly(p, col, [base, tip, base + d * 4.0])

	_circle(p, Vector2.ZERO, 9.0, col)
	_circle(p, Vector2(-2, -3), 4.0, Color(1, 1, 1, 0.9))


## --- DUGMAD SA BROJEVIMA ---

func _build_buttons() -> void:
	# Dva reda po BTN_PER_ROW - vidi komentar kod CHOICES.
	var per_row := BTN_PER_ROW
	var total := per_row * BTN_SIZE + (per_row - 1) * BTN_GAP
	var x0 := -total * 0.5 + BTN_SIZE * 0.5

	for i in (4 if Game.storybook else CHOICES.size()):
		var row := i / per_row
		var col := i % per_row
		var b := Node2D.new()
		b.position = Vector2(x0 + col * (BTN_SIZE + BTN_GAP),
			150.0 + float(row) * (BTN_SIZE + BTN_GAP))
		_stage.add_child(b)
		_buttons.append(b)

		# Kartica.
		_rounded(b, BTN_SIZE * 0.5, BTN_SIZE * 0.5, Color(0.55, 0.72, 0.88))
		_rounded(b, BTN_SIZE * 0.5 - 6.0, BTN_SIZE * 0.5 - 6.0,
			Color(0.98, 0.99, 1.0))

		# Broj. Cifre POSTOJE u Godotovom web fontu (slova i cifre rade;
		# samo simboli kao zvezda i srce ne) - proveravao sam ranije.
		var lbl := Label.new()
		lbl.text = str(CHOICES[i])
		lbl.add_theme_font_size_override("font_size", 62)
		lbl.add_theme_color_override("font_color", Color(0.18, 0.36, 0.58))
		lbl.size = Vector2(BTN_SIZE, BTN_SIZE)
		lbl.position = Vector2(-BTN_SIZE * 0.5, -BTN_SIZE * 0.5 + 4.0)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(lbl)

		# Tacki ispod broja - dete koje ne cita cifre moze da broji tacke.
		var dots := Node2D.new()
		dots.position = Vector2(0, BTN_SIZE * 0.5 - 20.0)
		b.add_child(dots)
		var cnt: int = CHOICES[i]
		var dstep := 15.0
		for k in cnt:
			_circle(dots, Vector2((float(k) - float(cnt - 1) * 0.5) * dstep, 0),
				5.0, Color(0.4, 0.62, 0.82))


## Tacan odgovor - zeleni okvir i kvacica.
func _mark_correct(b: Node2D) -> void:
	var ring := Node2D.new()
	ring.z_index = -1
	b.add_child(ring)
	_rounded(ring, BTN_SIZE * 0.5 + 8.0, BTN_SIZE * 0.5 + 8.0,
		Color(0.35, 0.8, 0.45))

	# Kvacica se CRTA, ne pise - Godotov web font nema znak za nju.
	var chk := Node2D.new()
	chk.position = Vector2(BTN_SIZE * 0.5 - 12.0, -BTN_SIZE * 0.5 + 12.0)
	chk.z_index = 4
	b.add_child(chk)
	_circle(chk, Vector2.ZERO, 17.0, Color(0.3, 0.75, 0.4))
	Draw2D.poly(chk, Color(1, 1, 1), [
		Vector2(-8, 0), Vector2(-3, 6), Vector2(9, -7),
		Vector2(9, -3), Vector2(-3, 10), Vector2(-8, 4)])

	var tw := create_tween()
	tw.tween_property(b, "scale", Vector2(1.16, 1.16), 0.13).set_trans(Tween.TRANS_BACK)
	tw.tween_property(b, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK)
	# Okvir i kvacica nestanu pre sledeceg zadatka.
	var fade := create_tween()
	fade.tween_interval(0.55)
	fade.tween_property(ring, "modulate:a", 0.0, 0.25)
	fade.parallel().tween_property(chk, "modulate:a", 0.0, 0.25)
	fade.tween_callback(func() -> void:
		ring.queue_free()
		chk.queue_free()
	)


func _shake(b: Node2D) -> void:
	var base := b.position
	var tw := create_tween()
	for i in 2:
		tw.tween_property(b, "position", base + Vector2(7, 0), 0.05)
		tw.tween_property(b, "position", base - Vector2(7, 0), 0.05)
	tw.tween_property(b, "position", base, 0.05)


## Uklopi scenu u ekran. Sest dugmadi je siroko; na telefonu se skalira.
func _fit_stage() -> void:
	if _stage == null:
		return
	var vp := get_viewport().get_visible_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return

	# Sirina po REDU dugmadi (BTN_PER_ROW), ne po svih osam - inace se
	# scena skupi na pola bez potrebe.
	var total_w := BTN_PER_ROW * BTN_SIZE + (BTN_PER_ROW - 1) * BTN_GAP

	# Visina se racuna iz STVARNOG opsega sadrzaja, ne kao zbir odoka.
	# Sadrzaj NIJE centriran oko nule: pahulje su oko y=-150, a dugmad
	# pocinju na y=+150 i idu nadole. Racun "150 + redovi + 320" je davao
	# 870px umesto 743px, i istovremeno je scena bila pozicionirana skoro
	# na nulu - pa je donji red dugmadi izlazio iz kadra. Video na snimku.
	var btn_rows := int(ceil(float(CHOICES.size()) / float(BTN_PER_ROW)))
	var flake_rows := int(ceil(float(MAX_FLAKES) / float(FLAKES_PER_ROW)))
	var top_y := -150.0 - float(flake_rows - 1) * 108.0 - FLAKE_R
	var bottom_y := 150.0 + float(btn_rows - 1) * (BTN_SIZE + BTN_GAP) \
		+ BTN_SIZE * 0.5
	var total_h := bottom_y - top_y

	# TOP_RESERVE je traka sa zadatkom gore; BOTTOM_MARGIN je vazduh dole.
	# Bez donje margine je racun davao donju ivicu tacno na granici kadra
	# i zadnji red dugmadi se odsecao - video na snimku.
	const TOP_RESERVE := 84.0
	const BOTTOM_MARGIN := 24.0
	var avail_h := vp.y - TOP_RESERVE - BOTTOM_MARGIN
	var s := minf((vp.x - 40.0) / total_w, avail_h / total_h)
	s = minf(s, 1.0)
	_stage.scale = Vector2(s, s)

	# Centriraj sadrzaj u slobodnom pojasu izmedju trake i donje margine.
	# Pojas u ekranskim koordinatama ide od (-vp.y/2 + TOP_RESERVE) do
	# (vp.y/2 - BOTTOM_MARGIN); scena je u centru viewporta, pa se pomera
	# tako da centar sadrzaja padne u centar tog pojasa.
	var band_mid := (-vp.y * 0.5 + TOP_RESERVE + vp.y * 0.5 - BOTTOM_MARGIN) * 0.5
	var content_mid := (top_y + bottom_y) * 0.5
	_stage.position = Vector2(0, band_mid - content_mid * s)

	# Kavez sa jezom gore-levo, van pahulja i dugmadi.
	if _friend != null:
		const CAGE_R := 62.0
		# Kavez je gore-levo gde je SLOBODAN prostor iznad dugmadi, pa ga
		# ogranicava visina do prve pahulje, ne sirina. Na snimku je pri
		# vezivanju za sirinu ispadao sitan (0.7).
		var free_h: float = 260.0 * s
		var fs: float = clampf(free_h / (CAGE_R * 2.2), 1.0, 2.0)
		_friend.scale = Vector2(fs, fs)
		_friend.position = Vector2(-vp.x * 0.5 + CAGE_R * fs + 18.0,
			-vp.y * 0.5 + TOP_RESERVE + CAGE_R * fs * 0.7)


## --- Helperi ---

func _rounded(parent: Node2D, hw: float, hh: float, col: Color) -> void:
	const R := 16.0
	var pts := PackedVector2Array()
	var corners := [
		[Vector2(hw - R, hh - R), 0.0],
		[Vector2(-hw + R, hh - R), PI * 0.5],
		[Vector2(-hw + R, -hh + R), PI],
		[Vector2(hw - R, -hh + R), PI * 1.5],
	]
	for c in corners:
		var center: Vector2 = c[0]
		var start: float = c[1]
		for i in 5:
			var a: float = start + PI * 0.5 * float(i) / 4.0
			pts.append(center + Vector2(cos(a), sin(a)) * R)
	var p := Polygon2D.new()
	p.color = col
	p.polygon = pts
	parent.add_child(p)

## Krug sa 16 segmenata - ovaj fajl crta glatkije oblike
## od podrazumevanih 14 u Draw2D.
func _circle(parent: Node, center: Vector2, r: float,
		col: Color) -> Polygon2D:
	return Draw2D.circle(parent, center, r, col, 16)
