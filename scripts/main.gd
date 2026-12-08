extends Control

const BG := Color("#0a1018")
const PANEL := Color("#111c28")
const PANEL_ALT := Color("#172535")
const LINE := Color("#293b4d")
const TEXT := Color("#e7edf3")
const MUTED := Color("#8fa2b5")
const ACCENT := Color("#d5a84f")
const GREEN := Color("#65bd91")
const RED := Color("#d86e6e")

var content: VBoxContainer
var page_label: Label

func _ready() -> void:
	_build_shell()
	show_menu()

func _build_shell() -> void:
	var bg := ColorRect.new()
	bg.color = BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 0)
	add_child(root)

	var top := HBoxContainer.new()
	top.custom_minimum_size.y = 72
	top.add_theme_constant_override("separation", 18)
	top.add_theme_constant_override("margin_left", 28)
	top.add_theme_constant_override("margin_right", 28)
	top.add_theme_constant_override("margin_top", 12)
	top.add_theme_constant_override("margin_bottom", 12)
	root.add_child(top)

	var brand := Label.new()
	brand.text = "◈  GEO BATTLE"
	brand.add_theme_font_size_override("font_size", 21)
	brand.add_theme_color_override("font_color", TEXT)
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(brand)

	var status := Label.new()
	status.text = "●  COMMAND NETWORK  /  OFFLINE PROTOTYPE"
	status.add_theme_font_size_override("font_size", 11)
	status.add_theme_color_override("font_color", GREEN)
	status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top.add_child(status)

	var commander_avatar := Label.new()
	commander_avatar.text = "GB"
	commander_avatar.custom_minimum_size = Vector2(42, 42)
	commander_avatar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	commander_avatar.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	commander_avatar.add_theme_font_size_override("font_size", 13)
	commander_avatar.add_theme_color_override("font_color", ACCENT)
	commander_avatar.add_theme_stylebox_override("normal", _style(PANEL_ALT, ACCENT, 21))
	top.add_child(commander_avatar)

	var rule := ColorRect.new()
	rule.color = LINE
	rule.custom_minimum_size.y = 1
	root.add_child(rule)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 0)
	root.add_child(body)

	var sidebar := VBoxContainer.new()
	sidebar.custom_minimum_size.x = 220
	sidebar.add_theme_constant_override("separation", 8)
	sidebar.add_theme_constant_override("margin_left", 18)
	sidebar.add_theme_constant_override("margin_right", 18)
	sidebar.add_theme_constant_override("margin_top", 24)
	body.add_child(sidebar)

	var section := _label("COMMAND", 11, ACCENT)
	sidebar.add_child(section)
	sidebar.add_child(_nav_button("OVERVIEW", show_menu))
	sidebar.add_child(_nav_button("SELECT NATION", show_nations))
	sidebar.add_child(_nav_button("WORLD MAP", show_map))
	sidebar.add_child(_nav_button("TERRITORY CAMPAIGN", show_campaign))
	sidebar.add_child(_nav_button("ARMORY & UPGRADES", show_armory))
	sidebar.add_child(_nav_button("BATTLE ARENA", show_battle))
	sidebar.add_spacer(false)
	sidebar.add_child(_label("BUILD  0.1.0  /  PROTOTYPE", 10, MUTED))

	var separator := ColorRect.new()
	separator.color = LINE
	separator.custom_minimum_size.x = 1
	body.add_child(separator)

	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 0)
	body.add_child(page)

	var page_header := HBoxContainer.new()
	page_header.custom_minimum_size.y = 58
	page_header.add_theme_constant_override("margin_left", 28)
	page_header.add_theme_constant_override("margin_right", 28)
	page_header.add_theme_constant_override("margin_top", 14)
	page_header.add_child(_label("GLOBAL OPERATIONS  /  COMMAND HQ", 11, MUTED))
	page.add_child(page_header)

	var line := ColorRect.new()
	line.color = LINE
	line.custom_minimum_size.y = 1
	page.add_child(line)

	content = VBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 16)
	content.add_theme_constant_override("margin_left", 30)
	content.add_theme_constant_override("margin_right", 30)
	content.add_theme_constant_override("margin_top", 26)
	content.add_theme_constant_override("margin_bottom", 26)
	page.add_child(content)

	var footer := HBoxContainer.new()
	footer.custom_minimum_size.y = 36
	footer.add_theme_constant_override("margin_left", 28)
	footer.add_child(_label("GEO BATTLE  •  EARLY DEVELOPMENT BUILD", 10, MUTED))
	page.add_child(footer)

func _clear_content() -> void:
	for child in content.get_children():
		child.queue_free()

func _label(value: String, size := 14, color := TEXT) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label

func _nav_button(value: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = "  " + value
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size.y = 42
	button.add_theme_font_size_override("font_size", 12)
	button.add_theme_color_override("font_color", MUTED)
	button.add_theme_color_override("font_hover_color", TEXT)
	button.add_theme_stylebox_override("normal", _style(PANEL, LINE, 5))
	button.add_theme_stylebox_override("hover", _style(PANEL_ALT, ACCENT, 5))
	button.pressed.connect(action)
	return button

func _style(fill: Color, border: Color, radius := 8) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(1)
	box.set_corner_radius_all(radius)
	box.content_margin_left = 14
	box.content_margin_right = 14
	box.content_margin_top = 9
	box.content_margin_bottom = 9
	return box

func _button(value: String, action: Callable, primary := false) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(170, 46)
	button.add_theme_font_size_override("font_size", 12)
	button.add_theme_color_override("font_color", BG if primary else TEXT)
	button.add_theme_stylebox_override("normal", _style(ACCENT if primary else PANEL_ALT, ACCENT if primary else LINE, 6))
	button.add_theme_stylebox_override("hover", _style(Color("#e8bd65") if primary else Color("#203348"), ACCENT, 6))
	button.pressed.connect(action)
	return button

func _heading(kicker: String, title: String, description: String) -> void:
	content.add_child(_label(kicker, 11, ACCENT))
	var heading := _label(title, 30, TEXT)
	heading.add_theme_font_size_override("font_size", 30)
	content.add_child(heading)
	content.add_child(_label(description, 13, MUTED))

func _card(title: String, value: String, note: String) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(190, 112)
	panel.add_theme_stylebox_override("panel", _style(PANEL, LINE, 8))
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 7)
	panel.add_child(stack)
	stack.add_child(_label(title, 10, MUTED))
	stack.add_child(_label(value, 23, TEXT))
	stack.add_child(_label(note, 10, ACCENT))
	return panel

func show_menu() -> void:
	_clear_content()
	_heading("STRATEGIC COMMAND  /  01", "Your nation. Your campaign.", "Build your forces, secure territory and lead your nation to victory.")
	var stats := GridContainer.new()
	stats.columns = 3
	stats.add_theme_constant_override("h_separation", 14)
	stats.add_theme_constant_override("v_separation", 10)
	content.add_child(stats)
	stats.add_child(_card("SELECTED NATION", GameState.state_summary(), "COMMANDER PROFILE"))
	stats.add_child(_card("BATTLES WON", str(GameState.wins), "CAMPAIGN RECORD"))
	stats.add_child(_card("BATTLES LOST", str(GameState.losses), "AFTER ACTION REPORT"))
	stats.add_child(_card("NETWORK", "OFFLINE", "LOCAL PROTOTYPE"))
	stats.add_child(_card("TERRITORIES", str(GameState.controlled_territory_count()), "UNDER YOUR CONTROL"))
	stats.add_child(_card("RESOURCES", str(GameState.resources), "CAMPAIGN SUPPLY"))
	stats.add_child(_card("COMMANDER RANK", GameState.commander_rank(), "LEVEL %d  ·  %d / %d XP" % [GameState.commander_level, GameState.commander_xp, GameState.xp_for_next_level()]))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(spacer)
	var banner := PanelContainer.new()
	banner.add_theme_stylebox_override("panel", _style(Color("#152535"), ACCENT, 10))
	banner.custom_minimum_size.y = 150
	content.add_child(banner)
	var banner_stack := VBoxContainer.new()
	banner_stack.add_theme_constant_override("separation", 9)
	banner.add_child(banner_stack)
	banner_stack.add_child(_label("OPERATION IRON FRONT", 11, ACCENT))
	banner_stack.add_child(_label("The world is waiting for a commander.", 22, TEXT))
	banner_stack.add_child(_label("Choose a nation to deploy your first campaign.", 12, MUTED))
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	content.add_child(actions)
	actions.add_child(_button("CHOOSE YOUR NATION  →", show_nations, true))
	actions.add_child(_button("ENTER BATTLE ARENA", show_battle))

func show_nations() -> void:
	_clear_content()
	_heading("NATION SELECTION  /  02", "Choose your nation", "Select a flag. Your first campaign begins with this decision.")
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	content.add_child(grid)
	for nation in GameState.NATIONS:
		var panel := PanelContainer.new()
		panel.custom_minimum_size = Vector2(220, 112)
		panel.add_theme_stylebox_override("panel", _style(PANEL, ACCENT if GameState.selected_nation.get("id", "") == nation.id else LINE, 8))
		grid.add_child(panel)
		var stack := VBoxContainer.new()
		stack.add_theme_constant_override("separation", 7)
		panel.add_child(stack)
		stack.add_child(_label("%s   %s" % [nation.flag, nation.name], 15, TEXT))
		stack.add_child(_label(nation.description, 11, MUTED))
		var choose := _button("SELECT NATION", func(): _choose_nation(nation), false)
		choose.custom_minimum_size.x = 0
		stack.add_child(choose)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(spacer)
	content.add_child(_button("CONTINUE TO WORLD MAP  →", show_map, true))

func _choose_nation(nation: Dictionary) -> void:
	GameState.select_nation(nation)
	show_nations()

func show_map() -> void:
	_clear_content()
	_heading("THEATER OF OPERATIONS  /  03", "World command map", "A strategic overview of the campaign. Select a region in Territory Operations to launch an attack.")
	var map_panel := PanelContainer.new()
	map_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_panel.add_theme_stylebox_override("panel", _style(Color("#101e29"), LINE, 10))
	content.add_child(map_panel)
	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 16)
	map_panel.add_child(stack)
	stack.add_child(_label("◎     GLOBAL THEATER     ◎", 12, ACCENT))
	var world := preload("res://scripts/world_map.gd").new()
	world.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	world.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stack.add_child(world)
	stack.add_child(_label("SCHEMATIC THEATER MAP  /  OPEN TERRITORY OPERATIONS TO CONQUER REGIONS", 11, MUTED))
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	content.add_child(actions)
	actions.add_child(_button("TERRITORY CAMPAIGN  →", show_campaign, true))
	actions.add_child(_button("DEPLOY TO BATTLE", show_battle))
	actions.add_child(_button("CHANGE NATION", show_nations))

func show_campaign() -> void:
	_clear_content()
	_heading("CAMPAIGN COMMAND  /  04", "Territory operations", "Capture unclaimed regions to expand your nation's influence and earn supply resources.")
	var summary := HBoxContainer.new()
	summary.add_theme_constant_override("separation", 14)
	content.add_child(summary)
	summary.add_child(_card("CONTROLLED", str(GameState.controlled_territory_count()), "TERRITORIES"))
	summary.add_child(_card("SUPPLY RESOURCES", str(GameState.resources), "AVAILABLE BALANCE"))
	summary.add_child(_card("CAMPAIGN TURN", str(GameState.campaign_turn), "STRATEGIC CYCLE"))
	content.add_child(_label("CAMPAIGN MISSIONS  /  COMPLETE OBJECTIVES TO EARN BONUS SUPPLIES", 11, ACCENT))
	var mission_grid := GridContainer.new()
	mission_grid.columns = 3
	mission_grid.add_theme_constant_override("h_separation", 10)
	mission_grid.add_theme_constant_override("v_separation", 10)
	content.add_child(mission_grid)
	for mission in GameState.CAMPAIGN_MISSIONS:
		var mission_panel := PanelContainer.new()
		mission_panel.custom_minimum_size = Vector2(190, 120)
		var complete := GameState.mission_is_complete(mission)
		var claimed := GameState.mission_is_claimed(str(mission.id))
		mission_panel.add_theme_stylebox_override("panel", _style(PANEL, GREEN if claimed else (ACCENT if complete else LINE), 8))
		mission_grid.add_child(mission_panel)
		var mission_stack := VBoxContainer.new()
		mission_stack.add_theme_constant_override("separation", 5)
		mission_panel.add_child(mission_stack)
		mission_stack.add_child(_label(str(mission.title), 11, TEXT))
		mission_stack.add_child(_label(str(mission.description), 10, MUTED))
		mission_stack.add_child(_label("REWARD  ·  %d SUPPLIES" % int(mission.reward), 10, ACCENT))
		var button_text := "REWARD CLAIMED" if claimed else ("CLAIM REWARD" if complete else "%d / %d CONTROLLED" % [GameState.controlled_territory_count(), int(mission.target)])
		var mission_button := _button(button_text, func(): _claim_campaign_mission(str(mission.id)), complete)
		mission_button.disabled = claimed or not complete
		mission_button.custom_minimum_size.x = 0
		mission_stack.add_child(mission_button)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	content.add_child(grid)
	for territory in GameState.territories:
		var panel := PanelContainer.new()
		panel.custom_minimum_size = Vector2(250, 104)
		var owned := GameState.is_player_territory(territory)
		panel.add_theme_stylebox_override("panel", _style(PANEL, GREEN if owned else (RED if territory.owner != "" else LINE), 8))
		grid.add_child(panel)
		var stack := VBoxContainer.new()
		stack.add_theme_constant_override("separation", 5)
		panel.add_child(stack)
		stack.add_child(_label(str(territory.name), 14, TEXT))
		stack.add_child(_label(str(territory.region), 10, MUTED))
		var status_color := GREEN if owned else (RED if territory.owner != "" else ACCENT)
		stack.add_child(_label("%s  ·  %s" % [GameState.territory_status(territory), GameState.territory_owner_name(territory)], 10, status_color))
		stack.add_child(_label("+%d SUPPLY / TURN" % int(territory.income), 10, MUTED))
		var action := _button("CONTROLLED" if owned else "ATTACK / CAPTURE", func(): _launch_territory_battle(str(territory.id)))
		action.disabled = owned
		action.custom_minimum_size.x = 0
		stack.add_child(action)
	content.add_child(_button("ADVANCE CAMPAIGN TURN  →", _advance_campaign_turn, true))
	content.add_child(_label("RIVAL CONTROL: %d REGIONS  ·  Your regions earn supplies each turn; rivals expand every second turn and raid every third turn." % GameState.rival_territory_count(), 11, MUTED))
	content.add_child(_button("RETURN TO WORLD MAP", show_map))

func _claim_campaign_mission(mission_id: String) -> void:
	GameState.claim_mission(mission_id)
	show_campaign()

func _advance_campaign_turn() -> void:
	GameState.advance_campaign_turn()
	show_campaign()

func show_armory() -> void:
	_clear_content()
	_heading("FORCE MODERNIZATION  /  05", "Armory & upgrades", "Spend campaign supplies on permanent improvements. Each upgrade applies to every future battle.")
	content.add_child(_card("AVAILABLE SUPPLIES", str(GameState.resources), "CAMPAIGN BALANCE"))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	content.add_child(grid)
	var weapon_panel := PanelContainer.new()
	weapon_panel.custom_minimum_size = Vector2(270, 170)
	weapon_panel.add_theme_stylebox_override("panel", _style(PANEL, ACCENT, 8))
	grid.add_child(weapon_panel)
	var weapon_stack := VBoxContainer.new()
	weapon_stack.add_theme_constant_override("separation", 9)
	weapon_panel.add_child(weapon_stack)
	weapon_stack.add_child(_label("WEAPON SYSTEMS", 15, TEXT))
	weapon_stack.add_child(_label("LEVEL %d / 3" % GameState.weapon_upgrade, 12, ACCENT))
	weapon_stack.add_child(_label("+3 damage per level to all weapons", 11, MUTED))
	var weapon_cost := GameState.upgrade_cost("weapon")
	var weapon_button := _button("MAX LEVEL" if GameState.weapon_upgrade >= 3 else "UPGRADE  ·  %d SUPPLIES" % weapon_cost, _buy_weapon_upgrade, true)
	weapon_button.disabled = GameState.weapon_upgrade >= 3 or GameState.resources < weapon_cost
	weapon_stack.add_child(weapon_button)
	var armour_panel := PanelContainer.new()
	armour_panel.custom_minimum_size = Vector2(270, 170)
	armour_panel.add_theme_stylebox_override("panel", _style(PANEL, GREEN, 8))
	grid.add_child(armour_panel)
	var armour_stack := VBoxContainer.new()
	armour_stack.add_theme_constant_override("separation", 9)
	armour_panel.add_child(armour_stack)
	armour_stack.add_child(_label("FIELD ARMOUR", 15, TEXT))
	armour_stack.add_child(_label("LEVEL %d / 3" % GameState.armour_upgrade, 12, GREEN))
	armour_stack.add_child(_label("Reduce incoming damage by 2 per level", 11, MUTED))
	var armour_cost := GameState.upgrade_cost("armour")
	var armour_button := _button("MAX LEVEL" if GameState.armour_upgrade >= 3 else "UPGRADE  ·  %d SUPPLIES" % armour_cost, _buy_armour_upgrade, true)
	armour_button.disabled = GameState.armour_upgrade >= 3 or GameState.resources < armour_cost
	armour_stack.add_child(armour_button)
	content.add_child(_label("NATION DOCTRINE  /  " + str(GameState.selected_nation.get("ability", "Select a nation to unlock its doctrine.")), 12, ACCENT))
	content.add_child(_button("BACK TO CAMPAIGN", show_campaign))

func _buy_weapon_upgrade() -> void:
	GameState.buy_upgrade("weapon")
	show_armory()

func _buy_armour_upgrade() -> void:
	GameState.buy_upgrade("armour")
	show_armory()

func _launch_territory_battle(territory_id: String) -> void:
	GameState.start_battle(territory_id)
	show_battle()

func show_battle() -> void:
	_clear_content()
	if GameState.selected_nation.is_empty():
		_heading("BATTLE ARENA  /  DEPLOYMENT REQUIRED", "Choose a nation first", "Your commander profile must be assigned before deployment.")
		content.add_child(_button("SELECT NATION  →", show_nations, true))
		return
	_heading("LIVE ENGAGEMENT  /  OPERATION IRON FRONT", "Battle arena", "Turn-based combat prototype · Local AI opponent")
	if GameState.selected_target_id != "":
		for territory in GameState.territories:
			if territory.id == GameState.selected_target_id:
				content.add_child(_label("OBJECTIVE  /  %s" % territory.name, 12, ACCENT))
				break
	var combatants := HBoxContainer.new()
	combatants.add_theme_constant_override("separation", 14)
	content.add_child(combatants)
	combatants.add_child(_combatant_card("%s  %s" % [GameState.selected_nation.flag, GameState.selected_nation.name], GameState.player_hp, true))
	combatants.add_child(_combatant_card("🔴  OPPOSING FORCES", GameState.enemy_hp, false))
	content.add_child(_label("TURN %02d     •     %s" % [GameState.turn_number, "ENGAGEMENT COMPLETE" if GameState.battle_over else "YOUR ACTION"], 11, ACCENT))
	var message := PanelContainer.new()
	message.add_theme_stylebox_override("panel", _style(PANEL, LINE, 6))
	content.add_child(message)
	message.add_child(_label(GameState.last_message, 12, TEXT))
	if GameState.battle_over:
		var result := _label("VICTORY — MISSION ACCOMPLISHED" if GameState.enemy_hp <= 0 else "DEFEAT — REGROUP YOUR FORCES", 18, GREEN if GameState.enemy_hp <= 0 else RED)
		content.add_child(result)
		content.add_child(_button("DEPLOY AGAIN", _restart_battle, true))
	else:
		content.add_child(_label("SELECT WEAPON", 11, MUTED))
		var weapons := HBoxContainer.new()
		weapons.add_theme_constant_override("separation", 12)
		content.add_child(weapons)
		for weapon in GameState.WEAPONS:
			var remaining := int(GameState.ammo[weapon.id])
			var action := func(): _fire(weapon.id)
			var btn := _button("%s  ·  %d AMMO" % [weapon.name, remaining], action)
			btn.disabled = remaining <= 0
			weapons.add_child(btn)
		content.add_child(_button("HOLD POSITION  /  DEFEND", _defend))

func _combatant_card(name: String, hp: int, friendly: bool) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size.y = 110
	panel.add_theme_stylebox_override("panel", _style(PANEL, GREEN if friendly else RED, 8))
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 8)
	panel.add_child(stack)
	stack.add_child(_label(name, 12, TEXT))
	stack.add_child(_label("UNIT INTEGRITY", 10, MUTED))
	var bar := ProgressBar.new()
	bar.max_value = GameState.max_player_hp() if friendly else GameState.enemy_max_hp
	bar.value = hp
	bar.show_percentage = false
	bar.custom_minimum_size.y = 14
	stack.add_child(bar)
	stack.add_child(_label("%d / %d HP" % [hp, GameState.max_player_hp() if friendly else GameState.enemy_max_hp], 15, GREEN if friendly else RED))
	return panel

func _fire(weapon_id: String) -> void:
	GameState.use_weapon(weapon_id)
	show_battle()

func _defend() -> void:
	GameState.defend()
	show_battle()

func _restart_battle() -> void:
	GameState.start_battle(GameState.selected_target_id)
	show_battle()
