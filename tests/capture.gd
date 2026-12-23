extends SceneTree
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 7:
		if i==6:
			game.start(1)
			game.hero.position=Vector3(12.3,1.02,0)
			game.cam.position=Vector3(14,3.2,11)
			game.clock=6
		elif i>=4:
			game.start(0)
			game.language = 1 if i==4 else 5
			TranslationServer.set_locale(game.LANG[game.language])
		elif i:
			game.start(i)
			if i==2:
				game.hero.position = Vector3(10,1.12,0)
				game.cam.position.x = 12
			else:
				game.hero.position.x = 3.8
		for j in 5:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/shot%d.png"%i)
	quit()
