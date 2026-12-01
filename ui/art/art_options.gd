class_name ArtOptions
extends PanelContainer
## Options panel (kit design 16.5): theme (only with two or more themes), numbers, close. A dimmer behind it
## blocks pointer input to the board; key presses stop here.

signal changed()

var dimmer: ColorRect
var theme_btn: Button
var numbers_btn: Button
var close_btn: Button


## Adds dimmer and panel to parent and focuses the first button.
static func open(parent: Control) -> ArtOptions:
	var p := ArtOptions.new()
	p.dimmer = ColorRect.new()
	p.dimmer.color = Color(0, 0, 0, 0.4)
	p.dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	p.dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(p.dimmer)
	parent.add_child(p)
	p._build()
	return p


func _build() -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Art.color("panel")
	box.border_color = Art.color("frame")
	box.set_border_width_all(4)
	box.set_corner_radius_all(18)
	box.set_content_margin_all(24)
	box.shadow_color = Art.color("shadow")
	box.shadow_size = 12
	add_theme_stylebox_override("panel", box)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", WhiteTheme.SPACING)
	col.custom_minimum_size = Vector2(320, 0)
	add_child(col)
	var title := WhiteUi.label(WhiteText.t("options"), WhiteTheme.FONT_SUBTITLE, Art.color("text"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	if Art.ids().size() > 1:
		theme_btn = _button(_next_theme)
		col.add_child(theme_btn)
	numbers_btn = _button(_toggle_numbers)
	col.add_child(numbers_btn)
	close_btn = _button(close)
	col.add_child(close_btn)
	_texts()
	set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH
	(theme_btn if theme_btn != null else numbers_btn).grab_focus()


func _button(action: Callable) -> Button:
	var b := WhiteUi.button("", action)
	b.focus_mode = Control.FOCUS_ALL
	Art.style_button(b)
	return b


func _texts() -> void:
	if theme_btn != null:
		theme_btn.text = WhiteText.t("theme") % Art.theme_name(Art.theme)
	numbers_btn.text = WhiteText.t("numbers_on") if Art.numbers else WhiteText.t("numbers_off")
	close_btn.text = WhiteText.t("close")


func _next_theme() -> void:
	var ids := Art.ids()
	Art.set_theme(ids[(ids.find(Art.theme) + 1) % ids.size()])
	_texts()
	changed.emit()


func _toggle_numbers() -> void:
	Art.set_numbers(not Art.numbers)
	_texts()
	changed.emit()


func close() -> void:
	if is_instance_valid(dimmer):
		dimmer.queue_free()
	queue_free()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()


# keys not used by the focused button never reach the board
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		get_viewport().set_input_as_handled()
