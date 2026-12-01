class_name Art
extends RefCounted
## Art layer of White Drift (kit design 16.8): theme table, active theme, depth, badge and button styling.
## Static only; Art.init(debug) runs once while the screen is built.

const THEMES := { # first key is the default
	"lantern_rafts": {"name": {"nl": "Lantaarnvlotten", "en": "Lantern rafts"},
		"colors": {
			"bg_top": Color("0B1B2B"), "boot": Color("0B1B2B"), "bg_bottom": Color("184259"),
			"hill_far": Color("0C2030"), "hill_near": Color("081521"),
			"lake_top": Color("0C2030"), "lake_bottom": Color("06111B"),
			"board": Color("1C4A63"), "board_bottom": Color("123347"), "board_lip": Color("1E2A32"),
			"board_shade": Color(0.027, 0.086, 0.137, 0.45), "ripple": Color(0.561, 0.816, 0.886, 0.28),
			"moonlight": Color(0.965, 0.922, 0.784, 0.08), "grid": Color(0.561, 0.816, 0.886, 0.07),
			"frame": Color("7C8C96"), "frame_bottom": Color("4A5862"), "frame_side": Color("36434C"),
			"mortar": Color(0.227, 0.282, 0.322, 0.8), "frame_light": Color(1, 1, 1, 0.18),
			"shadow": Color(0.016, 0.063, 0.102, 0.45), "side": Color("4E2F16"), "gloss": Color(1, 1, 1, 0.6),
			"text": Color("F4E9D2"), "dim": Color("8FB2C2"), "info": Color("B9D2DC"), "accent": Color("FFC861"),
			"button": Color("C08A55"), "button_hover": Color("CC9965"), "button_pressed": Color("E2B988"),
			"button_side": Color("4E2F16"), "button_text": Color("2A1A0C"),
			"button_disabled": Color("4A3624"), "button_disabled_text": Color("A08A70"),
			"badge": Color("0B1B2B"), "badge_text": Color("F4E9D2"),
			"lantern_2": Color("FFC861"), "lantern_3": Color("FF7F8E"), "lantern_4": Color("6FE3D2"),
			"star": Color(1, 1, 1, 0.6), "firefly": Color("FFE9A0"), "panel": Color("13283A"),
		},
		"assets": ["piece_raft", "piece_lantern_2", "piece_lantern_3", "piece_lantern_4", "piece_rock",
			"deco_moon", "deco_reed", "deco_lily"]},
}

const IMPORT_SCALE := 3.0 ## svg/scale of every file under art/ (kit design 16.3)

static var theme := "" ## active theme id; "" until init
static var numbers := false ## numbers option
static var motion := true ## ambient animation option
static var still := false ## true under --shot: no ambient animation, settings neither read nor written
static var _tex := {}
static var _font: FontVariation


## Settings file (unless debug has shot), then --theme, --numbers and --no-motion.
static func init(debug: Dictionary) -> void:
	still = debug.has("shot")
	var s := WhiteSettings.defaults(ids()) if still else WhiteSettings.read(ids())
	theme = s.theme
	numbers = s.numbers
	motion = s.motion
	if debug.has("no-motion"):
		motion = false
	if debug.has("theme"):
		theme = str(debug.theme) if THEMES.has(str(debug.theme)) else ids()[0]
	if debug.has("numbers"):
		numbers = str(debug.numbers) != "0"
	_tex.clear()


static func ids() -> PackedStringArray:
	return PackedStringArray(THEMES.keys())


static func color(key: String) -> Color:
	var t: Dictionary = THEMES.get(theme if THEMES.has(theme) else ids()[0])
	if not t.colors.has(key):
		push_error("Art: no colour %s" % key)
		return Color.MAGENTA
	return t.colors[key]


## res://art/<theme>/<name>.svg, else art/shared/; cached.
static func tex(name: String) -> Texture2D:
	var id := theme if THEMES.has(theme) else ids()[0]
	var key := id + "/" + name
	if not _tex.has(key):
		var path := "res://art/%s/%s.svg" % [id, name]
		if not ResourceLoader.exists(path):
			path = "res://art/shared/%s.svg" % name
		_tex[key] = load(path) if ResourceLoader.exists(path) else null
	return _tex[key]


## Size in base units at which a texture is drawn (its SVG width and height).
static func base_size(t: Texture2D) -> Vector2:
	return t.get_size() / IMPORT_SCALE


static func theme_name(id: String) -> String:
	var names: Dictionary = THEMES.get(id, {}).get("name", {})
	return str(names.get(WhiteText.lang, names.get("en", id)))


## Unknown id is ignored; writes settings unless still.
static func set_theme(id: String) -> void:
	if not THEMES.has(id):
		return
	theme = id
	_tex.clear()
	_save()


static func set_numbers(on: bool) -> void:
	numbers = on
	_save()


static func set_motion(on: bool) -> void:
	motion = on
	_save()


static func _save() -> void:
	if still:
		return
	var s := WhiteSettings.read(ids())
	s.theme = theme
	s.numbers = numbers
	s.motion = motion
	WhiteSettings.write(s, ids())


## State of WhiteOptionsPanel.open.
static func panel_state() -> Dictionary:
	return {"themes": ids(), "theme": theme, "numbers": numbers, "motion": motion}


## Applies a change of WhiteOptionsPanel and stores it.
static func apply_change(key: String, value: Variant) -> void:
	match key:
		"theme":
			set_theme(str(value))
		"numbers":
			set_numbers(bool(value))
		"motion":
			set_motion(bool(value))


## Shadow and side face of a rounded piece in rect (kit design 16.4); returns the top-face rect to draw on.
static func draw_depth(ci: CanvasItem, rect: Rect2, radius: float, cell: float, lifted: bool,
		alpha: float = 1.0) -> Rect2:
	var thick := 0.06 * cell
	var lift := 0.04 * cell if lifted else 0.0
	var off := 0.05 * cell * (2.0 if lifted else 1.0)
	var box := StyleBoxFlat.new()
	var sh := color("shadow")
	sh.a *= alpha
	var soft := sh
	soft.a *= 0.5
	var sr := Rect2(rect.position + Vector2(0, off), rect.size)
	box.set_corner_radius_all(int(radius * 1.03))
	box.bg_color = soft
	ci.draw_style_box(box, sr.grow(rect.size.x * 0.015))
	box.set_corner_radius_all(int(radius))
	box.bg_color = sh
	ci.draw_style_box(box, sr)
	var side := color("side")
	side.a *= alpha
	box.bg_color = side
	ci.draw_style_box(box, Rect2(rect.position - Vector2(0, lift), rect.size))
	return Rect2(rect.position - Vector2(0, lift), rect.size - Vector2(0, thick))


## Numbers option (kit design 16.6): value as a numeral in a badge at the bottom-right of the top face.
static func draw_badge(ci: CanvasItem, rect: Rect2, value: int, cell: float) -> void:
	var r := 0.18 * cell
	var c := rect.end - Vector2(r, r) * 0.95
	ci.draw_circle(c, r, color("badge"))
	ci.draw_arc(c, r, 0.0, TAU, 32, color("badge_text"), maxf(1.0, cell * 0.015), true)
	var size := int(0.26 * cell)
	var f := font()
	var s := str(value)
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	ci.draw_string(f, c + Vector2(-w / 2.0, (f.get_ascent(size) - f.get_descent(size)) / 2.0), s,
			HORIZONTAL_ALIGNMENT_LEFT, -1, size, color("badge_text"))


static func font() -> Font:
	if _font == null:
		_font = FontVariation.new()
		_font.base_font = ThemeDB.fallback_font
		_font.variation_embolden = 0.9
	return _font


## Plank look: wood face with a darker band below as thickness.
static func style_button(b: Button) -> void:
	var states := {"normal": "button", "hover": "button_hover", "pressed": "button_pressed",
		"hover_pressed": "button_pressed", "disabled": "button_disabled", "focus": "button_hover"}
	for state in states:
		var box := StyleBoxFlat.new()
		box.bg_color = color(states[state])
		box.set_corner_radius_all(WhiteTheme.BUTTON_RADIUS + 2)
		box.border_width_bottom = 6
		box.border_color = color("button_side")
		box.content_margin_left = WhiteTheme.BUTTON_PADDING
		box.content_margin_right = WhiteTheme.BUTTON_PADDING
		box.shadow_color = color("shadow")
		box.shadow_size = 3
		box.shadow_offset = Vector2(0, 3)
		if state == "focus":
			box.draw_center = false
			box.border_color = color("accent")
			box.set_border_width_all(3)
		b.add_theme_stylebox_override(state, box)
	for key in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(key, color("button_text"))
	b.add_theme_color_override("font_disabled_color", color("button_disabled_text"))


static func style_label(l: Label, key: String) -> void:
	WhiteArt.style_label(l, THEMES[theme if THEMES.has(theme) else ids()[0]].colors, key)


## Rounded rect as a polygon with a vertical colour gradient (water, stone rim).
static func draw_vgradient(ci: CanvasItem, rect: Rect2, top: Color, bottom: Color, radius: float) -> void:
	var pts := rounded_rect_points(rect, radius)
	var cols := PackedColorArray()
	for p in pts:
		cols.append(top.lerp(bottom, clampf((p.y - rect.position.y) / maxf(rect.size.y, 1.0), 0.0, 1.0)))
	ci.draw_polygon(pts, cols)


static func rounded_rect_points(rect: Rect2, radius: float, steps: int = 6) -> PackedVector2Array:
	var r := minf(radius, minf(rect.size.x, rect.size.y) / 2.0)
	var out := PackedVector2Array()
	var corners := [
		[Vector2(rect.end.x - r, rect.position.y + r), -PI / 2.0],
		[Vector2(rect.end.x - r, rect.end.y - r), 0.0],
		[Vector2(rect.position.x + r, rect.end.y - r), PI / 2.0],
		[Vector2(rect.position.x + r, rect.position.y + r), PI],
	]
	for c in corners:
		for i in steps + 1:
			out.append(c[0] + Vector2.from_angle(c[1] + PI / 2.0 * i / steps) * r)
	return out
