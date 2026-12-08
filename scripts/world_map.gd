extends Control

signal territory_selected(territory_id: String)

const HEX_SIZE := 31.0
const NEUTRAL := Color("#263c4b")
const NEUTRAL_EDGE := Color("#456174")
const OWNED := Color("#80663a")
const HOSTILE := Color("#713e46")
const OWNED_EDGE := Color("#e0b45a")
const HOSTILE_EDGE := Color("#d8787c")
const LABEL := Color("#e5edf1")

var territory_cells: Array[Vector2i] = [
	Vector2i(-2, 0), Vector2i(-1, -1), Vector2i(0, -2),
	Vector2i(0, 0), Vector2i(1, 1), Vector2i(2, 0)
]
var territory_centres: Array[Vector2] = []

func _ready() -> void:
	custom_minimum_size = Vector2(640, 390)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if not GameState.state_changed.is_connected(queue_redraw):
		GameState.state_changed.connect(queue_redraw)

func _draw() -> void:
	if size.x < 10 or size.y < 10:
		return
	territory_centres.clear()
	var origin := size * 0.5 + Vector2(0, 8)
	for r in range(-3, 4):
		for q in range(-3, 4):
			if abs(q + r) > 3:
				continue
			var axial := Vector2(q, r)
			var centre := origin + Vector2(HEX_SIZE * sqrt(3.0) * (q + r * 0.5), HEX_SIZE * 1.5 * r)
			var region_index := territory_cells.find(Vector2i(q, r))
			var fill := NEUTRAL
			var edge := NEUTRAL_EDGE
			if region_index >= 0 and region_index < GameState.territories.size():
				var territory: Dictionary = GameState.territories[region_index]
				if GameState.is_player_territory(territory):
					fill = OWNED
					edge = OWNED_EDGE
				elif str(territory.owner) != "":
					fill = HOSTILE
					edge = HOSTILE_EDGE
				territory_centres.append(centre)
			_draw_hex(centre, fill, edge)
			if region_index >= 0 and region_index < GameState.territories.size():
				var region: Dictionary = GameState.territories[region_index]
				var short_name := str(region.name).replace(" ", "\n")
				draw_string(ThemeDB.fallback_font, centre + Vector2(-25, 3), short_name, HORIZONTAL_ALIGNMENT_CENTER, 50, 8, LABEL)
	draw_string(ThemeDB.fallback_font, Vector2(12, 18), "WORLD TERRITORY GRID  /  37 HEX SECTORS", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#a8bac6"))
	draw_string(ThemeDB.fallback_font, Vector2(12, size.y - 10), "GOLD  YOUR NATION     RED  RIVAL     BLUE-GREY  NEUTRAL", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#a8bac6"))

func _draw_hex(centre: Vector2, fill: Color, edge: Color) -> void:
	var points := PackedVector2Array()
	for i in range(6):
		var angle := deg_to_rad(60.0 * i - 30.0)
		points.append(centre + Vector2(cos(angle), sin(angle)) * HEX_SIZE * 0.94)
	draw_colored_polygon(points, fill)
	points.append(points[0])
	draw_polyline(points, edge, 1.8, true)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var origin := size * 0.5 + Vector2(0, 8)
		for i in range(territory_cells.size()):
			var cell := territory_cells[i]
			var centre := origin + Vector2(HEX_SIZE * sqrt(3.0) * (cell.x + cell.y * 0.5), HEX_SIZE * 1.5 * cell.y)
			if event.position.distance_to(centre) <= HEX_SIZE:
				if i < GameState.territories.size() and not GameState.is_player_territory(GameState.territories[i]):
					territory_selected.emit(str(GameState.territories[i].id))
				break
