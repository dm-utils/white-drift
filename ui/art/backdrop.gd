class_name ArtBackdrop
extends Control
## Night scene behind the screen (kit design 16.2 layer 1): sky with stars and moon, dark hills behind the board,
## a lake with lilies and reeds around the stone basin. Never takes input; follows the board rect.

const STARS := [Vector2(0.64, 0.028), Vector2(0.69, 0.058), Vector2(0.94, 0.088), Vector2(0.53, 0.019),
	Vector2(0.06, 0.024), Vector2(0.33, 0.095), Vector2(0.82, 0.14), Vector2(0.18, 0.16), Vector2(0.45, 0.13)]

var board: Control ## board view; must have frame_rect()
var _last := Rect2()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)


# board rect moves with level size, insets and window size; redraw when it does
func _process(_delta: float) -> void:
	var r := board_rect()
	if r != _last:
		_last = r
		queue_redraw()


## Stone rim of the board in backdrop coordinates; empty before the board has a level.
func board_rect() -> Rect2:
	if board == null or not board.is_inside_tree() or not board.call("has_board"):
		return Rect2()
	var r: Rect2 = board.call("frame_rect")
	var to_local := get_global_transform().affine_inverse() * board.get_global_transform()
	return Rect2(to_local * r.position, r.size)


func _draw() -> void:
	var w := size.x
	var h := size.y
	var br := board_rect()
	if br.size == Vector2.ZERO:
		br = Rect2(Vector2(w * 0.05, h * 0.3), Vector2(w * 0.9, w * 0.9))
	var hills_y := br.position.y + 24.0
	_vgradient(Rect2(0, 0, w, hills_y), Art.color("bg_top"), Art.color("bg_bottom"))
	_vgradient(Rect2(0, hills_y, w, h - hills_y), Art.color("lake_top"), Art.color("lake_bottom"))
	for s in STARS:
		var p := Vector2(s.x * w, s.y * h)
		if p.y < hills_y - 90.0:
			draw_circle(p, 1.6, Art.color("star"))
	var moon := Art.tex("deco_moon")
	var mc := Vector2(br.get_center().x + br.size.x * 0.12, minf(72.0, hills_y * 0.3))
	draw_texture_rect(moon, Rect2(mc - Art.base_size(moon) / 2.0, Art.base_size(moon)), false)
	_hills(hills_y, w)
	_lake(br, w, h)


func _vgradient(r: Rect2, top: Color, bottom: Color) -> void:
	if r.size.y <= 0.0:
		return
	draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
			PackedColorArray([top, top, bottom, bottom]))


# two rolling ridges with a few pines, as in the design (360 wide mock-up, scaled to the width)
func _hills(base: float, w: float) -> void:
	var k := w / 360.0
	var far := PackedVector2Array([Vector2(0, base - 72)])
	var near := PackedVector2Array([Vector2(0, base - 44)])
	for i in 25:
		var x := w * i / 24.0
		far.append(Vector2(x, base - 64 - 18 * sin(i * 0.55) - 10 * sin(i * 1.3 + 1.0)))
		near.append(Vector2(x, base - 40 - 10 * sin(i * 0.4 + 2.0) - 6 * sin(i * 1.1)))
	far.append_array([Vector2(w, base), Vector2(0, base)])
	near.append_array([Vector2(w, base), Vector2(0, base)])
	draw_colored_polygon(far, Art.color("hill_far"))
	for px in [0.03, 0.88, 0.93]:
		var x: float = px * w
		var y := base - 66 - 18 * sin(x / w * 24 * 0.55)
		draw_colored_polygon(PackedVector2Array([Vector2(x, y), Vector2(x + 8 * k, y - 26 * k),
				Vector2(x + 16 * k, y)]), Art.color("hill_far"))
	draw_colored_polygon(near, Art.color("hill_near"))


# ripples, lilies, reeds and fireflies outside the board rect only
func _lake(br: Rect2, w: float, h: float) -> void:
	var rip := Art.color("ripple")
	rip.a *= 0.6
	var below := br.end.y + 40.0
	for r in [[0.12, 30.0, 70.0], [0.62, 80.0, 110.0], [0.3, 150.0, 60.0], [0.8, 190.0, 80.0]]:
		var y: float = below + r[1]
		if y < h - 20.0:
			var x: float = r[0] * w
			draw_arc(Vector2(x + r[2] / 2.0, y + r[2]), r[2], -PI * 0.65, -PI * 0.35, 12, rip, 2.0, true)
	var lily := Art.tex("deco_lily")
	var ls := Art.base_size(lily)
	# tucked under the rim corners so they never sit behind the message text
	for p in [Vector2(br.position.x + 6, br.end.y - ls.y * 0.45), Vector2(br.end.x - ls.x * 1.6, br.end.y - ls.y * 0.5)]:
		draw_texture_rect(lily, Rect2(p, ls), false)
	if br.position.x > ls.x * 1.5:
		draw_texture_rect(lily, Rect2(Vector2(br.position.x - ls.x * 1.3, br.get_center().y), ls), false)
		draw_texture_rect(lily, Rect2(Vector2(br.end.x + ls.x * 0.3, br.position.y + br.size.y * 0.25), ls), false)
	var reed := Art.tex("deco_reed")
	var rs := Art.base_size(reed)
	draw_texture_rect(reed, Rect2(Vector2(br.end.x - rs.x * 0.55, br.end.y - rs.y * 0.62), rs), false)
	draw_texture_rect(reed, Rect2(Vector2(br.position.x + rs.x * 0.55, br.end.y - rs.y * 0.62), Vector2(-rs.x, rs.y)), false)
	var ff := Art.color("firefly")
	for p in [Vector2(br.end.x - 6, br.end.y - rs.y * 0.5), Vector2(br.position.x + 10, br.end.y + 30),
			Vector2(br.end.x - 30, br.end.y + 40)]:
		var glow := ff
		glow.a = 0.18
		draw_circle(p, 8.0, glow)
		draw_circle(p, 2.0, ff)
