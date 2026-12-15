extends RefCounted
## Obrisi su u jediničnim koordinatama. Isti oblici za sve proslave.
const TINTS := ["ff78a6", "ffce55", "8addcf", "b697ff", "ff9775", "76cfff"]
static var shapes: Array[PackedVector2Array] = []


static func decorate(piece: Polygon2D, index: int, size: float) -> void:
	if shapes.is_empty():
		for shape in 4:
			shapes.append(_outline(shape))
	piece.polygon = shapes[index % shapes.size()]
	piece.scale = Vector2.ONE * size * 0.65
	piece.color = Color(TINTS[(index + floori(index / 4.0)) % TINTS.size()])
	piece.antialiased = true


static func _outline(shape: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 40:
		var t := TAU * i / 40.0
		var p := Vector2.UP.rotated(t)
		match shape:
			0: # Srce
				p = Vector2(pow(sin(t), 3.0), (-13 * cos(t) + 5 * cos(2 * t) + 2 * cos(3 * t) + cos(4 * t)) / 16.0)
			1: # Zvezdica
				p *= 0.75 + 0.25 * cos(5 * t)
			2: # Cvet
				p *= 0.84 + 0.16 * cos(6 * t)
			3: # Latica
				p.x *= 0.53 + p.y * 0.14
		points.append(p)
	return points
