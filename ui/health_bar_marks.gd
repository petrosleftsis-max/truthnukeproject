class_name HealthBarMarks
## What is laid over a health bar: the turn queue's faces, the party's portraits, a boss's bar along the top, the board's bars
## and the card game's alike.
##
## The preview: while a skill is being aimed, the stretch of the bar the hit would take away, so the damage is seen where the
## health is rather than only read off a prompt.
##
## And the change (`drain`, `fill`, the class Change). When health is lost the bar drops at once - its value always says exactly
## what is left - and the stretch where the lost health was stays behind a moment, then shrinks to the new end, so a hit reads
## as a hit rather than a number changing. Hit again before it has gone, the two are one stretch. Health coming back is seen
## filling, brighter than the bar, and fading into it. The bar shakes as it loses, further the more it lost, and glows as it gains.
##
## The longer stay, the strips on the board's bars and a boss's, the shake and the glow are H1, H2 and H6 of the ideas for making
## health easier to read (docs/handoff_2026-12-12.md; the designer, 2026-12-24: "do h1, h2, h4, h6"). Only to look at, and every
## number PROPOSAL. The shake asks Comfort's Screen shake dial and the glow its Flashes one; neither is there with Still menus on,
## nor headless (UiFeel.shown), and nothing at all while a fight is played through to catch up.

const PREVIEW_LOSS := Color(1.0, 0.36, 0.32, 0.9)
const PREVIEW_GAIN := Color(0.55, 0.95, 0.6, 0.75)
## What was just lost: how long it stays whole, and then takes to shrink. It stayed 0.25 until 2026-12-24.
const DRAIN := Color(0.95, 0.8, 0.45, 0.85)
const DRAIN_HOLD := 0.7
const DRAIN_TIME := 0.45
## A mend's stretch filling, brighter than the bar, then fading into it.
const FILL := Color(0.85, 1.0, 0.82, 0.95)
const FILL_TIME := 0.35
const FILL_HOLD := 0.3
## How far a bar shakes, in shares of its own height: SHAKE_LEAST for a scratch, up to SHAKE_MOST for SHAKE_FULL_AT of the bar.
const SHAKE_LEAST := 0.3
const SHAKE_MOST := 0.85
const SHAKE_FULL_AT := 0.3
const SHAKE_SECONDS := 0.35
const SHAKE_SWINGS := 3.0
## The light round a bar that gains: GLOW_RINGS, from the bar out, each GLOW_STEP of its height wide.
const GLOW := Color(0.62, 1.0, 0.66)
const GLOW_RINGS := [0.95, 0.5, 0.2]
const GLOW_STEP := 0.16
const GLOW_SECONDS := 0.9


## Marks the stretch of `bar` that `change` would take off (negative) or put
## back (positive) from `hp`, out of `most`, never past `cap` (their most, when some of the bar is devoured: show_devoured).
static func show_preview(bar: ProgressBar, hp: int, change: int, most: int, cap: int = -1):
	clear_preview(bar)
	if bar == null or change == 0 or most <= 0:
		return
	var after = clampi(hp + change, 0, most if cap < 0 else mini(cap, most))
	var from = float(mini(hp, after)) / float(most)
	var to = float(maxi(hp, after)) / float(most)
	var mark := _strip(bar, "Preview", from, to, PREVIEW_LOSS if change < 0 else PREVIEW_GAIN)
	# A slow pulse, so the prompt's number and the bar are seen to be one thing.
	var pulse := mark.create_tween().set_loops()
	pulse.tween_property(mark, "modulate:a", 0.45, 0.45)
	pulse.tween_property(mark, "modulate:a", 1.0, 0.45)


static func clear_preview(bar: ProgressBar):
	if bar == null:
		return
	var mark = bar.get_node_or_null("Preview")
	if mark != null:
		bar.remove_child(mark)
		mark.queue_free()


## Health fell from `before` to `after`, out of `most`: the stretch where it was left behind on `bar`, and `bar` shaken. Nothing
## when it did not fall.
static func drain(bar: Control, before: int, after: int, most: int):
	if after < before:
		_change(bar, before, after, most)


## Health came back from `before` to `after`, out of `most`: that stretch of `bar` seen filling, and `bar` glowing. Nothing when
## none did.
static func fill(bar: Control, before: int, after: int, most: int):
	if after > before:
		_change(bar, before, after, most)


static func _change(bar: Control, before: int, after: int, most: int):
	if bar == null or most <= 0 or not bar.is_inside_tree() or Net.catching_up():
		return
	var laid = bar.get_node_or_null("Change")
	if laid == null:
		laid = _Laid.new()
		bar.add_child(laid)
		# Under the devoured end and an aimed hit's preview.
		bar.move_child(laid, 0)
	laid.change.goes(before, after, most)
	laid.set_process(true)
	laid.queue_redraw()


## What `bar` shows of its last change, or null if it has never had one.
static func change_on(bar: Control) -> Change:
	var laid = bar.get_node_or_null("Change") if bar != null else null
	return laid.change if laid != null else null


## `bar` is somebody else's now: what it was showing of the last one's health goes.
static func forget(bar: Control):
	var laid = bar.get_node_or_null("Change") if bar != null else null
	if laid != null:
		laid.change = Change.new()


## What has been devoured of their maximum health (Combat "Devouring"), at the end of `bar`: `most` the most they have now,
## `devoured` what has gone from it. The bar is as long as their usual most, the devoured stretch at its end in the board's colour
## for it (CController.HEALTH_BAR_DEVOURED), as the board's bars and the sheet show it (the designer, 2026-12-06: "show the reduced
## max hp on the hp bars of the portraits as well"). Nothing devoured, the bar is their most and the stretch goes. Sets the bar's
## max_value; whatever marks the bar after reads that as the whole of it.
static func show_devoured(bar: ProgressBar, most: int, devoured: int):
	if bar == null:
		return
	most = maxi(most, 1)
	devoured = maxi(devoured, 0)
	bar.max_value = most + devoured
	var gone = bar.get_node_or_null("Devoured")
	if devoured <= 0:
		if gone != null:
			bar.remove_child(gone)
			gone.queue_free()
		return
	if gone == null:
		gone = ColorRect.new()
		gone.name = "Devoured"
		gone.color = CController.HEALTH_BAR_DEVOURED
		gone.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gone.anchor_right = 1.0
		gone.anchor_bottom = 1.0
		bar.add_child(gone)
	gone.anchor_left = float(most) / float(most + devoured)
	gone.offset_left = 0.0
	gone.offset_right = 0.0
	gone.offset_top = 0.0
	gone.offset_bottom = 0.0


static func _strip(bar: ProgressBar, called: String, from: float, to: float, colour: Color) -> ColorRect:
	var strip := ColorRect.new()
	strip.name = called
	strip.color = colour
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.position = Vector2(bar.size.x * from, 0)
	strip.size = Vector2(maxf(bar.size.x * (to - from), 1.0), bar.size.y)
	bar.add_child(strip)
	return strip


## How the health one bar shows has just changed, for whoever draws that bar: `_Laid` over a Control, CController over the board's.
## Kept as shares of the bar and the moments they began, by the clock on the wall: a fast enemy turn does not hurry it past
## anybody, nor does a slowed blow hold it back.
class Change extends RefCounted:
	## A moment so long ago that whatever began at it is over.
	const NEVER := -1000000

	## The stretch lost: the bar's new end, and where the stretch reached as it began to wait.
	var lost := Vector2.ZERO
	var lost_at := NEVER
	## The stretch come back: where it begins and ends, and how far it had filled when the last mend was added to it.
	var back := Vector2.ZERO
	var filled := 0.0
	var back_at := NEVER
	## What the last blow took, for how far it shakes the bar.
	var blow := 0.0
	var blow_at := NEVER


	## Health went from `before` to `now`, out of `most`.
	func goes(before: int, now: int, most: int):
		var whole := float(maxi(most, 1))
		var from := clampf(float(before) / whole, 0.0, 1.0)
		var to := clampf(float(now) / whole, 0.0, 1.0)
		if to < from:
			_loses(from, to)
		elif to > from:
			_gains(from, to)


	func _loses(from: float, to: float):
		# Hit again before the last stretch has gone: one stretch, out to where that one still reaches, and it waits afresh.
		lost = Vector2(to, maxf(from, lost_now().y))
		lost_at = Time.get_ticks_msec()
		blow = from - to
		blow_at = lost_at
		# What had only just come back is not lit once it has gone again.
		back.y = minf(back.y, to)
		filled = minf(filled, to)
		if back.y <= back.x:
			back_at = NEVER


	func _gains(from: float, to: float):
		# Mended again before the last stretch has faded: one stretch, which goes on filling from where it had got to.
		var lit := back_now()
		filled = lit.y if lit.z > 0.0 else from
		back = Vector2(back.x if lit.z > 0.0 else from, to)
		back_at = Time.get_ticks_msec()
		# What a blow left behind is still there only past what has come back, and goes as it was going.
		var left := lost_now()
		if left.y > to:
			lost = Vector2(to, left.y)
			lost_at = maxi(lost_at, back_at - roundi(DRAIN_HOLD * 1000.0))
		else:
			lost_at = NEVER


	## The stretch lost that still shows: from x to y of the bar. Nothing once it has gone.
	func lost_now() -> Vector2:
		var shrunk := (_since(lost_at) - DRAIN_HOLD) / DRAIN_TIME
		if shrunk >= 1.0:
			return Vector2.ZERO
		return Vector2(lost.x, lerpf(lost.y, lost.x, pow(maxf(shrunk, 0.0), 2.0)))


	## The stretch come back, as far as it has filled: from x to y of the bar, z how strongly it shows, 0 once it has faded.
	func back_now() -> Vector3:
		var seconds := _since(back_at)
		var faded := (seconds - FILL_TIME - FILL_HOLD) / FILL_TIME
		if faded >= 1.0:
			return Vector3.ZERO
		var grown := 1.0 - pow(1.0 - minf(seconds / FILL_TIME, 1.0), 2.0)
		return Vector3(back.x, lerpf(filled, back.y, grown), 1.0 - maxf(faded, 0.0))


	## How far to a side a bar `height` high is now, shaken by the last blow.
	func aside(height: float) -> float:
		var t := _since(blow_at) / SHAKE_SECONDS
		if t >= 1.0 or not UiFeel.shown():
			return 0.0
		var far := height * lerpf(SHAKE_LEAST, SHAKE_MOST, clampf(blow / SHAKE_FULL_AT, 0.0, 1.0))
		return sin(t * TAU * SHAKE_SWINGS) * pow(1.0 - t, 2.0) * far * Comfort.share(Comfort.SHAKE)


	## How brightly the bar glows now, 0 to 1: up at once as health comes back, and slowly down.
	func glow() -> float:
		var t := _since(back_at) / GLOW_SECONDS
		if t >= 1.0 or not UiFeel.shown():
			return 0.0
		return minf(t / 0.1, 1.0) * (1.0 - t) * Comfort.share(Comfort.FLASHES)


	## Whether there is anything of it left to see.
	func playing() -> bool:
		return _since(lost_at) < DRAIN_HOLD + DRAIN_TIME or _since(blow_at) < SHAKE_SECONDS \
			or _since(back_at) < maxf(FILL_TIME * 2.0 + FILL_HOLD, GLOW_SECONDS)


	## Draws it over the bar in `rect` of `canvas`: what was lost in `gold`, what has come back, and the glow unless something else
	## lights the bar just now.
	func draw_on(canvas: CanvasItem, rect: Rect2, gold: Color = DRAIN, glows: bool = true):
		var gone := lost_now()
		if gone.y > gone.x:
			canvas.draw_rect(_part(rect, gone.x, gone.y), gold)
		var come := back_now()
		if come.z > 0.0:
			canvas.draw_rect(_part(rect, come.x, come.y), Color(FILL, FILL.a * come.z))
		var light := glow() if glows else 0.0
		if light > 0.0:
			var step := maxf(rect.size.y * GLOW_STEP, 1.0)
			for ring in GLOW_RINGS.size():
				canvas.draw_rect(rect.grow(step * (ring + 0.5)), Color(GLOW, GLOW_RINGS[ring] * light), false, step)


	static func _part(rect: Rect2, from: float, to: float) -> Rect2:
		return Rect2(rect.position + Vector2(rect.size.x * from, 0.0), Vector2(maxf(rect.size.x * (to - from), 1.0), rect.size.y))


	static func _since(at: int) -> float:
		return float(Time.get_ticks_msec() - at) / 1000.0


## A Change laid over a Control's bar, and shaking it. Put there at the bar's first change and idle between them.
class _Laid extends Control:
	var change := Change.new()


	func _init():
		name = "Change"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_preset(Control.PRESET_FULL_RECT)
		# A menu opened in the middle of a shake does not leave the bar hanging to a side.
		process_mode = Node.PROCESS_MODE_ALWAYS


	func _process(_delta: float):
		# The offset transform is only drawn: a container goes on laying the bar out where it belongs.
		var bar: Control = get_parent()
		var aside := change.aside(size.y)
		bar.offset_transform_enabled = aside != 0.0
		bar.offset_transform_position = Vector2(aside, 0.0)
		queue_redraw()
		if not change.playing():
			set_process(false)


	func _draw():
		# A boss's bar already lit green, by what it has eaten (BossBars.flash_health), does not glow as well.
		change.draw_on(self, Rect2(Vector2.ZERO, size), DRAIN, get_parent().get_node_or_null("Lit") == null)
