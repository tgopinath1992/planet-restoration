extends Node
## Real gameplay pictures for the website and stores. Needs a window:
## BT_GALLERY=out_folder godot --path . res://tests/store_shots.tscn
const POPUPS := [4]
var main: BTShell

func _ready() -> void:
	var out := OS.get_environment("BT_GALLERY")
	seed(8)
	for s in [["desktop", Vector2i(1600, 1000)], ["phone", Vector2i(720, 1480)]]:
		DisplayServer.window_set_size(s[1])
		for i in 6:
			if main:
				main.queue_free()
				await get_tree().process_frame
			main = load("res://scenes/main.tscn").instantiate()
			add_child(main)
			await get_tree().process_frame
			await scene(i)
			if "achievements" in main.game:
				main._tick(0.001)
			if not (i in POPUPS):
				main._queue.clear()
				main.close_popup()
			for c in main.hud.get_children():
				if c.get_meta("toast", false):
					c.free()
			await get_tree().create_timer(0.5).timeout
			RenderingServer.force_draw(false)
			get_viewport().get_texture().get_image().save_png("%s/screen-%s%s.png" % [out, s[0], "" if i == 0 else "-%d" % (i + 1)])
	get_tree().quit()

func scene(i: int) -> void:
	var g: PlanetGame = main.game
	main.auto = false
	g.planet = [0, 0, 1, 3, 2, 0][i]
	g._land()
	var v: float = [0.07, 0.52, 0.84, 0.66, 1.0, 0.0][i]
	g.sys.assign([minf(v + 0.06, 1.0), minf(v + 0.02, 1.0), v])
	g.here = g.cfg.life.filter(func(l: Array) -> bool: return v >= float(l[1])).size()
	if i < 5:
		for l in g.cfg.life.slice(0, maxi(g.here, g.planet * 12)):
			g.seen[l[0]] = 1 + g.planet
		g.stats.values.merge({"touches": 90, "life": g.here + g.planet * 12, "planets": g.planet, "buys": 20, "calmed": 3, "stage": 99}, true)
		g.wallet.add("coins", [45.0, 2400.0, 61000.0, 4.1e6, 9.3e5][i])
		g.helpers.levels = {"hand": i * 2 + 1, "tower": i * 6 + 2, "comet": i * 6 + 1, "worms": i * 5 + 1, "rain": i * 3, "greenhouse": i * 2, "waves": maxi(i - 1, 0) * 2, "drone": maxi(i - 2, 0) * 3, "hive": 0 if i < 3 else 3, "satellite": 0 if i < 3 else 2}
	g.tool = g.best()
	main._update()
	main.open_tab(["help", "help", "life", "sky", "sky", "help"][i])
	main.view.yaw = [0.4, 2.2, 4.2, 1.0, 3.0, 0.0][i]
	main.view._map_of = -1
	main.view._clock = 9.0
	main.view.has_turned = i != 5
	await get_tree().create_timer(1.6).timeout
	if i == 3:
		g.start_trouble("storm")
	if i == 1 or i == 2:
		main.view.show_touch(main.view.to_planet(main.view.centre() + Vector2(40, -30)), g.tool, 1.5)
		await get_tree().create_timer(0.25).timeout
	if i == 4:
		main._ask_go()
