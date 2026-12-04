extends RefCounted
## How the darkness over what the party has not seen looks (HiddenPlaces "The look of the dark"), by the place, the hour and the
## weather. The designer, 2026-12-04, of the seven proposals that day: "These all sound good, build them all. 6 is mostly
## experimental" (6 is HiddenPlaces.remembered_as_memory). No class_name: preloaded by HiddenPlaces, so nothing has to be scanned
## by the editor first. Nothing here rolls or decides anything: it only says what to draw. Every number is a PROPOSAL.
##
## 1. The colour comes from the place and the hour. Under the open sky it is a pale haze by day, plum at dusk and blue-black at
##    night, from the sky's own tone (which carries the place's Sky Tint). Indoors it is a warm brown-black, underground a cold slate.
## 2. Thick weather is the veil itself: sand, fog, snow, rain and ash colour it, and what falls is drawn over it (LightView.SKY_Z).
## 3. It moves: a grain inside it, drifting with the wind (haze, sand, fog, snow, ash, dust indoors), or a cave's rock, still.
## 4. Its edge has a character: torn downwind in sand and snow, billowing in fog, warm where a lamp's light meets it.
## 5. Cold gives it a frosted rim, glints and a low mist curling out of it. Heat makes its edge waver.
## 7. A map, or part of one, can have a look of its own (HiddenPlaces.dark_look, AmbientArea.dark_look), and say whether it is cold or
##    warm (MapSetup.feels, AmbientArea.feels).
##
## A look is a Dictionary: "deep" (over what was never seen), "veil" (over what was seen, out of sight now), "grain", "grain_tone",
## "grain_scale" (world pixels a grain), "way" (a unit vector), "speed" (pixels a second along it), "stretch" (how much longer than
## wide a grain is, along the way), "tear", "breathe", "rim", "rim_amount", "glints", "floor_mist", "shimmer", "lamp_edge",
## "memory_tint". Each amount is 0 to 1.

## Appended only: stored by number (HiddenPlaces.dark_look, AmbientArea.dark_look).
enum Look { AUTOMATIC, PLAIN, STREET, SANDSTORM, FOG, COLD_CAVE, WARM_INTERIOR }
## Appended only: stored by number (MapSetup.feels, AmbientArea.feels).
enum Feels { AUTOMATIC, COLD, WARM, NEITHER }

## Under the open sky: a haze by day, multiplied by the sky's tone; plum at dusk, by how warm the tone is; ink at night.
const DAY_HAZE := Color(0.46, 0.5, 0.57)
const DUSK_PLUM := Color(0.2, 0.085, 0.13)
const NIGHT_INK := Color(0.028, 0.034, 0.08)
## The sky's light (Light.sky's "amount") at which the haze starts giving way to the evening's dark, and by which it has.
const EVENING_FROM := 0.97
const EVENING_DOWN := 0.8
## Indoors and underground.
const INDOORS := Color(0.08, 0.055, 0.04)
const INDOOR_DUST := Color(0.3, 0.22, 0.15)
const CAVE := Color(0.03, 0.038, 0.052)
const CAVE_ROCK := Color(0.11, 0.125, 0.15)
const LAVA_CAVE := Color(0.075, 0.035, 0.022)
## The weather's own, by day and by night.
const FOG_DAY := Color(0.72, 0.75, 0.79)
const FOG_NIGHT := Color(0.16, 0.18, 0.24)
const SAND_DAY := Color(0.7, 0.48, 0.24)
const SAND_NIGHT := Color(0.2, 0.13, 0.08)
const SAND_LIGHT := Color(0.93, 0.74, 0.46)
const SNOW_DAY := Color(0.8, 0.84, 0.9)
const SNOW_NIGHT := Color(0.15, 0.18, 0.27)
const RAIN_GREY := Color(0.3, 0.33, 0.38)
const ASH_GREY := Color(0.3, 0.28, 0.27)
const ASH_LIGHT := Color(0.55, 0.52, 0.5)
## Cold's rim, its glints and its mist; and the ember of a warm cave.
const FROST := Color(0.62, 0.8, 1.0)
const EMBER := Color(1.0, 0.42, 0.12)
## What a memory is tinted (HiddenPlaces.remembered_as_memory): sepia outdoors and indoors, a cold blue underground.
const SEPIA := Color(0.9, 0.8, 0.66)
const COLD_MEMORY := Color(0.68, 0.76, 0.88)

## How fast the grain drifts with no wind, and with the strongest, in world pixels a second.
const STILL_DRIFT := 8.0
const WIND_DRIFT := 240.0


## A look with nothing to it yet: black, still.
static func quiet() -> Dictionary:
	return {"deep": Color.BLACK, "veil": Color.BLACK, "grain": 0.0, "grain_tone": Color.BLACK, "grain_scale": 600.0,
		"way": Vector2.RIGHT, "speed": 0.0, "stretch": 1.0, "tear": 0.0, "breathe": 0.0, "rim": FROST, "rim_amount": 0.0,
		"glints": 0.0, "floor_mist": 0.0, "shimmer": 0.0, "lamp_edge": 0.0, "memory_tint": SEPIA}


## The Plain look: one colour each, nothing else (HiddenPlaces' Never Seen and Out Of Sight, as it was before 2026-12-04).
static func plain(never_seen: Color, out_of_sight: Color) -> Dictionary:
	var look := quiet()
	look.deep = Color(never_seen, 1.0)
	look.veil = Color(out_of_sight, 1.0)
	look.grain_tone = look.deep
	return look


## How far into the dark of the night `sky` is (Light.sky), 0 by day to 1: as LightView._night_share has it. Indoors and underground
## (no sky of their own), 1.
static func night_share(sky: Dictionary) -> float:
	var amount := float(sky.get("amount", -1.0))
	if amount < 0.0:
		return 1.0
	return clampf((0.8 - amount) / 0.34, 0.0, 1.0)


## Cold, warm or neither, of `feels` as set (Feels) in `ambient` (Light.Ambient) under `sky` with `lying` on the ground
## (Light.ground). Automatic: under the open sky by the weather (Light.cold, Light.hot); indoors warm; underground cold.
static func feels_of(feels: int, ambient: int, sky: Dictionary, lying: Dictionary) -> int:
	if feels != Feels.AUTOMATIC:
		return feels
	match ambient:
		Light.Ambient.INTERIOR:
			return Feels.WARM
		Light.Ambient.UNDERGROUND:
			return Feels.COLD
	if Light.cold(sky, lying):
		return Feels.COLD
	if Light.hot(sky):
		return Feels.WARM
	return Feels.NEITHER


## The look `look` (Look) in a place of `ambient` that feels `feels` as set (Feels), under the open sky's `sky` with `lying` on the
## ground, the wind blowing `wind` (Campaign.wind_now). A named look stands in for what it names - its place, its weather, its
## cold - and the hour still has its say. Plain is HiddenPlaces' to make (`plain`).
static func of(look: int, ambient: int, feels: int, sky: Dictionary, lying: Dictionary, wind: Vector2i) -> Dictionary:
	var place := ambient
	var weather := sky.duplicate()
	match look:
		Look.STREET:
			place = Light.Ambient.OUTDOORS
			_calm(weather)
		Look.SANDSTORM:
			place = Light.Ambient.OUTDOORS
			_calm(weather)
			weather["sand"] = 1.0
			weather["wind"] = 1.0
		Look.FOG:
			place = Light.Ambient.OUTDOORS
			_calm(weather)
			weather["mist"] = 1.0
		Look.COLD_CAVE:
			place = Light.Ambient.UNDERGROUND
			feels = Feels.COLD
		Look.WARM_INTERIOR:
			place = Light.Ambient.INTERIOR
			feels = Feels.WARM
	if place != Light.Ambient.INTERIOR and place != Light.Ambient.UNDERGROUND:
		place = Light.Ambient.OUTDOORS
	return automatic(place, weather if place == Light.Ambient.OUTDOORS else {}, feels_of(feels, place, weather, lying), wind)


## A sky with no weather in it.
static func _calm(sky: Dictionary):
	for key in ["mist", "sand", "snow", "rain", "hail", "ash", "shimmer", "wind"]:
		sky[key] = 0.0


## The look of `ambient` (Light.Ambient) under `sky` (Light.sky, its weather and all; nothing indoors or underground), feeling
## `feels` (COLD, WARM or NEITHER, from feels_of), the wind blowing `wind`.
static func automatic(ambient: int, sky: Dictionary, feels: int, wind: Vector2i) -> Dictionary:
	var look := quiet()
	look.way = Vector2(wind).normalized() if wind != Vector2i.ZERO else Vector2.RIGHT
	match ambient:
		Light.Ambient.INTERIOR:
			_indoors(look)
		Light.Ambient.UNDERGROUND:
			_underground(look)
		_:
			_outdoors(look, sky)
	match feels:
		Feels.COLD:
			_cold(look, ambient)
		Feels.WARM:
			_warm(look, ambient)
	return look


## Under the open sky (1, 2, 3, 4): the hour's colour, then whatever weather there is laid over it, the thickest showing most.
static func _outdoors(look: Dictionary, sky: Dictionary):
	var tone: Color = sky.get("tone", Color.WHITE)
	var night := night_share(sky)
	var warmth := clampf((tone.r - tone.b) * 2.0, 0.0, 1.0)
	var day := Color(DAY_HAZE.r * tone.r, DAY_HAZE.g * tone.g, DAY_HAZE.b * tone.b)
	# The evening comes in as the light falls, before the night does: by the start of dusk (Light's amount 0.84) the dark is nearly
	# down, plum by the sunset's warmth, ink by a cool sky (an early morning is lit as dusk is, and looks it, bluer).
	var evening := maxf(smoothstep(0.1, 0.85, night), smoothstep(EVENING_FROM, EVENING_DOWN, float(sky.get("amount", 0.0))))
	var deep: Color = day.lerp(NIGHT_INK.lerp(DUSK_PLUM, warmth), evening)
	var wind := clampf(float(sky.get("wind", 0.0)), 0.0, 1.0)
	look.grain = 0.12
	look.grain_tone = deep.lightened(0.16)
	look.grain_scale = 900.0
	look.speed = lerpf(STILL_DRIFT, WIND_DRIFT * 0.3, wind)
	look.stretch = 1.6 + wind
	look.lamp_edge = night
	look.memory_tint = SEPIA.lerp(Color(tone.r, tone.g, tone.b), 0.35)
	# Fog: the veil is the fog, billowing at its edge.
	var mist := clampf(float(sky.get("mist", 0.0)), 0.0, 1.0)
	if mist > 0.0:
		var fog: Color = FOG_DAY.lerp(FOG_NIGHT, night)
		deep = deep.lerp(fog, mist)
		look.grain = lerpf(look.grain, 0.45, mist)
		look.grain_tone = look.grain_tone.lerp(fog.lightened(0.22), mist)
		look.grain_scale = lerpf(look.grain_scale, 1500.0, mist)
		look.breathe = 0.9 * mist
	# Rain: greyer, in streaks leaning with the wind.
	var rain := clampf(float(sky.get("rain", 0.0)) + float(sky.get("hail", 0.0)) * 0.8, 0.0, 1.0)
	if rain > 0.0:
		deep = deep.lerp(RAIN_GREY.lerp(NIGHT_INK, night), rain * 0.45)
		look.grain = maxf(look.grain, 0.25 * rain)
		look.grain_tone = look.grain_tone.lerp(RAIN_GREY.lightened(0.2).lerp(FOG_NIGHT, night), rain * 0.5)
		look.way = Vector2(look.way.x * 0.35, 1.0).normalized()
		look.speed = maxf(look.speed, 320.0 * rain)
		look.stretch = maxf(look.stretch, 1.0 + 6.0 * rain)
		look.grain_scale = lerpf(look.grain_scale, 260.0, rain)
	# Ash: grey, with flecks drifting.
	var ash := clampf(float(sky.get("ash", 0.0)), 0.0, 1.0)
	if ash > 0.0:
		deep = deep.lerp(ASH_GREY.lerp(NIGHT_INK, night * 0.7), ash * 0.7)
		look.grain = maxf(look.grain, 0.35 * ash)
		look.grain_tone = look.grain_tone.lerp(ASH_LIGHT.darkened(night * 0.6), ash)
		look.grain_scale = lerpf(look.grain_scale, 380.0, ash)
	# Snow falling, a blizzard most of all: white, swirling, torn by the wind.
	var snow := clampf(float(sky.get("snow", 0.0)), 0.0, 1.0) * (0.55 + 0.45 * wind)
	if snow > 0.0:
		var white: Color = SNOW_DAY.lerp(SNOW_NIGHT, night)
		deep = deep.lerp(white, snow)
		look.grain = lerpf(look.grain, 0.45, snow)
		look.grain_tone = look.grain_tone.lerp(white.lightened(0.3), snow)
		look.grain_scale = lerpf(look.grain_scale, 420.0, snow)
		look.tear = maxf(look.tear, 0.6 * snow * wind)
	# Sand: the storm itself, ochre, streaming downwind, its edge torn to streaks.
	var sand := clampf(float(sky.get("sand", 0.0)), 0.0, 1.0)
	if sand > 0.0:
		deep = deep.lerp(SAND_DAY.lerp(SAND_NIGHT, night), sand)
		look.grain = lerpf(look.grain, 0.6, sand)
		look.grain_tone = look.grain_tone.lerp(SAND_LIGHT.lerp(SAND_NIGHT.lightened(0.25), night), sand)
		look.grain_scale = lerpf(look.grain_scale, 520.0, sand)
		look.stretch = lerpf(look.stretch, 6.0, sand)
		look.tear = maxf(look.tear, 0.9 * sand)
		look.memory_tint = look.memory_tint.lerp(SAND_LIGHT, sand * 0.5)
	if wind > 0.0 and (snow > 0.0 or sand > 0.0):
		look.speed = maxf(look.speed, WIND_DRIFT * wind)
	look.shimmer = clampf(float(sky.get("shimmer", 0.0)), 0.0, 1.0)
	look.deep = deep
	look.veil = deep


## Indoors: warm brown-black, dust drifting slowly, a lamp's warmth at its edge.
static func _indoors(look: Dictionary):
	look.deep = INDOORS
	look.veil = INDOORS
	look.grain = 0.16
	look.grain_tone = INDOOR_DUST
	look.grain_scale = 320.0
	look.speed = 6.0
	look.lamp_edge = 0.9
	look.memory_tint = SEPIA


## Underground: cold slate, the rock's grain in it lying in strata, still.
static func _underground(look: Dictionary):
	look.deep = CAVE
	look.veil = CAVE
	look.grain = 0.3
	look.grain_tone = CAVE_ROCK
	look.grain_scale = 240.0
	look.way = Vector2.RIGHT
	look.speed = 0.0
	look.stretch = 2.2
	look.lamp_edge = 1.0
	look.memory_tint = COLD_MEMORY


## Cold (5): a frosted rim, glints in it and a low mist curling out, the dark itself bluer. Less of each under the open sky.
static func _cold(look: Dictionary, ambient: int):
	var open := ambient != Light.Ambient.INTERIOR and ambient != Light.Ambient.UNDERGROUND
	look.rim = FROST
	look.rim_amount = 0.3 if open else 0.5
	look.glints = 0.4 if open else 0.7
	look.floor_mist = 0.3 if open else 0.55
	var cool := Vector3(0.93, 0.97, 1.06) if open else Vector3(0.85, 0.95, 1.2)
	for key in ["deep", "veil"]:
		var colour: Color = look[key]
		look[key] = Color(colour.r * cool.x, colour.g * cool.y, minf(colour.b * cool.z + 0.012, 1.0))
	look.memory_tint = look.memory_tint.lerp(COLD_MEMORY, 0.6)


## Warm (5): under the open sky the heat makes the edge waver; indoors a lamp's warmth shows more; underground, embers at its rim and
## the air wavering, as in a cave with fire in it.
static func _warm(look: Dictionary, ambient: int):
	match ambient:
		Light.Ambient.INTERIOR:
			look.lamp_edge = 1.0
		Light.Ambient.UNDERGROUND:
			look.deep = LAVA_CAVE
			look.veil = LAVA_CAVE
			look.grain_tone = CAVE_ROCK.lerp(EMBER, 0.15)
			look.rim = EMBER
			look.rim_amount = 0.3
			look.shimmer = maxf(look.shimmer, 0.5)
			look.memory_tint = SEPIA
		_:
			look.shimmer = maxf(look.shimmer, 0.4)


## The numbers of a look a shader takes, per slot: [deep (rgb, grain), veil (rgb, memory), grain_tone (rgb, scale), way (x, y, speed,
## stretch), rim (rgb, amount), extras (tear, breathe, glints, floor_mist), more (shimmer, lamp_edge, 0, 0), memory_tint (rgb, 0)].
static func packed(look: Dictionary) -> Array:
	var deep: Color = look.deep
	var veil: Color = look.veil
	var tone: Color = look.grain_tone
	var way: Vector2 = look.way
	var rim: Color = look.rim
	var tint: Color = look.memory_tint
	return [Vector4(deep.r, deep.g, deep.b, look.grain), Vector4(veil.r, veil.g, veil.b, 0.0),
		Vector4(tone.r, tone.g, tone.b, look.grain_scale), Vector4(way.x, way.y, look.speed, look.stretch),
		Vector4(rim.r, rim.g, rim.b, look.rim_amount), Vector4(look.tear, look.breathe, look.glints, look.floor_mist),
		Vector4(look.shimmer, look.lamp_edge, 0.0, 0.0), Vector4(tint.r, tint.g, tint.b, 0.0)]
