extends Node

signal state_changed

var NATIONS: Array[Dictionary] = []

const COUNTRY_DATA := """Afghanistan|AF
Albania|AL
Algeria|DZ
Andorra|AD
Angola|AO
Antigua and Barbuda|AG
Argentina|AR
Armenia|AM
Australia|AU
Austria|AT
Azerbaijan|AZ
Bahamas|BS
Bahrain|BH
Bangladesh|BD
Barbados|BB
Belarus|BY
Belgium|BE
Belize|BZ
Benin|BJ
Bhutan|BT
Bolivia|BO
Bosnia and Herzegovina|BA
Botswana|BW
Brazil|BR
Brunei|BN
Bulgaria|BG
Burkina Faso|BF
Burundi|BI
Cabo Verde|CV
Cambodia|KH
Cameroon|CM
Canada|CA
Central African Republic|CF
Chad|TD
Chile|CL
China|CN
Colombia|CO
Comoros|KM
Congo|CG
Costa Rica|CR
Cote d'Ivoire|CI
Croatia|HR
Cuba|CU
Cyprus|CY
Czechia|CZ
Democratic Republic of the Congo|CD
Denmark|DK
Djibouti|DJ
Dominica|DM
Dominican Republic|DO
Ecuador|EC
Egypt|EG
El Salvador|SV
Equatorial Guinea|GQ
Eritrea|ER
Estonia|EE
Eswatini|SZ
Ethiopia|ET
Fiji|FJ
Finland|FI
France|FR
Gabon|GA
Gambia|GM
Georgia|GE
Germany|DE
Ghana|GH
Greece|GR
Grenada|GD
Guatemala|GT
Guinea|GN
Guinea-Bissau|GW
Guyana|GY
Haiti|HT
Honduras|HN
Hungary|HU
Iceland|IS
India|IN
Indonesia|ID
Iran|IR
Iraq|IQ
Ireland|IE
Israel|IL
Italy|IT
Jamaica|JM
Japan|JP
Jordan|JO
Kazakhstan|KZ
Kenya|KE
Kiribati|KI
Kuwait|KW
Kyrgyzstan|KG
Laos|LA
Latvia|LV
Lebanon|LB
Lesotho|LS
Liberia|LR
Libya|LY
Liechtenstein|LI
Lithuania|LT
Luxembourg|LU
Madagascar|MG
Malawi|MW
Malaysia|MY
Maldives|MV
Mali|ML
Malta|MT
Marshall Islands|MH
Mauritania|MR
Mauritius|MU
Mexico|MX
Micronesia|FM
Moldova|MD
Monaco|MC
Mongolia|MN
Montenegro|ME
Morocco|MA
Mozambique|MZ
Myanmar|MM
Namibia|NA
Nauru|NR
Nepal|NP
Netherlands|NL
New Zealand|NZ
Nicaragua|NI
Niger|NE
Nigeria|NG
North Korea|KP
North Macedonia|MK
Norway|NO
Oman|OM
Pakistan|PK
Palau|PW
Palestine|PS
Panama|PA
Papua New Guinea|PG
Paraguay|PY
Peru|PE
Philippines|PH
Poland|PL
Portugal|PT
Qatar|QA
Romania|RO
Russia|RU
Rwanda|RW
Saint Kitts and Nevis|KN
Saint Lucia|LC
Saint Vincent and the Grenadines|VC
Samoa|WS
San Marino|SM
Sao Tome and Principe|ST
Saudi Arabia|SA
Senegal|SN
Serbia|RS
Seychelles|SC
Sierra Leone|SL
Singapore|SG
Slovakia|SK
Slovenia|SI
Solomon Islands|SB
Somalia|SO
South Africa|ZA
South Korea|KR
South Sudan|SS
Spain|ES
Sri Lanka|LK
Sudan|SD
Suriname|SR
Sweden|SE
Switzerland|CH
Syria|SY
Tajikistan|TJ
Tanzania|TZ
Thailand|TH
Timor-Leste|TL
Togo|TG
Tonga|TO
Trinidad and Tobago|TT
Tunisia|TN
Turkey|TR
Turkmenistan|TM
Tuvalu|TV
Uganda|UG
Ukraine|UA
United Arab Emirates|AE
United Kingdom|GB
United States|US
Uruguay|UY
Uzbekistan|UZ
Vanuatu|VU
Vatican City|VA
Venezuela|VE
Vietnam|VN
Yemen|YE
Zambia|ZM
Zimbabwe|ZW"""

func _build_nations() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for line in COUNTRY_DATA.split("\n", false):
		var fields := line.split("|")
		if fields.size() != 2:
			continue
		var name := fields[0]
		var code := fields[1]
		var nation_id := code.to_lower()
		if code == "US": nation_id = "usa"
		elif code == "GB": nation_id = "uk"
		elif code == "IN": nation_id = "india"
		elif code == "DE": nation_id = "germany"
		elif code == "JP": nation_id = "japan"
		elif code == "BR": nation_id = "brazil"
		var doctrine := "National doctrine"
		var description := "National forces · standard military doctrine"
		if nation_id == "usa":
			doctrine = "Rifle expertise"
			description = "Industrial power · +2 rifle damage"
		elif nation_id == "uk":
			doctrine = "Fortified doctrine"
			description = "Elite units · 20% less damage while defending"
		elif nation_id == "india":
			doctrine = "Manpower reserve"
			description = "Large manpower · +10 deployment HP"
		elif nation_id == "germany":
			doctrine = "Precision artillery"
			description = "Engineering · +5 artillery damage"
		elif nation_id == "japan":
			doctrine = "Precision marksmen"
			description = "Technology · +5 sniper damage"
		elif nation_id == "brazil":
			doctrine = "Resource network"
			description = "Resources · +20% territory capture supplies"
		var hue := float(abs(hash(code)) % 360) / 360.0
		result.append({
			"id": nation_id,
			"code": code,
			"name": name.to_upper(),
			"flag": _country_flag(code),
			"color": Color.from_hsv(hue, 0.38, 0.82),
			"description": description,
			"ability": doctrine
		})
	return result

func _country_flag(code: String) -> String:
	if code.length() != 2:
		return "🌐"
	var first := String.chr(0x1F1E6 + code.unicode_at(0) - 65)
	var second := String.chr(0x1F1E6 + code.unicode_at(1) - 65)
	return first + second

const WEAPONS := [
	{"id":"rifle","name":"ASSAULT RIFLE","damage":18,"ammo":99,"detail":"Reliable · balanced"},
	{"id":"sniper","name":"SNIPER","damage":32,"ammo":5,"detail":"High damage · limited ammo"},
	{"id":"artillery","name":"ARTILLERY","damage":25,"ammo":3,"detail":"Heavy strike · scarce shells"}
]

const STARTING_TERRITORIES := [
	{"id":"capital","name":"HOME COMMAND","region":"National capital","income":0},
	{"id":"north_atlantic","name":"NORTH ATLANTIC","region":"Oceanic logistics hub","income":80},
	{"id":"western_europe","name":"WESTERN EUROPE","region":"Industrial corridor","income":120},
	{"id":"north_africa","name":"NORTH AFRICA","region":"Desert supply route","income":90},
	{"id":"south_asia","name":"SOUTH ASIA","region":"Trade and manpower hub","income":110},
	{"id":"east_asia","name":"EAST ASIA","region":"Technology and shipping hub","income":130}
]

var selected_nation: Dictionary = {}
var territories: Array[Dictionary] = []
var resources := 500
var campaign_turn := 1
var weapon_upgrade := 0
var armour_upgrade := 0
var selected_target_id := ""
var player_hp := 100
var enemy_hp := 100
var enemy_max_hp := 100
var ammo := {"rifle": 99, "sniper": 5, "artillery": 3}
var grenade_ammo := 3
var poison_ammo := 2
var airstrike_ammo := 1
var nuke_ammo := 2
var poison_turns_remaining := 0
var coins := 120
var commander_avatar_index := 0
var turn_number := 1
var wins := 0
var losses := 0
var commander_xp := 0
var commander_level := 1
var battle_over := false
var last_message := "Choose your nation and prepare for battle."

const CAMPAIGN_MISSIONS := [
	{"id":"first_conquest","title":"FIRST CONQUEST","description":"Bring 2 regions under your control.","target":2,"reward":150},
	{"id":"regional_power","title":"REGIONAL POWER","description":"Control 4 regions at the same time.","target":4,"reward":300},
	{"id":"continental_dominance","title":"CONTINENTAL DOMINANCE","description":"Control all 6 campaign regions.","target":6,"reward":600}
]

var mission_rewards_claimed: Dictionary = {}

const SAVE_PATH := "user://commander_profile.cfg"
const BATTLE_WIN_COINS := 80
const BATTLE_LOSS_COINS := 15
const POISON_TICK_DAMAGE := 7
const COMMANDER_AVATARS := ["🪖", "👨🏻‍✈️", "🦅", "🐺", "🦁", "🎖️", "🤖", "🛡️"]
const DEFAULT_AVATAR_INDEX := 0

func _ready() -> void:
	NATIONS = _build_nations()
	_reset_territories()
	_load_progress()

func _reset_territories() -> void:
	territories.clear()
	for item in STARTING_TERRITORIES:
		var territory := item.duplicate(true)
		territory["owner"] = ""
		territories.append(territory)

func _load_progress() -> void:
	var save := ConfigFile.new()
	if save.load(SAVE_PATH) != OK:
		return
	wins = int(save.get_value("profile", "wins", 0))
	losses = int(save.get_value("profile", "losses", 0))
	commander_xp = int(save.get_value("profile", "commander_xp", 0))
	commander_level = int(save.get_value("profile", "commander_level", 1))
	resources = int(save.get_value("profile", "resources", 500))
	coins = int(save.get_value("profile", "coins", 120))
	commander_avatar_index = int(save.get_value("profile", "avatar_index", DEFAULT_AVATAR_INDEX))
	campaign_turn = int(save.get_value("campaign", "turn", 1))
	mission_rewards_claimed = save.get_value("campaign", "mission_rewards_claimed", {})
	weapon_upgrade = int(save.get_value("upgrades", "weapon", 0))
	armour_upgrade = int(save.get_value("upgrades", "armour", 0))
	var nation_id := str(save.get_value("profile", "nation_id", ""))
	for nation in NATIONS:
		if nation.id == nation_id:
			selected_nation = nation
			break
	var saved_owners: Dictionary = save.get_value("campaign", "territory_owners", {})
	for territory in territories:
		territory["owner"] = str(saved_owners.get(territory.id, ""))
	if not selected_nation.is_empty() and _territory_owner("capital") == "":
		_set_territory_owner("capital", selected_nation.id)

func _save_progress() -> void:
	var save := ConfigFile.new()
	save.set_value("profile", "wins", wins)
	save.set_value("profile", "losses", losses)
	save.set_value("profile", "commander_xp", commander_xp)
	save.set_value("profile", "commander_level", commander_level)
	save.set_value("profile", "resources", resources)
	save.set_value("profile", "coins", coins)
	save.set_value("profile", "avatar_index", commander_avatar_index)
	save.set_value("campaign", "turn", campaign_turn)
	save.set_value("campaign", "mission_rewards_claimed", mission_rewards_claimed)
	save.set_value("profile", "nation_id", str(selected_nation.get("id", "")))
	save.set_value("upgrades", "weapon", weapon_upgrade)
	save.set_value("upgrades", "armour", armour_upgrade)
	var owners := {}
	for territory in territories:
		owners[territory.id] = territory.owner
	save.set_value("campaign", "territory_owners", owners)
	var error := save.save(SAVE_PATH)
	if error != OK:
		push_warning("Could not save commander profile: %s" % error)

func select_nation(nation: Dictionary) -> void:
	selected_nation = nation
	if _territory_owner("capital") == "":
		_set_territory_owner("capital", nation.id)
	_save_progress()
	state_changed.emit()

func _set_territory_owner(territory_id: String, owner_id: String) -> void:
	for territory in territories:
		if territory.id == territory_id:
			territory["owner"] = owner_id
			return

func _territory_owner(territory_id: String) -> String:
	for territory in territories:
		if territory.id == territory_id:
			return str(territory.owner)
	return ""

func is_player_territory(territory: Dictionary) -> bool:
	return not selected_nation.is_empty() and str(territory.owner) == str(selected_nation.id)

func territory_status(territory: Dictionary) -> String:
	if is_player_territory(territory):
		return "CONTROLLED"
	if str(territory.owner) == "":
		return "UNCLAIMED"
	return "HOSTILE"

func start_battle(target_id := "") -> void:
	selected_target_id = target_id
	player_hp = max_player_hp()
	var target_is_hostile := false
	for territory in territories:
		if str(territory.id) == target_id and str(territory.owner) != "" and not is_player_territory(territory):
			target_is_hostile = true
			break
	enemy_max_hp = mini(160, 100 + (20 if target_is_hostile else 0) + int(campaign_turn / 3) * 5)
	enemy_hp = enemy_max_hp
	ammo = {"rifle": 99, "sniper": 5, "artillery": 3}
	grenade_ammo = 3
	poison_ammo = 2
	airstrike_ammo = 1
	nuke_ammo = 2
	poison_turns_remaining = 0
	turn_number = 1
	battle_over = false
	last_message = "Engagement started. Secure the objective, Commander."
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
	var damage := int(weapon.damage) + randi_range(-4, 5) + weapon_upgrade * 3
	var nation_id := str(selected_nation.get("id", ""))
	if nation_id == "usa" and weapon_id == "rifle":
		damage += 2
	elif nation_id == "germany" and weapon_id == "artillery":
		damage += 5
	elif nation_id == "japan" and weapon_id == "sniper":
		damage += 5
	enemy_hp = maxi(0, enemy_hp - damage)
	last_message = "%s hit confirmed. Enemy took %d damage." % [weapon.name, damage]
	if enemy_hp <= 0:
		battle_over = true
		wins += 1
		coins += BATTLE_WIN_COINS
		_award_commander_xp(100)
		_capture_target()
		_save_progress()
		last_message += " Victory. Objective secured."
	else:
		_enemy_turn()
	state_changed.emit()

func _capture_target() -> void:
	if selected_target_id == "":
		return
	var reward := 0
	for territory in territories:
		if territory.id == selected_target_id and not is_player_territory(territory):
			territory["owner"] = selected_nation.id
			reward = int(territory.income)
			break
	if str(selected_nation.get("id", "")) == "brazil":
		reward = int(round(float(reward) * 1.2))
	resources += reward
	if reward > 0:
		last_message += " Supply depot secured: +%d resources." % reward

func use_grenade() -> void:
	if battle_over or grenade_ammo <= 0:
		return
	grenade_ammo -= 1
	var damage := randi_range(22, 30) + weapon_upgrade * 2
	enemy_hp = maxi(0, enemy_hp - damage)
	last_message = "GRENADE DETONATION · Enemy took %d damage." % damage
	_resolve_special_attack()

func use_poison() -> void:
	if battle_over or poison_ammo <= 0:
		return
	poison_ammo -= 1
	poison_turns_remaining = 3
	enemy_hp = maxi(0, enemy_hp - 6)
	last_message = "POISON GAS DEPLOYED · Enemy poisoned for 3 turns."
	_resolve_special_attack()

func use_airstrike() -> void:
	if battle_over or airstrike_ammo <= 0:
		return
	airstrike_ammo -= 1
	var damage := randi_range(38, 48) + weapon_upgrade * 2
	enemy_hp = maxi(0, enemy_hp - damage)
	last_message = "AIRSTRIKE CONFIRMED · Enemy took %d damage." % damage
	_resolve_special_attack()

func use_nuke() -> void:
	if battle_over or nuke_ammo <= 0:
		return
	nuke_ammo -= 1
	var damage := randi_range(62, 78) + weapon_upgrade * 3
	enemy_hp = maxi(0, enemy_hp - damage)
	last_message = "NUCLEAR STRIKE · Enemy took %d damage." % damage
	_resolve_special_attack()

func _resolve_special_attack() -> void:
	if enemy_hp <= 0:
		battle_over = true
		wins += 1
		coins += 80
		_award_commander_xp(100)
		_capture_target()
		_save_progress()
		last_message += " Victory. Objective secured. +80 coins."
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
	if poison_turns_remaining > 0:
		var poison_damage := POISON_TICK_DAMAGE
		enemy_hp = maxi(0, enemy_hp - poison_damage)
		poison_turns_remaining -= 1
		last_message += " Poison tick: %d damage." % poison_damage
		if enemy_hp <= 0:
			battle_over = true
			wins += 1
			coins += 80
			_award_commander_xp(100)
			_capture_target()
			_save_progress()
			last_message += " Poison eliminated the enemy. +80 coins."
			return
	var damage := randi_range(8, 16) + int(campaign_turn / 5)
	if defending:
		damage = int(ceil(float(damage) * 0.4))
	if str(selected_nation.get("id", "")) == "uk":
		damage = int(ceil(float(damage) * 0.8))
	damage = maxi(1, damage - armour_upgrade * 2)
	player_hp = maxi(0, player_hp - damage)
	last_message += " Enemy counterattack: %d damage." % damage
	if player_hp <= 0:
		battle_over = true
		losses += 1
		coins += BATTLE_LOSS_COINS
		_award_commander_xp(25)
		_save_progress()
		last_message += " Your forces have been defeated."


func xp_for_next_level() -> int:
	return 250 + (commander_level - 1) * 100

func commander_rank() -> String:
	if commander_level >= 10:
		return "SUPREME COMMANDER"
	if commander_level >= 7:
		return "FIELD MARSHAL"
	if commander_level >= 4:
		return "GENERAL"
	if commander_level >= 2:
		return "CAPTAIN"
	return "RECRUIT"

func _award_commander_xp(amount: int) -> void:
	commander_xp += amount
	var promoted := false
	while commander_xp >= xp_for_next_level():
		commander_xp -= xp_for_next_level()
		commander_level += 1
		promoted = true
	if promoted:
		last_message += " PROMOTION: Commander rank advanced to %s." % commander_rank()
	_save_progress()

func state_summary() -> String:
	if selected_nation.is_empty():
		return "No nation selected"
	return "%s %s" % [selected_nation.flag, selected_nation.name]

func mission_is_complete(mission: Dictionary) -> bool:
	return controlled_territory_count() >= int(mission.get("target", 0))

func mission_is_claimed(mission_id: String) -> bool:
	return bool(mission_rewards_claimed.get(mission_id, false))

func claim_mission(mission_id: String) -> bool:
	for mission in CAMPAIGN_MISSIONS:
		if str(mission.id) != mission_id:
			continue
		if mission_is_claimed(mission_id) or not mission_is_complete(mission):
			last_message = "Mission requirements are not complete or reward was already claimed."
			return false
		var reward := int(mission.reward)
		resources += reward
		mission_rewards_claimed[mission_id] = true
		last_message = "%s completed. +%d supply resources secured." % [mission.title, reward]
		_save_progress()
		state_changed.emit()
		return true
	return false

func advance_campaign_turn() -> void:
	if selected_nation.is_empty():
		last_message = "Select a nation before advancing the campaign."
		state_changed.emit()
		return
	campaign_turn += 1
	var income := 0
	for territory in territories:
		if is_player_territory(territory):
			income += int(territory.income)
	resources += income
	last_message = "Turn %d: your territories generated +%d supplies." % [campaign_turn, income]
	if campaign_turn % 2 == 0:
		_ai_expand()
	if campaign_turn % 3 == 0 and controlled_territory_count() > 1:
		var raid_loss := mini(resources, 35 + campaign_turn * 5)
		resources -= raid_loss
		last_message += " Enemy supply raid cost you %d supplies." % raid_loss
	_save_progress()
	state_changed.emit()

func _ai_expand() -> void:
	var rivals: Array[String] = []
	for nation in NATIONS:
		if str(nation.id) != str(selected_nation.id):
			rivals.append(str(nation.id))
	var neutral: Array[int] = []
	for i in range(territories.size()):
		if str(territories[i].owner) == "":
			neutral.append(i)
	if neutral.is_empty():
		last_message += " All regions are claimed; rival forces are consolidating."
		return
	var target_index: int = neutral[randi_range(0, neutral.size() - 1)]
	var rival_id: String = rivals[randi_range(0, rivals.size() - 1)]
	territories[target_index]["owner"] = rival_id
	var rival_name := rival_id.to_upper()
	for nation in NATIONS:
		if str(nation.id) == rival_id:
			rival_name = str(nation.name)
			break
	last_message += " Intelligence: %s forces occupied %s." % [rival_name, territories[target_index].name]

func territory_owner_name(territory: Dictionary) -> String:
	var owner_id := str(territory.get("owner", ""))
	if owner_id == "":
		return "UNCLAIMED"
	for nation in NATIONS:
		if str(nation.id) == owner_id:
			return str(nation.name)
	return "UNKNOWN FACTION"

func rival_territory_count() -> int:
	var count := 0
	for territory in territories:
		if str(territory.owner) != "" and not is_player_territory(territory):
			count += 1
	return count

func controlled_territory_count() -> int:
	var count := 0
	for territory in territories:
		if is_player_territory(territory):
			count += 1
	return count

func max_player_hp() -> int:
	return 110 if str(selected_nation.get("id", "")) == "india" else 100

func upgrade_cost(kind: String) -> int:
	var level := weapon_upgrade if kind == "weapon" else armour_upgrade
	return 250 * (level + 1) if kind == "weapon" else 200 * (level + 1)

func buy_upgrade(kind: String) -> bool:
	var level := weapon_upgrade if kind == "weapon" else armour_upgrade
	if level >= 3:
		last_message = "This upgrade is already at maximum level."
		return false
	var cost := upgrade_cost(kind)
	if coins < cost:
		last_message = "Not enough coins. Win more battles to earn coins."
		return false
	coins -= cost
	if kind == "weapon":
		weapon_upgrade += 1
	else:
		armour_upgrade += 1
	last_message = "%s upgraded to level %d." % ["Weapon systems" if kind == "weapon" else "Field armour", level + 1]
	_save_progress()
	state_changed.emit()
	return true
