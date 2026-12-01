extends WhiteDayScreen
## White Drift screen: the kit day screen in practice mode with the tilt board and the best route.
## Debug (screenshots, nothing saved): -- --shot=<png> --practice [--level=N] [--keys=RLDUzr] [--lang=en] [--best]
## [--safe=l,t,r,b] [--numbers] [--theme=<id>] [--options]

var best_btn: Button
var options_btn: Button


func _game_id() -> String:
	return DriftGame.GAME_ID


func _game_title() -> String:
	return "WHITE DRIFT"


func _first_day() -> String:
	return WhiteDaily.today() # kit needs a value; no daily puzzle in phase 1


func _texts() -> Dictionary:
	return DriftStrings.TEXT


func _practice_only() -> bool:
	return true


func _max_content_width() -> int:
	return 720


func _use_safe_area() -> bool:
	return true


func _load_practice(index: int) -> Array:
	return DriftGame.store().practice_set(index)


func _practice_count() -> int:
	return DriftGame.store().practice_count()


func _load_day(_d: String) -> Array:
	return []


func _count_mode(_is_practice: bool) -> int:
	return WhiteAttempt.CountMode.FINAL_ONLY


func _new_attempt(puzzle: Dictionary, mode: int) -> WhiteAttempt:
	return WhiteAttempt.new(puzzle.board, mode)


func _make_view() -> Control:
	var v := DriftBoardView.new()
	v.move_chosen.connect(_on_move)
	v.finished.connect(_on_view_finished)
	return v


func _view_show(a: WhiteAttempt) -> void:
	view.show_attempt(a)


func _view_clear() -> void:
	view.clear()


func _view_update(a: WhiteAttempt) -> void:
	view.update_attempt(a)


func _extra_buttons() -> Array[Button]:
	best_btn = WhiteUi.button("", _show_best)
	refreshed.connect(func() -> void: best_btn.text = WhiteText.t("best_route"))
	_add_options_button()
	return [best_btn]


# --- art layer (kit design 16.2) ---------------------------------------------------------------------------------

## Art.init runs here, first thing of the build; the backdrop gets its board in _add_options_button.
func _make_backdrop() -> Control:
	Art.init(_debug)
	return ArtBackdrop.new()


## Backdrop board and options button; called with the other extra buttons, when the view exists.
func _add_options_button() -> void:
	(backdrop as ArtBackdrop).board = view
	options_btn = WhiteUi.button("", _open_options)
	lang_btn.get_parent().add_child(options_btn)
	refreshed.connect(func() -> void: options_btn.text = WhiteText.t("options"))


## Restyles labels and buttons from the active theme; again after a theme change.
func _style_screen() -> void:
	Art.style_label(title, "text")
	Art.style_label(subtitle, "dim")
	Art.style_label(counter, "accent")
	Art.style_label(par_label, "info")
	Art.style_label(clock_label, "info")
	Art.style_label(message, "info")
	for b in tabs + [undo_btn, restart_btn, share_btn, next_btn, mode_btn, lang_btn, options_btn, best_btn]:
		Art.style_button(b)
	backdrop.queue_redraw()
	(backdrop as ArtBackdrop).fireflies.refresh()


func _open_options() -> void:
	var p := WhiteOptionsPanel.open(self, Art.panel_state(), Art.THEMES[Art.theme].colors, Art.theme_name)
	p.changed.connect(func(key: String, value: Variant) -> void:
		Art.apply_change(key, value)
		restyle())


func _hint_text() -> String:
	return WhiteText.t("hint")


## Dead-end notice (design 2.9), shown when the animation is done.
func _play_message(a: WhiteAttempt) -> String:
	if view.busy():
		return ""
	var b := a.rules as DriftBoard
	if a.moves_made > 0 and b.is_dead_end(a.state):
		return WhiteText.t("dead_end")
	return ""


func _key_move(event: InputEventKey) -> Variant:
	return view.key_move(event)


func _on_view_finished() -> void:
	if not puzzles.is_empty() and not _replaying:
		_refresh()


func _on_debug_extra() -> void:
	if _debug.has("best"):
		for m in puzzles[level].path:
			_on_move(m)
	if _debug.has("options"):
		_open_options()


## Plays the stored solution from the start; the attempt itself is not changed.
func _show_best() -> void:
	if _replaying:
		return
	_replaying = true
	view.input_enabled = false
	var p: Dictionary = puzzles[level]
	var b: DriftBoard = p.board
	view.finish_animation()
	view.show_values(b.start)
	await get_tree().create_timer(0.6).timeout
	var s := b.start
	for m in p.path:
		if not _replaying:
			break
		view.play_tilt(s, m)
		s = b.tilt(s, m)
		while view.busy() and _replaying:
			await get_tree().process_frame
		await get_tree().create_timer(0.35).timeout
	view.input_enabled = true
	if _replaying:
		_replaying = false
		view.finish_animation()
		view.show_values(attempts[level].state)
