extends MinigamePick
## Svaka tabla koristi iste velike dodirne mete, bez vremenskog ograničenja.
@export var rescue: String
const GAMES := {
	"leptir":["livada","Nađi drugo krilo!",6],
	"puzic":["mocvara","Prati list do kućice!",8],
	"jednorog":["bajka","Nastavi niz!",6],
	"skoljka":["plaza","Gde se krije biser?",5],
	"danica":["svemir","Spoji zvezde od 1 do 9!",9],
}
const ICONS := ["apple","moon","leaf","bow","ball","day","heart","fish"]
const TINTS := ["fa89ab","85d7dc","c7a3ec","ffbe70"]
const PATH := [0,1,5,4,8,9,10,6,7]
const STARS := [Vector2(-326,55),Vector2(-234,-112),Vector2(-66,-156),Vector2(86,-77),Vector2(238,-159),Vector2(354,5),Vector2(215,166),Vector2(32,115),Vector2(-161,175)]
const Toy := preload("res://scripts/storybook/toy.gd")
var stage: Node2D
var wanted := 0
var last := -1


func _setup() -> void:
	friend_kind = rescue
	biome = GAMES[rescue][0]
	task_text = GAMES[rescue][1]
	set_total_steps(GAMES[rescue][2])


func _ready() -> void:
	super()
	stage = Node2D.new()
	add_child(stage)
	_fit()
	get_viewport().size_changed.connect(_fit)
	_round()


func _fit() -> void:
	fit_stage(stage,Vector2(1160,570),114)
	stage.position.y = 42
	_friend.position = stage.position + Vector2(-476,-184)*stage.scale
	_friend.scale = stage.scale*2.15


func _icon(parent: Node2D, kind: String, p: Vector2, factor := 1.0) -> Node2D:
	var toy := Toy.new()
	toy.position = p
	toy.scale = Vector2.ONE*factor
	toy.kind = kind
	toy.tint = Color("ff6291")
	parent.add_child(toy)
	return toy


func _disc(p: Vector2, radius: float, tint := Color("fff8ef"),active := true) -> Node2D:
	var disc := Node2D.new()
	disc.position = p
	stage.add_child(disc)
	Draw2D.circle(disc,Vector2(0,7),radius+4,Color("74487c"),48)
	Draw2D.circle(disc,Vector2.ZERO,radius,tint,48)
	if active: add_target(disc,radius+16)
	return disc


func _round() -> void:
	clear_targets()
	for old in stage.get_children():
		old.hide()
		old.queue_free()
	match rescue:
		"leptir": _wings()
		"puzic": _path()
		"jednorog": _beads()
		"skoljka": _pearl()
		"danica": _stars()


func _wings() -> void:
	var colors := [0,1,2,3]
	colors.shuffle()
	var count := 3 if _steps_done < 2 else 4
	wanted = randi_range(0,count-1)
	for i in range(-1,count):
		var example := i < 0
		var center := Vector2(8,-120) if example else Vector2((i-(count-1)*0.5)*219,111)
		var body := _disc(center,97,Color("fff8ed"),not example)
		var side := -1 if example else 1
		var value: int = colors[wanted if example else i]
		var symbol: int = value if _steps_done<3 else value%2
		var col := Color(TINTS[value if _steps_done<3 else value/2])
		for j in 2:
			var at := Vector2(side*10,-33 if j==0 else 36)
			Draw2D.circle(body,at,49 if j==0 else 39,col,40)
			_icon(body,ICONS[symbol+j*4],at,1.05 if j==0 else 0.84)
		Draw2D.circle(body,Vector2(-side*36,0),12,Color("734975"),20)


func _path() -> void:
	var here: int = PATH[_steps_done]
	wanted = PATH[_steps_done+1]
	for i in 12:
		var p := Vector2((i%4-1.5)*190,(i/4-1)*170)
		var visited := i in PATH.slice(0,_steps_done)
		var cell := _disc(p,70,Color("9ce1c4") if visited else Color("fff8ec"))
		if i == here:
			var snail := preload("res://scripts/storybook/pet.gd").new()
			snail.kind = "puzic"
			snail.scale = Vector2.ONE*3
			cell.add_child(snail)
		elif i == PATH[-1]:
			_icon(cell,"home",Vector2(0,10),0.55)
		elif not visited:
			_icon(cell,"leaf" if i in PATH else "bath",Vector2.ZERO,1.58)
		else: _icon(cell,"done",Vector2.ZERO)
	# Među listovima se bira samo susedni. Pokaži smer pužića.
	var arrow := _icon(stage,"next",_targets[here].position.lerp(_targets[wanted].position,0.5),0.74)
	arrow.rotation = (_targets[wanted].position-_targets[here].position).angle()


func _beads() -> void:
	var values := ICONS.duplicate()
	values.shuffle()
	var pattern: Array = [[0,1],[1,0],[0,1,2],[0,0,1],[0,1,1],[0,1,2,1]][_steps_done]
	var n := 6 if pattern.size()==2 else pattern.size()*2
	for i in n:
		var p := Vector2((i-(n-1)*0.5)*114,-105+49*sin(PI*i/(n-1)))
		var bead := _disc(p,51,Color("fff9ed") if i<n-1 else Color("9464b7"),false)
		if i<n-1: _icon(bead,values[pattern[i%pattern.size()]],Vector2.ZERO,1.26)
		else: _number(bead,"?")
	var choices := [0,1,2,3]
	choices.shuffle()
	wanted = choices.find(pattern[-1])
	for i in 4:
		_icon(_disc(Vector2((i-1.5)*215,143),82),values[choices[i]],Vector2.ZERO,2.0)


func _pearl() -> void:
	busy = true
	var n := 3 if _steps_done<2 else 4
	wanted = randi_range(0,n-1)
	if wanted == last: wanted = (wanted+1)%n
	last = wanted
	for i in n:
		var p := Vector2((i-(n-1)*0.5)*225,60)
		var shell := _disc(p,95,Color(TINTS[i]))
		for j in range(-2,3):
			var a := j*0.56
			Draw2D.circle(shell,Vector2(0,14)+Vector2.UP.rotated(a)*41,31,Color("ffe1d6"),28)
		Draw2D.circle(shell,Vector2(0,26),37,Color("f4869d"),36)
	var pearl := _disc(_targets[wanted].position+Vector2(0,-115),37,Color("fffdf3"),false)
	Draw2D.circle(pearl,Vector2(-11,-12),11,Color("9fdfef"),24)
	var tw := pearl.create_tween()
	tw.tween_interval(1.05)
	tw.tween_property(pearl,"position:y",78.0,0.55)
	tw.tween_property(pearl,"scale",Vector2.ZERO,0.19)
	await tw.finished
	pearl.queue_free()
	if _steps_done>=2:
		var other := (wanted+1)%n
		var a := _targets[wanted]
		var b := _targets[other]
		var pa := a.position
		var pb := b.position
		var swap := create_tween().set_parallel()
		swap.tween_property(a,"position",pa.lerp(pb,0.5)+Vector2.UP*119,0.58)
		swap.tween_property(b,"position",pa.lerp(pb,0.5)+Vector2.DOWN*119,0.58)
		swap.chain().tween_property(a,"position",pb,0.58)
		swap.parallel().tween_property(b,"position",pa,0.58)
		await swap.finished
	busy = false


func _number(parent: Node2D, value: String) -> void:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size",54)
	label.add_theme_color_override("font_color",Color.WHITE)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.position = Vector2(-42,-46)
	label.size = Vector2(84,92)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)


func _stars() -> void:
	wanted = _steps_done
	if wanted > 1:
		var line := Line2D.new()
		line.points = PackedVector2Array(STARS.slice(0,wanted))
		line.width = 10
		line.default_color = Color("ffdf78")
		stage.add_child(line)
	for i in STARS.size():
		var node := _disc(STARS[i],62,Color("7754a3"))
		if i < wanted:
			var star := Game.Style.Trinket.new()
			star.scale = Vector2.ONE*5.5
			node.add_child(star)
		else: _number(node,str(i+1))


func _on_pick(index: int) -> void:
	if busy or _done: return
	if index != wanted:
		shake(_targets[index])
		help_after_miss(_targets[wanted])
		if _mistakes >= 2 and not _targets[wanted].has_meta("pulse"):
			var node := _targets[wanted]
			node.set_meta("pulse",true)
			pop(node)
			node.create_tween().tween_callback(node.remove_meta.bind("pulse")).set_delay(0.35)
		return
	busy = true
	pop(_targets[index])
	step_done()
	await get_tree().create_timer(0.34).timeout
	if _steps_done == _steps_total:
		stage.hide()
		win()
	else:
		busy = false
		_round()
