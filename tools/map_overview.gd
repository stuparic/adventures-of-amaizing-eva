extends Node
## Regeneriši nakon izmene pejzaža: godot --audio-driver Dummy tools/map_overview.tscn
## Potreban je grafički renderer. Snimaju se samo ostrva i more, bez napretka igrača.
const Map := preload("res://scripts/world_map.gd")


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Za crtanje mape pokreni Godot bez --headless.")
		get_tree().quit(1)
		return
	Audio._muted = true
	for style in ["classic", "flower"]:
		Game.outfit = style
		var view := SubViewport.new()
		var span := Map.OVERVIEW_END - Map.OVERVIEW_START
		const SCALE := 0.375
		view.size = Vector2i(span * SCALE)
		add_child(view)
		var map := preload("res://scenes/world_map.tscn").instantiate()
		map.rendering_overview = true
		view.add_child(map)
		map.process_mode = Node.PROCESS_MODE_DISABLED
		map.camera.enabled = false
		for child in map.get_children():
			if child.name not in ["Ocean", "Scenery"] and (child is CanvasLayer or child is CanvasItem):
				child.hide()
		view.canvas_transform = Transform2D(Vector2.RIGHT * SCALE, Vector2.DOWN * SCALE,
			-Map.OVERVIEW_START * SCALE)
		view.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		var path := "res://scenes/overview_%s.webp" % style
		if view.get_texture().get_image().save_webp(path, false) != OK:
			get_tree().quit(1)
			return
		view.queue_free()
		await get_tree().process_frame
	get_tree().quit()
