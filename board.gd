extends Node2D
## A Galton board. Every ball is a physics body that bounces down through the pegs;
## where it lands is counted and compared with the binomial distribution.

const ROWS := 12
const SPACING := 46.0
const ROW_HEIGHT := 33.0
const PEG_RADIUS := 6.0
const BALL_RADIUS := 7.0
const TOP := Vector2(430, 96)
const FLOOR := 690.0
const BINS_TOP := TOP.y + ROWS * ROW_HEIGHT + 4.0
const TOTAL := 1000

const INK := Color("2b2a33")
const MUTED := Color("77727f")
const DOT := Color("d1495b")
const BAR := Color("edae49")
const CURVE := Color("00798c")

var counts: Array[int] = []
var dropped := 0
var landed := 0
var rate := 8.0  ## Balls dropped each second.
var pouring := true
var wait := 0.0
## Tuned with tests/distribution.gd: bouncier balls skip pegs and spread too far, duller ones not far enough.
var bounce := 0.267
var drag := 2.2
var balls: Array[RigidBody2D] = []
var shape := CircleShape2D.new()
var smooth := PhysicsMaterial.new()


func _ready() -> void:
	randomize()
	shape.radius = BALL_RADIUS
	smooth.bounce = bounce
	smooth.friction = 0.0
	counts.resize(ROWS + 1)
	counts.fill(0)
	_build_pegs()


## Row r has r + 1 pegs, so a ball passes one peg a row and lands in one of ROWS + 1 bins.
static func peg(row: int, i: int) -> Vector2:
	return TOP + Vector2((i - row / 2.0) * SPACING, row * ROW_HEIGHT)


static func bin_x(i: int) -> float:
	return TOP.x + (i - ROWS / 2.0) * SPACING


func _build_pegs() -> void:
	var body := StaticBody2D.new()
	body.physics_material_override = smooth
	for row in ROWS:
		for i in row + 1:
			var c := CollisionShape2D.new()
			var circle := CircleShape2D.new()
			circle.radius = PEG_RADIUS
			c.shape = circle
			c.position = peg(row, i)
			body.add_child(c)
	add_child(body)


func _physics_process(delta: float) -> void:
	if pouring and dropped < TOTAL:
		wait -= delta
		while wait <= 0.0 and dropped < TOTAL:
			wait += 1.0 / rate
			_drop()
	for i in range(balls.size() - 1, -1, -1):
		var ball := balls[i]
		if ball.position.y >= BINS_TOP:
			_land(ball)
			balls.remove_at(i)
		elif ball.linear_velocity.length() < 2.0 and ball.position.y > TOP.y - 20.0:
			# A ball can come to rest exactly on top of a peg. Real boards get tapped; so does this one.
			ball.apply_central_impulse(Vector2(randf_range(-20.0, 20.0), 0.0))
	queue_redraw()


func _drop() -> void:
	var ball := RigidBody2D.new()
	ball.position = TOP + Vector2(randf_range(-2.5, 2.5), -52)
	ball.physics_material_override = smooth
	ball.gravity_scale = 0.55
	# Drag stops a ball picking up speed, so that each bounce depends little on the one before.
	ball.linear_damp = drag
	ball.continuous_cd = RigidBody2D.CCD_MODE_CAST_SHAPE
	# Balls meet the pegs (layer 1) but not each other.
	ball.collision_layer = 2
	ball.collision_mask = 1
	var c := CollisionShape2D.new()
	c.shape = shape
	ball.add_child(c)
	add_child(ball)
	balls.append(ball)
	dropped += 1


func _land(ball: RigidBody2D) -> void:
	var i := clampi(roundi((ball.position.x - TOP.x) / SPACING + ROWS / 2.0), 0, ROWS)
	counts[i] += 1
	landed += 1
	ball.queue_free()


func reset() -> void:
	for ball in balls:
		ball.queue_free()
	balls.clear()
	counts.fill(0)
	dropped = 0
	landed = 0
	wait = 0.0
	pouring = true


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed():
		return
	match event.keycode:
		KEY_SPACE: pouring = not pouring
		KEY_R: reset()
		KEY_UP: rate = minf(rate * 2.0, 64.0)
		KEY_DOWN: rate = maxf(rate / 2.0, 1.0)


static func binomial(k: int) -> float:
	var ways := 1.0
	for i in k:
		ways = ways * (ROWS - i) / (i + 1)
	return ways / pow(2.0, ROWS)


func mean() -> float:
	var sum := 0.0
	for i in counts.size():
		sum += i * counts[i]
	return sum / maxi(landed, 1)


func deviation() -> float:
	var m := mean()
	var sum := 0.0
	for i in counts.size():
		sum += counts[i] * (i - m) ** 2
	return sqrt(sum / maxi(landed, 1))


func _draw() -> void:
	_draw_board()
	_draw_panel()


func _draw_board() -> void:
	var left := bin_x(0) - SPACING / 2.0
	var right := bin_x(ROWS) + SPACING / 2.0
	# The scale is fixed by the balls still to come, so the bars grow into the curve.
	var tallest := (FLOOR - BINS_TOP - 26.0) / (binomial(ROWS / 2) * 1.12)
	for i in counts.size():
		var h := minf(counts[i] / float(TOTAL) * tallest, FLOOR - BINS_TOP - 4.0)
		var x := bin_x(i) - SPACING / 2.0
		draw_rect(Rect2(x + 3, FLOOR - h, SPACING - 6, h), BAR)
		draw_line(Vector2(x, BINS_TOP + 14), Vector2(x, FLOOR), MUTED, 2.0)
		if counts[i] > 0:
			_text(Vector2(x, FLOOR - h - 6), str(counts[i]), 13, INK, SPACING)
	draw_line(Vector2(right, BINS_TOP + 14), Vector2(right, FLOOR), MUTED, 2.0)
	draw_line(Vector2(left, FLOOR), Vector2(right, FLOOR), INK, 3.0)

	var line := PackedVector2Array()
	for i in counts.size():
		line.append(Vector2(bin_x(i), FLOOR - binomial(i) * tallest))
	draw_polyline(line, CURVE, 3.0, true)
	for p in line:
		draw_circle(p, 4.0, CURVE)

	for row in ROWS:
		for i in row + 1:
			draw_circle(peg(row, i), PEG_RADIUS, INK)
	draw_line(TOP + Vector2(-64, -80), TOP + Vector2(-13, -48), INK, 4.0, true)
	draw_line(TOP + Vector2(64, -80), TOP + Vector2(13, -48), INK, 4.0, true)
	for ball in balls:
		draw_circle(ball.position, BALL_RADIUS, DOT)


func _draw_panel() -> void:
	var x := 830.0
	_text(Vector2(x, 90), "Galton board", 34, INK)
	_text(Vector2(x, 124), "Each peg sends a ball left or right.", 17, MUTED)
	_text(Vector2(x, 147), "Many small chances add up to a bell curve.", 17, MUTED)

	_text(Vector2(x, 210), "%d of %d balls landed" % [landed, TOTAL], 22, INK)
	_text(Vector2(x + 180, 258), "Measured", 16, MUTED)
	_text(Vector2(x + 290, 258), "Expected", 16, MUTED)
	_text(Vector2(x, 288), "Average bin", 18, INK)
	_text(Vector2(x + 180, 288), "%.2f" % mean() if landed else "–", 18, INK)
	_text(Vector2(x + 290, 288), "%.2f" % (ROWS / 2.0), 18, INK)
	_text(Vector2(x, 318), "Spread (std. dev.)", 18, INK)
	_text(Vector2(x + 180, 318), "%.2f" % deviation() if landed else "–", 18, INK)
	_text(Vector2(x + 290, 318), "%.2f" % (sqrt(ROWS) / 2.0), 18, INK)

	draw_rect(Rect2(x, 362, 20, 14), BAR)
	_text(Vector2(x + 32, 376), "Where the balls landed", 17, INK)
	draw_line(Vector2(x, 399), Vector2(x + 20, 399), CURVE, 3.0)
	_text(Vector2(x + 32, 405), "Binomial distribution, %d rows" % ROWS, 17, INK)

	var state := "Pouring" if pouring else "Paused"
	if dropped == TOTAL:
		state = "All balls dropped"
	_text(Vector2(x, 560), "%s, %d balls a second" % [state, int(rate)], 18, INK)
	_text(Vector2(x, 596), "Space   pause or pour", 16, MUTED)
	_text(Vector2(x, 620), "Up, Down   faster or slower", 16, MUTED)
	_text(Vector2(x, 644), "R   start again", 16, MUTED)


func _text(at: Vector2, words: String, size: int, color: Color, width := -1.0) -> void:
	var align := HORIZONTAL_ALIGNMENT_LEFT if width < 0.0 else HORIZONTAL_ALIGNMENT_CENTER
	draw_string(ThemeDB.fallback_font, at, words, align, width, size, color)
