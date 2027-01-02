extends BTShell
## Screen and controls of Planet Restoration.

const ART := {"hand": "soil"}
var game: PlanetGame
var view: PlanetStage
var _money: PanelContainer
var _coins: Label
var _rate: Label
var _where: PanelContainer
var _name: Label
var _step: Label
var _hint: Label
## The player picked a tool by hand a moment ago.
var _hand := 0.0

func _ready() -> void:
	tabs = ["help", "life", "sky", "more"]
	tab_icons = {"help": "things/greenhouse.webp", "life": "life/deer.webp", "sky": "things/satellite.webp", "more": "things/hive.webp"}
	save_name = "planet_restoration"
	save_version = PlanetGame.SAVE_VERSION
	stage_share = 0.62
	lively = true
	gift_icon = "things/soil.webp"
	coin_icon = "things/soil.webp"
	goal_defs = [{"stat": "touches", "step": 20, "growth": 1.25}, {"stat": "buys", "step": 4, "growth": 1.25}, {"stat": "life", "step": 2, "growth": 1.1}, {"stat": "calmed", "step": 2, "growth": 1.2}, {"stat": "planets", "step": 1}]
	colors.merge({"paper": Color("14283f"), "card": Color("1e3a56"), "ink": Color("f0fbf6"), "soft": Color("b4cbd8"), "line": Color("37597a"), "accent": Color("1f8a56"), "good": Color("27794f"), "night": Color("081322")}, true)
	for s in ["wind", "drop", "earth", "storm", "life", "buy", "good", "no"]:
		BT.audio.register(s, "res://audio/%s.wav" % s)
	BT.audio.register("air", "res://audio/air.wav")
	start()
	BT.audio.music("air")

func _new_game() -> void:
	game = PlanetGame.new()
	game.achievement.connect(func(id: String) -> void:
		BT.audio.play("good")
		toast(BT.t("ach." + id)))
	game.came.connect(_on_came)
	game.stage_up.connect(func(n: int) -> void:
		if n > 0:
			view.say2(BT.t("stage.%d" % n) + "!", Color("fff2a0"), 46))
	game.trouble_came.connect(func(kind: String) -> void:
		view.show_trouble(kind)
		BT.audio.play("storm"))
	game.trouble_over.connect(func(_kind: String, calmed: bool) -> void:
		if calmed:
			view.say(view.world(view._trouble_at, 1.2), BT.t("say.calm"), Color("a8ffca"), 36)
			view.calm_bits(26, Color("a8ffca"))
			fly_coins(view.trouble_place(), 8)
			BT.audio.play("good", 1.2, 0.6)
			BT.haptics.pulse(25))
	game.finished.connect(func(_n: int) -> void:
		view.leave()
		BT.audio.play("good", 0.8)
		store()
		if tab != "more":
			open_tab.call_deferred(tab))

func _on_came(id: String, fresh: bool) -> void:
	view.show_new(id)
	BT.audio.play("life", 1.0 + 0.03 * game.here, 0.7)
	BT.haptics.pulse(20)
	fly_coins(view.centre(), 6)
	toast(BT.t("say.new", {"n": BT.t("name." + id)}), load("res://assets/life/%s.webp" % id))
	if fresh and tab == "life":
		open_tab.call_deferred(tab)
	if game.is_done() or game.here == game.cfg.life.size():
		store()

func _load_game(d: Dictionary) -> void:
	game.from_dict(d)

func _save_game() -> Dictionary:
	return game.to_dict()

func _make_stage() -> Control:
	view = PlanetStage.new()
	view.game = game
	view.font = heading
	view.tool_picked.connect(_pick)
	view.touched.connect(func(e: float) -> void:
		_hand = 6.0
		BT.audio.play(["wind", "drop", "earth"][game.tool], randf_range(0.9, 1.15), 0.5)
		BT.haptics.pulse(8)
		if e > 1.3 and randf() < 0.12:
			view.say2(BT.t("say.best"), Color("a8ffca"), 30))
	view.calmed.connect(func() -> void:
		game.calm()
		BT.audio.play("wind", 1.3, 0.6))
	view.go_pressed.connect(_ask_go)
	return view

func _pick(i: int) -> void:
	_hand = 12.0
	game.tool = i
	BT.audio.play(["wind", "drop", "earth"][i], 1.2, 0.5)

func planet_name(n: int) -> String:
	return BT.t("planet." + game.info(n).id) if n < game.cfg.planets.size() else BT.t("planet.far", {"n": n + 1})

func planet_art() -> Texture2D:
	return load("res://assets/life/whale.webp")

func _ask_go() -> void:
	if game.is_done() and _overlay == null:
		popup(planet_art(), BT.t("done.small"), BT.t("done.title", {"p": planet_name(game.planet)}), BT.t("done.info"), [[BT.t("sky.go"), "good", func() -> void: game.fly_on()]])

func _worth() -> float:
	return game.worth()

func _auto() -> void:
	_hand -= 0.35
	if _hand <= 0.0:
		var t := game.best()
		match game.help():
			"touch":
				view.show_touch(view.front(), t, 1.0)
			"calm":
				view.calm_bits(8, Color.WHITE)
	var did := false
	for i in 3:
		did = auto_buy(game.helpers, 0.9) or did
	if did:
		game.stats.add("buys")

func _big() -> Callable:
	if game.is_done():
		return func() -> void: game.fly_on()
	return Callable()

func _make_hud() -> void:
	_money = dark_panel()
	hud.add_child(_money)
	var h := HBoxContainer.new()
	_money.add_child(h)
	h.add_child(BTUI.icon(load("res://assets/things/soil.webp"), 52))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -10)
	h.add_child(v)
	_coins = title("0", 36, Color("d9ffd0"))
	v.add_child(_coins)
	_rate = BTUI.label("", 20, Color("bcd6e6"))
	v.add_child(_rate)
	_where = dark_panel()
	hud.add_child(_where)
	var w := VBoxContainer.new()
	w.add_theme_constant_override("separation", -6)
	_where.add_child(w)
	_name = title("", 27, Color.WHITE)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	w.add_child(_name)
	_step = BTUI.label("", 20, Color("bcd6e6"))
	_step.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	w.add_child(_step)
	_hint = title("", 25, Color("fff2b8"))
	_hint.add_theme_color_override("font_outline_color", col("night"))
	_hint.add_theme_constant_override("outline_size", 12)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud.add_child(_hint)

func _layout_hud(inset: float) -> void:
	_money.position = Vector2(14, 14 + inset)
	_where.position = Vector2(hud.size.x - _where.size.x - 14, 14 + inset)
	_hint.position = Vector2(20, 112 + inset)
	_hint.size = Vector2(hud.size.x - 40, 40)
	air.purse = Vector2(46, 50 + inset)

func _tick(delta: float) -> void:
	game.tick(delta)

func _hint_now() -> String:
	if not game.trouble.is_empty():
		return BT.t("hint." + game.trouble.kind)
	if game.is_done():
		return BT.t("hint.done")
	if game.stats.value("touches") < 8:
		return BT.t("hint.start")
	if _hand > 0.0 and game.tool != game.best() and game.ease_of(game.tool) < 0.5:
		return BT.t("hint.wait.%d" % game.tool)
	return BT.t("hint.loop") if game.planet == 0 and game.here < 4 else ""

func _update() -> void:
	_coins.text = BTNumber.short(floorf(game.wallet.get_amount("coins")))
	_rate.text = BT.t("hud.rate", {"n": BTNumber.short(game.income())})
	_money.reset_size()
	_name.text = planet_name(game.planet)
	_step.text = BT.t("stage.%d" % game.stage()) + "  ·  " + BT.t("hud.all", {"n": int(game.alive() * 100.0)})
	_where.reset_size()
	_where.position.x = hud.size.x - _where.size.x - 14
	_hint.text = _hint_now()
	air.kind = "stars"
	air.color = Color("dff0ff")
	air.rays = 0.0
	badge("help", game.helpers.defs.keys().any(func(id: String) -> bool: return game.wallet.get_amount("coins") >= game.helpers.next_cost(id)))
	badge("sky", game.is_done())

func _fill_tab(id: String) -> void:
	match id:
		"help": _tab_help()
		"life": _tab_life()
		"sky": _tab_sky()
		"more": _tab_more()

func _tab_help() -> void:
	list.add_child(BTUI.label(BT.t("help.info"), 22, col("soft"), true))
	for id: String in game.helpers.defs:
		var h := card()
		h.add_child(BTUI.icon(load("res://assets/things/%s.webp" % ART.get(id, id)), 88))
		var w := words(h, "")
		var b := side_button(h, "", col("accent"), func() -> void: pass, load("res://assets/things/soil.webp"))
		b.pressed.connect(func() -> void:
			if game.buy(id):
				BT.audio.play("buy")
				bounce(b))
		live.append(func() -> void:
			w[0].text = "%s · %s" % [BT.t("help." + id), BT.t("ui.level", {"n": game.helpers.level(id)})]
			if id == "hand":
				w[1].text = BT.t("help.hand.info", {"n": BTNumber.short(game.touch_power())})
			else:
				var what: Array = game.helpers.defs[id].does.map(func(i: float) -> String: return BT.t("do.%d" % int(i)))
				w[1].text = BT.t("help.does", {"what": ", ".join(what), "n": BTNumber.short(game.power_of(id))})
			b.text = BTNumber.short(game.helpers.next_cost(id))
			b.disabled = game.wallet.get_amount("coins") < game.helpers.next_cost(id))

func _tab_life() -> void:
	list.add_child(BTUI.label(BT.t("life.info"), 22, col("soft"), true))
	for l in game.cfg.life:
		var id: String = l[0]
		var h := card()
		var i := BTUI.icon(load("res://assets/life/%s.webp" % id), 96)
		h.add_child(i)
		if game.seen.has(id):
			words(h, BT.t("name." + id), BT.t("fact." + id) + ("\n" + BT.t("life.home", {"n": game.seen[id]}) if game.seen[id] > 1 else ""))
		else:
			i.modulate = Color(0, 0, 0, 0.6)
			words(h, "?", BT.t("life.at", {"n": int(float(l[1]) * 100.0)}))

func _tab_sky() -> void:
	if game.planet > 0:
		list.add_child(BTUI.label(BT.t("sky.bonus", {"n": "%.1f" % game.bonus() if game.bonus() < 100.0 else BTNumber.short(game.bonus())}), 22, col("soft"), true))
	var last := maxi(game.cfg.planets.size(), game.planet + 2)
	for n in range(maxi(game.planet - 6, 0), last):
		var h := card()
		var i := Globe.new()
		i.make(view, game.info(n), n * 1.3, 1.0 if n < game.planet else 0.0)
		h.add_child(i)
		if n > game.planet + 1:
			i.modulate = Color(0.4, 0.4, 0.5)
		var w := words(h, planet_name(n), BT.t("rule." + game.info(n).slow))
		if n < game.planet:
			w[1].text = BT.t("sky.done", {"n": roundi(float(game.cfg.bonus) * 100.0)})
		elif n == game.planet:
			live.append(func() -> void:
				w[1].text = BT.t("rule." + game.info(n).slow) + "\n" + BT.t("sky.now", {"n": int(game.alive() * 100.0)})
				i.show_state(view._now))
			var b := side_button(h, BT.t("sky.go.b"), col("good"), _ask_go)
			live.append(func() -> void: b.visible = game.is_done())

func _tab_more() -> void:
	list.add_child(title("%s  %d/%d" % [BT.t("more.achievements"), game.achievements.count(), game.cfg.achievements.size()], 26, col("ink")))
	var flow := HFlowContainer.new()
	flow.mouse_filter = MOUSE_FILTER_PASS
	list.add_child(flow)
	for a in game.cfg.achievements:
		var got := game.achievements.done.has(a.id)
		var p := PanelContainer.new()
		p.mouse_filter = MOUSE_FILTER_PASS
		p.add_theme_stylebox_override("panel", BTUI.box(col("good") if got else Color(col("line"), 0.6), 22, 12))
		p.add_child(BTUI.label(BT.t("ach." + a.id), 20, Color.WHITE if got else col("soft")))
		flow.add_child(p)
	fill_settings()

func _came_back(seconds: float) -> void:
	var v := game.apply_offline(seconds)
	if v > 0.0:
		later(popup.bind(load("res://assets/things/greenhouse.webp"), "", BT.t("offline.title"), BT.t("offline.info", {"t": BTNumber.duration(seconds), "n": BTNumber.short(v)})))

func _key(code: Key) -> void:
	match code:
		KEY_SPACE:
			if game.is_done():
				_ask_go()
			elif not game.trouble.is_empty():
				game.calm()
				view.calm_bits(8, Color.WHITE)
			else:
				var t := game.tool
				view.show_touch(view.front(), t, game.touch())
				_hand = 6.0
		KEY_Q: _pick(0)
		KEY_W: _pick(1)
		KEY_E: _pick(2)

## A small planet on a card.
class Globe extends ColorRect:
	var _m := ShaderMaterial.new()
	func make(stage: PlanetStage, d: Dictionary, spin: float, life: float) -> void:
		custom_minimum_size = Vector2(92, 92)
		mouse_filter = MOUSE_FILTER_IGNORE
		size_flags_vertical = SIZE_SHRINK_CENTER
		_m.shader = load("res://shaders/card.gdshader")
		_m.set_shader_parameter("map", stage._mat.get_shader_parameter("map"))
		stage._colors(_m, d)
		_m.set_shader_parameter("spin", spin)
		_m.set_shader_parameter("state", Vector3.ONE * life)
		material = _m
	func show_state(s: Vector3) -> void:
		_m.set_shader_parameter("state", s)
