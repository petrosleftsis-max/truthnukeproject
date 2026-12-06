class_name HealthBarMarks
## Two marks laid over a health bar, for the turn queue's faces and the party's
## portraits alike.
##
## The preview: while a skill is being aimed, the stretch of the bar the hit
## would take away, so the damage is seen where the health is rather than only
## read off a prompt. And the drain: when health is lost, the bar drops at once
## - its value always says exactly what is left - and a strip where the lost
## health was fades back to the new end over a moment, so a hit reads as a hit
## rather than a number changing.

const PREVIEW_LOSS := Color(1.0, 0.36, 0.32, 0.9)
const PREVIEW_GAIN := Color(0.55, 0.95, 0.6, 0.75)
const DRAIN := Color(0.95, 0.8, 0.45, 0.85)
const DRAIN_HOLD := 0.25
const DRAIN_TIME := 0.45
## A mend's stretch filling, brighter than the bar, then fading into it.
const FILL := Color(0.85, 1.0, 0.82, 0.95)
const FILL_TIME := 0.35
const FILL_HOLD := 0.3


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


## Health fell from `before` to `after`, out of `most`: the strip where it was,
## fading down to the new end of the bar.
static func drain(bar: ProgressBar, before: int, after: int, most: int):
	if bar == null or after >= before or most <= 0 or not bar.is_inside_tree():
		return
	var old = bar.get_node_or_null("Drain")
	if old != null:
		bar.remove_child(old)
		old.queue_free()
	var from = float(clampi(after, 0, most)) / float(most)
	var to = float(clampi(before, 0, most)) / float(most)
	var strip := _strip(bar, "Drain", from, to, DRAIN)
	var tween := strip.create_tween()
	tween.tween_interval(DRAIN_HOLD)
	tween.tween_property(strip, "size:x", 0.0, DRAIN_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(strip.queue_free)


## Health came back from `before` to `after`, out of `most`: the bar's value is
## the new one at once, as for a loss, and the stretch that came back is seen
## filling - brighter than the rest - and fading into it (MoveFeel).
static func fill(bar: ProgressBar, before: int, after: int, most: int):
	if bar == null or after <= before or most <= 0 or not bar.is_inside_tree():
		return
	var old = bar.get_node_or_null("Fill")
	if old != null:
		bar.remove_child(old)
		old.queue_free()
	var from = float(clampi(before, 0, most)) / float(most)
	var to = float(clampi(after, 0, most)) / float(most)
	var strip := _strip(bar, "Fill", from, to, FILL)
	var width := strip.size.x
	strip.size.x = 1.0
	var tween := strip.create_tween()
	tween.tween_property(strip, "size:x", width, FILL_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_interval(FILL_HOLD)
	tween.tween_property(strip, "modulate:a", 0.0, FILL_TIME)
	tween.tween_callback(strip.queue_free)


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
