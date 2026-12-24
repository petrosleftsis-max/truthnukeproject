extends PanelContainer
## One party member's portrait: in the column down the left of the HUD, and the
## large one beside the skills. The face on top, and who it is and how they are
## doing written underneath it rather than across the art.

## Health bar colours, matching the turn queue and the battle selector's party
## panel - amber below a third, so a bar means the same thing everywhere it
## appears.
const HEALTH_FULL := Color("6fb26a")
const HEALTH_HURT := Color("c8913f")
const HURT_BELOW := 0.34

var _hp := -1

## The gold the map rings somebody in while their portrait is pointed at: the
## portrait lights up in the same colour, so the two read as one.
const HOVER_EDGE := Color(1.0, 0.84, 0.35, 0.95)

## Whether it lights up under the cursor. Only the party column's portraits
## do - those are the ones a click does something with; the big one beside the
## skills is the one acting, not a button.
var lights_on_hover := false:
	set(value):
		lights_on_hover = value
		if not value:
			_light(false)


## Asked for the tooltip each time one is about to show, so it can say what a
## click on the portrait would do right now. Unset, it is tooltip_text.
var tip_source: Callable


func _ready():
	mouse_entered.connect(func(): _light(lights_on_hover))
	mouse_exited.connect(_light.bind(false))


func _get_tooltip(_at_position: Vector2) -> String:
	var words: String = tip_source.call() if tip_source.is_valid() else tooltip_text
	if _held.has("clock"):
		words += "\n%s · %s" % [_held.name,Combat.Grove.live_detail(_held,_in_fight)]
	return words.strip_edges() if _held.has("clock") else words


## Whether it is lit up under the cursor right now.
func is_lit() -> bool:
	return has_theme_stylebox_override("panel")


func _light(on: bool):
	remove_theme_stylebox_override("panel")
	if not on:
		return
	var base := get_theme_stylebox("panel")
	if base is SkyLook.SkyPanel:
		# The interface's night (SkyLook): ringed in the gold rather than an edge recoloured.
		add_theme_stylebox_override("panel", (base as SkyLook.SkyPanel).lit(HOVER_EDGE))
		return
	var lit: StyleBox = base.duplicate() if base != null else StyleBoxFlat.new()
	if lit is StyleBoxFlat:
		lit.border_color = HOVER_EDGE
		lit.set_border_width_all(2)
		lit.bg_color = lit.bg_color.lightened(0.08)
	add_theme_stylebox_override("panel", lit)


func set_icon(texture: Texture2D):
	$Layout/Icon.texture = texture


## Who this is, under the face. Empty hides the line.
func set_name_text(text: String):
	if $Layout/Name.text != text:
		_forget_health()
	$Layout/Name.text = text
	$Layout/Name.visible = text != ""


## The id of whose portrait this is, for one that goes from hand to hand: the big one beside the moves. By id, since two Gnawers
## in turn share a name.
var _whose := -1


func show_whose(id: int):
	if id != _whose:
		_forget_health()
	_whose = id


## Somebody else's portrait now: their health is not counted to from the last one's, nor shown as lost or come back.
func _forget_health():
	_hp = -1
	UiFeel.forget_number($Layout/HealthText)
	HealthBarMarks.forget($Layout/Health)


## Their health's numbers while some of their most is devoured: red, as the sheet writes a lowered most.
const DEVOURED_TEXT := Color("e07070")
## Their most health as last told, the bar's end but for what is devoured.
var _most := -1


## The numbers and a bar underneath them. The numbers alone were exact but
## needed reading; the bar is the one that survives being glanced at while
## something else has your attention.
func set_health(hp: int, hp_max: int, overheal: int = 0, devoured: int = 0):
	var bar: ProgressBar = $Layout/Health
	# Overheal (Combat.overheal) after it, as what is taken first.
	# Counted to, not jumped to (UiFeel "Numbers that count"); written at once the first time and for somebody new.
	var after := " +%d" % overheal if overheal > 0 else ""
	UiFeel.count_to($Layout/HealthText, hp, func(shown: int) -> String: return "%d/%d" % [shown, hp_max] + after)
	# What has been devoured of their most, at the bar's end (HealthBarMarks.show_devoured): the bar as long as it usually is.
	var whole := maxi(hp_max, 1) + maxi(devoured, 0)
	if _hp > hp:
		HealthBarMarks.drain(bar, _hp, hp, whole)
	elif _hp < hp and _hp >= 0:
		# From nothing too: stood back up, it fills from the start.
		HealthBarMarks.fill(bar, _hp, hp, whole)
	_hp = hp
	HealthBarMarks.show_devoured(bar, hp_max, devoured)
	_most = maxi(hp_max, 1)
	if devoured > 0:
		$Layout/HealthText.add_theme_color_override("font_color", DEVOURED_TEXT)
	elif $Layout/HealthText.has_theme_color_override("font_color"):
		$Layout/HealthText.remove_theme_color_override("font_color")
	bar.value = clampi(hp, 0, maxi(hp_max, 1))
	var fill := bar.get_theme_stylebox("fill") as StyleBoxFlat
	if fill == null:
		return
	var fraction = 0.0 if hp_max <= 0 else float(hp) / float(hp_max)
	fill.bg_color = HEALTH_FULL if fraction > HURT_BELOW else HEALTH_HURT


## The tether a spell of theirs is held by (Combat "Tethers"): a thin violet
## bar under the health, there only while they hold one - `most` 0 for none.
const TETHER := Color("9d7fe0")

var _held := {}
var _in_fight := true

func set_tether(value: float, most: float, current: Dictionary = {}, tactical := true):
	_held = current
	_in_fight = tactical
	var bar := get_node_or_null("Layout/Tether") as ProgressBar
	if most <= 0.0:
		if bar != null:
			bar.visible = false
		return
	if bar == null:
		bar = ProgressBar.new()
		bar.name = "Tether"
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 6)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var fill := StyleBoxFlat.new()
		fill.bg_color = TETHER
		bar.add_theme_stylebox_override("fill", fill)
		var back := StyleBoxFlat.new()
		back.bg_color = Color(0.1, 0.08, 0.15, 0.85)
		bar.add_theme_stylebox_override("background", back)
		$Layout.add_child(bar)
		$Layout.move_child(bar, $Layout/Health.get_index() + 1)
	bar.visible = true
	bar.max_value = most
	bar.value = clampf(value, 0.0, most)


## What an aimed skill would do to them - see HealthBarMarks.
func show_change(change: int):
	var bar: ProgressBar = $Layout/Health
	HealthBarMarks.show_preview(bar, int(bar.value), change, int(bar.max_value), _most)


func clear_change():
	HealthBarMarks.clear_preview($Layout/Health)
