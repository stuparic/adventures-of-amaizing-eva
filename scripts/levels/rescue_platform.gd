extends LevelBase
## Svaka putanja je niz odmorišta [visina, širina, razmak do sledećeg].
@export var rescue: String
const TRAILS := {
	"pcela": ["livada","ground","double_jump","pollen",
		[[0,300,78],[-54,182,90],[-112,172,82],[-160,260,100],[-95,152,110],[-32,180,90],[-84,240,100],[-135,290,0]]],
	"zabica": ["mocvara","wood","swim","leaf",
		[[0,320,85],[-24,135,95],[-10,145,94],[-60,200,125],[-10,170,120],[-55,142,100],[-16,154,119],[0,310,0]]],
	"jagnje": ["bajka","ground","double_jump","clover",
		[[0,260,65],[-70,168,78],[-130,180,105],[-66,180,95],[10,276,88],[-52,175,85],[-112,160,77],[-173,192,99],[-120,310,0]]],
	"kit": ["plaza","sand","swim","fish",
		[[0,295,110],[-45,170,93],[-92,148,110],[-40,155,105],[0,225,126],[-53,180,124],[-103,182,102],[-25,170,135],[0,340,0]]],
	"oblak": ["svemir","stone","glide","moon",
		[[0,270,70],[-50,144,80],[-101,152,88],[-156,157,83],[-218,254,124],[-154,148,105],[-95,158,98],[-150,156,90],[-218,194,76],[-269,285,0]]],
}


func _setup() -> void:
	var trail: Array = TRAILS[rescue]
	biome = trail[0]
	power = trail[2]
	var steps: Array = trail[4]
	var material_kind: String = trail[1]
	if Game.storybook:
		material_kind = {"pcela":"honey","zabica":"lily","jagnje":"fluff","kit":"coral","oblak":"cloud"}[rescue]
		$Sky/Bg.color = {"pcela":Color("ffd580"),"zabica":Color("7bddb5"),"jagnje":Color("ffadd1"),
			"kit":Color("46b5db"),"oblak":Color("5b4499")}[rescue]
	var x := 0.0
	for i in steps.size():
		var y: float = steps[i][0]
		var width: float = steps[i][1]
		var gap: float = steps[i][2]
		add_ground(Rect2(x,y,width,36),material_kind)
		if power == "swim" and gap > 0:
			add_water(Rect2(x+width,12,gap,250))
		if i%3 == 0: add_checkpoint(Vector2(x+55,y-34))
		if i == steps.size()-1:
			set_friend(Vector2(x+width-82,y-34),rescue)
		else:
			add_star(Vector2(x+width*0.46,y-32))
			add_star(Vector2(x+width+gap/2,minf(y,steps[i+1][0])-59))
		if i == steps.size()-1: break
		var sign := preload("res://scripts/storybook/snacks.gd").new()
		sign.kind = trail[3]
		sign.position = Vector2(x+width*0.77,y-14)
		sign.scale = Vector2.ONE*0.43
		sign.z_index = -1
		add_child(sign)
		x += width+gap


func intro_text() -> String:
	return "Prati zvezdice! SPACE za skok"
