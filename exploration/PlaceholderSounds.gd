extends RefCounted
class_name PlaceholderSounds
## Short blips made on the spot, standing in for the sounds PictureFeedback has
## no file for yet: a rising note for picking something up, a buzz for the
## wrong item, a little chime for a clue. Nothing to import, nothing shipped -
## and each is gone the moment a real sound goes in its slot.

const RATE := 22050

## Per sound: the notes it is made of, one after another -
## [from Hz, to Hz, seconds, wave, loudness]. Wave is "sine", "square",
## "noise" or "rest".
const RECIPES := {
	"hover": [[1800, 1800, 0.012, "noise", 0.05]],
	"look": [[620, 700, 0.06, "sine", 0.28]],
	"take": [[480, 900, 0.1, "sine", 0.3]],
	"talk": [[520, 520, 0.05, "square", 0.1], [0, 0, 0.03, "rest", 0.0], [640, 640, 0.05, "square", 0.1]],
	"go": [[300, 900, 0.16, "noise", 0.12]],
	"back": [[800, 300, 0.12, "noise", 0.1]],
	"locked": [[190, 170, 0.1, "square", 0.12]],
	"use_right": [[523, 523, 0.07, "sine", 0.3], [659, 659, 0.11, "sine", 0.3]],
	"use_wrong": [[150, 140, 0.16, "square", 0.12]],
	"combine_right": [[523, 523, 0.06, "sine", 0.3], [659, 659, 0.06, "sine", 0.3], [784, 784, 0.13, "sine", 0.3]],
	"combine_wrong": [[220, 180, 0.15, "square", 0.12]],
	"clue": [[880, 880, 0.08, "sine", 0.26], [1320, 1320, 0.18, "sine", 0.2]],
	"deduction": [[523, 523, 0.07, "sine", 0.26], [659, 659, 0.07, "sine", 0.26], [784, 784, 0.07, "sine", 0.26], [1047, 1047, 0.22, "sine", 0.26]],
	"no_deduction": [[440, 440, 0.08, "sine", 0.24], [330, 330, 0.15, "sine", 0.24]],
	"present": [[392, 392, 0.08, "sine", 0.26], [587, 587, 0.17, "sine", 0.26]],
	"dial": [[2600, 1800, 0.018, "noise", 0.2]],
	"pick_up": [[900, 1250, 0.045, "sine", 0.2]],
	"put_down": [[700, 480, 0.05, "sine", 0.2]],
	"snap": [[1600, 1600, 0.02, "square", 0.1], [1000, 1000, 0.05, "sine", 0.24]],
	"solved": [[523, 523, 0.08, "sine", 0.28], [784, 784, 0.08, "sine", 0.28], [1047, 1047, 0.26, "sine", 0.28]],
	"lens": [[320, 900, 0.18, "sine", 0.14]],
	"journal": [[900, 350, 0.11, "noise", 0.1]],
	# A player pinging something for the others (Pings): two bright taps.
	"ping": [[1568, 1568, 0.05, "sine", 0.26], [0, 0, 0.03, "rest", 0.0], [2093, 2093, 0.08, "sine", 0.22]],
	# A foreseen turn changed in a fight (Combat._future_changed): glass going,
	# then a few bright pieces of it.
	"future_changed": [[5200, 2400, 0.07, "noise", 0.22], [2093, 2093, 0.05, "sine", 0.16], [2794, 2794, 0.05, "sine", 0.14],
		[3520, 3520, 0.05, "sine", 0.12], [2637, 2637, 0.12, "sine", 0.1]],
	# A move in a fight, in three (MoveFeel): leaving its user...
	"launch_shot": [[3200, 900, 0.035, "noise", 0.2], [160, 90, 0.05, "sine", 0.22]],
	"launch_spell": [[420, 960, 0.13, "sine", 0.12]],
	"launch_throw": [[700, 1500, 0.09, "noise", 0.09]],
	"launch_roar": [[120, 85, 0.28, "square", 0.08]],
	"launch_puff": [[1400, 500, 0.12, "noise", 0.08]],
	"card_sting": [[110, 55, 0.55, "square", 0.28], [660, 330, 0.4, "sine", 0.18]],
	"card_fall": [[220, 70, 0.8, "sine", 0.3]],
	# ...travelling...
	"travel": [[700, 350, 0.26, "noise", 0.05]],
	"travel_beam": [[220, 230, 0.3, "sine", 0.07]],
	"travel_spray": [[1600, 900, 0.45, "noise", 0.07]],
	# ...and landing, by its element - or a mend, a miss, a graze, an image gone.
	"impact_physical": [[150, 60, 0.08, "sine", 0.3], [900, 300, 0.03, "noise", 0.08]],
	"impact_fire": [[420, 120, 0.16, "noise", 0.16]],
	"impact_water": [[2200, 380, 0.13, "noise", 0.12]],
	"impact_wind": [[800, 1600, 0.13, "noise", 0.08]],
	"impact_earth": [[95, 45, 0.13, "sine", 0.32], [300, 120, 0.06, "noise", 0.14]],
	"impact_poison": [[300, 520, 0.04, "sine", 0.14], [0, 0, 0.02, "rest", 0.0], [340, 600, 0.04, "sine", 0.12],
		[0, 0, 0.02, "rest", 0.0], [380, 680, 0.04, "sine", 0.1]],
	"impact_psychic": [[760, 520, 0.08, "sine", 0.14], [520, 760, 0.08, "sine", 0.12]],
	"impact_plasma": [[4200, 3000, 0.03, "noise", 0.18], [1300, 260, 0.05, "square", 0.06], [3800, 2600, 0.03, "noise", 0.16],
		[0, 0, 0.015, "rest", 0.0], [3400, 2200, 0.05, "noise", 0.12]],
	"impact_ice": [[1760, 1760, 0.05, "sine", 0.16], [2350, 2350, 0.11, "sine", 0.12]],
	"impact_pressure": [[900, 240, 0.09, "noise", 0.1], [120, 42, 0.16, "sine", 0.34]],
	"impact_metal": [[900, 900, 0.03, "square", 0.08], [1320, 1250, 0.16, "sine", 0.16]],
	"impact_acid": [[3200, 2100, 0.26, "noise", 0.07]],
	"impact_idol": [[1047, 1047, 0.12, "sine", 0.16], [1568, 1568, 0.2, "sine", 0.12]],
	"impact_mend": [[523, 784, 0.2, "sine", 0.12]],
	"impact_miss": [[1300, 600, 0.11, "noise", 0.05]],
	"impact_graze": [[200, 120, 0.06, "sine", 0.16]],
	"impact_shatter": [[5200, 2400, 0.06, "noise", 0.16], [2794, 2794, 0.05, "sine", 0.1], [3520, 3520, 0.08, "sine", 0.08]],
	"impact_thud": [[110, 50, 0.12, "sine", 0.32], [400, 150, 0.05, "noise", 0.12]],
	# A belly torn open (MoveFeel.belly_torn): a tearing hiss falling, a wet thump, and what spills.
	"belly_torn": [[3600, 900, 0.14, "noise", 0.2], [130, 55, 0.14, "sine", 0.34], [1400, 300, 0.22, "noise", 0.12]],
	# A blow resisted, and one they are vulnerable to (MoveFeel.resisted, vulnerable).
	"impact_dull": [[95, 70, 0.09, "sine", 0.26], [260, 120, 0.04, "noise", 0.06]],
	"impact_ring": [[1568, 1568, 0.05, "sine", 0.14], [2093, 2093, 0.16, "sine", 0.1], [3136, 3136, 0.2, "sine", 0.05]],
	# A step (Footsteps), and a step that splashes.
	"step": [[160, 90, 0.035, "sine", 0.2], [900, 400, 0.025, "noise", 0.05]],
	"step_wet": [[150, 85, 0.03, "sine", 0.22], [2600, 900, 0.09, "noise", 0.12]],
	# On a map (MapFeel.sound): a door's creak and its coming to rest, something taken, a lamp put out, a wall down, a splash.
	"door_creak": [[210, 320, 0.09, "square", 0.035], [330, 250, 0.08, "square", 0.03]],
	"door_shut": [[120, 60, 0.07, "sine", 0.3], [600, 200, 0.03, "noise", 0.1]],
	"picked_up": [[880, 1320, 0.05, "sine", 0.16], [1760, 1760, 0.05, "sine", 0.1]],
	"lamp_out": [[2400, 700, 0.16, "noise", 0.07]],
	"wall_breaks": [[90, 40, 0.22, "sine", 0.34], [900, 180, 0.3, "noise", 0.2], [300, 90, 0.2, "noise", 0.12]],
	# Something of the map breaking in a fight (Combat "Things that break"): a barrel or a crate, wood splitting.
	"thing_breaks": [[1800, 600, 0.06, "noise", 0.22], [160, 70, 0.12, "sine", 0.26], [700, 250, 0.14, "noise", 0.12]],
	# Ground catching: a soft whoosh that crackles. Put out: a hiss. Water freezing over: a creak and a ring.
	"fire_catches": [[300, 900, 0.22, "noise", 0.12], [2600, 1400, 0.1, "noise", 0.06], [1800, 2400, 0.08, "noise", 0.05]],
	"fire_out": [[5200, 1600, 0.5, "noise", 0.14]],
	"water_freezes": [[420, 880, 0.12, "triangle", 0.08], [1400, 2600, 0.18, "sine", 0.07], [3000, 2400, 0.16, "noise", 0.04]],
	# Ice that will not hold much longer: two creaks. Giving way: a crack and what is under it.
	"ice_cracks": [[900, 500, 0.07, "triangle", 0.1], [0, 0, 0.16, "rest", 0.0], [1500, 600, 0.05, "noise", 0.08], [620, 320, 0.11, "triangle", 0.09]],
	"ice_breaks": [[2200, 900, 0.05, "noise", 0.2], [700, 260, 0.08, "triangle", 0.14], [1600, 500, 0.16, "noise", 0.12], [150, 70, 0.14, "sine", 0.16]],
	# A sluice let go: a long rush of water going down, as long as it is seen to go (SluiceWater). Its lever before it, iron going over,
	# and a grate's own two: the last of it gurgling, and a drip.
	"sluice": [[1500, 2200, 0.5, "noise", 0.1], [2200, 1300, 1.6, "noise", 0.15], [1300, 500, 1.5, "noise", 0.11], [500, 260, 0.6, "noise", 0.05]],
	# A quest, in the corner: begun a rising pair, moved a single tap, settled three up, lost two down, time running out a tick and a tick.
	"quest_begun": [[392, 392, 0.1, "sine", 0.12], [587, 587, 0.22, "sine", 0.12]],
	"quest_moved": [[494, 494, 0.14, "sine", 0.1]],
	"quest_settled": [[392, 392, 0.09, "sine", 0.11], [494, 494, 0.09, "sine", 0.11], [659, 659, 0.3, "sine", 0.12]],
	"quest_lost": [[392, 392, 0.14, "sine", 0.11], [294, 280, 0.34, "sine", 0.11]],
	"quest_warned": [[880, 880, 0.04, "square", 0.05], [0, 0, 0.12, "rest", 0.0], [880, 880, 0.04, "square", 0.05]],
	"lever": [[520, 300, 0.05, "square", 0.07], [0, 0, 0.12, "rest", 0.0], [140, 70, 0.16, "square", 0.1], [900, 300, 0.06, "noise", 0.1]],
	"gurgle": [[170, 330, 0.13, "sine", 0.12], [0, 0, 0.07, "rest", 0.0], [150, 290, 0.12, "sine", 0.1], [0, 0, 0.1, "rest", 0.0],
		[130, 260, 0.14, "sine", 0.09], [0, 0, 0.14, "rest", 0.0], [110, 230, 0.2, "sine", 0.08]],
	"drip": [[900, 1500, 0.03, "sine", 0.12], [0, 0, 0.05, "rest", 0.0], [1300, 1700, 0.025, "sine", 0.04]],
	"water_splash": [[2600, 700, 0.16, "noise", 0.14], [180, 90, 0.06, "sine", 0.12]],
	"voice_tick": [[520, 500, 0.022, "sine", 0.1]],
	"refused": [[196, 150, 0.07, "square", 0.07]],
	"danger": [[72, 52, 0.09, "sine", 0.5], [0, 0, 0.07, "rest", 0.0], [64, 46, 0.12, "sine", 0.38]],
	# Stealth, felt (StealthWatch, Footsteps, HidingSpot): a guard's heavier step, a takedown's muffled thump, a clatter skittering,
	# a bush's rustle, a cupboard's creak, a body's scrape.
	"guard_step": [[125, 70, 0.045, "sine", 0.22], [650, 280, 0.03, "noise", 0.06]],
	"takedown": [[88, 42, 0.16, "sine", 0.36], [320, 110, 0.07, "noise", 0.1]],
	"clatter": [[2300, 1500, 0.035, "noise", 0.12], [0, 0, 0.04, "rest", 0.0], [1900, 1200, 0.03, "noise", 0.08],
		[0, 0, 0.05, "rest", 0.0], [1600, 1000, 0.025, "noise", 0.05]],
	"rustle": [[3400, 1900, 0.24, "noise", 0.05]],
	"creak": [[190, 280, 0.11, "square", 0.03], [280, 220, 0.07, "square", 0.025]],
	"body_drag": [[700, 320, 0.28, "noise", 0.035]],
	# A quick time coming (QuickTime "The wind-up"): a low swell rising into a bright sting.
	"quick_time_comes": [[160, 420, 0.26, "noise", 0.05], [440, 880, 0.12, "sine", 0.12], [1175, 1175, 0.16, "sine", 0.1]],
	# A kind of creature's sheet, opened on it studied for the first time.
	"reveal": [[392, 784, 0.12, "sine", 0.12], [784, 1175, 0.14, "sine", 0.11], [1568, 1568, 0.25, "sine", 0.08]],
	# Wandering (the proposals of 2026-11-19): a secret's chime, a hidden mark's shimmer, a rest's settling breath, Iris's rainbow, a
	# foe's call on seeing you, a climb's scuff, the archive shifting, the dream opening, Lethe's hush, a gate's voice.
	"secret_found": [[660, 660, 0.09, "sine", 0.1], [990, 990, 0.12, "sine", 0.09], [1320, 1320, 0.2, "sine", 0.07]],
	"mark_seen": [[1800, 2400, 0.25, "sine", 0.05], [2400, 3000, 0.3, "sine", 0.03]],
	"rest": [[220, 180, 0.4, "sine", 0.1], [330, 260, 0.5, "sine", 0.06]],
	"rainbow": [[392, 523, 0.1, "sine", 0.1], [523, 659, 0.1, "sine", 0.1], [659, 784, 0.1, "sine", 0.1], [784, 1047, 0.3, "sine", 0.09]],
	"roamer_sees": [[300, 520, 0.12, "square", 0.08], [520, 410, 0.1, "square", 0.06]],
	"climb": [[900, 500, 0.06, "noise", 0.08], [140, 110, 0.05, "sine", 0.12]],
	"shift": [[60, 48, 0.6, "sine", 0.22], [400, 120, 0.5, "noise", 0.04]],
	# The story changing a place (MapChange): a deep groan with stone cracking over it.
	"map_change": [[52, 38, 0.9, "sine", 0.24], [700, 150, 0.7, "noise", 0.06], [2000, 900, 0.09, "noise", 0.05]],
	"dream": [[262, 330, 0.5, "sine", 0.07], [330, 392, 0.5, "sine", 0.07], [392, 523, 0.8, "sine", 0.06]],
	"lethe": [[1200, 300, 0.7, "noise", 0.04], [440, 220, 0.6, "sine", 0.05]],
	"gate_voice": [[110, 110, 0.35, "square", 0.05], [0, 0, 0.08, "rest", 0.0], [110, 98, 0.45, "square", 0.04]],
	# Beds of sound for a place (SoundArea), looped: wind, a city's murmur, drips, the dream's hum, leaves stirring, water running.
	"ambience_wind": [[500, 380, 1.6, "noise", 0.03], [380, 520, 1.6, "noise", 0.03]],
	"ambience_city": [[260, 300, 1.2, "noise", 0.025], [700, 640, 0.9, "noise", 0.012], [300, 260, 1.1, "noise", 0.025]],
	"ambience_drips": [[0, 0, 0.7, "rest", 0.0], [1500, 900, 0.05, "sine", 0.06], [0, 0, 1.1, "rest", 0.0], [1700, 1100, 0.05, "sine", 0.05],
		[0, 0, 0.6, "rest", 0.0]],
	"ambience_dream": [[196, 196, 1.5, "sine", 0.03], [247, 247, 1.5, "sine", 0.03]],
	"ambience_leaves": [[2600, 1900, 1.4, "noise", 0.012], [1900, 2900, 1.1, "noise", 0.016], [2900, 2200, 1.7, "noise", 0.01]],
	"ambience_water": [[900, 1300, 0.9, "noise", 0.02], [1300, 800, 0.8, "noise", 0.022], [800, 900, 1.0, "noise", 0.02]],
	# Steps by what is underfoot (SoundArea's surface).
	"step_stone": [[1400, 600, 0.04, "noise", 0.07], [180, 120, 0.03, "sine", 0.08]],
	"step_wood": [[320, 180, 0.06, "sine", 0.12], [900, 400, 0.03, "noise", 0.05]],
	"step_grass": [[3000, 1800, 0.07, "noise", 0.035]],
	"step_earth": [[115, 70, 0.045, "sine", 0.18], [700, 320, 0.035, "noise", 0.035]],
	"step_leaves": [[3600, 2300, 0.05, "noise", 0.045], [2600, 1500, 0.06, "noise", 0.03]],
	# The card game (SoundBank "The card game"): its cards, its blows and Block, statuses, turns, a fight's opening and close, and
	# the run's rewards, gold, relics, map and rooms. Its fire's crackle and its music have none: silent until filled.
	"card_drawn": [[3200, 2000, 0.05, "noise", 0.06]],
	"card_shuffled": [[2600, 2200, 0.015, "noise", 0.08], [0, 0, 0.02, "rest", 0.0], [2500, 2100, 0.015, "noise", 0.08],
		[0, 0, 0.02, "rest", 0.0], [2400, 2000, 0.015, "noise", 0.08], [0, 0, 0.02, "rest", 0.0], [2300, 1900, 0.015, "noise", 0.08],
		[0, 0, 0.02, "rest", 0.0], [2200, 1800, 0.02, "noise", 0.08]],
	"card_discarded": [[1800, 900, 0.05, "noise", 0.05]],
	"card_exhausted": [[1400, 300, 0.3, "noise", 0.08], [200, 120, 0.1, "sine", 0.06]],
	"card_played_attack": [[900, 300, 0.07, "noise", 0.12], [220, 160, 0.05, "sine", 0.12]],
	"card_played_skill": [[500, 800, 0.08, "sine", 0.12]],
	"card_played_power": [[392, 523, 0.08, "sine", 0.12], [523, 784, 0.14, "sine", 0.11]],
	"card_hover": [[2200, 2200, 0.01, "noise", 0.03]],
	"card_hit": [[150, 60, 0.08, "sine", 0.3], [900, 300, 0.03, "noise", 0.08]],
	"card_hit_heavy": [[110, 40, 0.16, "sine", 0.38], [700, 160, 0.08, "noise", 0.16]],
	"card_block_gained": [[700, 900, 0.04, "square", 0.05], [1200, 1200, 0.08, "sine", 0.12]],
	"card_block_struck": [[900, 900, 0.03, "square", 0.08], [1320, 1250, 0.12, "sine", 0.14]],
	"card_block_broken": [[5200, 2400, 0.06, "noise", 0.16], [2794, 2794, 0.05, "sine", 0.1], [3520, 3520, 0.08, "sine", 0.08]],
	"card_status_good": [[523, 659, 0.06, "sine", 0.12], [784, 784, 0.1, "sine", 0.1]],
	"card_status_bad": [[440, 330, 0.08, "sine", 0.12], [300, 220, 0.1, "square", 0.05]],
	"card_poison": [[300, 520, 0.04, "sine", 0.14], [0, 0, 0.02, "rest", 0.0], [340, 600, 0.04, "sine", 0.12]],
	"card_spines": [[2600, 1800, 0.03, "noise", 0.12], [400, 250, 0.05, "square", 0.06]],
	"card_mend": [[523, 784, 0.2, "sine", 0.12]],
	"card_energy_filled": [[392, 784, 0.16, "sine", 0.12], [1047, 1047, 0.08, "sine", 0.08]],
	"card_enemy_falls": [[220, 70, 0.6, "sine", 0.26]],
	# How enemies choose and their traits (2026-11-27).
	"card_woke": [[180, 420, 0.18, "square", 0.12], [660, 660, 0.06, "sine", 0.1]],
	"card_countdown": [[880, 880, 0.05, "square", 0.08], [0, 0, 0.05, "rest", 0.0], [660, 660, 0.06, "square", 0.08]],
	"card_curled": [[300, 160, 0.12, "noise", 0.12], [700, 700, 0.1, "sine", 0.1]],
	"card_phase": [[110, 55, 0.5, "square", 0.18], [330, 440, 0.3, "sine", 0.12]],
	"card_junk": [[900, 300, 0.1, "noise", 0.08], [240, 200, 0.08, "square", 0.06]],
	"card_stolen": [[1400, 2200, 0.06, "noise", 0.07], [880, 1320, 0.06, "sine", 0.08]],
	"card_summoned": [[200, 520, 0.22, "sine", 0.14], [130, 130, 0.12, "square", 0.06]],
	"card_rose": [[160, 480, 0.3, "sine", 0.14], [480, 640, 0.12, "sine", 0.1]],
	"card_overtime": [[988, 988, 0.08, "square", 0.1], [740, 740, 0.08, "square", 0.1], [494, 494, 0.16, "square", 0.1]],
	# Prometheus's hacking (2026-11-27).
	"card_terminal_beep": [[1320, 1320, 0.04, "square", 0.06], [0, 0, 0.02, "rest", 0.0], [1760, 1760, 0.05, "square", 0.05]],
	"card_code_tick": [[2400, 2400, 0.012, "square", 0.03]],
	"card_glitch": [[3000, 600, 0.05, "noise", 0.1], [180, 120, 0.06, "square", 0.08]],
	"card_scanned": [[400, 1600, 0.18, "sine", 0.1], [1600, 1600, 0.05, "square", 0.05]],
	"card_choked": [[220, 90, 0.25, "noise", 0.14], [160, 110, 0.2, "square", 0.1]],
	"card_trace_rose": [[660, 880, 0.06, "square", 0.06], [880, 880, 0.06, "square", 0.05]],
	"card_fragment": [[523, 1046, 0.2, "sine", 0.12], [1318, 1318, 0.1, "sine", 0.1], [1568, 1568, 0.18, "sine", 0.1]],
	# The designer's "try them all" (2026-11-27): Tethers, the Message, the Blessings.
	"card_tether_tied": [[300, 900, 0.12, "sine", 0.12], [900, 900, 0.06, "square", 0.05]],
	"card_tether_frayed": [[1200, 700, 0.06, "noise", 0.05]],
	"card_tether_snapped": [[1800, 200, 0.12, "noise", 0.14], [200, 120, 0.1, "square", 0.08]],
	"card_tether_cut": [[2400, 400, 0.08, "noise", 0.12], [400, 300, 0.06, "square", 0.06]],
	"card_message_grows": [[440, 440, 0.12, "sine", 0.12], [554, 554, 0.12, "sine", 0.1], [659, 659, 0.24, "sine", 0.1]],
	"card_truth_spoken": [[220, 220, 0.3, "sine", 0.16], [330, 330, 0.3, "sine", 0.14], [440, 440, 0.5, "sine", 0.14]],
	"card_blessing": [[784, 1046, 0.3, "sine", 0.14], [1318, 1318, 0.3, "sine", 0.1]],
	"card_end_turn": [[600, 400, 0.06, "sine", 0.12]],
	"card_your_turn": [[523, 523, 0.07, "sine", 0.12], [784, 784, 0.12, "sine", 0.1]],
	"card_enemy_turn": [[330, 330, 0.08, "square", 0.06], [262, 262, 0.14, "square", 0.05]],
	"card_fight_begins": [[110, 55, 0.4, "square", 0.12], [440, 330, 0.3, "sine", 0.1]],
	"card_elite_arrives": [[98, 49, 0.5, "square", 0.16], [330, 220, 0.4, "sine", 0.12]],
	"card_boss_arrives": [[82, 41, 0.7, "square", 0.2], [220, 110, 0.6, "sine", 0.16], [55, 40, 0.5, "sine", 0.2]],
	"card_fight_won": [[523, 523, 0.08, "sine", 0.28], [659, 659, 0.08, "sine", 0.28], [784, 784, 0.08, "sine", 0.28],
		[1047, 1047, 0.3, "sine", 0.26]],
	"card_fight_lost": [[392, 370, 0.3, "sine", 0.2], [330, 311, 0.3, "sine", 0.18], [262, 220, 0.6, "sine", 0.16]],
	"card_reward_turned": [[1800, 1200, 0.04, "noise", 0.06], [880, 880, 0.05, "sine", 0.08]],
	"card_reward_rare": [[784, 784, 0.07, "sine", 0.14], [1047, 1047, 0.07, "sine", 0.14], [1568, 1568, 0.25, "sine", 0.12]],
	"card_taken": [[880, 1320, 0.05, "sine", 0.16], [1760, 1760, 0.05, "sine", 0.1]],
	"card_gold": [[2093, 2093, 0.03, "sine", 0.1], [2637, 2637, 0.05, "sine", 0.08]],
	"card_gold_spent": [[2637, 2637, 0.03, "sine", 0.08], [2093, 2093, 0.05, "sine", 0.1]],
	"card_relic_gained": [[523, 523, 0.08, "sine", 0.14], [784, 784, 0.08, "sine", 0.14], [1175, 1175, 0.22, "sine", 0.12]],
	"card_relic_used": [[1320, 1320, 0.05, "sine", 0.1], [1760, 1760, 0.08, "sine", 0.08]],
	"card_map_step": [[160, 110, 0.04, "sine", 0.14], [700, 400, 0.02, "noise", 0.04]],
	"card_room_entered": [[300, 900, 0.16, "noise", 0.08]],
	"card_chest_opened": [[210, 320, 0.09, "square", 0.04], [784, 784, 0.07, "sine", 0.12], [1175, 1175, 0.2, "sine", 0.1]],
	"card_upgraded": [[880, 880, 0.04, "square", 0.06], [1320, 1320, 0.06, "sine", 0.12], [1760, 1760, 0.14, "sine", 0.1]],
	"card_removed": [[1400, 200, 0.35, "noise", 0.08]],
	"card_text_tick": [[520, 500, 0.022, "sine", 0.1]],
}

static var _made := {}
static var _silent: AudioStreamWAV = null


## A moment of nothing, for a stand-in a release keeps quiet.
static func _silence() -> AudioStreamWAV:
	if _silent == null:
		_silent = AudioStreamWAV.new()
		_silent.format = AudioStreamWAV.FORMAT_16_BITS
		_silent.mix_rate = RATE
		var data := PackedByteArray()
		data.resize(64)
		_silent.data = data
	return _silent


## The blip for `event`, made once and kept. A plain click for anything without
## a recipe.
static func make(event: String) -> AudioStreamWAV:
	# A release build plays no stand-in but the few it keeps (Release.STAND_INS_KEPT).
	if Release.silences(event):
		return _silence()
	if _made.has(event):
		return _made[event]
	var notes: Array = RECIPES.get(event, [[700, 700, 0.03, "sine", 0.2]])
	var data := PackedByteArray()
	var noise := RandomNumberGenerator.new()
	noise.seed = hash(event)
	for note in notes:
		var count := int(RATE * float(note[2]))
		var phase := 0.0
		var held := 0.0
		for i in count:
			var t := float(i) / maxf(count - 1, 1)
			var hz := lerpf(float(note[0]), float(note[1]), t)
			phase += TAU * hz / RATE
			var value := 0.0
			match note[3]:
				"sine":
					value = sin(phase)
				"square":
					value = 1.0 if sin(phase) >= 0.0 else -1.0
				"noise":
					# Held for a stretch set by the pitch, so a higher "note"
					# is a finer hiss.
					if fmod(phase, TAU) < TAU * hz / RATE or i == 0:
						held = noise.randf_range(-1.0, 1.0)
					value = held
			# In and out over a few milliseconds, so no note starts or stops
			# with a click of its own.
			var edge := minf(minf(float(i), float(count - i)) / (RATE * 0.004), 1.0)
			var sample := int(clampf(value * float(note[4]) * edge, -1.0, 1.0) * 32767.0)
			data.append(sample & 0xFF)
			data.append((sample >> 8) & 0xFF)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = data
	_made[event] = stream
	return stream
