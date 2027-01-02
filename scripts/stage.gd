class_name PlanetStage
extends BTStage3D
## The planet in 3D: a globe that shows the three numbers of the game, with everything that
## lives and works on it standing on its surface. Drag to turn it, touch or hold to work on it.

signal touched(power: float)
signal calmed
signal tool_picked(i: int)
signal go_pressed

const R := 3.0
const TINT := [Color("bff0ff"), Color("4db8ff"), Color("c9925a")]
const COPIES := {"moss": 5, "fern": 4, "flowers": 6, "bee": 3, "pine": 7, "frog": 2, "oak": 6, "turtle": 3, "parrot": 3, "deer": 3, "elephant": 2, "whale": 2}
const WET := ["turtle", "whale", "waves"]
const TALL := {"moss": 0.42, "fern": 0.5, "flowers": 0.55, "bee": 0.34, "pine": 0.5, "frog": 0.42, "oak": 0.52, "turtle": 0.42, "parrot": 0.42, "deer": 0.5, "elephant": 0.56, "whale": 0.55,
	"tower": 0.62, "comet": 0.55, "worms": 0.6, "rain": 0.62, "greenhouse": 0.66, "waves": 0.55, "hive": 0.52}
const GROUND := ["tower", "tower", "comet", "comet", "worms", "worms", "rain", "rain", "greenhouse", "greenhouse", "waves", "waves", "hive", "hive"]
var game: PlanetGame
var _thing := {}
var _globe := MeshInstance3D.new()
var _shell := MeshInstance3D.new()
var _glow := MeshInstance3D.new()
var _mat := ShaderMaterial.new()
var _map: Image
var _map_of := -1
var _things: Array = []
var _walker: Array = []
var _heading := [0.0, 0.0]
var _hover := [0.0, 0.0]
var _small: Array = []
var _now := Vector3.ZERO
var _waves: Array = []
var _falling: Array = []
var _trouble_at := Vector3.FORWARD
var _trouble_now := 0.0
var _trouble_kind := 0
var _fly := 0.0
var _pop := 0.0
var _press := [0.0, 0.0, 0.0]
var _dust: Array = []

func _ready() -> void:
	super()
	models("res://assets/models.bin")
	fit = Vector2(7.5, 8.7)
	target = Vector3.ZERO
	lift = -0.03
	pitch = 0.35
	pitch_min = -1.2
	pitch_max = 1.2
	idle_turn = 0.13
	turn_hint_at = 0.24
	for n in PlanetGame.NAMES:
		_thing[n] = load("res://assets/things/%s.webp" % n)
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 160
	ball.rings = 80
	_globe.mesh = ball
	_globe.scale = Vector3.ONE * R
	_mat.shader = load("res://shaders/globe.gdshader")
	_globe.material_override = _mat
	var thin := SphereMesh.new()
	thin.radius = 1.0
	thin.height = 2.0
	_shell.mesh = thin
	_shell.scale = Vector3.ONE * R * 1.085
	_glow.mesh = thin
	_glow.scale = Vector3.ONE * R * 1.17
	for p in [[_shell, "shell"], [_glow, "glow"]]:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/%s.gdshader" % p[1])
		p[0].material_override = m
		p[0].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for n in [_globe, _shell, _glow]:
		n.custom_aabb = AABB(Vector3(-2, -2, -2), Vector3(4, 4, 4))
		view.add_child(n)
	for i in 18:
		_dust.append([Vector3(randf_range(-1, 1), randf_range(-0.16, 0.16), 0), randf() * TAU, randf_range(4.1, 5.0), randf_range(0.05, 0.16)])
	air(Color("0a1230"), Color("1b2350"), Color("241a4a"), 0.0, 1.0)

func tool_size() -> float:
	return minf(size.x * 0.08, 52.0)

func tool_at(i: int) -> Vector2:
	return Vector2(size.x * 0.5 + (i - 1) * tool_size() * 3.5, size.y - 26.0 - tool_size() * 1.72)

## Two planets never look the same: the map is made from the number of the planet.
func _make_map() -> void:
	_map_of = game.planet
	var a := FastNoiseLite.new()
	a.seed = 11 + game.planet * 7
	a.frequency = 0.9
	a.fractal_octaves = 4
	var b := FastNoiseLite.new()
	b.seed = 5 + game.planet
	b.frequency = 3.6
	b.fractal_octaves = 3
	var c := FastNoiseLite.new()
	c.seed = 90 + game.planet
	c.frequency = 1.5
	c.fractal_octaves = 4
	c.domain_warp_enabled = true
	c.domain_warp_amplitude = 0.5
	c.domain_warp_frequency = 1.0
	var w := 384
	var h := 192
	var data := PackedByteArray()
	data.resize(w * h * 3)
	var i := 0
	for y in h:
		var lat := (0.5 - (y + 0.5) / h) * PI
		var cl := cos(lat)
		var py := sin(lat)
		for x in w:
			var lon := ((x + 0.5) / w - 0.5) * TAU
			var px := sin(lon) * cl
			var pz := cos(lon) * cl
			data[i] = int(clampf(0.5 + a.get_noise_3d(px, py, pz) * 0.85, 0.0, 1.0) * 255.0)
			data[i + 1] = int(clampf(0.5 + b.get_noise_3d(px, py, pz) * 0.9, 0.0, 1.0) * 255.0)
			data[i + 2] = int(clampf(0.5 + c.get_noise_3d(px, py * 1.6, pz) * 0.95, 0.0, 1.0) * 255.0)
			i += 3
	_map = Image.create_from_data(w, h, false, Image.FORMAT_RGB8, data)
	var t := ImageTexture.create_from_image(_map)
	_mat.set_shader_parameter("map", t)
	(_shell.material_override as ShaderMaterial).set_shader_parameter("map", t)
	(_glow.material_override as ShaderMaterial).set_shader_parameter("sky", Color(game.info().sky))
	_colors(_mat, game.info())
	_settle()
	_make_small()

func _colors(m: ShaderMaterial, d: Dictionary) -> void:
	m.set_shader_parameter("dry_a", Color(d.dry[0]))
	m.set_shader_parameter("dry_b", Color(d.dry[1]))
	m.set_shader_parameter("sea_a", Color(d.sea[0]))
	m.set_shader_parameter("sea_b", Color(d.sea[1]))

func height(q: Vector3) -> float:
	var u := fposmod(atan2(q.x, q.z) / TAU + 0.5, 1.0)
	var v := 0.5 - asin(clampf(q.y, -1.0, 1.0)) / PI
	return _map.get_pixel(mini(int(u * _map.get_width()), _map.get_width() - 1), clampi(int(v * _map.get_height()), 0, _map.get_height() - 1)).r

## Finds a place for everything that may come: on land, or in the sea.
func _settle() -> void:
	_things = []
	var r := RandomNumberGenerator.new()
	r.seed = 40 + game.planet
	var taken: Array = []
	var all: Array = []
	for id in GROUND:
		all.append([id, "help", 0 if all.size() % 2 == 0 else 1])
	var n := 0
	for l in game.cfg.life:
		n += 1
		for k in COPIES[l[0]]:
			all.append([l[0], "life", n])
	for e in all:
		var best := Vector3.FORWARD
		var top := -INF
		for k in 26:
			var lat := r.randf_range(-1.1, 1.1)
			var lon := r.randf() * TAU
			var q := Vector3(sin(lon) * cos(lat), sin(lat), cos(lon) * cos(lat))
			var near := 2.0
			for t in taken:
				near = minf(near, q.distance_to(t))
			var g := height(q)
			var v := minf(near, 0.42) * 3.2 + (clampf((0.38 - g) * 12.0, -3.0, 0.5) if e[0] in WET else clampf((g - 0.54) * 12.0, -3.0, 0.5))
			if v > top:
				top = v
				best = q
		taken.append(best)
		_things.append({"id": e[0], "what": e[1], "n": e[2], "q": best, "born": 0.0, "s": r.randf() * TAU})


## Finished planets stay near, as small living globes.
func _make_small() -> void:
	for s in _small:
		s.queue_free()
	_small = []
	for i in range(maxi(game.planet - 5, 0), game.planet):
		var n := MeshInstance3D.new()
		var b := SphereMesh.new()
		b.radial_segments = 40
		b.rings = 20
		b.radius = 1.0
		b.height = 2.0
		n.mesh = b
		var m := _mat.duplicate() as ShaderMaterial
		_colors(m, game.info(i))
		m.set_shader_parameter("state", Vector3.ONE)
		m.set_shader_parameter("trouble", Vector4.ZERO)
		n.material_override = m
		view.add_child(n)
		_small.append(n)

## Height of the ground, as a share of the radius.
func top_of(q: Vector3) -> float:
	var sea: float = lerpf(0.18, 0.49, smoothstep(0.0, 0.85, _now.y))
	return 1.0 + maxf(height(q), sea) * 0.12 - 0.065

func world(q: Vector3, up := 1.0) -> Vector3:
	return _globe.transform * (q * up)

func to_screen(q: Vector3, up := 1.04) -> Vector3:
	var p := world(q, up)
	var s := spot(p)
	return Vector3(s.x, s.y, (p - _globe.position).normalized().dot((cam.position - p).normalized()))

func centre() -> Vector2:
	return spot(_globe.position)

func radius() -> float:
	return scale_at(_globe.position) * R

## The place of the planet under a touch, or ZERO beside it.
func to_planet(at: Vector2, near := 1.0) -> Vector3:
	var l := ray(at)
	var inv := _globe.transform.affine_inverse()
	var o: Vector3 = inv * l[0]
	var d: Vector3 = (inv.basis * l[1]).normalized()
	var b := o.dot(d)
	var k := b * b - o.length_squared() + near * near
	return (o + d * (-b - sqrt(k))).normalized() if k > 0.0 else Vector3.ZERO

func say2(text: String, color: Color, big: int) -> void:
	say(cam.basis.y * R * 0.55, text, color, big)

## Shows one touch on the planet, by hand or by the autopilot.
func show_touch(q: Vector3, tool: int, good: float) -> void:
	if q == Vector3.ZERO:
		return
	_waves.push_front({"q": q, "t": 0.0, "c": TINT[tool]})
	if _waves.size() > 4:
		_waves.resize(4)
	if BT.motion():
		var side := q.cross(Vector3(0.1, 1, 0.1)).normalized()
		for i in 3 + int(good * 2.0):
			var a := randf() * TAU
			var p := (q + (side * cos(a) + q.cross(side) * sin(a)) * randf() * 0.13).normalized()
			_falling.append({"q": p, "t": -randf() * 0.3, "k": tool})
	_sparkle(q, TINT[tool], 3 + int(good * 3.0))

func _sparkle(q: Vector3, color: Color, n: int, wide := 1.4) -> void:
	if BT.motion():
		for i in n:
			var d := (q + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.7).normalized()
			_bits.append({"p": world(q, 1.05), "v": d * wide * randf_range(0.4, 1.3), "t": randf() * 0.2, "c": color, "s": randf_range(0.5, 1.2), "g": 0.0})

func show_trouble(kind: String) -> void:
	# It comes on the side that faces the player.
	_trouble_at = to_planet(centre() + Vector2(-radius() * 0.25, -radius() * randf_range(-0.2, 0.3)))
	_trouble_kind = int(game.cfg.troubles[kind])
	_trouble_now = 0.01

func show_new(id: String) -> void:
	_pop = 1.0
	for e in _things:
		if e.id == id:
			_sparkle(e.q, Color("fff2a0"), 10)

func front() -> Vector3:
	return to_planet(centre() + Vector2.from_angle(randf() * TAU) * radius() * sqrt(randf()) * 0.75)

func trouble_place() -> Vector2:
	var s := to_screen(_trouble_at)
	return Vector2(s.x, s.y)

func calm_bits(n: int, color: Color) -> void:
	_sparkle(_trouble_at, color, n, 2.4)

func leave() -> void:
	_fly = 1.0

func _stand(q: Vector3, up: float, turn: float, grow: float) -> Transform3D:
	var side := q.cross(Vector3(0.02, 1, 0.03)).normalized()
	return _globe.transform * Transform3D(Basis(side, q, side.cross(q)) * Basis(Vector3.UP, turn) * Basis.from_scale(Vector3.ONE * grow / R), q * up)

func _scene(real: float) -> void:
	if _map_of != game.planet:
		_make_map()
		_now = Vector3.ZERO
	var calm := 1.0 if BT.motion() else 0.0
	var t := _clock * calm
	_pop = maxf(_pop - real * 1.5, 0.0)
	_fly = maxf(_fly - real * 0.55, 0.0)
	idle_turn = 0.0 if not game.trouble.is_empty() else 0.13
	for i in 3:
		_press[i] = maxf(_press[i] - real * 4.0, 0.0)
	_now = _now.lerp(Vector3(game.sys[0], game.sys[1], game.sys[2]), minf(real * 3.0, 1.0))
	_trouble_now = move_toward(_trouble_now, 0.0 if game.trouble.is_empty() else 1.0, real * 1.6)
	# A new planet comes flying out of the dark.
	_globe.scale = Vector3.ONE * R * (1.0 + 0.02 * sin(_pop * 20.0) * _pop) * (1.0 - 0.95 * _fly * _fly * calm)
	_globe.position = (-cam.basis.z * 26.0 + cam.basis.x * 7.0) * _fly * _fly * calm
	for n in [_shell, _glow]:
		n.position = _globe.position
	_shell.scale = _globe.scale * 1.085
	_glow.scale = _globe.scale * 1.17
	for w in _waves:
		w.t += real * 1.4
	_waves = _waves.filter(func(w: Dictionary) -> bool: return w.t < 1.0)
	var ws := []
	var wc := []
	for i in 4:
		if i < _waves.size():
			ws.append(Vector4(_waves[i].q.x, _waves[i].q.y, _waves[i].q.z, 1.0 - _waves[i].t))
			wc.append(Vector3(_waves[i].c.r, _waves[i].c.g, _waves[i].c.b) * 0.6)
		else:
			ws.append(Vector4(0, 0, 0, 0))
			wc.append(Vector3.ZERO)
	_mat.set_shader_parameter("state", _now)
	_mat.set_shader_parameter("clock", t)
	_mat.set_shader_parameter("trouble", Vector4(_trouble_at.x, _trouble_at.y, _trouble_at.z, _trouble_now))
	_mat.set_shader_parameter("kind", _trouble_kind)
	_mat.set_shader_parameter("wave", ws)
	_mat.set_shader_parameter("wave_color", wc)
	(_shell.material_override as ShaderMaterial).set_shader_parameter("much", clampf(minf(_now.x, _now.y + 0.1) * 1.05, 0.0, 1.0))
	(_shell.material_override as ShaderMaterial).set_shader_parameter("clock", t)
	(_glow.material_override as ShaderMaterial).set_shader_parameter("much", _now.x)
	# The sun goes along with the view, a little to the left, so the side you see is bright.
	var y := atan2(cam.position.x, cam.position.z)
	light(Vector3(-28 - rad_to_deg(pitch) * 0.5, rad_to_deg(y) - 38.0, 0), Color("fff2dc"), 0.95, Color("8fa6da"), 0.34)
	_living(real, t)
	_people(t)
	_working(t)
	for i in _small.size():
		var a := t * (0.06 + 0.01 * i) + TAU * i / maxf(_small.size(), 1.0) + 0.6
		_small[i].scale = Vector3.ONE * 0.36
		_small[i].position = Vector3(cos(a) * 5.0, sin(a * 2.0) * 0.5 + 1.2, sin(a) * 5.0)
		_small[i].rotation.y = t * 0.3
	for f in _falling:
		f.t += real * 1.9
		if f.t > 0.0 and f.t < 1.0:
			var at := _stand(f.q, 1.06 + 0.42 * (1.0 - f.t), f.t * 3.0, 0.9 if f.k == 1 else 1.3)
			if f.k == 1:
				put_t("drop", at)
			else:
				put_t("dust", at.scaled_local(Vector3.ONE * (0.45 if f.k == 0 else 0.28)), Color(0, 0, 0.25, 0), TINT[f.k])
	_falling = _falling.filter(func(f: Dictionary) -> bool: return f.t < 1.0)
	if _trouble_now > 0.02 and _trouble_kind == 0:
		# A dust storm whirls round its middle.
		var side := _trouble_at.cross(Vector3.UP).normalized()
		for i in 14:
			var a := t * (2.6 - i * 0.07) + i * 0.9
			var far := 0.06 + 0.024 * i
			var q := (_trouble_at + (side * cos(a) + _trouble_at.cross(side) * sin(a)) * far).normalized()
			put_t("dust", _stand(q, 1.06 + 0.012 * i, a, (0.5 + 0.06 * i) * _trouble_now), Color(0, 0, 0.08, 0), Color(game.info().dry[0]).lightened(0.35))
	elif _trouble_now > 0.02:
		for i in 9:
			var u := fmod(t * 0.7 + i * 0.11, 1.0)
			var q := (_trouble_at + Vector3(sin(i * 2.4), cos(i * 1.7), sin(i * 4.1)) * 0.16).normalized()
			put_t("dust", _stand(q, 1.05 + 0.3 * u, u * 4.0, 0.7 * (1.0 - u) * _trouble_now), Color(0, 0, 0.3, 0), Color("b8d048") if _trouble_kind == 1 else Color("ff8a2a").lerp(Color("5a4a48"), u))

func _living(real: float, t: float) -> void:
	for e in _things:
		var on: bool = game.here >= e.n if e.what == "life" else game.helpers.level(e.id) > e.n * 7
		e.born = move_toward(e.born, 1.0 if on else 0.0, real * 1.2)
		if e.born <= 0.0:
			continue
		var q: Vector3 = e.q
		var up := 0.0
		var act := Color(t * 3.0 + e.s, 0, 0, 0)
		var turn: float = e.s
		match e.id:
			"bee", "parrot":
				var a: float = t * (0.3 if e.id == "parrot" else 0.42) + e.s
				var far := 0.34
				var side := q.cross(Vector3.UP).normalized()
				q = (q + (side * cos(a) + q.cross(side) * sin(a)) * far).normalized()
				up = 0.2 + 0.03 * sin(t * 3.0 + e.s)
				act = Color(t * (9.0 if e.id == "bee" else 4.0) + e.s, 1, 0, 0)
				turn = -a
			"deer", "elephant", "frog":
				var walk := maxf(sin(t * 0.5 + e.s), 0.0)
				var a: float = t * 0.16 + e.s
				var side := q.cross(Vector3.UP).normalized()
				q = (q + (side * cos(a) + q.cross(side) * sin(a)) * 0.07).normalized()
				turn = -a
				act = Color(t * 7.0 + e.s, 0.9, 0, 0)
				if e.id == "frog":
					up = absf(sin(t * 4.0 + e.s)) * 0.05 * (1.0 if walk > 0.1 else 0.0)
			"whale", "turtle":
				var a: float = t * 0.14 + e.s
				var side := q.cross(Vector3.UP).normalized()
				q = (q + (side * cos(a) + q.cross(side) * sin(a)) * 0.07).normalized()
				turn = -a
				up = -0.035 + 0.03 * sin(t * 1.1 + e.s)
				act = Color(t * 1.1 + e.s, 1, 0, 0)
				if e.id == "whale" and sin(t * 1.1 + e.s) > 0.93 and randf() < 0.4 and BT.motion():
					_bits.append({"p": world(q, 1.16), "v": (q * 1.6 + Vector3(randf_range(-0.4, 0.4), randf_range(-0.4, 0.4), randf_range(-0.4, 0.4))), "t": 0.1, "c": Color("dff4ff"), "s": 0.8, "g": 0.0})
			"rain":
				up = 0.24 + 0.012 * sin(t * 1.5 + e.s)
				for i in 5:
					var u := fmod(t * 1.1 + i * 0.2, 1.0)
					var p := (q + Vector3(sin(i * 2.4), cos(i * 2.4), sin(i * 5.0)) * 0.05).normalized()
					put_t("drop", _stand(p, top_of(p) + 0.2 * (1.0 - u), 0, 0.55 * e.born * calm_one()))
		var grow: float = (e.born + sin(e.born * PI) * 0.35) * TALL[e.id]
		put_t(e.id, _stand(q, (1.02 if e.id in ["bee", "parrot", "rain"] else top_of(q) - 0.004) + up, turn, grow), act)

## Two people look after the planet. They walk to where you look, and float over water.
func _people(t: float) -> void:
	var front_now := to_planet(centre())
	if front_now.length() < 0.5:
		return
	for i in 2:
		var side := front_now.cross(Vector3.UP).normalized()
		var a := t * 0.12 * (1.0 if i == 0 else -1.0) + i * 2.6
		var goal := (front_now + (side * cos(a) + front_now.cross(side) * sin(a)) * 0.45).normalized()
		if _walker.size() <= i:
			_walker.append(goal)
		var was: Vector3 = _walker[i]
		var far := was.angle_to(goal)
		var q := goal if calm_one() == 0.0 or far < 0.001 else was.slerp(goal, minf(get_process_delta_time() * 0.5 / maxf(far, 0.01), 1.0)).normalized()
		_walker[i] = q
		var to := goal - was
		if to.length() > 0.004:
			# Which way is ahead, seen on the ground here.
			var east := q.cross(Vector3(0.02, 1, 0.03)).normalized()
			_heading[i] = lerp_angle(_heading[i], atan2(to.dot(east), to.dot(east.cross(q))), 0.06)
		var sea: float = lerpf(0.18, 0.49, smoothstep(0.0, 0.85, _now.y))
		_hover[i] = move_toward(_hover[i], 1.0 if height(q) < sea else 0.0, get_process_delta_time() * 2.0)
		put_t(["gardener", "ranger"][i], _stand(q, top_of(q) + 0.05 * _hover[i], _heading[i], 0.5), Color(t * 6.0 + i, 0.6 * (1.0 - 0.8 * _hover[i]) * calm_one(), 0.05, 0))

func calm_one() -> float:
	return 1.0 if BT.motion() else 0.0

func _working(t: float) -> void:
	for i in mini(game.helpers.level("satellite"), 3):
		var a := t * 0.5 + TAU * i / 3.0
		put("satellite", Vector3(cos(a) * 4.1, sin(a) * 1.3, sin(a) * 4.1), -a, 0.8)
	for i in mini(game.helpers.level("drone"), 4):
		var a := t * 0.35 + i * 1.6
		var q := Vector3(cos(a) * cos(sin(a * 1.7) * 0.7), sin(sin(a * 1.7) * 0.7), sin(a) * cos(sin(a * 1.7) * 0.7))
		put_t("drone", _stand(q, 1.25, -a, 0.75))
		for j in 3:
			var u := fmod(t * 1.1 + j * 0.33, 1.0)
			put_t("dust", _stand(q, 1.2 - 0.14 * u, 0, 0.1 * (1.0 - u) * calm_one()), Color(0, 0, 0.1, 0), Color("e0b060"))
	if game.is_done():
		# The rocket waits to fly on.
		put("rocket", cam.position + (-cam.basis.z * 9.0 + cam.basis.x * 1.15 - cam.basis.y * (1.0 - 0.06 * sin(t * 2.0))), t, 0.5)
		put("flame", cam.position + (-cam.basis.z * 9.0 + cam.basis.x * 1.15 - cam.basis.y * (0.89 - 0.06 * sin(t * 2.0))), t, 0.4 + 0.08 * sin(t * 30.0))
	# A belt of small stones far round the planet.
	for d in _dust:
		var a: float = d[1] + t * 0.03
		put("dust", Vector3(cos(a) * d[2] * 1.25, d[0].y * 2.0, sin(a) * d[2] * 1.25), a * 3.0, d[3], Color(0, 0, 0.1, 0), Color("8c86a8"))

func _word(at: Vector2, text: String, s: int, c := Color.WHITE) -> void:
	word(at, text, s, c)

func _over() -> void:
	var calm := calm_one()
	var r := radius()
	if not game.trouble.is_empty():
		var p := trouble_place()
		if to_screen(_trouble_at).z > 0.0:
			var q := 1.0 + 0.1 * sin(_clock * 7.0) * calm
			over.draw_arc(p, r * 0.36 * q, 0, TAU, 48, Color(1, 1, 1, 0.9), 4.0, true)
			over.draw_arc(p, r * 0.36 * q, -PI * 0.5, -PI * 0.5 + TAU * float(game.trouble.taps) / float(game.cfg.trouble_taps), 48, Color("7dffb0"), 9.0, true)
	var s := tool_size()
	var best := game.best()
	for i in 3:
		var p := tool_at(i)
		# The arrows of the loop glow while the help flows well.
		if i < 2:
			var q := tool_at(i + 1)
			for j in 3:
				var u := fmod(_clock * 0.7 * calm + j / 3.0, 1.0)
				var c := p.lerp(q, 0.36 + 0.28 * u)
				var good: bool = game.sys[i] + 0.12 >= game.sys[i + 1]
				over.draw_colored_polygon(PackedVector2Array([c + Vector2(-6, -9), c + Vector2(8, 0), c + Vector2(-6, 9)]), Color(TINT[i].lightened(0.3), (0.9 if good else 0.25) * sin(u * PI)))
		var z: float = 1.0 + 0.08 * _press[i] + (0.04 * sin(_clock * 5.0) * calm if i == best and not game.is_done() else 0.0)
		over.draw_circle(p, s * 1.12 * z, Color("10233c") if game.tool != i else Color("f4fbff"))
		over.draw_arc(p, s * 1.12 * z, 0, TAU, 48, Color(1, 1, 1, 0.25), 8.0, true)
		over.draw_arc(p, s * 1.12 * z, -PI * 0.5, -PI * 0.5 + TAU * game.sys[i], 48, Color("5fe08f") if game.sys[i] >= 1.0 else TINT[i], 9.0, true)
		var w := s * 1.5 * z
		over.draw_texture_rect(_thing[PlanetGame.NAMES[i]], Rect2(p - Vector2(w, w * 1.08) * 0.5, Vector2(w, w)), false)
		_word(p + Vector2(0, s * 1.5), "%s %d%%" % [BT.t("sys.%d" % i), int(game.sys[i] * 100.0)], 23, Color("fff2a8") if i == best and not game.is_done() else Color.WHITE)
	if game.is_done():
		var w := minf(size.x * 0.62, 400.0)
		var p := Vector2(size.x * 0.5, centre().y + r * 0.72)
		var z := 1.0 + 0.03 * sin(_clock * 5.0) * calm
		over.draw_style_box(BTUI.box(Color("2c9a5e"), 30, 0, 4, Color("d8ffe6")), Rect2(p - Vector2(w, 70) * 0.5 * z, Vector2(w, 70) * z))
		_word(p + Vector2(0, 10), BT.t("sky.go"), 28)

func _work(at: Vector2) -> void:
	if game.trouble.size() > 0 and at.distance_to(trouble_place()) < radius() * 0.5:
		calmed.emit()
		calm_bits(8, Color.WHITE)
		return
	var q := to_planet(at, 1.08)
	if q != Vector3.ZERO and not game.is_done():
		var t := game.tool
		var e := game.touch()
		show_touch(q, t, e)
		touched.emit(e)

func _tap(at: Vector2) -> void:
	for i in 3:
		if at.distance_to(tool_at(i)) < tool_size() * 1.6:
			_press[i] = 1.0
			tool_picked.emit(i)
			return
	if game.is_done():
		go_pressed.emit()
		return
	_work(at)

func _hold(at: Vector2) -> void:
	if at.y < tool_at(0).y - tool_size() * 1.6 and not game.is_done():
		_work(at)
