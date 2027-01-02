extends Node
## Opens the real game without a screen and uses every tab and pop-up.
func _ready() -> void:
	var main: BTShell = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	main.game.wallet.add("coins", 3e4)
	for i in 4000:
		main._process(0.1)
		if i % 5 == 0:
			main.view._process(0.1)
			main.air._process(0.1)
		if i % 7 == 0:
			main.close_popup()
	main._queue.clear()
	main.close_popup()
	print("     ", main.game.stats.values, " goals ", main.goals.number)
	var ok: bool = main.game.planet > 0 and main.game.stats.value("buys") > 5 and main.goals.number > 1
	main.air._gift = {}
	main.air.bring_gift()
	ok = ok and main.air.touch(main.air.gift_place())
	main.set_speed(4)
	main.set_speed(1)
	# By hand: pick a tool, stroke the planet, calm every trouble, fly on.
	main.auto = false
	main.game.sys.assign([0.3, 0.3, 0.3])
	main.game.trouble = {}
	tap(main, main.view.tool_at(2))
	ok = ok and main.game.tool == 2
	var n: float = main.game.stats.value("touches")
	tap(main, main.view.centre())
	main.view._hold(main.view.centre())
	ok = ok and main.game.stats.value("touches") == n + 2
	for k in ["storm", "sour", "fire"]:
		main.game.start_trouble(k)
		main._update()
		main.view._process(0.1)
		for i in 4:
			tap(main, main.view.trouble_place())
		ok = ok and main.game.trouble.is_empty()
		await get_tree().process_frame
	# Dragging turns the planet, and does no work.
	var yaw: float = main.view.yaw
	n = main.game.stats.value("touches")
	main.view.press(main.view.centre())
	main.view.move(main.view.centre() + Vector2(60, 10))
	main.view.move(main.view.centre() + Vector2(140, 20))
	main.view.release(main.view.centre() + Vector2(140, 20))
	ok = ok and absf(main.view.yaw - yaw) > 0.1 and main.game.stats.value("touches") == n
	main._key(KEY_Q)
	main._key(KEY_SPACE)
	main.game.sys.assign([1.0, 1.0, 1.0])
	main._tick(0.1)
	var at: int = main.game.planet
	tap(main, main.view.centre())
	ok = ok and main._overlay != null
	main.close_popup()
	ok = ok and main.game.fly_on() and main.game.planet == at + 1
	main.view._process(0.1)
	main._queue.clear()
	for t in main.tabs:
		main.open_tab(t)
		main._update()
		await get_tree().process_frame
		ok = ok and main.list.get_child_count() > 0
	main._came_back(4000.0)
	main.ask_reset()
	await get_tree().process_frame
	main.close_popup()
	BT.settings.set_value("high_contrast", true)
	BT.settings.set_value("large_text", true)
	BT.settings.set_value("reduced_motion", true)
	await get_tree().process_frame
	await get_tree().process_frame
	main.view._process(0.1)
	main.open_tab("more")
	ok = ok and main.list.get_child_count() > 4
	print("SMOKE ", "ok" if ok else "FAILED")
	get_tree().quit(0 if ok else 1)

func tap(main: BTShell, at: Vector2) -> void:
	main.view.press(at)
	main.view.release(at)
