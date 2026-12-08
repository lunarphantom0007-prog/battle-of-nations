extends Control

const BG := Color("#07111d")
const PANEL := Color("#101f2e")
const PANEL2 := Color("#172b3d")
const LINE := Color("#294154")
const TEXT := Color("#f1f5f8")
const MUTED := Color("#91a6b7")
const GOLD := Color("#edbd59")
const GREEN := Color("#63c89a")
const RED := Color("#e56f78")
const SERVER := "wss://geo-battle-multiplayer.lunarphantom101.workers.dev/room/"

var page := "war"
var content: VBoxContainer
var footer: HBoxContainer
var status_label: Label
var room_input: LineEdit
var name_input: LineEdit
var socket := WebSocketPeer.new()
var connected := false
var joining := false
var room_code := ""
var player_id := ""
var player_name := "Commander"
var selected_target := ""
var battle_state: Dictionary = {}
var event_log: Array[String] = []
var selected_nation: Dictionary = {}
var nation_grid: GridContainer
var worker_url := SERVER
var ai_battle_active := false
var sound_enabled := true
var music_player: AudioStreamPlayer

func _ready() -> void:
	selected_nation = GameState.selected_nation
	if selected_nation.is_empty() and GameState.NATIONS.size() > 2:
		selected_nation = GameState.NATIONS[2]
		GameState.select_nation(selected_nation)
	_build_shell()
	show_war()

func _process(_delta: float) -> void:
	if socket.get_ready_state() == WebSocketPeer.STATE_CONNECTING:
		socket.poll()
	elif socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		socket.poll()
		if not joining:
			joining = true
			_send({"type":"join","playerId":player_id,"name":player_name,"nation":str(selected_nation.get("id","india"))})
		while socket.get_available_packet_count() > 0:
			var packet := socket.get_packet().get_string_from_utf8()
			var parsed = JSON.parse_string(packet)
			if parsed is Dictionary:
				_handle_server_message(parsed)
	elif connected:
		connected = false
		joining = false
		if status_label:
			status_label.text = "DISCONNECTED · RECONNECT OR JOIN AGAIN"

func _build_shell() -> void:
	var background := ColorRect.new()
	background.color = BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 0)
	add_child(root)
	var top := HBoxContainer.new()
	top.custom_minimum_size.y = 58
	top.add_theme_constant_override("margin_left", 16)
	top.add_theme_constant_override("margin_right", 16)
	top.add_theme_constant_override("margin_top", 8)
	top.add_theme_constant_override("margin_bottom", 8)
	root.add_child(top)
	var logo := Label.new()
	logo.text = "⚔  GEO BATTLE"
	logo.add_theme_font_size_override("font_size", 19)
	logo.add_theme_color_override("font_color", GOLD)
	logo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(logo)
	status_label = Label.new()
	status_label.text = "● WORLD WAR"
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.add_theme_color_override("font_color", GREEN)
	top.add_child(status_label)
	var sound_button := Button.new()
	sound_button.text = "🔊"
	sound_button.custom_minimum_size = Vector2(42, 38)
	sound_button.pressed.connect(func():
		sound_enabled = not sound_enabled
		sound_button.text = "🔊" if sound_enabled else "🔇"
		if sound_enabled and ai_battle_active and not GameState.battle_over:
			_start_battle_music()
		elif not sound_enabled:
			_stop_battle_music()
	)
	top.add_child(sound_button)
	var divider := ColorRect.new()
	divider.color = LINE
	divider.custom_minimum_size.y = 1
	root.add_child(divider)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	content.add_theme_constant_override("margin_left", 14)
	content.add_theme_constant_override("margin_right", 14)
	content.add_theme_constant_override("margin_top", 16)
	content.add_theme_constant_override("margin_bottom", 20)
	scroll.add_child(content)
	var rule := ColorRect.new()
	rule.color = LINE
	rule.custom_minimum_size.y = 1
	root.add_child(rule)
	footer = HBoxContainer.new()
	footer.custom_minimum_size.y = 58
	footer.add_theme_constant_override("separation", 4)
	footer.add_theme_constant_override("margin_left", 5)
	footer.add_theme_constant_override("margin_right", 5)
	footer.add_theme_constant_override("margin_top", 5)
	footer.add_theme_constant_override("margin_bottom", 5)
	root.add_child(footer)
	_add_nav("⚔\nHOME", "war")
	_add_nav("🌐\nNATION", "nation")
	_add_nav("▣\nARSENAL", "arsenal")
	_add_nav("★\nPROFILE", "profile")

func _add_nav(label_text: String, destination: String) -> void:
	var button := Button.new()
	button.text = label_text
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 48
	button.add_theme_font_size_override("font_size", 10)
	button.add_theme_color_override("font_color", GOLD if page == destination else MUTED)
	button.add_theme_stylebox_override("normal", _style(PANEL, LINE, 7))
	button.add_theme_stylebox_override("hover", _style(PANEL2, GOLD, 7))
	button.pressed.connect(func(): _navigate(destination))
	footer.add_child(button)

func _navigate(destination: String) -> void:
	if destination != "ai":
		_stop_battle_music()
	page = destination
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_build_shell()
	match page:
		"war": show_war()
		"multiplayer": show_multiplayer()
		"ai": show_ai_battle()
		"nation": show_nation()
		"arsenal": show_arsenal()
		"profile": show_profile()

func _clear() -> void:
	for child in content.get_children():
		child.queue_free()

func _label(value: String, size := 14, color := TEXT) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _style(fill: Color, border: Color, radius := 9) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(1)
	box.set_corner_radius_all(radius)
	box.content_margin_left = 12
	box.content_margin_right = 12
	box.content_margin_top = 10
	box.content_margin_bottom = 10
	return box

func _panel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(PANEL, LINE))
	return panel

func _button(label_text: String, action: Callable, primary := false) -> Button:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size.y = 46
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 12)
	button.add_theme_color_override("font_color", BG if primary else TEXT)
	button.add_theme_stylebox_override("normal", _style(GOLD if primary else PANEL2, GOLD if primary else LINE, 8))
	button.add_theme_stylebox_override("hover", _style(Color("#ffcf72") if primary else Color("#203b50"), GOLD, 8))
	button.pressed.connect(action)
	return button

func _heading(kicker: String, title: String, note: String) -> void:
	content.add_child(_label(kicker, 10, GOLD))
	content.add_child(_label(title, 26, TEXT))
	content.add_child(_label(note, 12, MUTED))

func _card(title: String, value: String, note: String) -> PanelContainer:
	var panel := _panel()
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 5)
	panel.add_child(stack)
	stack.add_child(_label(title, 9, MUTED))
	stack.add_child(_label(value, 20, TEXT))
	stack.add_child(_label(note, 10, GOLD))
	return panel

func _combatant_card(title: String, flag_text: String, avatar_text: String, hp: int, max_hp: int, is_player: bool) -> PanelContainer:
	var panel := _panel()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _style(PANEL2 if is_player else PANEL, GOLD if is_player else LINE, 10))
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 6)
	panel.add_child(stack)
	stack.add_child(_label(title, 9, GOLD if is_player else MUTED))
	stack.add_child(_label(avatar_text, 32, TEXT))
	stack.add_child(_label(flag_text, 24, TEXT))
	var health := ProgressBar.new()
	health.max_value = max(1, max_hp)
	health.value = hp
	health.show_percentage = false
	health.custom_minimum_size.y = 13
	stack.add_child(health)
	stack.add_child(_label("HP  %d / %d" % [hp, max_hp], 10, GREEN if hp > max_hp * 0.35 else RED))
	return panel

func _build_battlefield_visual() -> Control:
	var field := Control.new()
	field.custom_minimum_size = Vector2(0, 250)
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ground := ColorRect.new()
	ground.color = Color("#182c2c")
	ground.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	field.add_child(ground)
	var horizon := ColorRect.new()
	horizon.color = Color("#263b36")
	horizon.position = Vector2(0, 142)
	horizon.size = Vector2(720, 108)
	field.add_child(horizon)
	for i in range(7):
		var trench := ColorRect.new()
		trench.color = Color("#31463b")
		trench.position = Vector2(float(i) * 112.0, 175 + float(i % 2) * 17.0)
		trench.size = Vector2(64, 5)
		field.add_child(trench)
	var left_flag := Label.new()
	left_flag.text = str(selected_nation.get("flag", "🌐")) + " YOUR FORCES"
	left_flag.position = Vector2(14, 8)
	left_flag.add_theme_font_size_override("font_size", 12)
	left_flag.add_theme_color_override("font_color", GOLD)
	field.add_child(left_flag)
	var right_flag := Label.new()
	right_flag.text = "ENEMY FORCES 🏴"
	right_flag.position = Vector2(520, 8)
	right_flag.add_theme_font_size_override("font_size", 12)
	right_flag.add_theme_color_override("font_color", RED)
	field.add_child(right_flag)
	var commander := Label.new()
	commander.text = _avatar_emoji()
	commander.position = Vector2(18, 54)
	commander.add_theme_font_size_override("font_size", 38)
	field.add_child(commander)
	var enemy_commander := Label.new()
	enemy_commander.text = "🤖"
	enemy_commander.position = Vector2(648, 54)
	enemy_commander.add_theme_font_size_override("font_size", 38)
	field.add_child(enemy_commander)
	var friendly_alive := clampi(int(ceil(float(GameState.player_hp) / float(maxi(1, GameState.max_player_hp())) * 4.0)), 0, 4)
	var hostile_alive := clampi(int(ceil(float(GameState.enemy_hp) / float(maxi(1, GameState.enemy_max_hp)) * 4.0)), 0, 4)
	for i in range(4):
		if i < friendly_alive:
			var friendly := Label.new()
		if i < friendly_alive:
			var friendly := Label.new()
			friendly.text = "🪖" if i != 3 else "🧑‍✈️"
			friendly.position = Vector2(78.0 + float(i) * 54.0, 112.0 + float(i % 2) * 30.0)
			friendly.add_theme_font_size_override("font_size", 31)
			field.add_child(friendly)
			var friend_gun := Label.new()
			friend_gun.text = "🔫"
			friend_gun.position = friendly.position + Vector2(8, 28)
			friend_gun.add_theme_font_size_override("font_size", 17)
			field.add_child(friend_gun)
			var move := create_tween().set_loops()
			move.tween_property(friendly, "position:x", friendly.position.x + 13.0, 0.7).set_trans(Tween.TRANS_SINE)
			move.tween_property(friendly, "position:x", friendly.position.x, 0.7).set_trans(Tween.TRANS_SINE)
		if i < hostile_alive:
			var hostile := Label.new()
			hostile.text = "🪖" if i != 3 else "💂"
			hostile.position = Vector2(425.0 + float(i) * 54.0, 112.0 + float((i + 1) % 2) * 30.0)
			hostile.add_theme_font_size_override("font_size", 31)
			field.add_child(hostile)
			var hostile_gun := Label.new()
			hostile_gun.text = "🔫"
			hostile_gun.position = hostile.position + Vector2(8, 28)
			hostile_gun.add_theme_font_size_override("font_size", 17)
			field.add_child(hostile_gun)
			var enemy_move := create_tween().set_loops()
			enemy_move.tween_property(hostile, "position:x", hostile.position.x - 13.0, 0.7).set_trans(Tween.TRANS_SINE)
			enemy_move.tween_property(hostile, "position:x", hostile.position.x, 0.7).set_trans(Tween.TRANS_SINE)
	var tracer := Label.new()
	tracer.text = "✦"
	tracer.position = Vector2(205, 145)
	tracer.add_theme_font_size_override("font_size", 23)
	tracer.add_theme_color_override("font_color", GOLD)
	field.add_child(tracer)
	var tracer_motion := create_tween().set_loops()
	tracer_motion.tween_property(tracer, "position", Vector2(470, 145), 0.42)
	tracer_motion.tween_property(tracer, "position", Vector2(205, 145), 0.42)
	var impact_flash := Label.new()
	impact_flash.text = "✹"
	impact_flash.position = Vector2(445, 112)
	impact_flash.add_theme_font_size_override("font_size", 28)
	impact_flash.add_theme_color_override("font_color", RED)
	field.add_child(impact_flash)
	var flash_tween := create_tween().set_loops()
	flash_tween.tween_property(impact_flash, "modulate:a", 0.1, 0.18)
	flash_tween.tween_property(impact_flash, "modulate:a", 1.0, 0.18)
	var center := Label.new()
	center.text = "⚔  ACTIVE FRONTLINE  ⚔"
	center.position = Vector2(250, 220)
	center.add_theme_font_size_override("font_size", 11)
	center.add_theme_color_override("font_color", GOLD)
	field.add_child(center)
	return field

func show_war() -> void:
	_clear()
	_heading("GEO BATTLE  ·  WORLD WAR", "Choose your battle", "Select a mode. Territory conquest is not part of this game.")
	var hero := _panel()
	hero.add_theme_stylebox_override("panel", _style(Color("#142b3c"), GOLD, 12))
	var hero_stack := VBoxContainer.new()
	hero_stack.add_theme_constant_override("separation", 8)
	hero.add_child(hero_stack)
	hero_stack.add_child(_label("⚔  BATTLE OF NATIONS", 11, GOLD))
	hero_stack.add_child(_label("One country. One battlefield.", 21, TEXT))
	hero_stack.add_child(_label("Choose your nation and fight against AI or real players.", 11, MUTED))
	content.add_child(hero)
	var chosen := selected_nation if not selected_nation.is_empty() else GameState.NATIONS[2]
	content.add_child(_label("YOUR COUNTRY", 10, GOLD))
	content.add_child(_button("%s  %s  ·  CHANGE COUNTRY" % [str(chosen.get("flag","🌐")), str(chosen.get("name","SELECT NATION"))], func(): _navigate("nation")))
	var ai := _panel()
	var ai_stack := VBoxContainer.new()
	ai_stack.add_theme_constant_override("separation", 7)
	ai.add_child(ai_stack)
	ai_stack.add_child(_label("SINGLE PLAYER", 10, GOLD))
	ai_stack.add_child(_label("AI BATTLE", 20, TEXT))
	ai_stack.add_child(_label("Fight computer-controlled nations offline.", 11, MUTED))
	ai_stack.add_child(_button("PLAY AGAINST AI  →", func(): _navigate("ai"), true))
	content.add_child(ai)
	var multi := _panel()
	var multi_stack := VBoxContainer.new()
	multi_stack.add_theme_constant_override("separation", 7)
	multi.add_child(multi_stack)
	multi_stack.add_child(_label("ONLINE", 10, GOLD))
	multi_stack.add_child(_label("MULTIPLAYER", 20, TEXT))
	multi_stack.add_child(_label("Create a private room or join friends with a room code.", 11, MUTED))
	multi_stack.add_child(_button("PLAY MULTIPLAYER  →", func(): _navigate("multiplayer")))
	content.add_child(multi)

func show_ai_battle() -> void:
	_clear()
	if GameState.battle_over:
		_stop_battle_music()
	if not ai_battle_active:
		_heading("SINGLE PLAYER  ·  VS COMPUTER", "AI battle", "Your country faces an AI-controlled opponent.")
		var chosen := selected_nation if not selected_nation.is_empty() else GameState.NATIONS[2]
		content.add_child(_card("YOUR COUNTRY", "%s %s" % [str(chosen.get("flag","🌐")), str(chosen.get("name","INDIA"))], "COMMANDER"))
		content.add_child(_card("OPPONENT", "🤖 RIVAL COMMAND", "COMPUTER CONTROLLED"))
		content.add_child(_button("START AI BATTLE", _start_ai_battle, true))
		content.add_child(_button("BACK TO MODES", func(): _navigate("war")))
		return
	_heading("SINGLE PLAYER  ·  VS COMPUTER", "Battle in progress", "Turn %d  ·  Choose your action" % GameState.turn_number)
	var battlefield := HBoxContainer.new()
	battlefield.add_theme_constant_override("separation", 8)
	var chosen_flag := str(selected_nation.get("flag", "🌐"))
	battlefield.add_child(_combatant_card("YOUR COMMAND", chosen_flag, _avatar_emoji(), GameState.player_hp, GameState.max_player_hp(), true))
	battlefield.add_child(_combatant_card("AI RIVAL", "🏴", "🤖", GameState.enemy_hp, GameState.enemy_max_hp, false))
	content.add_child(battlefield)
	content.add_child(_build_battlefield_visual())
	content.add_child(_label(GameState.last_message, 11, MUTED))
	if not GameState.battle_over:
		content.add_child(_label("CHOOSE YOUR ATTACK", 10, GOLD))
		for weapon in GameState.WEAPONS:
			var wid := str(weapon.id)
			content.add_child(_button("%s  ·  %d DMG  ·  AMMO %d" % [str(weapon.name), int(weapon.damage), int(GameState.ammo.get(wid, 0))], _make_ai_attack(wid)))
		content.add_child(_label("SPECIAL ORDNANCE", 10, GOLD))
		content.add_child(_button("💣 GRENADE  ·  %d LEFT" % GameState.grenade_ammo, _make_special_attack("grenade")))
		content.add_child(_button("☠️ POISON GAS  ·  %d LEFT" % GameState.poison_ammo, _make_special_attack("poison")))
		content.add_child(_button("✈️ AIRSTRIKE  ·  %d LEFT" % GameState.airstrike_ammo, _make_special_attack("airstrike")))
		content.add_child(_button("☢️ NUCLEAR STRIKE  ·  %d LEFT" % GameState.nuke_ammo, _make_special_attack("nuke")))
		content.add_child(_button("🛡️ DEFEND", _defend_ai))
	else:
		content.add_child(_label("VICTORY" if GameState.enemy_hp <= 0 else "DEFEAT", 20, GOLD))
		content.add_child(_button("PLAY AGAIN", _start_ai_battle, true))
		content.add_child(_button("BACK TO MODES", _exit_ai_battle))

func _start_ai_battle() -> void:
	GameState.start_battle()
	ai_battle_active = true
	_start_battle_music()
	show_ai_battle()

func _make_ai_attack(weapon_id: String) -> Callable:
	return func():
		_play_sfx(weapon_id)
		GameState.use_weapon(weapon_id)
		show_ai_battle()

func _make_special_attack(action: String) -> Callable:
	return func():
		_run_special_attack(action)

func _run_special_attack(action: String) -> void:
	_play_sfx(action)
	await _play_combat_animation(action)
	match action:
		"grenade": GameState.use_grenade()
		"poison": GameState.use_poison()
		"airstrike": GameState.use_airstrike()
		"nuke": GameState.use_nuke()
	show_ai_battle()

func _play_combat_animation(kind: String) -> void:
	var projectile := Label.new()
	match kind:
		"grenade": projectile.text = "💣"
		"poison": projectile.text = "☠️"
		"airstrike": projectile.text = "✈️"
		"nuke": projectile.text = "🚀"
	projectile.add_theme_font_size_override("font_size", 54)
	projectile.pivot_offset = Vector2(27, 27)
	projectile.position = Vector2(50, 570)
	add_child(projectile)
	var destination := Vector2(560, 310)
	if kind == "airstrike":
		projectile.position = Vector2(-80, 270)
		destination = Vector2(820, 270)
	elif kind == "poison":
		destination = Vector2(560, 360)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(projectile, "position", destination, 0.85)
	tween.tween_property(projectile, "scale", Vector2(1.45, 1.45), 0.85)
	tween.tween_property(projectile, "modulate:a", 0.0, 0.85)
	await tween.finished
	projectile.queue_free()
	if kind == "nuke" or kind == "airstrike" or kind == "grenade":
		var blast := Label.new()
		blast.text = "☢️" if kind == "nuke" else "💥"
		blast.add_theme_font_size_override("font_size", 66 if kind == "nuke" else 48)
		blast.pivot_offset = Vector2(32, 32)
		blast.position = Vector2(545, 280)
		add_child(blast)
		var impact := create_tween()
		impact.set_parallel(true)
		impact.tween_property(blast, "scale", Vector2(2.1, 2.1), 0.45)
		impact.tween_property(blast, "modulate:a", 0.0, 0.45)
		await impact.finished
		blast.queue_free()

func _avatar_emoji() -> String:
	return GameState.COMMANDER_AVATARS[posmod(GameState.commander_avatar_index, GameState.COMMANDER_AVATARS.size())]

func _cycle_avatar() -> void:
	GameState.commander_avatar_index = (GameState.commander_avatar_index + 1) % GameState.COMMANDER_AVATARS.size()
	GameState._save_progress()
	show_profile()

func _make_battle_music() -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	var seconds := 4.0
	var count := int(stream.mix_rate * seconds)
	stream.loop_begin = 0
	stream.loop_end = count
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var roots := [55.0, 65.4, 73.4, 65.4]
	for i in range(count):
		var t := float(i) / float(stream.mix_rate)
		var root := roots[int(t) % roots.size()]
		var pulse := 0.72 + 0.28 * sin(TAU * 1.5 * t)
		var bass := sin(TAU * root * t) * 0.55
		var fifth := sin(TAU * root * 1.5 * t) * 0.22
		var high := sin(TAU * root * 2.0 * t) * 0.10
		var sample := int((bass + fifth + high) * pulse * 2600.0)
		bytes.encode_s16(i * 2, sample)
	stream.data = bytes
	return stream

func _start_battle_music() -> void:
	if not sound_enabled or (music_player != null and music_player.playing):
		return
	music_player = AudioStreamPlayer.new()
	music_player.stream = _make_battle_music()
	music_player.volume_db = -13.0
	add_child(music_player)
	music_player.play()

func _stop_battle_music() -> void:
	if music_player != null:
		music_player.stop()
		music_player.queue_free()
		music_player = null

func _play_sfx(kind: String) -> void:
	if not sound_enabled:
		return
	var player := AudioStreamPlayer.new()
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	var duration := 0.34
	var count := int(stream.mix_rate * duration)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var base_frequency := 180.0
	match kind:
		"grenade": base_frequency = 92.0
		"poison": base_frequency = 310.0
		"airstrike": base_frequency = 72.0
		"nuke": base_frequency = 48.0
		"sniper": base_frequency = 720.0
		"artillery": base_frequency = 110.0
	for i in range(count):
		var t := float(i) / float(stream.mix_rate)
		var envelope := (1.0 - t / duration) * minf(1.0, t * 28.0)
		var sweep := base_frequency * (1.0 - 0.35 * t / duration)
		var tone := sin(TAU * sweep * t) * 0.34
		var sub_boom := sin(TAU * (base_frequency * 0.42) * t) * 0.42
		var crackle := randf_range(-1.0, 1.0) * (0.52 if kind in ["grenade", "airstrike", "nuke", "artillery"] else 0.12)
		var transient := sin(TAU * (base_frequency * 3.1) * t) * exp(-t * 24.0) * 0.32
		var sample := int(clampf((tone + sub_boom + crackle + transient) * envelope, -1.0, 1.0) * 17500.0)
		bytes.encode_s16(i * 2, sample)
	stream.data = bytes
	player.stream = stream
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

func _defend_ai() -> void:
	GameState.defend()
	show_ai_battle()

func _exit_ai_battle() -> void:
	ai_battle_active = false
	_stop_battle_music()
	_navigate("war")

func show_multiplayer() -> void:
	_clear()
	if not battle_state.is_empty() and battle_state.has("players"):
		_show_live_battle()
		return
	_heading("WORLD WAR  ·  ONLINE MULTIPLAYER", "Battle of Nations", "Choose your nation, join a world battle, and fight for the last commander standing.")
	var hero := _panel()
	hero.add_theme_stylebox_override("panel", _style(Color("#142b3c"), GOLD, 12))
	var hero_stack := VBoxContainer.new()
	hero.add_child(hero_stack)
	hero_stack.add_child(_label("GLOBAL BATTLEFIELD", 10, GOLD))
	hero_stack.add_child(_label("One nation. One commander. One battlefield.", 18, TEXT))
	hero_stack.add_child(_label("Up to 6 real players · turn-based attacks · weapons · shields · medkits", 11, MUTED))
	content.add_child(hero)
	content.add_child(_label("YOUR NATION", 10, GOLD))
	var chosen := selected_nation if not selected_nation.is_empty() else GameState.NATIONS[2]
	var nation_button := _button("%s  %s  ·  CHANGE NATION" % [str(chosen.get("flag","🌐")), str(chosen.get("name","SELECT NATION"))], func(): _navigate("nation"))
	content.add_child(nation_button)
	content.add_child(_label("MULTIPLAYER ROOM", 10, GOLD))
	var form := _panel()
	var form_stack := VBoxContainer.new()
	form_stack.add_theme_constant_override("separation", 8)
	form.add_child(form_stack)
	name_input = LineEdit.new()
	name_input.placeholder_text = "Commander name"
	name_input.text = player_name
	name_input.custom_minimum_size.y = 42
	form_stack.add_child(name_input)
	room_input = LineEdit.new()
	room_input.placeholder_text = "Room code (4–8 characters)"
	room_input.max_length = 8
	room_input.text = room_code
	room_input.custom_minimum_size.y = 42
	form_stack.add_child(room_input)
	var room_actions := HBoxContainer.new()
	room_actions.add_theme_constant_override("separation", 8)
	form_stack.add_child(room_actions)
	room_actions.add_child(_button("CREATE ROOM", _create_room, true))
	room_actions.add_child(_button("JOIN ROOM", _join_room))
	content.add_child(form)
	content.add_child(_label("SERVER STATUS", 10, GOLD))
	content.add_child(_label(status_label.text, 11, GREEN if connected else MUTED))
	if not event_log.is_empty():
		content.add_child(_label("BATTLE FEED", 10, GOLD))
		for item in event_log:
			content.add_child(_label("• " + item, 11, MUTED))
	content.add_child(_label("Room capacity: 6 players. Host starts when at least 2 players have joined.", 10, MUTED))

func _create_room() -> void:
	room_code = str(randi_range(1000, 9999))
	room_input.text = room_code
	_join_room()

func _join_room() -> void:
	if socket.get_ready_state() == WebSocketPeer.STATE_OPEN or socket.get_ready_state() == WebSocketPeer.STATE_CONNECTING:
		return
	room_code = room_input.text.strip_edges().to_upper()
	if room_code.length() < 4:
		status_label.text = "ENTER A ROOM CODE"
		return
	player_name = name_input.text.strip_edges()
	if player_name.is_empty():
		player_name = "Commander"
	player_id = str(Time.get_ticks_usec()) + str(randi_range(100, 999))
	joining = false
	connected = false
	battle_state.clear()
	var error := socket.connect_to_url(SERVER + room_code)
	if error != OK:
		status_label.text = "CONNECTION FAILED · TRY AGAIN"
		return
	status_label.text = "CONNECTING TO ROOM " + room_code

func _send(message: Dictionary) -> void:
	if socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		socket.send_text(JSON.stringify(message))

func _handle_server_message(message: Dictionary) -> void:
	match str(message.get("type", "")):
		"state":
			battle_state = message
			connected = true
			status_label.text = "● ROOM " + room_code + " · ONLINE"
			if page == "multiplayer":
				show_multiplayer()
		"system":
			event_log.push_front(str(message.get("message", "")))
			while event_log.size() > 8:
				event_log.pop_back()
			if page == "multiplayer" and not battle_state.get("started", false):
				show_multiplayer()
		"error":
			status_label.text = "⚠ " + str(message.get("message", "SERVER ERROR"))
			connected = false

func _show_live_battle() -> void:
	var players: Array = battle_state.get("players", [])
	var started := bool(battle_state.get("started", false))
	var finished := bool(battle_state.get("finished", false))
	var current_id := str(battle_state.get("currentPlayerId", ""))
	_heading("WORLD WAR  ·  ROOM " + room_code, "Battle arena", "ROUND %s  ·  %d / 6 COMMANDERS" % [str(battle_state.get("round", 1)), players.size()])
	var state_panel := _panel()
	var state_stack := VBoxContainer.new()
	state_panel.add_child(state_stack)
	state_stack.add_child(_label("BATTLE STATUS", 9, GOLD))
	state_stack.add_child(_label("MATCH COMPLETE" if finished else ("WAITING FOR HOST" if not started else ("YOUR TURN" if current_id == player_id else "COMMANDER TURN")), 18, GREEN if current_id == player_id else TEXT))
	content.add_child(state_panel)
	content.add_child(_label("COMMANDERS", 10, GOLD))
	for p in players:
		var card := _panel()
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		card.add_child(row)
		var nation := _nation_for_id(str(p.get("nation","")))
		var is_local_player := str(p.get("playerId","")) == player_id
		var avatar := _avatar_emoji() if is_local_player else "🎖️"
		var head := "%s  %s  %s  %s" % [str(nation.get("flag","🌐")), avatar, str(p.get("name","Commander")), "YOU" if is_local_player else ""]
		row.add_child(_label(head, 13, GOLD if str(p.get("playerId","")) == player_id else TEXT))
		var health := int(p.get("health", 0))
		var bar := ProgressBar.new()
		bar.max_value = int(p.get("max", 100))
		bar.value = health
		bar.show_percentage = false
		bar.custom_minimum_size.y = 10
		row.add_child(bar)
		row.add_child(_label("HP %d  ·  KILLS %d  ·  %s" % [health, int(p.get("kills",0)), "ELIMINATED" if not bool(p.get("alive",false)) else ("SHIELDED" if bool(p.get("shield",false)) else "ACTIVE")], 9, MUTED))
		if started and current_id == player_id and bool(p.get("alive",false)) == false:
			pass
		elif started and current_id == player_id and bool(p.get("alive",false)) and str(p.get("playerId","")) != player_id and bool(p.get("alive",false)):
			var target_id := str(p.get("playerId",""))
			row.add_child(_button("TARGET THIS NATION" if selected_target != target_id else "TARGET SELECTED", func(): _select_target(target_id)))
		content.add_child(card)
	if not started:
		if str(battle_state.get("hostId","")) == player_id:
			content.add_child(_button("START WORLD BATTLE", func(): _send({"type":"start"}), true))
		else:
			content.add_child(_label("Waiting for the room host to start the battle…", 11, MUTED))
	elif not finished and current_id == player_id:
		content.add_child(_label("SELECT WEAPON", 10, GOLD))
		var weapons := HBoxContainer.new()
		weapons.add_theme_constant_override("separation", 7)
		weapons.add_child(_button("RIFLE\n18 DMG", func(): _attack("rifle"), true))
		weapons.add_child(_button("SNIPER\n34 DMG", func(): _attack("sniper")))
		weapons.add_child(_button("ARTILLERY\n27 DMG", func(): _attack("artillery")))
		content.add_child(weapons)
		var support := HBoxContainer.new()
		support.add_theme_constant_override("separation", 7)
		support.add_child(_button("SHIELD", func(): _send({"type":"shield"})))
		support.add_child(_button("MEDKIT", func(): _send({"type":"medkit"})))
		content.add_child(support)
	elif finished:
		content.add_child(_button("BACK TO WORLD WAR", _return_to_war, true))
	else:
		content.add_child(_label("Waiting for the active commander…", 11, MUTED))
	if not event_log.is_empty():
		content.add_child(_label("BATTLE LOG", 10, GOLD))
		for entry in event_log:
			content.add_child(_label("• " + entry, 10, MUTED))
	content.add_child(_button("LEAVE ROOM", _leave_room))

func _select_target(target_id: String) -> void:
	selected_target = target_id
	show_multiplayer()

func _attack(weapon: String) -> void:
	if selected_target.is_empty():
		status_label.text = "SELECT AN ENEMY COMMANDER FIRST"
		return
	_send({"type":"attack","weapon":weapon,"targetId":selected_target})

func _leave_room() -> void:
	_send({"type":"leave"})
	socket.close()
	connected = false
	joining = false
	battle_state.clear()
	show_multiplayer()

func _nation_for_id(nation_id: String) -> Dictionary:
	for nation in GameState.NATIONS:
		if str(nation.id) == nation_id:
			return nation
	return {"id":nation_id,"name":nation_id.to_upper(),"flag":"🌐"}

func show_nation() -> void:
	_clear()
	_heading("NATION IDENTITY", "Choose your nation", "Search all 195 countries and select the flag you will represent.")
	var search := LineEdit.new()
	search.placeholder_text = "Search country…"
	search.custom_minimum_size.y = 44
	content.add_child(search)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 7)
	content.add_child(list)
	search.text_changed.connect(func(query: String): _render_nation_rows(list, query))
	_render_nation_rows(list, "")
	content.add_child(_button("BACK TO MODES", func(): _navigate("war"), true))

func _render_nation_rows(list: VBoxContainer, query: String) -> void:
	for child in list.get_children():
		child.queue_free()
	var needle := query.strip_edges().to_upper()
	for nation in GameState.NATIONS:
		if needle != "" and not str(nation.name).contains(needle):
			continue
		var panel := _panel()
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		panel.add_child(row)
		row.add_child(_label(str(nation.flag), 25, TEXT))
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		details.add_child(_label(str(nation.name), 11, TEXT))
		details.add_child(_label(str(nation.ability), 9, MUTED))
		row.add_child(details)
		var select := _button("SELECT", func(): _choose_nation(nation))
		select.custom_minimum_size.x = 78
		row.add_child(select)
		list.add_child(panel)
	if list.get_child_count() == 0:
		list.add_child(_label("No country found.", 11, MUTED))

func _choose_nation(nation: Dictionary) -> void:
	GameState.select_nation(nation)
	selected_nation = nation
	_navigate("war")

func show_arsenal() -> void:
	_clear()
	_heading("COUNTRY MILITARY", "Arsenal & upgrades", "Manage your weapons and improve your nation's military power.")
	content.add_child(_card("AVAILABLE COINS", str(GameState.coins), "WIN +80  ·  LOSS +15"))
	content.add_child(_card("SUPPLY RESOURCES", str(GameState.resources), "CAMPAIGN TERRITORY INCOME"))
	for weapon in GameState.WEAPONS:
		var panel := _panel()
		var stack := VBoxContainer.new()
		panel.add_child(stack)
		stack.add_child(_label(str(weapon.name), 15, GOLD))
		stack.add_child(_label("%d BASE DAMAGE  ·  %d AMMO" % [int(weapon.damage), int(weapon.ammo)], 11, TEXT))
		stack.add_child(_label(str(weapon.detail), 10, MUTED))
		content.add_child(panel)
	var upgrades := _panel()
	var up_stack := VBoxContainer.new()
	upgrades.add_child(up_stack)
	up_stack.add_child(_label("MILITARY UPGRADES", 11, GOLD))
	up_stack.add_child(_label("Weapon power level %d / 3" % GameState.weapon_upgrade, 12, TEXT))
	up_stack.add_child(_button("UPGRADE WEAPONS  ·  %d COINS" % GameState.upgrade_cost("weapon"), _upgrade_weapons))
	up_stack.add_child(_label("Defence level %d / 3" % GameState.armour_upgrade, 12, TEXT))
	up_stack.add_child(_button("UPGRADE DEFENCE  ·  %d COINS" % GameState.upgrade_cost("armour"), _upgrade_defence))
	content.add_child(upgrades)

func show_profile() -> void:
	_clear()
	_heading("COMMANDER RECORD", "Your profile", "Your local progression and battle record.")
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	content.add_child(grid)
	grid.add_child(_card("COMMANDER", _avatar_emoji() + " " + str(selected_nation.get("name","NOT SELECTED")), "AVATAR · YOUR NATION"))
	grid.add_child(_card("RANK", GameState.commander_rank(), "LEVEL %d" % GameState.commander_level))
	grid.add_child(_card("WINS", str(GameState.wins), "LOCAL RECORD"))
	grid.add_child(_card("LOSSES", str(GameState.losses), "LOCAL RECORD"))
	grid.add_child(_card("XP", str(GameState.commander_xp), "NEXT LEVEL %d XP" % GameState.xp_for_next_level()))
	content.add_child(_button("CHANGE COMMANDER AVATAR  ·  " + _avatar_emoji(), _cycle_avatar))
	content.add_child(_card("COINS", str(GameState.coins), "WIN +80  ·  LOSS +15"))
	content.add_child(_label("Global rankings and persistent online profiles are not connected yet.", 10, MUTED))
	content.add_child(_button("RETURN TO WORLD WAR", func(): _navigate("war"), true))

func _return_to_war() -> void:
	battle_state.clear()
	show_war()

func _upgrade_weapons() -> void:
	GameState.buy_upgrade("weapon")
	show_arsenal()

func _upgrade_defence() -> void:
	GameState.buy_upgrade("armour")
	show_arsenal()
