class_name ArtFireflies
extends Control
## Fireflies over the lake (kit design 16.15 A): own node, so only this one redraws per frame. Pose is a pure
## function of time and index; no sim state, no random source. Still (--shot, --no-motion, motion off) = pose(0, i).

const COUNT := 8
const DRIFT := 2.8 ## per axis, so the pose stays within 8 base units of the base (2.8 * 2 * sqrt 2 < 8)
const ALPHA_MIN := 0.3
## Fixed tables per firefly: Lissajous periods and phases (s, rad), alpha period (s).
const PERIOD_X := [4.0, 5.5, 7.0, 9.0, 4.5, 6.0, 8.0, 5.0]
const PERIOD_Y := [6.0, 4.0, 8.5, 5.0, 7.5, 9.0, 4.5, 6.5]
const PHASE_X := [0.0, 1.3, 2.6, 3.9, 5.2, 0.7, 2.0, 4.4]
const PHASE_Y := [2.1, 0.4, 3.3, 1.1, 4.8, 5.6, 0.9, 3.0]
const PERIOD_A := [2.0, 3.0, 4.0, 2.5, 3.5, 2.2, 3.2, 3.8]

var board_rect := Rect2() ## in this node's coordinates; set by the backdrop
var t := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	set_process(false)


## Process only with motion on and not under --shot; call after the options changed.
func refresh() -> void:
	var on := Art.motion and not Art.still
	set_process(on)
	if not on:
		t = 0.0
	queue_redraw()


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


## Offset from the base position and alpha at time t; (zero, 1) at t = 0.
static func pose(time: float, i: int) -> Dictionary:
	var k := i % COUNT
	var off := Vector2(
		DRIFT * (sin(TAU * time / PERIOD_X[k] + PHASE_X[k]) - sin(PHASE_X[k])),
		DRIFT * (sin(TAU * time / PERIOD_Y[k] + PHASE_Y[k]) - sin(PHASE_Y[k])))
	var a := 0.5 * (1.0 + ALPHA_MIN) + 0.5 * (1.0 - ALPHA_MIN) * cos(TAU * time / PERIOD_A[k])
	return {"offset": off, "alpha": a}


## Base positions in the free strip above the rim and in the gaps beside the board, away from the board and labels.
static func bases(rim: Rect2, view: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	if rim.size == Vector2.ZERO:
		rim = Rect2(Vector2(view.x * 0.05, view.y * 0.3), Vector2(view.x * 0.9, view.x * 0.9))
	var fx := [0.08, 0.27, 0.46, 0.64, 0.83, 0.17, 0.55, 0.93]
	var dy := [14.0, 30.0, 12.0, 26.0, 16.0, 44.0, 42.0, 40.0]
	for i in COUNT:
		out.append(Vector2(rim.position.x + rim.size.x * fx[i], maxf(10.0, rim.position.y - dy[i])))
	return out


func _draw() -> void:
	var ff := Art.color("firefly")
	var b := bases(board_rect, size)
	for i in COUNT:
		var p := pose(t, i)
		var c: Vector2 = b[i] + p.offset
		var glow := ff
		glow.a = 0.18 * p.alpha
		draw_circle(c, 8.0, glow)
		var core := ff
		core.a = p.alpha
		draw_circle(c, 2.0, core)
