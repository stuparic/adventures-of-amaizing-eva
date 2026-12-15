extends Node2D
## Pratilac pamti položaje Eve da preskoči rupu istom putanjom.
var eva: CharacterBody2D
var pet := preload("res://scripts/storybook/pet.gd").new()
var history: Array[Vector2] = []
var side := -1.0
var clock := 0.0


func _ready() -> void:
	pet.kind = Game.companion()
	pet.scale = Vector2.ONE * 0.66
	add_child(pet)
	position = eva.position + Vector2(-24,0)


func _physics_process(delta: float) -> void:
	clock += delta
	if absf(eva.velocity.x)>10: side = -signf(eva.velocity.x)
	if position.distance_to(eva.position)>160:
		history.clear()
		position = eva.position
	history.append(eva.position)
	if history.size()>12: history.pop_front()
	var target := history[0]
	var moving := absf(eva.velocity.x)>10
	if not moving:
		target.x += side*21
	elif absf(target.x-eva.position.x)<16:
		target.x = eva.position.x+side*16
	target.y += 2.0 - absf(sin(clock*8))*5.0 if moving else 1.0
	position = position.lerp(target,1.0-exp(-delta*19))
	pet.rotation = 0.08*sin(clock*4) if moving else -side*0.16
