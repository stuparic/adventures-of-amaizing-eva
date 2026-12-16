extends Control
## Igranje je slobodno, nezavisno od napretka u spasavanju.
signal closed
const Pet := preload("res://scripts/storybook/pet.gd")
const Toy := preload("res://scripts/storybook/toy.gd")
const PINK := Color("c5457d")
const TEAL := Color("197d88")
const PLUM := Color("7452a4")
const INK := Color("553563")
const ROUNDS := 5
## Snimci u audio/narration: slovo_<ključ>.ogg i broj_<n>.ogg.
const SOUNDS := {"A":"a","B":"b","V":"v","G":"g","D":"d","Đ":"dj","E":"e","Ž":"zh","Z":"z",
	"I":"i","J":"j","K":"k","L":"l","LJ":"lj","M":"m","N":"n","NJ":"nj","O":"o","P":"p","R":"r",
	"S":"s","T":"t","Ć":"cj","U":"u","F":"f","H":"h","C":"c","Č":"ch","DŽ":"dzh","Š":"sh"}
const NAMES := [
	{"eva":"EVA","pcela":"ZUJA","oblak":"PUF"},
	{"kuca":"ROKI","zeka":"BAKI","sova":"MUDRA","jednorog":"LUNA"},
	{"maca":"ČARLI","pingvin":"FRKA","leptir":"ŠARA","kornjaca":"ŽUĆA"},
	{"slepimis":"ŠUŠKO","jelen":"ŠUMKO","kit":"TALAS","robot":"KOCKICA"},
	{"jez":"BODLJKO","pahuljica":"PAHULJICA","iskrica":"ISKRICA","danica":"DANICA"}
]
var board: Control
var mode := ""
var stage := 0
var locked := false
var letters: Array[String] = []
var slots: Array[Label] = []
var choices: Array[Button] = []
var cursor := 0
var total := 0
var counter: Label
var helper: Label
var friend := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	resized.connect(_fit)
	Pismo.changed.connect(_script_changed)
	_home()


func _fit() -> void:
	if not board: return
	var z := minf(size.x/1200.0,size.y/610.0)
	board.scale = Vector2.ONE*z
	board.position = (size-board.size*z)/2


func _button(title: String, at: Vector2, extent: Vector2, tint: Color, action: Callable) -> Button:
	var b := Button.new()
	b.text = title
	b.focus_mode = FOCUS_NONE
	b.size = extent
	b.position = at-extent/2
	b.pivot_offset = extent/2
	b.add_theme_font_size_override("font_size",31)
	Game.Style.button(b,tint)
	board.add_child(b)
	if action.is_valid(): b.pressed.connect(action)
	return b


func _label(value: String, at: Vector2, width: float, font: int) -> Label:
	var l := Label.new()
	l.text = value
	l.size = Vector2(width,88)
	l.position = at-l.size/2
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",font)
	l.add_theme_color_override("font_color",INK)
	l.add_theme_color_override("font_outline_color",Color("fffaf2"))
	l.add_theme_constant_override("outline_size",7)
	l.mouse_filter = MOUSE_FILTER_IGNORE
	board.add_child(l)
	return l


func _icon(parent: Node, kind: String, at: Vector2, factor: float) -> Toy:
	var item := Toy.new()
	item.kind = kind
	item.position = at
	item.scale = Vector2.ONE*factor
	parent.add_child(item)
	return item


func _page(title: String) -> void:
	if board:
		board.hide()
		board.queue_free()
	board = Control.new()
	board.size = Vector2(1200,610)
	add_child(board)
	_fit()
	board.add_child(preload("res://scripts/storybook/meadow.gd").new())
	var back_button := _button("",Vector2(76,62),Vector2(112,92),PLUM,back)
	back_button.name = "Back"
	_icon(back_button,"back",back_button.size/2,1.0)
	_label(title,Vector2(600,58),730,42)
	Pismo.attach(_button("",Vector2(1060,62),Vector2(234,84),TEAL,Callable()))
	choices.clear()
	slots.clear()
	cursor = 0
	locked = false


func back() -> void:
	Audio.stop_speech()
	if mode == "": closed.emit()
	else: _home()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		back()


func _home() -> void:
	mode = ""
	_page("Evina školica")
	for i in 2:
		var x := 350+i*500
		var key := "letters" if i==0 else "numbers"
		var b := _button("",Vector2(x,317),Vector2(420,350),PINK if i==0 else PLUM,start.bind(key))
		b.name = key
		for j in 3:
			_icon(b,["heart","garden","trail"][j] if i==0 else "apple",Vector2(115+j*95,85),1.25)
		for line in 2:
			var l := _label([["A B C","Složi ime"],["1 2 3","Prebroj"]][i][line],Vector2(x,320+line*103),410,66 if line==0 else 40)
			l.add_theme_color_override("font_color",Color.WHITE)
			l.add_theme_constant_override("outline_size",0)
			if i==0 and line==0:
				l.name = "Abc"
				l.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	_label("Izaberi igru",Vector2(600,551),650,32)
	_script_changed()


## Azbuka i abeceda počinju različitim slovima.
func _script_changed() -> void:
	var abc := board.get_node_or_null("Abc") as Label
	if abc: abc.text = "А Б В" if Pismo.cyrillic else "A B C"


func start(key: String) -> void:
	mode = key
	stage = 0
	_round()


func _round() -> void:
	_page("Složi ime" if mode=="letters" else "Prebroj")
	for i in ROUNDS:
		var star := _icon(board,"trail",Vector2(500+i*50,116),0.68)
		if i>=stage: star.modulate = Color(0.5,0.39,0.61,0.45)
	if mode=="letters": _letters()
	else: _numbers()


func _letters() -> void:
	var pool: Dictionary = NAMES[stage]
	var key: String = pool.keys().pick_random()
	friend = key
	letters = Pismo.split_letters(pool[key])
	if key=="eva":
		var eva := Game.Style.Doll.new()
		eva.position = Vector2(191,267)
		eva.scale = Vector2.ONE*5
		board.add_child(eva)
	else:
		var pet := Pet.new()
		pet.kind = key
		pet.position = Vector2(191,253)
		pet.scale = Vector2.ONE*5.4
		board.add_child(pet)
	Audio.greeting("name_"+key)
	var step := minf(115,810.0/letters.size())
	var options := []
	for i in letters.size():
		var at := Vector2(704+(i-(letters.size()-1)*0.5)*step,247)
		var tile := Panel.new()
		tile.name = "Tile"+str(i)
		tile.size = Vector2(step-14,112)
		tile.position = at-tile.size/2
		tile.pivot_offset = tile.size/2
		tile.mouse_filter = MOUSE_FILTER_IGNORE
		board.add_child(tile)
		var slot := _label(letters[i],at,step,53)
		slots.append(slot)
		if not options.has(letters[i]): options.append(letters[i])
	options.shuffle()
	if options[0]==letters[0]: options.push_back(options.pop_front())
	for i in options.size():
		var value: String = options[i]
		var x := 600+(i-(options.size()-1)*0.5)*minf(188,1110.0/options.size())
		var b := _button(value,Vector2(x,432),Vector2(130,126),PLUM,_letter.bind(value,i))
		b.add_theme_font_size_override("font_size",52)
		choices.append(b)
	helper = _label("Dodirni označeno slovo",Vector2(600,550),950,32)
	_focus_letter()


## Složena slova su zelena, sledeće je uokvireno, a ostala čekaju na kartici.
func _focus_letter() -> void:
	for i in letters.size():
		var box := StyleBoxFlat.new()
		box.set_corner_radius_all(22)
		box.set_border_width_all(6 if i==cursor else 3)
		box.border_color = PINK if i==cursor else (TEAL if i<cursor else Color("e4d6ec"))
		box.bg_color = Color("dff5f0") if i<cursor else Color("fffaf2")
		var tile := board.get_node("Tile"+str(i)) as Panel
		tile.add_theme_stylebox_override("panel",box)
		tile.scale = Vector2.ONE*(1.1 if i==cursor else 1.0)
		slots[i].add_theme_color_override("font_color",TEAL if i<cursor else (PINK if i==cursor else INK))
		slots[i].add_theme_font_size_override("font_size",64 if i==cursor else 54)
		slots[i].modulate.a = 1.0 if i<=cursor else 0.45


func _letter(value: String, index: int) -> void:
	if locked: return
	Audio.say("slovo_"+SOUNDS[value])
	if value != letters[cursor]:
		_hint(letters[cursor])
		return
	_pop(choices[index])
	cursor += 1
	_focus_letter()
	if cursor == letters.size(): _success()
	else: Audio.play("star",0,0.9+cursor*0.045)


func _numbers() -> void:
	total = 1+stage*2+randi_range(0,1)
	var kind: String = ["apple","garden","fish","heart","trail"][stage]
	for i in total:
		var row := i/5
		var count := mini(total-row*5,5)
		var x := 530+(i%5-(count-1)*0.5)*150
		var y := 250 if total<=5 else 194+row*116
		var b := _button("",Vector2(x,y),Vector2(130,105),TEAL,_count.bind(i))
		b.name = "Item"+str(i)
		_icon(b,kind,b.size/2,1.23)
	counter = _label("",Vector2(1015,252),154,71)
	var options := [total]
	for offset in [-1,1,-2,2]:
		var n: int = total+offset
		if n>=1 and n<=10: options.append(n)
		if options.size()==3: break
	options.shuffle()
	for i in 3:
		var value: int = options[i]
		var b := _button(str(value),Vector2(377+223*i,443),Vector2(180,116),PLUM,_number.bind(value))
		b.add_theme_font_size_override("font_size",61)
		choices.append(b)
	helper = _label("Dodirni sličice pa izaberi broj",Vector2(600,557),980,32)


func _count(index: int) -> void:
	if locked: return
	var item := board.get_node("Item"+str(index)) as Button
	if item.disabled: return
	item.disabled = true
	item.get_child(0).hide()
	cursor += 1
	item.text = str(cursor)
	item.add_theme_font_size_override("font_size",46)
	item.add_theme_stylebox_override("disabled",item.get_theme_stylebox("normal").duplicate())
	item.add_theme_color_override("font_disabled_color",Color.WHITE)
	counter.text = str(cursor)
	Audio.play("star",0,0.83+cursor*0.05)
	Audio.say("broj_%d" % cursor)
	if cursor==total: helper.text = "Nađi isti broj"


func _number(value: int) -> void:
	if locked: return
	Audio.say("broj_%d" % value)
	if value==total: _success()
	elif cursor==total: _hint(str(total))
	else:
		helper.text = "Prebroj sličice prstićem"
		for i in total:
			var item := board.get_node("Item"+str(i)) as Button
			if not item.disabled:
				_pop(item)
				break


func _hint(value: String) -> void:
	for option in choices:
		if option.text==value: _pop(option)


func _pop(button: Button) -> void:
	var tw := button.create_tween().set_trans(Tween.TRANS_SINE)
	tw.tween_property(button,"scale",Vector2.ONE*1.12,0.15)
	tw.tween_property(button,"scale",Vector2.ONE,0.18)


func _success() -> void:
	locked = true
	helper.text = "Bravo, Eva!"
	Audio.play("checkpoint")
	stage += 1
	var tw := board.create_tween()
	if mode=="letters":
		# Posle poslednjeg slova Eva čuje celo ime.
		tw.tween_interval(0.6)
		tw.tween_callback(Audio.say.bind("name_"+friend))
		tw.tween_interval(1.5)
	else:
		tw.tween_interval(0.85)
	tw.tween_callback(_round if stage<ROUNDS else _finish)


func _finish() -> void:
	_page("Bravo, Eva!")
	for i in ROUNDS: _icon(board,"trail",Vector2(270+i*165,225-55*sin(i*PI/4)),1.92)
	_button("Još jednom",Vector2(600,365),Vector2(460,100),PINK,start.bind(mode))
	_button("Izaberi igru",Vector2(600,495),Vector2(460,100),TEAL,_home)
