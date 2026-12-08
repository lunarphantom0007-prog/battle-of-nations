extends Control

const LAND := Color("#294b4b")
const LAND_EDGE := Color("#47716c")
const GRID := Color("#1b3540")
const GOLD := Color("#d5a84f")
const BLUE := Color("#66a7c9")
const RED := Color("#d86e6e")

func _ready() -> void:
	custom_minimum_size = Vector2(640, 330)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if not GameState.state_changed.is_connected(queue_redraw):
		GameState.state_changed.connect(queue_redraw)

func _draw() -> void:
	var s := size
	if s.x < 10 or s.y < 10:
		return
	for i in range(1, 8):
		var x := s.x * float(i) / 8.0
		draw_line(Vector2(x, 0), Vector2(x, s.y), GRID, 1.0)
	for i in range(1, 5):
		var y := s.y * float(i) / 5.0
		draw_line(Vector2(0, y), Vector2(s.x, y), GRID, 1.0)
	_draw_land([
		Vector2(0.08,0.22),Vector2(0.14,0.12),Vector2(0.25,0.10),Vector2(0.31,0.17),
		Vector2(0.29,0.28),Vector2(0.25,0.34),Vector2(0.24,0.46),Vector2(0.18,0.50),
		Vector2(0.15,0.42),Vector2(0.10,0.38)
	])
	_draw_land([
		Vector2(0.25,0.52),Vector2(0.31,0.55),Vector2(0.34,0.66),Vector2(0.31,0.82),
		Vector2(0.27,0.94),Vector2(0.23,0.82),Vector2(0.22,0.68)
	])
	_draw_land([
		Vector2(0.43,0.18),Vector2(0.48,0.12),Vector2(0.55,0.15),Vector2(0.58,0.22),
		Vector2(0.54,0.30),Vector2(0.49,0.29),Vector2(0.46,0.24)
	])
	_draw_land([
		Vector2(0.48,0.32),Vector2(0.56,0.30),Vector2(0.60,0.40),Vector2(0.57,0.60),
		Vector2(0.53,0.75),Vector2(0.48,0.65),Vector2(0.46,0.48)
	])
	_draw_land([
		Vector2(0.56,0.17),Vector2(0.66,0.10),Vector2(0.79,0.13),Vector2(0.91,0.20),
		Vector2(0.94,0.31),Vector2(0.86,0.37),Vector2(0.79,0.33),Vector2(0.72,0.40),
		Vector2(0.64,0.33),Vector2(0.58,0.29)
	])
	_draw_land([
		Vector2(0.77,0.47),Vector2(0.84,0.43),Vector2(0.90,0.50),Vector2(0.88,0.63),
		Vector2(0.82,0.70),Vector2(0.77,0.61)
	])
	_draw_land([
		Vector2(0.86,0.77),Vector2(0.93,0.75),Vector2(0.96,0.84),Vector2(0.92,0.91),
		Vector2(0.86,0.87)
	])
	_marker(Vector2(0.23,0.27), "NORTH AMERICA", BLUE)
	_marker(Vector2(0.51,0.23), "EUROPE", GOLD)
	_marker(Vector2(0.72,0.27), "ASIA", RED)
	_marker(Vector2(0.29,0.68), "S. AMERICA", BLUE)
	_marker(Vector2(0.53,0.52), "AFRICA", GOLD)
	_marker(Vector2(0.84,0.55), "OCEANIA", RED)
	_draw_campaign_markers()
	draw_string(ThemeDB.fallback_font, Vector2(12, 20), "TACTICAL WORLD GRID  /  SCHEMATIC", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#9db4c1"))
	draw_string(ThemeDB.fallback_font, Vector2(12, size.y - 12), "GOLD  CONTROLLED     RED  HOSTILE     GREY  UNCLAIMED", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#9db4c1"))

func _draw_campaign_markers() -> void:
	var positions := [
		Vector2(0.51, 0.23), Vector2(0.43, 0.19), Vector2(0.49, 0.25),
		Vector2(0.53, 0.49), Vector2(0.66, 0.37), Vector2(0.79, 0.27)
	]
	for i in range(mini(GameState.territories.size(), positions.size())):
		var territory: Dictionary = GameState.territories[i]
		var point: Vector2 = positions[i]
		var marker_color := Color("#526577")
		if GameState.is_player_territory(territory):
			marker_color = GOLD
		elif str(territory.owner) != "":
			marker_color = RED
		var p := Vector2(point.x * size.x, point.y * size.y)
		draw_circle(p, 7.0, Color("#0a1018"))
		draw_circle(p, 4.5, marker_color)
		draw_arc(p, 9.0, 0.0, TAU, 20, marker_color, 1.2, true)

func _draw_land(points: Array[Vector2]) -> void:
	var scaled := PackedVector2Array()
	for point in points:
		scaled.append(Vector2(point.x * size.x, point.y * size.y))
	draw_colored_polygon(scaled, LAND)
	var outline := scaled.duplicate()
	outline.append(scaled[0])
	draw_polyline(outline, LAND_EDGE, 1.5, true)

func _marker(point: Vector2, label: String, color: Color) -> void:
	var p := Vector2(point.x * size.x, point.y * size.y)
	draw_circle(p, 4.5, color)
	draw_arc(p, 9.0, 0.0, TAU, 24, color, 1.0, true)
	draw_string(ThemeDB.fallback_font, p + Vector2(9, 4), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#b7c7cf"))
