extends SceneTree
func _initialize()->void:
	call_deferred("test")
func test()->void:
	var game=load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 4:
		match i:
			1: game.choose(0)
			2: game.hero.position=Vector3(7,0,-2.8)
			3:
				game.mission.climbed=true
				game.mission.escaped=true
				game.hero.position=Vector3(39.6,0,0)
		if i:
			game.mission.camera(1)
		for j in 6:
			await physics_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/view%d.png"%i)
	quit()
