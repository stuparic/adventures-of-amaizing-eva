extends CanvasLayer
## Svaki palac zadržava svoju ulogu do otpuštanja. Dodiri ne menjaju
## globalni Input, pa ne mogu da ugase taster ili ostanu posle nivoa.

@onready var root: Control = $Root

var direction := 0
var jump_held := false
var _jump_hint := false
var _jump_pending := false
var _move_id := -1
var _jump_id := -1
var _pad: Vector2
var _jump: Vector2
var _radius: float


func _ready() -> void:
	visible = DisplayServer.is_touchscreen_available()
	root.draw.connect(_draw_controls)
	root.resized.connect(_place)
	visibility_changed.connect(_clear)
	_place()


func _place() -> void:
	_clear()
	var size := root.size
	_radius = clampf(size.y * 0.12, 74.0, 88.0)
	var inset := _radius * 0.48
	var bottom := _radius * 0.98
	_pad = Vector2(inset + 2.1 * _radius, size.y - bottom - _radius)
	_jump = size - Vector2(inset, bottom) - Vector2.ONE * (1.14 * _radius)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_PAUSED:
		_clear()


func _clear() -> void:
	_move_id = -1
	_jump_id = -1
	direction = 0
	jump_held = false
	_jump_pending = false
	if is_instance_valid(root):
		root.queue_redraw()


## I vrlo kratak dodir između dva fizička frejma daje tačno jedan skok.
func consume_jump() -> bool:
	var pending := _jump_pending
	_jump_pending = false
	return pending


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		if event.canceled or not event.pressed:
			if event.index == _move_id:
				_move_id = -1
				direction = 0
			elif event.index == _jump_id:
				_jump_id = -1
				jump_held = false
				if event.canceled:
					_jump_pending = false
			else:
				return
		elif _move_id == -1 and _inside_pad(event.position):
			_move_id = event.index
			direction = -1 if event.position.x < _pad.x else 1
		elif _jump_id == -1 and event.position.distance_to(_jump) <= 1.55 * _radius:
			_jump_id = event.index
			jump_held = true
			_jump_pending = true
		else:
			return
	elif event is InputEventScreenDrag:
		if event.index == _move_id:
			var offset: Vector2 = (event.position - _pad) / _radius
			# Mala tolerancija oko sredine sprečava treperenje smera.
			if absf(offset.y) > 1.85 or absf(offset.x) > 3.0:
				direction = 0
			elif absf(offset.x) > 0.12:
				direction = -1 if offset.x < 0.0 else 1
		elif event.index != _jump_id:
			return
	else:
		return
	root.queue_redraw()
	get_viewport().set_input_as_handled()


func _inside_pad(point: Vector2) -> bool:
	var offset := (point - _pad).abs()
	return offset.x <= 2.55 * _radius and offset.y <= 1.48 * _radius


func show_jump_hint(value: bool) -> void:
	if _jump_hint != value:
		_jump_hint = value
		root.queue_redraw()


func _draw_controls() -> void:
	if _jump_hint:
		root.draw_arc(_jump, _radius*1.23, 0, TAU, 48, Color("ffdc63"), 9, true)
	for side in [-1, 1]:
		_draw_button(_pad + Vector2(side * 1.1 * _radius, 0), _radius,
			Vector2(side, 0), direction == side, Color("247ca9"))
	_draw_button(_jump, _radius * 1.14, Vector2.UP, jump_held, Color("ce477d"))


func _draw_button(center: Vector2, radius: float, arrow: Vector2, held: bool, tint: Color) -> void:
	var r := radius * (0.94 if held else 1.0)
	var ink := Color("193354")
	root.draw_circle(center + Vector2(0, 5), r, Color(ink, 0.24), true, -1, true)
	root.draw_circle(center, r, Color(tint, 0.91 if held else 0.53), true, -1, true)
	root.draw_arc(center, r - 3, 0, TAU, 72, Color(Color.WHITE, 0.92 if held else 0.69), 5, true)
	var points := PackedVector2Array()
	for p in [Vector2(-0.43, -0.16), Vector2(0, -0.16), Vector2(0, -0.44),
			Vector2(0.48, 0), Vector2(0, 0.44), Vector2(0, 0.16), Vector2(-0.43, 0.16)]:
		points.append(center + p.rotated(arrow.angle()) * r)
	root.draw_colored_polygon(points, Color.WHITE)
