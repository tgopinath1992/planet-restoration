extends BTTest

func test_the_loop() -> void:
	var g := PlanetGame.new()
	g.planet = 1
	g.sys = [0.5, 0.2, 0.1]
	eq(g.best(), 1, "water after air")
	ok(g.ease_of(1) > g.ease_of(0) * 2.0, "air runs ahead and waits for soil")
	g.sys = [0.5, 0.5, 0.2]
	eq(g.best(), 2, "soil after water")
	g.sys = [1.0, 1.0, 1.0]
	near(g.ease_of(0), 0.0, 0.001, "full is full")
	ok(g.is_done(), "done")

func test_slow_part() -> void:
	var g := PlanetGame.new()
	g.sys = [0.3, 0.3, 0.3]
	near(g.ease_of(1), g.ease_of(0) * 0.5, 0.001, "water is rare on the rusty planet")

func test_life_comes_and_stays() -> void:
	var g := PlanetGame.new()
	var got: Array = []
	g.came.connect(func(id: String, _f: bool) -> void: got.append(id))
	g.sys = [0.3, 0.3, 0.3]
	g.tick(0.01)
	eq(got, ["moss", "fern", "flowers"])
	g.start_trouble("sour")
	for i in 200:
		g.tick(0.05)
	ok(g.sys[1] >= 0.25, "what lives here stays")
	eq(g.here, 3)
	for i in 100:
		g.tick(0.05)
	ok(g.trouble.is_empty(), "trouble ends by itself")
	g.start_trouble("fire")
	for i in 4:
		ok(g.calm(), "a tap")
	ok(g.trouble.is_empty() and g.stats.value("calmed") == 1.0, "calmed")

func test_fly_on() -> void:
	var g := PlanetGame.new()
	ok(not g.fly_on(), "not yet")
	g.sys = [1.0, 1.0, 1.0]
	g.tick(0.01)
	eq(g.here, 12)
	g.helpers.levels = {"tower": 3}
	var p := g.power_of("tower")
	ok(g.fly_on(), "goes on")
	eq(g.planet, 1)
	eq(g.here, 0)
	near(g.power_of("tower"), p * 1.5, 0.001, "helpers come along and get faster")

func test_save() -> void:
	var g := PlanetGame.new()
	g.sys = [0.4, 0.3, 0.3]
	g.tick(0.1)
	g.wallet.add("coins", 500)
	g.buy("tower")
	var h := PlanetGame.new()
	h.from_dict(JSON.parse_string(JSON.stringify(g.to_dict())))
	eq(h.to_dict(), g.to_dict())
	h.from_dict({"planet": -4, "sys": [9, "x"], "here": 99, "helpers": {"none": 3}, "seen": {"bad": 1}})
	ok(h.planet == 0 and h.sys[0] == 1.0 and h.here == 12 and h.seen.is_empty(), "broken save is cleaned")

func test_texts() -> void:
	var t: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://localization/en.json"))
	var g := PlanetGame.new()
	for l in g.cfg.life:
		ok(t.has("name." + l[0]) and t.has("fact." + l[0]), l[0])
	for h in g.cfg.helpers:
		ok(t.has("help." + h.id), h.id)
	for p in g.cfg.planets:
		ok(t.has("planet." + p.id) and t.has("rule." + p.slow), p.id)
	for a in g.cfg.achievements:
		ok(t.has("ach." + a.id), a.id)

func test_offline() -> void:
	var g := PlanetGame.new()
	g.helpers.levels = {"tower": 5, "comet": 5, "worms": 5}
	ok(g.apply_offline(3600) > 0.0, "helpers worked")
	ok(g.sys.max() <= 1.0, "never too much")
