extends RefCounted
## Platforme su u lokalnim koordinatama nivoa. Igrač bira kad kreće
## skok, a pomoć cilja bezbednu tačku na sledećoj platformi.
const EDGE := 10.0
var platforms: Array[Rect2] = []
var guiding := false
var landing_speed := 0.0
var edge := false
var current := Rect2()


func setup(terrain: Array) -> void:
	for entry in terrain:
		var rect: Rect2 = entry[0]
		# Susedne ploče iste visine su jedna staza, bez lažne ivice.
		for i in range(platforms.size()-1, -1, -1):
			var other := platforms[i]
			if rect.position.y != other.position.y:
				continue
			if other.position.x <= rect.end.x and rect.position.x <= other.end.x:
				rect = rect.merge(other)
				platforms.remove_at(i)
		platforms.append(rect)


func update(body: CharacterBody2D, facing: int) -> void:
	edge = false
	if not body.is_on_floor():
		if facing < 0:
			guiding = false
		if guiding:
			body.velocity.x = landing_speed
		return
	guiding = false
	current = Rect2()
	var feet := body.position + Vector2(0,12)
	for r in platforms:
		if absf(feet.y-r.position.y) < 6 and feet.x >= r.position.x-5 and feet.x <= r.end.x+5:
			current = r
			break
	if current.size.x == 0:
		return
	if facing < 0:
		if feet.x <= current.position.x + EDGE:
			body.velocity.x = 0
		return
	edge = feet.x >= current.end.x - EDGE
	if edge:
		body.velocity.x = 0


func launch(body: CharacterBody2D, facing: int, gravity: float) -> void:
	if facing < 0 or not body.is_on_floor() or current.size.x == 0:
		return
	var x := body.position.x
	if current.end.x - x > 78:
		return
	var best := INF
	var target := Vector2.ZERO
	for r in platforms:
		var rise := current.position.y - r.position.y
		if r == current or rise > 165 or rise < -255:
			continue
		# Na strmim usponima sledeća stepenica može biti tačno iznad Eve.
		var overhead := r.end.x <= current.end.x + 4
		if overhead and (rise < 38 or r.end.x < x-45):
			continue
		if not overhead and r.position.x < current.end.x and rise < 0 and r.end.x > current.end.x + 126:
			continue
		var landing := minf(r.get_center().x,r.position.x + 48)
		if overhead:
			landing = clampf(x,r.position.x+22,r.end.x-22)
		var gap := landing - x
		if gap > 385 or gap < -80:
			continue
		var cost := absf(gap) + absf(rise)*0.32 + (350 if overhead else 0)
		if cost < best:
			best = cost
			target = Vector2(landing, rise)
	if best == INF:
		return
	# Simetričan luk za kratak dodir i za držanje. Brzina se računa tako
	# da Eva prođe kroz cilj u silaznom delu skoka.
	var height := maxf(76, target.y + 36)
	var impulse := sqrt(2.0 * gravity * height)
	var seconds := (impulse + sqrt(2.0 * gravity * (height-target.y))) / gravity
	landing_speed = (target.x-x)/seconds
	body.velocity = Vector2(landing_speed, -impulse)
	guiding = true
