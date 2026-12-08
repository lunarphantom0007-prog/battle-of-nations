extends Node

signal state_changed

const NATIONS := [
	{"id":"usa","name":"UNITED STATES","flag":"🇺🇸","color":Color("#4d83c5"),"description":"Industrial power · balanced forces"},
	{"id":"uk","name":"UNITED KINGDOM","flag":"🇬🇧","color":Color("#7b82c9"),"description":"Elite units · tactical advantage"},
	{"id":"india","name":"INDIA","flag":"🇮🇳","color":Color("#dc9651"),"description":"Large manpower · resilient defence"},
	{"id":"germany","name":"GERMANY","flag":"🇩🇪","color":Color("#b9a15b"),"description":"Engineering · precision strikes"},
	{"id":"japan","name":"JAPAN","flag":"🇯🇵","color":Color("#d16c70"),"description":"Technology · rapid deployment"},
	{"id":"brazil","name":"BRAZIL","flag":"🇧🇷","color":Color("#5da987"),"description":"Resources · adaptable forces"}
]

const WEAPONS := [
	{"id":"rifle","name":"ASSAULT RIFLE","damage":18,"ammo":99,"detail":"Reliable · balanced"},
	{"id":"sniper","name":"SNIPER","damage":32,"ammo":5,"detail":"High damage · limited ammo"},
	{"id":"artillery","name":"ARTILLERY","damage":25,"ammo":3,"detail":"Heavy strike · scarce shells"}
]

var selected_nation: Dictionary = {}
var player_hp := 100
var enemy_hp := 100
var ammo := {"rifle": 99, "sniper": 5, "artillery": 3}
var turn_number := 1
var wins := 0
var losses := 0
var battle_over := false
var last_message := "Choose your nation and prepare for battle."

const SAVE_PATH := "user://commander_profile.cfg"

func _ready() -> void:
	_load_progress()

func _load_progress() -> void:
	var save := ConfigFile.new()
	if save.load(SAVE_PATH) != OK:
		return
	wins = int(save.get_value("profile", "wins", 0))
	losses = int(save.get_value("profile", "losses", 0))
	var nation_id := str(save.get_value("profile", "nation_id", ""))
	for nation in NATIONS:
		if nation.id == nation_id:
			selected_nation = nation
			break

func _save_progress() -> void:
	var save := ConfigFile.new()
	save.set_value("profile", "wins", wins)
	save.set_value("profile", "losses", losses)
	save.set_value("profile", "nation_id", str(selected_nation.get("id", "")))
	var error := save.save(SAVE_PATH)
	if error != OK:
		push_warning("Could not save commander profile: %s" % error)

func select_nation(nation: Dictionary) -> void:
	selected_nation = nation
	_save_progress()
	state_changed.emit()

func start_battle() -> void:
	player_hp = 100
	enemy_hp = 100
	ammo = {"rifle": 99, "sniper": 5, "artillery": 3}
	turn_number = 1
	battle_over = false
	last_message = "Engagement started. Your move, Commander."
	state_changed.emit()

func use_weapon(weapon_id: String) -> void:
	if battle_over or player_hp <= 0 or enemy_hp <= 0:
		return
	var weapon: Dictionary = {}
	for item in WEAPONS:
		if item.id == weapon_id:
			weapon = item
			break
	if weapon.is_empty() or int(ammo.get(weapon_id, 0)) <= 0:
		last_message = "No ammunition remaining for that weapon."
		state_changed.emit()
		return
	ammo[weapon_id] = int(ammo[weapon_id]) - 1
	var damage := int(weapon.damage) + randi_range(-4, 5)
	enemy_hp = maxi(0, enemy_hp - damage)
	last_message = "%s hit confirmed. Enemy took %d damage." % [weapon.name, damage]
	if enemy_hp <= 0:
		battle_over = true
		wins += 1
		_save_progress()
		last_message += " Victory is yours."
	else:
		_enemy_turn()
	state_changed.emit()

func defend() -> void:
	if battle_over:
		return
	last_message = "Defensive posture established. Incoming damage reduced."
	_enemy_turn(true)
	state_changed.emit()

func _enemy_turn(defending := false) -> void:
	if battle_over:
		return
	turn_number += 1
	var damage := randi_range(8, 16)
	if defending:
		damage = int(ceil(float(damage) * 0.4))
	player_hp = maxi(0, player_hp - damage)
	last_message += " Enemy counterattack: %d damage." % damage
	if player_hp <= 0:
		battle_over = true
		losses += 1
		_save_progress()
		last_message += " Your forces have been defeated."

func state_summary() -> String:
	if selected_nation.is_empty():
		return "No nation selected"
	return "%s %s" % [selected_nation.flag, selected_nation.name]
