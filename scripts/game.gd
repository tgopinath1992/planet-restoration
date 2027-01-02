class_name PlanetGame
## All rules of Planet Restoration. No drawing and no input here, so tests can play it.
## Air helps water, water helps soil, soil helps air. Life comes when all three are good enough.

signal achievement(id: String)
signal came(id: String, fresh: bool)
signal stage_up(n: int)
signal trouble_came(kind: String)
signal trouble_over(kind: String, calmed: bool)
signal finished(n: int)

const SAVE_VERSION := 1
const NAMES := ["air", "water", "soil"]
var cfg: Dictionary
var wallet := BTWallet.new()
var helpers: BTLevels
var stats := BTStats.new()
var achievements: BTAchievements
## Number of the planet, from 0. Every finished planet stays for ever.
var planet := 0
## Air, water and soil, from 0 to 1.
var sys: Array[float] = [0.0, 0.0, 0.0]
var tool := 0
## How many living things of the list are here.
var here := 0
var seen := {}
## {kind, sys, t, taps} or empty.
var trouble := {}
var _wait := 30.0

func _init() -> void:
	cfg = JSON.parse_string(FileAccess.get_file_as_string("res://configurations/game.json"))
	helpers = BTLevels.new(cfg.helpers)
	achievements = BTAchievements.new(cfg.achievements)
	achievements.unlocked.connect(func(id: String) -> void: achievement.emit(id))
	_land()

func info(n := -1) -> Dictionary:
	var i := planet if n < 0 else n
	return cfg.planets[i % cfg.planets.size()]

func _land() -> void:
	here = 0
	trouble = {}
	_wait = 30.0
	for i in 3:
		sys[i] = float(info().start[i])
	tool = best()

## Work that one part of this planet needs.
func size() -> float:
	return float(cfg.size) * pow(float(cfg.size_growth), planet)

func bonus() -> float:
	return pow(1.0 + float(cfg.bonus), planet)

func alive() -> float:
	return minf(sys[0], minf(sys[1], sys[2]))

func is_done() -> bool:
	return alive() >= 1.0

func stage() -> int:
	var s := 0
	for i in cfg.stages.size():
		if alive() >= float(cfg.stages[i]):
			s = i
	return s

## The part that helps this one: air for water, water for soil, soil for air.
static func friend(i: int) -> int:
	return (i + 2) % 3

## How well work on this part goes now.
func ease_of(i: int) -> float:
	if sys[i] >= 1.0:
		return 0.0
	var f := sys[friend(i)]
	var e := 0.5 + 1.5 * f
	if sys[i] > f + 0.12:
		e *= 0.2
	return e * (0.5 if info().slow == NAMES[i] else 1.0)

## The part where one touch brings the planet furthest.
func best() -> int:
	var b := 0
	var top := -INF
	for i in 3:
		var v := ease_of(i) * (1.6 - sys[i]) if sys[i] < 1.0 else -1.0
		if v > top:
			top = v
			b = i
	return b

func touch_power() -> float:
	return (float(cfg.tap) + float(helpers.defs.hand.add) * helpers.level("hand") + 0.25 * _machines()) * bonus()

func power_of(id: String) -> float:
	var l := helpers.level(id)
	@warning_ignore("integer_division")
	return float(helpers.defs[id].get("power", 0.0)) * l * pow(2.0, l / 10) * bonus()

func _machines() -> float:
	var s := 0.0
	for id in helpers.defs:
		s += power_of(id) / maxf(bonus(), 1.0)
	return s

## Work for each part in one second from the helpers.
func machine_rate(i: int) -> float:
	var s := 0.0
	for id in helpers.defs:
		if float(i) in helpers.defs[id].get("does", []):
			s += power_of(id)
	return s

func income() -> float:
	var s := 0.4 * bonus()
	for i in 3:
		s += machine_rate(i) * 0.45
	return s * (1.0 + 0.12 * here)

func worth() -> float:
	return income() + touch_power()

func _grow(i: int, work: float) -> void:
	sys[i] = minf(sys[i] + work * ease_of(i) / size(), 1.0)

## One touch with the chosen tool. Returns how well it went.
func touch() -> float:
	if is_done():
		return 0.0
	var e := ease_of(tool)
	_grow(tool, touch_power())
	wallet.add("coins", touch_power() * (0.4 + 0.3 * e))
	stats.add("touches")
	_look()
	return e

func calm() -> bool:
	if trouble.is_empty():
		return false
	trouble.taps = int(trouble.taps) + 1
	if trouble.taps >= int(cfg.trouble_taps):
		var k: String = trouble.kind
		trouble = {}
		_wait = float(cfg.trouble_every)
		wallet.add("coins", worth() * 12.0)
		stats.add("calmed")
		trouble_over.emit(k, true)
		achievements.check(stats)
	return true

func start_trouble(kind: String) -> void:
	trouble = {"kind": kind, "sys": int(cfg.troubles[kind]), "t": 0.0, "taps": 0}
	trouble_came.emit(kind)

func tick(delta: float) -> void:
	for i in 3:
		var w := machine_rate(i)
		if w > 0.0:
			_grow(i, w * delta)
		# A planet that lives goes on by itself, a little.
		if here > 0:
			_grow(i, size() * 0.00022 * here * delta)
	wallet.add("coins", income() * delta)
	if not trouble.is_empty():
		trouble.t = float(trouble.t) + delta
		var s: int = trouble.sys
		# What lives here never leaves again.
		var least := float(cfg.life[here - 1][1]) if here > 0 else 0.0
		sys[s] = maxf(sys[s] - 0.004 * delta, minf(sys[s], least))
		if trouble.t > float(cfg.trouble_time):
			var k: String = trouble.kind
			trouble = {}
			_wait = float(cfg.trouble_every)
			trouble_over.emit(k, false)
	elif here > 1 and not is_done():
		_wait -= delta
		if _wait <= 0.0:
			var all: Array = cfg.troubles.keys()
			start_trouble("storm" if here < 4 else all[randi() % all.size()])
	_look()

func _look() -> void:
	var s := stage()
	while here < cfg.life.size() and alive() >= float(cfg.life[here][1]):
		var id: String = cfg.life[here][0]
		here += 1
		var fresh := not seen.has(id)
		seen[id] = int(seen.get(id, 0)) + 1
		stats.add("life")
		wallet.add("coins", worth() * 15.0)
		came.emit(id, fresh)
	if s > int(stats.value("stage") - planet * 10.0):
		stats.raise_to("stage", planet * 10.0 + s)
		stage_up.emit(s)
	achievements.check(stats)

## Leave a living planet for the next one.
func fly_on() -> bool:
	if not is_done():
		return false
	stats.add("planets")
	planet += 1
	_land()
	finished.emit(planet - 1)
	achievements.check(stats)
	return true

func buy(id: String) -> bool:
	if helpers.buy(id, wallet):
		stats.add("buys")
		achievements.check(stats)
		return true
	return false

## One step of the autopilot.
func help() -> String:
	if not trouble.is_empty() and float(trouble.t) > 1.5:
		calm()
		return "calm"
	tool = best()
	if not is_done():
		touch()
		return "touch"
	return ""

func apply_offline(seconds: float) -> float:
	var v := income() * seconds * 0.5
	wallet.add("coins", v)
	for k in 60:
		for i in 3:
			_grow(i, machine_rate(i) * seconds / 120.0)
	_look()
	return v

func to_dict() -> Dictionary:
	return {"wallet": wallet.to_dict(), "helpers": helpers.to_dict(), "stats": stats.values, "done": achievements.done, "planet": planet, "sys": sys, "here": here, "seen": seen, "tool": tool}

func from_dict(d: Dictionary) -> void:
	wallet.from_dict(d.get("wallet", {}))
	helpers.from_dict(d.get("helpers", {}))
	for k in d.get("stats", {}):
		stats.values[k] = maxf(float(d.stats[k]), 0.0)
	achievements.from_dict(d.get("done", {}))
	planet = clampi(int(d.get("planet", 0)), 0, 200)
	_land()
	var s: Array = d.get("sys", [])
	for i in mini(s.size(), 3):
		sys[i] = clampf(float(s[i]), 0.0, 1.0)
	here = clampi(int(d.get("here", 0)), 0, cfg.life.size())
	tool = clampi(int(d.get("tool", 0)), 0, 2)
	seen = {}
	for l in cfg.life:
		if int(d.get("seen", {}).get(l[0], 0)) > 0:
			seen[l[0]] = int(d.seen[l[0]])
