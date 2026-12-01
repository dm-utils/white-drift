extends RefCounted
## Art layer (kit design 16.9): assets load and follow the cleaning rules, theme colours, settings file, Art.init,
## lantern layout, backdrop behind the board, options panel.

const BANNED := ["<filter", "filter=", "<use", "href=", "<text", "<style", "class=", "<image"]
const TEST_PATH := "user://white_drift_test_settings.json"

var _check: Callable
var _node: Node


func run(check: Callable, node: Node) -> void:
	_check = check
	_node = node
	var keep := [Art.theme, Art.numbers, Art.still, Art.motion]
	_assets()
	_svg_rules()
	_colors()
	_settings()
	_init_args()
	_lanterns()
	await _screen()
	Art.theme = keep[0]
	Art.numbers = keep[1]
	Art.still = keep[2]
	Art.motion = keep[3]


func _assets() -> void:
	for id in Art.ids():
		Art.theme = id
		var ok := true
		for name in Art.THEMES[id].assets:
			var t := Art.tex(name)
			var good := t != null and t.get_width() > 0 and t.get_height() > 0
			good = good and t.get_width() <= 2048 and t.get_height() <= 2048
			if not good:
				print("asset %s/%s missing or wrong size" % [id, name])
			ok = ok and good
		_check.call(ok, "%s: every listed asset loads as a texture of 1 to 2048 px" % id)


func _svg_files(dir: String, out: PackedStringArray) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".svg"):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		_svg_files(dir.path_join(d), out)


func _svg_rules() -> void:
	var files := PackedStringArray(["res://icon.svg"])
	_svg_files("res://art", files)
	var ok := files.size() > 1
	for f in files:
		var text := FileAccess.get_file_as_string(f)
		for bad in BANNED:
			if text.contains(bad):
				print("%s contains %s" % [f, bad])
				ok = false
	_check.call(ok, "no SVG under art/ or icon.svg uses filters, references, text, styles or images")
	_check.call(FileAccess.get_file_as_string("res://icon.svg").contains('viewBox="0 0 128 128"'),
			"icon.svg has a 128 x 128 viewBox")


func _colors() -> void:
	var base: Dictionary = Art.THEMES[Art.ids()[0]].colors
	for id in Art.ids():
		var ok := true
		for key in base:
			ok = ok and Art.THEMES[id].colors.has(key)
		_check.call(ok, "%s has every colour key of the default theme" % id)
	Art.theme = Art.ids()[0]
	_check.call(Art.color("board") == base.board, "Art.color reads the active theme")


func _settings() -> void:
	var ids := Art.ids()
	var d := WhiteSettings.defaults(ids)
	_check.call(d.theme == ids[0] and d.numbers == false and d.motion == true, "defaults: first theme, numbers off, motion on")
	var all := true
	for bad in [null, "x", [], {"theme": 3}, {"theme": "nope"}]:
		var s := WhiteSettings.sanitize(bad, ids)
		all = all and s.theme == d.theme and s.numbers == false and s.motion == true
	_check.call(all, "missing, not an object, wrong type and unknown theme give the defaults")
	var last := ids[ids.size() - 1]
	var kept := WhiteSettings.sanitize({"theme": last, "numbers": true, "k": 1}, ids)
	_check.call(kept.theme == last and kept.numbers == true and kept.k == 1, "valid values and unknown keys are kept")
	_check.call(WhiteSettings.sanitize({"numbers": "yes"}, ids).numbers == false, "numbers of the wrong type gives off")
	_check.call(WhiteSettings.sanitize({"motion": "x"}, ids).motion == true, "motion of the wrong type gives on")
	var wrote := WhiteSettings.write({"theme": last, "numbers": true, "motion": false, "k": 1}, ids, TEST_PATH)
	var back := WhiteSettings.read(ids, TEST_PATH)
	_check.call(wrote and back.theme == last and back.numbers == true and back.motion == false and back.k == 1,
			"write and read round-trip")
	var f := FileAccess.open(TEST_PATH, FileAccess.WRITE)
	f.store_string("{not json")
	f.close()
	_check.call(WhiteSettings.read(ids, TEST_PATH) == d, "a damaged file reads as the defaults")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	_check.call(WhiteSettings.read(ids, TEST_PATH) == d, "a missing file reads as the defaults")


func _init_args() -> void:
	var last := Art.ids()[Art.ids().size() - 1]
	Art.init({"theme": last, "shot": "x"})
	_check.call(Art.theme == last and Art.still and not Art.numbers, "--theme selects a theme under --shot")
	Art.init({"theme": "nope", "shot": "x"})
	_check.call(Art.theme == Art.ids()[0], "an unknown theme id gives the default")
	Art.init({"numbers": "1", "shot": "x"})
	_check.call(Art.numbers, "--numbers turns the numbers option on")
	Art.init({"no-motion": "1", "shot": "x"})
	_check.call(not Art.motion, "--no-motion turns the motion option off")
	Art.init({"shot": "x"})
	_check.call(Art.motion, "motion is on by default")
	Art.set_motion(false)
	_check.call(not Art.motion, "set_motion switches the option (nothing written under --shot)")
	Art.set_motion(true)
	Art.set_numbers(false)
	_check.call(not Art.numbers, "set_numbers switches the option (nothing written under --shot)")
	Art.set_theme("nope")
	_check.call(Art.theme == Art.ids()[0], "set_theme ignores an unknown id")
	_check.call(Art.theme_name("lantern_rafts") != "lantern_rafts", "the theme has a display name")


func _lanterns() -> void:
	var ok := true
	for v in [2, 3, 4]:
		var ps := DriftBoardView.lantern_offsets(v)
		ok = ok and ps.size() == v
		for p in ps:
			ok = ok and p.x > 0.2 and p.x < 0.8 and p.y > 0.2 and p.y < 0.8
	_check.call(ok, "a raft carries as many lanterns as its value, all inside the raft")
	_check.call(DriftBoardView.lantern_offsets(1).is_empty() and DriftBoardView.lantern_offsets(9).is_empty(),
			"no lanterns for values without a pattern")
	var keys := true
	for k in ["lantern_2", "lantern_3", "lantern_4"]:
		keys = keys and Art.THEMES[Art.ids()[0]].colors.has(k)
	_check.call(keys, "every count has its own lantern colour")


func _screen() -> void:
	Art.still = true
	var scene: PackedScene = load("res://ui/main.tscn")
	var m: WhiteDayScreen = scene.instantiate()
	_node.add_child(m)
	await _node.get_tree().process_frame
	var bd: ArtBackdrop = m.get("backdrop")
	_check.call(bd != null and bd.get_index() == 1 and bd.mouse_filter == Control.MOUSE_FILTER_IGNORE,
			"the backdrop sits right above the kit background and takes no input")
	_check.call(bd != null and bd.get_index() < m.margin.get_index(), "the backdrop is behind the board view")
	var v: DriftBoardView = m.view
	var lay := WhiteTileView.layout(v.size, v.grid_w, v.grid_h, v.fit)
	var grid := Rect2(lay.origin, Vector2(v.grid_w, v.grid_h) * float(lay.cell))
	_check.call(v.frame_rect().encloses(grid) and Rect2(Vector2.ZERO, v.size).encloses(v.frame_rect()),
			"the stone rim surrounds the cells and fits inside the view")
	var opt: Button = m.get("options_btn")
	_check.call(opt != null and opt.get_parent() == m.lang_btn.get_parent(), "Options sits next to the language button")
	m.call("_open_options")
	var panel: WhiteOptionsPanel = null
	for c in m.get_children():
		if c is WhiteOptionsPanel:
			panel = c
	_check.call(panel != null and panel.dimmer.mouse_filter == Control.MOUSE_FILTER_STOP and not panel.theme_btn.visible,
			"the options panel opens over a dimmer, without a theme row for one theme")
	var before := Art.numbers
	panel.numbers_btn.pressed.emit()
	_check.call(Art.numbers != before, "the numbers button toggles the option")
	panel.numbers_btn.pressed.emit()
	panel.close_btn.pressed.emit()
	await _node.get_tree().process_frame
	_check.call(not is_instance_valid(panel), "Close removes the panel")
	m.queue_free()
