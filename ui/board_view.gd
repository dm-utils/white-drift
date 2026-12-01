class_name DriftBoardView
extends WhiteTileView
## Board view of White Drift (design 10, art: kit design 16): wooden rafts with 2 to 4 paper lanterns on dark water
## in a stone rim, rocks as blocks. A swipe or arrow key tilts the whole board.

const MOVE_SPEED := 16.0 ## cells per second
const RAFT_RADIUS := 0.18 ## corner radius, part of the raft size
const LANTERN_SIZE := 0.5 ## lantern with halo, part of the raft size
const WATER_PAD := 0.1 ## water between cells and rim, in cells
const RIM := 0.3 ## stone rim width, in cells
const RIM_THICK := 0.07 ## rim side face, in cells
const RIM_RADIUS := 0.32 ## in cells
const FIT := 1.05 ## board margin in cells: rim, water and rim thickness on both sides
## Lantern centres per count, in parts of the raft's top face (design symbols l2, l3, l4).
const LANTERNS := {
	2: [Vector2(0.31, 0.5), Vector2(0.69, 0.5)],
	3: [Vector2(0.5, 0.29), Vector2(0.29, 0.69), Vector2(0.71, 0.69)],
	4: [Vector2(0.3, 0.3), Vector2(0.7, 0.3), Vector2(0.3, 0.7), Vector2(0.7, 0.7)],
}
## Dot layout of the plain look before the art layer; dot_offsets is kept as tested geometry.
const RING_RADIUS := 0.26 ## in cells
## Dot angles in degrees, 0 = right, 90 = down on screen; first dot at the top.
const DOT_ANGLES := {
	2: [270.0, 90.0],
	3: [270.0, 30.0, 150.0],
	4: [270.0, 0.0, 90.0, 180.0],
}

var board: DriftBoard


func _init() -> void:
	input_mode = InputMode.BOARD_SWIPES
	fit = FIT
	board_color = Color.TRANSPARENT
	grid_color = Color.TRANSPARENT
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


# --- hooks -------------------------------------------------------------------------------------------------------

func _is_tile(value: int) -> bool:
	return value >= 2


func _resolve_board_swipe(dir: int) -> int:
	if board == null:
		return -1
	var s := shown()
	return dir if board.tilt(s, dir) != s else -1


## Stone rim with thickness and the water inside it (kit design 16.2: frame and surface before the pieces).
## Drawn at the layout origin like before (not at the nudged one): the tilt nudge moves the pieces only.
func _draw_board(_rect: Rect2, _cell: float) -> void:
	var cell := float(layout(size, grid_w, grid_h, fit).cell)
	var water := water_rect()
	var rim := frame_rect()
	var rad := cell * RIM_RADIUS
	var box := StyleBoxFlat.new()
	box.set_corner_radius_all(int(rad))
	box.bg_color = Art.color("shadow")
	draw_style_box(box, Rect2(rim.position + Vector2(-2, cell * 0.06), rim.size + Vector2(4, 0)))
	box.bg_color = Art.color("frame_side")
	draw_style_box(box, Rect2(rim.position + Vector2(0, cell * RIM_THICK), rim.size))
	Art.draw_vgradient(self, rim, Art.color("frame"), Art.color("frame_bottom"), rad)
	draw_rect(Rect2(rim.position + Vector2(rad * 0.6, 2), Vector2(rim.size.x - rad * 1.2, 4)), Art.color("frame_light"))
	_draw_mortar(rim, water, cell)
	box.set_corner_radius_all(int(rad * 0.7))
	box.bg_color = Art.color("board_lip")
	draw_style_box(box, water.grow(3))
	Art.draw_vgradient(self, water, Art.color("board"), Art.color("board_bottom"), rad * 0.62)
	box.bg_color = Art.color("board_shade")
	draw_style_box(box, Rect2(water.position, Vector2(water.size.x, cell * 0.12)))
	var streak := PackedVector2Array()
	for i in 13:
		var k := i / 12.0
		streak.append(water.position + Vector2(water.size.x * 0.8 + cell * 0.12 * sin(k * 5.0), water.size.y * k))
	draw_polyline(streak, Art.color("moonlight"), cell * 0.16, true)
	var lay := layout(size, grid_w, grid_h, fit)
	var o: Vector2 = lay.origin
	for x in range(1, grid_w):
		draw_line(o + Vector2(x * cell, 0), o + Vector2(x * cell, grid_h * cell), Art.color("grid"), 2.0)
	for y in range(1, grid_h):
		draw_line(o + Vector2(0, y * cell), o + Vector2(grid_w * cell, y * cell), Art.color("grid"), 2.0)


# joints between stones: short ticks across the rim, as in the design
func _draw_mortar(rim: Rect2, water: Rect2, cell: float) -> void:
	var col := Art.color("mortar")
	var w := maxf(1.5, cell * 0.015)
	var step := cell * 0.9
	var x := rim.position.x + step * 0.7
	while x < rim.end.x - step * 0.4:
		draw_line(Vector2(x, rim.position.y), Vector2(x, water.position.y - 3), col, w)
		draw_line(Vector2(x + step * 0.45, water.end.y + 3), Vector2(x + step * 0.45, rim.end.y), col, w)
		x += step
	var y := rim.position.y + step * 0.9
	while y < rim.end.y - step * 0.5:
		draw_line(Vector2(rim.position.x, y), Vector2(water.position.x - 3, y), col, w)
		draw_line(Vector2(water.end.x + 3, y + step * 0.4), Vector2(rim.end.x, y + step * 0.4), col, w)
		y += step


func _draw_static(rect: Rect2, _value: int) -> void:
	var c := rect.get_center()
	var sh := Art.color("shadow")
	draw_set_transform(c + Vector2(0, cell_px * 0.07), 0.0, Vector2(1.0, 0.72))
	draw_circle(Vector2.ZERO, rect.size.x * 0.46, sh)
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect(Art.tex("piece_rock"), rect, false)


func _draw_tile_body(rect: Rect2, _value: int, alpha: float) -> void:
	var cell := rect.size.x / (1.0 - tile_gap)
	var top := Art.draw_depth(self, rect, rect.size.x * RAFT_RADIUS, cell, false, alpha)
	draw_texture_rect(Art.tex("piece_raft"), top, false, Color(1, 1, 1, alpha))


## Joined equal rafts: a rope of lantern light across the gap.
func _draw_links(tiles: Array) -> void:
	for ai in tiles.size():
		for bi in range(ai + 1, tiles.size()):
			var a: Dictionary = tiles[ai]
			var b: Dictionary = tiles[bi]
			if a.value != b.value:
				continue
			if not joined(a.pos, b.pos):
				continue
			var col: Color = Art.color("lantern_%d" % a.value)
			col.a = minf(a.alpha, b.alpha) * 0.9
			var ca: Vector2 = a.center
			var cb: Vector2 = b.center
			var dir := (cb - ca).normalized()
			var half: float = a.cell * (1.0 - tile_gap) * 0.5 * minf(a.scale, b.scale)
			var p0: Vector2 = ca + dir * (half - a.cell * 0.06)
			var p1: Vector2 = cb - dir * (half - a.cell * 0.06)
			var n: Vector2 = Vector2(-dir.y, dir.x) * a.cell * 0.14
			draw_line(p0 + n, p1 + n, col, maxf(2.0, a.cell * 0.05))
			draw_line(p0 - n, p1 - n, col, maxf(2.0, a.cell * 0.05))


func _draw_tile_face(rect: Rect2, value: int, alpha: float, scale_f: float) -> void:
	var top := Rect2(rect.position, rect.size - Vector2(0, cell_px * 0.06 * scale_f)) # as Art.draw_depth
	var t := Art.tex("piece_lantern_%d" % value)
	var side := top.size.x * LANTERN_SIZE
	for p in lantern_offsets(value):
		var c: Vector2 = top.position + (p as Vector2) * top.size
		draw_texture_rect(t, Rect2(c - Vector2(side, side) / 2.0, Vector2(side, side)), false, Color(1, 1, 1, alpha))
	if Art.numbers:
		Art.draw_badge(self, top, value, cell_px * scale_f)


## Lantern centres on the raft's top face, in parts of its size (design: two side by side, a triangle, a square).
static func lantern_offsets(value: int) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for p in LANTERNS.get(value, []):
		out.append(p)
	return out


## Outer rect of the stone rim in view coordinates (also used by the backdrop).
func frame_rect() -> Rect2:
	var cell := float(layout(size, grid_w, grid_h, fit).cell)
	return water_rect().grow(cell * RIM)


func water_rect() -> Rect2:
	var lay := layout(size, grid_w, grid_h, fit)
	var cell: float = lay.cell
	return Rect2(lay.origin, Vector2(grid_w, grid_h) * cell).grow(cell * WATER_PAD)


# --- pure helpers (tested) ---------------------------------------------------------------------------------------

## Dot centres relative to the tile centre, in cells (screen orientation, y down).
static func dot_offsets(value: int) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for deg in DOT_ANGLES.get(value, []):
		out.append(Vector2.from_angle(deg_to_rad(deg)) * RING_RADIUS)
	return out


## View steps for the steps of DriftBoard.tilt_traced (design 10.2).
static func to_view_steps(steps: Array) -> Array:
	var out: Array = []
	for s in steps:
		if s.kind == "tilt":
			out.append({"kind": "move", "moves": s.moves, "speed": MOVE_SPEED})
		elif s.kind == "vanish":
			out.append({"kind": "vanish", "cells": s.cells})
	return out


## Tiles at these positions (cells) touch along an edge, so equal ones are drawn joined.
static func joined(a: Vector2, b: Vector2) -> bool:
	var d := b - a
	var horizontal := absf(absf(d.x) - 1.0) < 0.02 and absf(d.y) < 0.02
	var vertical := absf(absf(d.y) - 1.0) < 0.02 and absf(d.x) < 0.02
	return horizontal or vertical


# --- state -------------------------------------------------------------------------------------------------------

## Shows the attempt's state at once (new board, no animation).
func show_attempt(a: WhiteAttempt) -> void:
	board = a.rules as DriftBoard
	show_cells(board.w, board.h, a.state)


## After a tilt: animates it; after undo or restart: shows the state at once.
func update_attempt(a: WhiteAttempt) -> void:
	finish_animation()
	var rec := a.record
	var code: Variant = board.decode_move(rec.right(1)) if not rec.is_empty() and not a.history.is_empty() else null
	if code == null:
		show_values(a.state)
		return
	play_tilt(a.history.back(), code)


## Animates a tilt from state `before` (also used by Best route).
func play_tilt(before: PackedByteArray, dir: int) -> void:
	animate(to_view_steps(board.tilt_traced(before, dir).steps), before)
