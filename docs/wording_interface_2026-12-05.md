# The interface's words, 2026-12-05

**Since 26 December the game says "speed" where a row here says "movement"** for how far somebody can walk. The rows are as they stood
then; [the register](wording_authorship.md#26-december--speed-and-their-texts-corrected) names the ones that changed.

The interface's words added since (the rebuilt glossary's, the target picker's, the sheet's devoured health) are in
[wording_2026-12-04.md](wording_2026-12-04.md), sections 10 and 12; the line numbers below are as they were on 2026-12-05.

The second companion to [wording_2026-12-04.md](wording_2026-12-04.md); the first,
[wording_everything_2026-12-05.md](wording_everything_2026-12-05.md), has the moves, items, creatures and the rest of the data.
This one has every string the interface's code in `ui/` writes itself: the fight's HUD, the aim prompt and the tooltips, the
character sheet, the codex and the journal, the menus, options and saves, the end of a fight, the map's panels, the clock and the
calendar, and playing together.

How to use it, as in the wording doc:
- Write your own wording on each **Yours:** line and send it back. I'll put it in and leave everything else as it is.
- A line you leave empty keeps mine.
- `<…>` marks a word, a name or a whole line the game fills in, and `<number>` a number. Keep them where you want them, or say
  where they go.
- `↵` is a line break. A string used in several places is one row, with every line it is on.
- Many strings are pieces the game puts together with others (a label and its number, a list joined by commas). The Where column
  says where to look; ask me if a piece makes no sense on its own.
- Rows that are also in the wording doc say so: answer those there.

What is left out: names of nodes, keys, file paths and debug messages, which the player never reads. I found the strings by reading
the code, so one that is never shown may have slipped in, and one built in an unusual way may be missing.

## How I told mine from yours

The interface is my code, built from the first commit on. The exceptions are in the last section: strings already there in git's
first commit (2026-09-09), when it was much smaller, and the four stage descriptions on the title screen, which read like yours.

## How many

943 entries of mine and 28 I can't place.

| Section | Entries |
|---|---|
| M. The interface (`ui/`) | 943 |
| &nbsp;&nbsp;M1. The fight's HUD, aim prompt and tooltips | 315 |
| &nbsp;&nbsp;M2. The character sheet, codex and journal | 235 |
| &nbsp;&nbsp;M3. Menus, options, saves and the end of a fight | 179 |
| &nbsp;&nbsp;M4. Maps, stealth, the clock and the calendar | 146 |
| &nbsp;&nbsp;M5. Playing together | 68 |
| Unsure who wrote them (N8) | 28 |

## M. The interface (`ui/`)

Sorted by where on the screen they are, then by file and line.

### M1. The fight's HUD, aim prompt and tooltips

| # | Now | Where |
|---|---|---|
| M1.1 | `Grid` | ui/combat_ui.gd:177 |
| M1.2 | `Keep the grid lines up. Off, they show only near the pointer while moving or aiming` | ui/combat_ui.gd:181 |
| M1.3 | `Round <number>` | ui/combat_ui.gd:214 |
| M1.4 | `Moves` | ui/combat_ui.gd:258 |
| M1.5 | `Walk back to where this turn began - or to just after the last skill, item or reaction - with the movement you had there. Takes back lying down or getting up too` | ui/combat_ui.gd:335 |
| M1.6 | `Too late to walk back: something happened on the way - a reaction, a skill or item, or somebody's state changed` | ui/combat_ui.gd:336 |
| M1.7 | `Undo Move` | ui/combat_ui.gd:346 |
| M1.8 | `Lie flat, for nothing: 50% Damage Mitigation against ranged moves and areas, but melee against you has +100% Output Efficiency, and no walking until you get up` | ui/combat_ui.gd:359 |
| M1.9 | `Get up, for <number> of your movement, and walk again` | ui/combat_ui.gd:360 |
| M1.10 | `Go Prone` | ui/combat_ui.gd:369,435 |
| M1.11 | `Land, for nothing, and walk: out of the wind's way, which blows whoever flies a tile as their turn starts` | ui/combat_ui.gd:376 |
| M1.12 | `Take to the air again, for nothing` | ui/combat_ui.gd:377 |
| M1.13 | `Land` | ui/combat_ui.gd:388,410 |
| M1.14 | `Take Off` | ui/combat_ui.gd:410 |
| M1.15 | `Get Up (<number>)` | ui/combat_ui.gd:435 |
| M1.16 | `Prone - Move <number>` | ui/combat_ui.gd:443 |
| M1.17 | `Move <number>` | ui/combat_ui.gd:444 |
| M1.18 | `Ready` | ui/combat_ui.gd:462 |
| M1.19 | `Hold a move back for the right moment: it goes off as your reaction when what you choose happens, before your next turn. It costs your main action now.` | ui/combat_ui.gd:463 |
| M1.20 | `Click which way the cone points - <…> to stop` | ui/combat_ui.gd:495 |
| M1.21 | `End this character's turn (<…>) ↵ <…>: the skills, Undo Move and End Turn    <…>: next tab ↵ ` | ui/combat_ui.gd:550 |
| M1.22 | `<…> / <…>: the skill before / after - aiming, the next target ↵ ` | ui/combat_ui.gd:551 |
| M1.23 | `<…> (hold): see where enemies could strike ↵ <…>: character sheet    <…>: menu ↵ ` | ui/combat_ui.gd:552 |
| M1.24 | `Left stick or D-pad: tile to tile    <…>: choose    <…>: back` | ui/combat_ui.gd:553 |
| M1.25 | `End this character's turn (<…>) ↵ 1-9: pick a skill    <…>: next tab ↵ ` | ui/combat_ui.gd:558 |
| M1.26 | `<…>: undo a walk    <…>: go prone or get up ↵ <…>: see where enemies could strike ↵ <…>: character sheet    <…>: menu` | ui/combat_ui.gd:559 |
| M1.27 | `<…> on a hero, then on a highlighted tile to move them there. <…>, then <…> on Begin Battle, to start.` | ui/combat_ui.gd:567 |
| M1.28 | `Click a hero, then a highlighted tile to move them there.` | ui/combat_ui.gd:569 |
| M1.29 | `Red: an enemy could reach and hit here next turn - deeper red, more of them ↵ Orange edge: stepping out of here sets off an enemy's reaction` | ui/combat_ui.gd:656 |
| M1.30 | `<…> ↵ Hidden - somewhere you cannot see` | ui/combat_ui.gd:693 |
| M1.31 | ` ↵ Readying <…> - it lands on their next turn<…>` | ui/combat_ui.gd:698 |
| M1.32 | ` (hackable)` | ui/combat_ui.gd:698 |
| M1.33 | ` ↵ Read: <…>` | ui/combat_ui.gd:701 |
| M1.34 | `<…> ↵ <number> / <number> HP<…> ↵ Click to find them on the map` | ui/combat_ui.gd:704 |
| M1.35 | ` ↵ Fighting for the other side<…>` | ui/combat_ui.gd:711 |
| M1.36 | ` - <number> more turn<…>` | ui/combat_ui.gd:711 |
| M1.37 | ` this fight` | ui/combat_ui.gd:711 |
| M1.38 | ` ↵ Its foreseen turn was changed - until its next turn` | ui/combat_ui.gd:714 |
| M1.39 | ` ↵ Broken - running for a way out` | ui/combat_ui.gd:716 |
| M1.40 | ` ↵ Broken - fleeing` | ui/combat_ui.gd:716 |
| M1.41 | ` ↵ Inside <…> - digested <…> unless they get out` | ui/combat_ui.gd:719 |
| M1.42 | `as its next turn begins` | ui/combat_ui.gd:720 |
| M1.43 | `in <number> of its turns` | ui/combat_ui.gd:720 |
| M1.44 | ` ↵ Up on <…>` | ui/combat_ui.gd:722 |
| M1.45 | ` ↵ Has <…> inside it` | ui/combat_ui.gd:724 |
| M1.46 | ` ↵ Bound to <…> - a hack could rebind it` | ui/combat_ui.gd:726 |
| M1.47 | ` ↵ Would walk away for <number> gold` | ui/combat_ui.gd:728 |
| M1.48 | ` ↵ Ready: <…> - when <…>` | ui/combat_ui.gd:731 |
| M1.49 | `<…>'s Turn` | ui/combat_ui.gd:1066 |
| M1.50 | `<…>'s Turn - <…>` | ui/combat_ui.gd:1070 |
| M1.51 | `Show the combat log` | ui/combat_ui.gd:1178 |
| M1.52 | `Hide the combat log` | ui/combat_ui.gd:1178 |
| M1.53 | `Spells` | ui/combat_ui.gd:1207 |
| M1.54 | `Amplify: off` | ui/combat_ui.gd:1228 |
| M1.55 | `Amplify: +<number> gate<…>` | ui/combat_ui.gd:1228 |
| M1.56 | `Cast the next spell through a deeper gate: +<number>% Output Efficiency for each gate deeper. ↵ <number> free until a short rest.` | ui/combat_ui.gd:1235 |
| M1.57 | `Intimidate, Persuade and Deceive - for somebody the party has something on.` | ui/combat_ui.gd:1256 |
| M1.58 | `<…> - click to see their side of the HUD` | ui/combat_ui.gd:1606 |
| M1.59 | `Looking at <…> - <…> to go back` | ui/combat_ui.gd:1693,3138 |
| M1.60 | `Begin Battle` | ui/combat_ui.gd:1792 |
| M1.61 | `[color=<…>]<…>[/color]` | ui/combat_ui.gd:2084 |
| M1.62 | `Your <…> is spent - this will use <…>. ↵  ↵ <…>` | ui/combat_ui.gd:2224 |
| M1.63 | `Devoured by <…>` | ui/combat_ui.gd:2233 |
| M1.64 | `Declared: announcing it is free; it lands where it was aimed at the start of your next turn once the other side have all had one, and spends that turn's action` | ui/combat_ui.gd:2522 |
| M1.65 | `Hackable: Hack can pick it apart while it is wound up` | ui/combat_ui.gd:2524 |
| M1.66 | `Gate Nade: casts <…> with no gate opened - for anybody who knows it or could learn it` | ui/combat_ui.gd:2526 |
| M1.67 | `Costs: <…>, or any higher gate` | ui/combat_ui.gd:2528 |
| M1.68 | `Main or Secondary` | ui/combat_ui.gd:2552 |
| M1.69 | `Main, or Secondary through <…>` | ui/combat_ui.gd:2557 |
| M1.70 | `Action: <…>` | ui/combat_ui.gd:2558 |
| M1.71 | `Uses: <number> of <number> left until a short rest` | ui/combat_ui.gd:2563 |
| M1.72 | `<…>: <number> of <number> left, spent before a gate` | ui/combat_ui.gd:2567 |
| M1.73 | `Those with the least <…> first, until theirs adds up to <…> times its user's` | ui/combat_ui.gd:2570 |
| M1.74 | `Range: <number>-<number>, <…>` | ui/combat_ui.gd:2574 |
| M1.75 | `the caster's <…>` | ui/combat_ui.gd:2584 |
| M1.76 | `Lands on anyone with <…> below <…>. <…>` | ui/combat_ui.gd:2587 |
| M1.77 | `Everyone else takes it with 50% Damage Mitigation, and none of the rest.` | ui/combat_ui.gd:2589 |
| M1.78 | `Everyone else shrugs it off entirely.` | ui/combat_ui.gd:2590 |
| M1.79 | `, through <…>` | ui/combat_ui.gd:2605 |
| M1.80 | ` - the caster's spellcasting stat` | ui/combat_ui.gd:2608 |
| M1.81 | `Scales with: <…><…>` | ui/combat_ui.gd:2609 |
| M1.82 | `Ignores <number>% of the target's Defense` | ui/combat_ui.gd:2611 |
| M1.83 | `Everyone caught in it` | ui/combat_ui.gd:2612 |
| M1.84 | `(<…> by their size)` | ui/combat_ui.gd:2622 |
| M1.85 | `Blast: Radius <number> round whoever it lands on` | ui/combat_ui.gd:2626 |
| M1.86 | `<…>: goes off when <…>` | ui/combat_ui.gd:2630 |
| M1.87 | `Reaction only` | ui/combat_ui.gd:2630 |
| M1.88 | ` (on yourself)` | ui/combat_ui.gd:2639 |
| M1.89 | `Tether: <number>` | ui/combat_ui.gd:2647 |
| M1.90 | ` - frays <number> a turn, <number> turn<…> if nothing hits the caster` | ui/combat_ui.gd:2650 |
| M1.91 | `, and <…> for every 1% of their health they lose` | ui/combat_ui.gd:2652 |
| M1.92 | `. Only one at a time. Right click what it holds to end it` | ui/combat_ui.gd:2653 |
| M1.93 | `until their next turn starts` | ui/combat_ui.gd:2708 |
| M1.94 | `for <number> of their turns, gone as the next starts` | ui/combat_ui.gd:2709 |
| M1.95 | `for the rest of this turn and <number> more` | ui/combat_ui.gd:2711 |
| M1.96 | `for <number> of their turns, gone as the last ends` | ui/combat_ui.gd:2712 |
| M1.97 | `Swallows the spell they are casting into its belly: they cannot cast it until the belly is torn open` | ui/combat_ui.gd:2719 |
| M1.98 | `<number> of their main stat (never below <number>, or <number>% of it)` | ui/combat_ui.gd:2722 |
| M1.99 | `<number> of their maximum health (never below <number>% of it)` | ui/combat_ui.gd:2725 |
| M1.100 | `the first item they have ready` | ui/combat_ui.gd:2727 |
| M1.101 | `Devours nothing` | ui/combat_ui.gd:2729 |
| M1.102 | `Devours <…>, into its belly - until it is torn open, or the fight ends` | ui/combat_ui.gd:2730 |
| M1.103 | `<…> and <…>` | ui/combat_ui.gd:2731 |
| M1.104 | `Damage: <number> <…>` | ui/combat_ui.gd:2751 |
| M1.105 | `Base Damage: <number> <…>` | ui/combat_ui.gd:2754 |
| M1.106 | `Base Damage: <…>` | ui/combat_ui.gd:2755 |
| M1.107 | `<number>% of <…> health` | ui/combat_ui.gd:2764 |
| M1.108 | `their own` | ui/combat_ui.gd:2764 |
| M1.109 | ` (+100% Output Efficiency the first time on a foe at half health)` | ui/combat_ui.gd:2766 |
| M1.110 | `Heal: <…>` | ui/combat_ui.gd:2768 |
| M1.111 | `Heal: <number><…>` | ui/combat_ui.gd:2770 |
| M1.112 | `<…> to <…>` | ui/combat_ui.gd:2780 |
| M1.113 | `Raises the element of their next damaging spell (<…>), <…>` | ui/combat_ui.gd:2782 |
| M1.114 | `<number>% Damage Mitigation against <…> <…>` | ui/combat_ui.gd:2789 |
| M1.115 | `+<number>% Output Efficiency for <…> against them <…>` | ui/combat_ui.gd:2790 |
| M1.116 | `Moves as flying <…>: over what blocks a walker, and across rough ground as though it were flat` | ui/combat_ui.gd:2794 |
| M1.117 | `Moves as <…> <…>` | ui/combat_ui.gd:2795 |
| M1.118 | `Damage over time: <…><number> <…> a turn <…>` | ui/combat_ui.gd:2802 |
| M1.119 | `base ` | ui/combat_ui.gd:2803,3981 |
| M1.120 | `Damage over time: <number>-<number> <…> <…>` | ui/combat_ui.gd:2806 |
| M1.121 | `Inflicts a condition (none assigned)` | ui/combat_ui.gd:2819 |
| M1.122 | `for as long as the tether holds` | ui/combat_ui.gd:2827,2932 |
| M1.123 | `until they get up` | ui/combat_ui.gd:2829 |
| M1.124 | `Inflicts <…> <…>: <…>` | ui/combat_ui.gd:2838 |
| M1.125 | `, for a base <number> <…> on collision` | ui/combat_ui.gd:2853 |
| M1.126 | `, dealing <number>-<number> damage on collision` | ui/combat_ui.gd:2856 |
| M1.127 | `Slips out of sight, if no enemy can see them - until one can` | ui/combat_ui.gd:2868 |
| M1.128 | `Nobody notices them, even in plain view, until they do anything at all - or nobody on their side is left in sight` | ui/combat_ui.gd:2871 |
| M1.129 | `Turns them invisible, even in plain view - until they do something to an enemy, or nobody on their side is left in sight` | ui/combat_ui.gd:2872 |
| M1.130 | `Cancels the spell they are casting: none of it happens, and their action is lost, though not their gate` | ui/combat_ui.gd:2874 |
| M1.131 | `Makes them a size smaller, for as long as the tether holds` | ui/combat_ui.gd:2877 |
| M1.132 | `Makes them a size bigger <…>, if there is room` | ui/combat_ui.gd:2878 |
| M1.133 | `for the rest of the fight` | ui/combat_ui.gd:2878 |
| M1.134 | `for <number> turn<…>` | ui/combat_ui.gd:2878 |
| M1.135 | `Puts up a <…> up to <number> tiles long, from where you click to where you click next, straight or diagonal: <…>` | ui/combat_ui.gd:2885 |
| M1.136 | `only the other side believes in it` | ui/combat_ui.gd:2886 |
| M1.137 | `it is really there, and stops both sides` | ui/combat_ui.gd:2886 |
| M1.138 | `Puts <number> images of a <…> round where it is aimed: the other side takes them for real, one hit shatters each<…>` | ui/combat_ui.gd:2888 |
| M1.139 | `, and whoever sees them arrive loses some nerve` | ui/combat_ui.gd:2889 |
| M1.140 | `Calls up <…> on the tile aimed at, to fight on your turn<…>` | ui/combat_ui.gd:2890 |
| M1.141 | ` - as strong as you` | ui/combat_ui.gd:2891 |
| M1.142 | `Your summon moves and acts now; then the turn is yours again` | ui/combat_ui.gd:2893 |
| M1.143 | `Takes everything a fallen enemy beside you carried, and whatever they wore into the stash` | ui/combat_ui.gd:2895 |
| M1.144 | `Takes one thing out of your pouch and puts it on your baldric, ready to use` | ui/combat_ui.gd:2897 |
| M1.145 | `A hidden trap` | ui/combat_ui.gd:2899 |
| M1.146 | `Hidden traps on every free tile within <number>` | ui/combat_ui.gd:2899 |
| M1.147 | `: whoever of the other side steps in is <…>` | ui/combat_ui.gd:2900 |
| M1.148 | `, and it bursts for x<…> within <number>` | ui/combat_ui.gd:2901 |
| M1.149 | `Outside a fight only: a familiar in the shape of the map's animal, steered and seen through while the party waits - through small gaps, unnoticed but close up, felt by magic sensors` | ui/combat_ui.gd:2904 |
| M1.150 | `Ends what spells did to the one it lands on, theirs or the other side's - or a spell's zone, aimed at its ground. Cast through any gate from its own down: it reaches only what came through that gate or a shallower one` | ui/combat_ui.gd:2906 |
| M1.151 | `your side` | ui/combat_ui.gd:2908 |
| M1.152 | `the other side` | ui/combat_ui.gd:2908 |
| M1.153 | `the other side takes it for deadly and will not step on it, though it does nothing` | ui/combat_ui.gd:2911 |
| M1.154 | `<…> standing in it is <…>` | ui/combat_ui.gd:2913 |
| M1.155 | `every step in it costs twice` | ui/combat_ui.gd:2915 |
| M1.156 | `, but not for fliers` | ui/combat_ui.gd:2915 |
| M1.157 | `<…> <…> damage as their turn starts in it` | ui/combat_ui.gd:2917 |
| M1.158 | `anybody takes` | ui/combat_ui.gd:2917 |
| M1.159 | `the other side take` | ui/combat_ui.gd:2917 |
| M1.160 | `your side are mended as their turn starts in it` | ui/combat_ui.gd:2919 |
| M1.161 | `and at every step anybody takes in it` | ui/combat_ui.gd:2921 |
| M1.162 | `what it hurts it leaves burning` | ui/combat_ui.gd:2923 |
| M1.163 | `a melee blow on anybody in it carries them to its edge, and any shove goes that much further` | ui/combat_ui.gd:2925 |
| M1.164 | `anybody who starts or ends a turn in it is blown out` | ui/combat_ui.gd:2927 |
| M1.165 | `it goes where you go` | ui/combat_ui.gd:2929 |
| M1.166 | `you can move it with a secondary action` | ui/combat_ui.gd:2931 |
| M1.167 | `for <number> of your turns` | ui/combat_ui.gd:2932 |
| M1.168 | `Stays on the ground <…>: <…>` | ui/combat_ui.gd:2933 |
| M1.169 | `Whoever it lands on, invisible or hidden, is seen` | ui/combat_ui.gd:2935 |
| M1.170 | `Moves what you laid, up to <number> tiles from where it is` | ui/combat_ui.gd:2937 |
| M1.171 | `Sends the double they made there` | ui/combat_ui.gd:2939 |
| M1.172 | `Puts on a disguise that fits, and walks in plain sight` | ui/combat_ui.gd:2941 |
| M1.173 | `Every lingering condition of yours, on every enemy, goes off at once - all it had left, with +<number>% Output Efficiency - then starts again` | ui/combat_ui.gd:2943 |
| M1.174 | `Swallows whoever it has hold of, whole - digested in <number> of its turns unless they get out` | ui/combat_ui.gd:2945 |
| M1.175 | `Lays their character sheet open to you for the rest of the battle` | ui/combat_ui.gd:2949 |
| M1.176 | `Brings back a fallen ally with <number>% of their health - everything about them but their movement <number>% lower until a long rest, and lower again each time` | ui/combat_ui.gd:2951 |
| M1.177 | `Leaves a double of them where you point, which you can send about with a secondary action. It stays until it is hit or dispelled` | ui/combat_ui.gd:2955 |
| M1.178 | `Puts an image of them beside them: one point of health, no turns - the enemy goes for it as it would for them` | ui/combat_ui.gd:2956 |
| M1.179 | `Uses the thing beside you - rings the bell, pulls the lever, drops the chandelier` | ui/combat_ui.gd:2958 |
| M1.180 | `Hacks apart the spell they are winding up, before it lands - or the binding on a bound creature` | ui/combat_ui.gd:2960 |
| M1.181 | `Marks what they will do on their next turn - and they are held to it` | ui/combat_ui.gd:2962 |
| M1.182 | `They give up, and can be questioned afterwards` | ui/combat_ui.gd:2964 |
| M1.183 | `Health on top of their own, taken first, gone by the end of the fight` | ui/combat_ui.gd:2966 |
| M1.184 | `Shakes their nerve (<number>-<number>), toward fleeing or surrendering` | ui/combat_ui.gd:2968 |
| M1.185 | `Climbs onto them, to fight from on top: every blow on them lands, with +<number>% Output Efficiency, until they shake you off` | ui/combat_ui.gd:2970 |
| M1.186 | `Pays their price to leave the fight` | ui/combat_ui.gd:2972 |
| M1.187 | `Tries to break the grip of whoever is holding you` | ui/combat_ui.gd:2974 |
| M1.188 | `Takes up to <number> of the things in one of the target's containers - you choose which - to use yourself` | ui/combat_ui.gd:2977 |
| M1.189 | `Empties one of the target's containers - you choose which - into your own` | ui/combat_ui.gd:2978 |
| M1.190 | `<…> - <…>'s summon, <number> / <number> HP` | ui/combat_ui.gd:3087 |
| M1.191 | `Just looking at <…>'s <…> - <…> to stop` | ui/combat_ui.gd:3125 |
| M1.192 | `<…> or right-click` | ui/combat_ui.gd:3127 |
| M1.193 | `  -  Tether <number>` | ui/combat_ui.gd:3446 |
| M1.194 | `<…>'s - just looking, can't be used now` | ui/combat_ui.gd:3449 |
| M1.195 | `<…> - if it could get there:` | ui/combat_ui.gd:3451 |
| M1.196 | `<number> here: it lands on one, chosen as you let it go` *(also wording doc 10.1: answer there)* | ui/combat_ui.gd:3455 |
| M1.197 | `Aimed at the <…>` | ui/combat_ui.gd:3482 |
| M1.198 | `Run into: <number> damage` | ui/combat_ui.gd:3489 |
| M1.199 | `and <number> more that break` *(also wording doc 1.6: answer there)* | ui/combat_ui.gd:3496 |
| M1.200 | `Smashes through in the way: <…>` *(also wording doc 2.4: answer there)* | ui/combat_ui.gd:3502 |
| M1.201 | `<…> - which one?` *(also wording doc 10.2: answer there)* | ui/combat_ui.gd:3545 |
| M1.202 | `<…>   <number> / <number>   -   <number> damage<…>` | ui/combat_ui.gd:3565 |
| M1.203 | ` - breaks it` *(also wording doc 1.2: answer there)* | ui/combat_ui.gd:3566,3571,3721,3764 |
| M1.204 | `does not break` *(also wording doc 1.3: answer there)* | ui/combat_ui.gd:3571,3721 |
| M1.205 | `<number> damage<…>` | ui/combat_ui.gd:3571,3721,3764,3831 |
| M1.206 | `Stays put: <…>` | ui/combat_ui.gd:3673 |
| M1.207 | `<…> <number> tile<…>` | ui/combat_ui.gd:3676 |
| M1.208 | `a wall` | ui/combat_ui.gd:3679 |
| M1.209 | `, into <…>` | ui/combat_ui.gd:3683 |
| M1.210 | `Shoved into <…>` | ui/combat_ui.gd:3683 |
| M1.211 | `: <number> damage` | ui/combat_ui.gd:3685 |
| M1.212 | ` - lethal` | ui/combat_ui.gd:3687,3831 |
| M1.213 | `blown off course from their next turn: any of the tiles marked` | ui/combat_ui.gd:3691 |
| M1.214 | `lands in full` | ui/combat_ui.gd:3731 |
| M1.215 | `shrugged off - 50% Damage Mitigation, nothing else` | ui/combat_ui.gd:3733 |
| M1.216 | `shrugged off - nothing lands` | ui/combat_ui.gd:3735 |
| M1.217 | `your ` | ui/combat_ui.gd:3738 |
| M1.218 | `Their <…> <number> vs <…> <number>: <…>` | ui/combat_ui.gd:3739 |
| M1.219 | `Loses: <…>` | ui/combat_ui.gd:3743 |
| M1.220 | `<number>% to hit` | ui/combat_ui.gd:3745 |
| M1.221 | `Health <number> / <number>: breaks` *(also wording doc 1.5: answer there)* | ui/combat_ui.gd:3773 |
| M1.222 | `Health <number> / <number>: <number> left after` *(also wording doc 1.4: answer there)* | ui/combat_ui.gd:3774 |
| M1.223 | `Driven aside, guard broken - the charge goes on` *(also wording doc 2.1: answer there)* | ui/combat_ui.gd:3780 |
| M1.224 | `Holds against it: <…> stops on the tile before them, and nobody past them is touched` *(also wording doc 2.2: answer there)* | ui/combat_ui.gd:3782 |
| M1.225 | `Too big to drive aside, or nowhere to go: stops the charge, guard broken, takes all of it` *(also wording doc 2.3: answer there)* | ui/combat_ui.gd:3784 |
| M1.226 | `Carries - <…>` | ui/combat_ui.gd:3798 |
| M1.227 | `Carries nothing` | ui/combat_ui.gd:3798 |
| M1.228 | `heals <number>` | ui/combat_ui.gd:3833 |
| M1.229 | `no damage` | ui/combat_ui.gd:3837 |
| M1.230 | `<…><number> <…> damage a turn` | ui/combat_ui.gd:3980 |
| M1.231 | `<number>-<number> <…> damage a turn` | ui/combat_ui.gd:3985 |
| M1.232 | `Combined Load - pick two` | ui/combat_ui.gd:4115 |
| M1.233 | `Load both` | ui/combat_ui.gd:4142 |
| M1.234 | `Cancel` | ui/combat_ui.gd:4148,4211 |
| M1.235 | `<…> - with which action?` | ui/combat_ui.gd:4195 |
| M1.236 | `Secondary action` | ui/combat_ui.gd:4203 |
| M1.237 | `Main action` | ui/combat_ui.gd:4203 |
| M1.238 | `Main` | ui/ui.tscn:193 |
| M1.239 | `Secondary` | ui/ui.tscn:199 |
| M1.240 | `Items` | ui/ui.tscn:205 |
| M1.241 | `Spells` | ui/ui.tscn:214 |
| M1.242 | `End this character's turn (Space)` | ui/ui.tscn:246 |
| M1.243 | `Hide the combat log` | ui/ui.tscn:274 |
| M1.244 | `Main action: <…>` | ui/action_pips.gd:33 |
| M1.245 | `still to use` | ui/action_pips.gd:33,36 |
| M1.246 | `barred by a condition` | ui/action_pips.gd:36 |
| M1.247 | `Secondary action: <…>` | ui/action_pips.gd:37 |
| M1.248 | `Lingering wound` | ui/condition_strip.gd:188 |
| M1.249 | `Lingering wound from <…>` | ui/condition_strip.gd:188 |
| M1.250 | `<…> ↵ <number> <…> damage a turn for <…> (<number> in all) ↵ <…>` | ui/condition_strip.gd:190 |
| M1.251 | `Moving as <…>` | ui/condition_strip.gd:202 |
| M1.252 | `Crosses what stops a walker, and ignores rough ground.` | ui/condition_strip.gd:204 |
| M1.253 | `<number> <…> damage a turn (<number> in all)` | ui/condition_strip.gd:226 |
| M1.254 | `<number>-<number> <…> damage a turn (<number>-<number> in all)` | ui/condition_strip.gd:233 |
| M1.255 | `<number> movement` | ui/condition_strip.gd:236 |
| M1.256 | `<number>% to hit` | ui/condition_strip.gd:238 |
| M1.257 | `<number>%<number>efense` | ui/condition_strip.gd:240 |
| M1.258 | `cannot reach past <number> tile(s)` | ui/condition_strip.gd:242 |
| M1.259 | `loses their turn` | ui/condition_strip.gd:244 |
| M1.260 | `cannot move` | ui/condition_strip.gd:246 |
| M1.261 | `no secondary action` | ui/condition_strip.gd:248 |
| M1.262 | `no reactions` | ui/condition_strip.gd:250 |
| M1.263 | `cannot cast spells` | ui/condition_strip.gd:252 |
| M1.264 | `<number> images left` | ui/condition_strip.gd:254 |
| M1.265 | `ordered: <…>` | ui/condition_strip.gd:256 |
| M1.266 | `Until they break free - their main action - or are let go` | ui/condition_strip.gd:263 |
| M1.267 | `Held by <…> until they break free - their main action, <number>% a try - or are let go` | ui/condition_strip.gd:265 |
| M1.268 | `From <…>` | ui/condition_strip.gd:284 |
| M1.269 | `1 turn` | ui/condition_strip.gd:298 |
| M1.270 | `<number> turns` | ui/condition_strip.gd:298 |
| M1.271 | `For as long as the tether holds` | ui/condition_strip.gd:316 |
| M1.272 | `Until they get up` | ui/condition_strip.gd:318 |
| M1.273 | `Until the last image is gone` | ui/condition_strip.gd:320 |
| M1.274 | `Wears off as their next turn starts` | ui/condition_strip.gd:326 |
| M1.275 | `Holds through their next <…>, and wears off as the one after starts` | ui/condition_strip.gd:327 |
| M1.276 | `Wears off at the end of this turn` | ui/condition_strip.gd:329 |
| M1.277 | `Wears off at the end of their next turn` | ui/condition_strip.gd:331 |
| M1.278 | `Holds through their next <…>, and wears off as the last ends` | ui/condition_strip.gd:332 |
| M1.279 | `Level <number>     <number> / <number> HP` | ui/unit_card.gd:46 |
| M1.280 | `Invisible` | ui/unit_card.gd:64 |
| M1.281 | `Hidden` | ui/unit_card.gd:64 |
| M1.282 | `STAGGERED` | ui/boss_bars.gd:185 |
| M1.283 | `Stagger` | ui/boss_bars.gd:185 |
| M1.284 | `<…>: <number> of <number> left` | ui/gate_tag.gd:93 |
| M1.285 | `Escape: back to aiming` *(also wording doc 10.5: answer there)* | ui/target_picker.gd:55 |
| M1.286 | `<…> can react` | ui/reaction_prompt.gd:46,52,79 |
| M1.287 | `<…> is leaving range. Use <…> on them? ↵ This spends <…>'s one reaction until their next turn.` | ui/reaction_prompt.gd:47 |
| M1.288 | ` on <…>` | ui/reaction_prompt.gd:49 |
| M1.289 | ` ↵ It lets go of <…>.` | ui/reaction_prompt.gd:51 |
| M1.290 | `<…>. Use <…><…>? ↵ This spends <…>'s one reaction until their next turn.<…>` | ui/reaction_prompt.gd:53 |
| M1.291 | `<…> is leaving range` | ui/reaction_prompt.gd:78 |
| M1.292 | `<…>. What does <…> do? ↵ Whichever, it spends <…>'s one reaction until their next turn.` | ui/reaction_prompt.gd:80 |
| M1.293 | `Use` | ui/reaction_prompt.tscn:48 |
| M1.294 | `Skip` | ui/reaction_prompt.tscn:53 |
| M1.295 | `<…> steps into its reach` | ui/ready_picker.gd:53 |
| M1.296 | `<…> leaves its reach` | ui/ready_picker.gd:54 |
| M1.297 | `<…> casts a spell` | ui/ready_picker.gd:55 |
| M1.298 | `<…> steps into a cone you point` | ui/ready_picker.gd:58 |
| M1.299 | `<…> is hit` | ui/ready_picker.gd:63 |
| M1.300 | `Cancel` | ui/ready_picker.gd:97,97 |
| M1.301 | `Ready what?` | ui/ready_picker.gd:102 |
| M1.302 | `Nothing <…> could ready now.` | ui/ready_picker.gd:110 |
| M1.303 | `<…> - for when?` | ui/ready_picker.gd:120 |
| M1.304 | `Back` | ui/ready_picker.gd:129,129 |
| M1.305 | `Are you sure?` | ui/tether_choice.gd:35 |
| M1.306 | `Keep it` | ui/tether_choice.gd:51 |
| M1.307 | `<…> asks you to end <…>` | ui/tether_request.gd:39 |
| M1.308 | `<…> holds it on a tether. Ending it costs nothing, and it is gone for good.` | ui/tether_request.gd:46 |
| M1.309 | `Agree` | ui/tether_request.gd:54 |
| M1.310 | `Refuse` | ui/tether_request.gd:60 |
| M1.311 | `Floors` | ui/floor_bar.gd:25 |
| M1.312 | `Floor <number>` | ui/floor_bar.gd:35 |
| M1.313 | `Show this floor` | ui/floor_bar.gd:37 |
| M1.314 | `<…> - enemy turns play at <…>× speed` | ui/battle_speed_picker.gd:31 |
| M1.315 | `Enemy turns: <…>` | ui/battle_speed_picker.gd:50 |

Yours:
- M1.1: As is
- M1.2: As is
- M1.3: As is
- M1.4: As is
- M1.5: `Walk back to where this turn began - or to just after the last skill, item or reaction - with the movement you had there.`
- M1.6: `Can only undo movement until the last time an action was used, or somebody's state changed.`
- M1.7: As is
- M1.8: `It costs no movement to go Prone, but half your total movement to get back up.`
- M1.9: As is
- M1.10: As is
- M1.11: `It costs no movement to start walking or flying.`
- M1.12: Same as 1.11
- M1.13: As is
- M1.14: As is
- M1.15: As is
- M1.16: As is
- M1.17: As is
- M1.18: As is
- M1.19: `Turn a Main Action move into a Reaction.`
- M1.20:
- M1.21:
- M1.22:
- M1.23:
- M1.24:
- M1.25:
- M1.26:
- M1.27:
- M1.28:
- M1.29:
- M1.30:
- M1.31:
- M1.32:
- M1.33:
- M1.34:
- M1.35:
- M1.36:
- M1.37:
- M1.38:
- M1.39:
- M1.40:
- M1.41:
- M1.42:
- M1.43:
- M1.44:
- M1.45:
- M1.46:
- M1.47:
- M1.48:
- M1.49:
- M1.50:
- M1.51:
- M1.52:
- M1.53:
- M1.54:
- M1.55:
- M1.56:
- M1.57:
- M1.58:
- M1.59:
- M1.60:
- M1.61:
- M1.62:
- M1.63:
- M1.64:
- M1.65:
- M1.66:
- M1.67:
- M1.68:
- M1.69:
- M1.70:
- M1.71:
- M1.72:
- M1.73:
- M1.74:
- M1.75:
- M1.76:
- M1.77:
- M1.78:
- M1.79:
- M1.80:
- M1.81:
- M1.82:
- M1.83:
- M1.84:
- M1.85:
- M1.86:
- M1.87:
- M1.88:
- M1.89:
- M1.90:
- M1.91:
- M1.92:
- M1.93:
- M1.94:
- M1.95:
- M1.96:
- M1.97:
- M1.98:
- M1.99:
- M1.100:
- M1.101:
- M1.102:
- M1.103:
- M1.104:
- M1.105:
- M1.106:
- M1.107:
- M1.108:
- M1.109:
- M1.110:
- M1.111:
- M1.112:
- M1.113:
- M1.114:
- M1.115:
- M1.116:
- M1.117:
- M1.118:
- M1.119:
- M1.120:
- M1.121:
- M1.122:
- M1.123:
- M1.124:
- M1.125:
- M1.126:
- M1.127:
- M1.128:
- M1.129:
- M1.130:
- M1.131:
- M1.132:
- M1.133:
- M1.134:
- M1.135:
- M1.136:
- M1.137:
- M1.138:
- M1.139:
- M1.140:
- M1.141:
- M1.142:
- M1.143:
- M1.144:
- M1.145:
- M1.146:
- M1.147:
- M1.148:
- M1.149:
- M1.150:
- M1.151:
- M1.152:
- M1.153:
- M1.154:
- M1.155:
- M1.156:
- M1.157:
- M1.158:
- M1.159:
- M1.160:
- M1.161:
- M1.162:
- M1.163:
- M1.164:
- M1.165:
- M1.166:
- M1.167:
- M1.168:
- M1.169:
- M1.170:
- M1.171:
- M1.172:
- M1.173:
- M1.174:
- M1.175:
- M1.176:
- M1.177:
- M1.178:
- M1.179:
- M1.180:
- M1.181:
- M1.182:
- M1.183:
- M1.184:
- M1.185:
- M1.186:
- M1.187:
- M1.188:
- M1.189:
- M1.190:
- M1.191:
- M1.192:
- M1.193:
- M1.194:
- M1.195:
- M1.196:
- M1.197:
- M1.198:
- M1.199:
- M1.200:
- M1.201:
- M1.202:
- M1.203:
- M1.204:
- M1.205:
- M1.206:
- M1.207:
- M1.208:
- M1.209:
- M1.210:
- M1.211:
- M1.212:
- M1.213:
- M1.214:
- M1.215:
- M1.216:
- M1.217:
- M1.218:
- M1.219:
- M1.220:
- M1.221:
- M1.222:
- M1.223:
- M1.224:
- M1.225:
- M1.226:
- M1.227:
- M1.228:
- M1.229:
- M1.230:
- M1.231:
- M1.232:
- M1.233:
- M1.234:
- M1.235:
- M1.236:
- M1.237:
- M1.238:
- M1.239:
- M1.240:
- M1.241:
- M1.242:
- M1.243:
- M1.244:
- M1.245:
- M1.246:
- M1.247:
- M1.248:
- M1.249:
- M1.250:
- M1.251:
- M1.252:
- M1.253:
- M1.254:
- M1.255:
- M1.256:
- M1.257:
- M1.258:
- M1.259:
- M1.260:
- M1.261:
- M1.262:
- M1.263:
- M1.264:
- M1.265:
- M1.266:
- M1.267:
- M1.268:
- M1.269:
- M1.270:
- M1.271:
- M1.272:
- M1.273:
- M1.274:
- M1.275:
- M1.276:
- M1.277:
- M1.278:
- M1.279:
- M1.280:
- M1.281:
- M1.282:
- M1.283:
- M1.284:
- M1.285:
- M1.286:
- M1.287:
- M1.288:
- M1.289:
- M1.290:
- M1.291:
- M1.292:
- M1.293:
- M1.294:
- M1.295:
- M1.296:
- M1.297:
- M1.298:
- M1.299:
- M1.300:
- M1.301:
- M1.302:
- M1.303:
- M1.304:
- M1.305:
- M1.306:
- M1.307:
- M1.308:
- M1.309:
- M1.310:
- M1.311:
- M1.312:
- M1.313:
- M1.314:
- M1.315:

### M2. The character sheet, codex and journal

| # | Now | Where |
|---|---|---|
| M2.1 | `Out of sight: the other side treats them as not being there, and nothing can react to them. It lasts until an enemy has a clear line to them - being hit, or being the last of their side standing, gives them away too.` | ui/character_sheet.gd:70 |
| M2.2 | `Out of sight even in plain view: the other side treats them as not being there, and nothing can react to them. Being seen or hit does not end it - doing anything to an enemy does, and so does nobody else on their side being left in sight.` | ui/character_sheet.gd:72 |
| M2.3 | `Choose a path` | ui/character_sheet.gd:199,586 |
| M2.4 | `<…> or <…> to close    <…> for the next page` | ui/character_sheet.gd:370 |
| M2.5 | ` (known)` | ui/character_sheet.gd:580 |
| M2.6 | `Level <number>    <…><number> / <number> HP` | ui/character_sheet.gd:581 |
| M2.7 | `Change path` | ui/character_sheet.gd:586 |
| M2.8 | `Studied for the first time: <…>` | ui/character_sheet.gd:701 |
| M2.9 | `Studied again: <…> - it has changed` | ui/character_sheet.gd:771 |
| M2.10 | `Studied again: <…> - new: <…>` | ui/character_sheet.gd:772 |
| M2.11 | `<number> tiles` | ui/character_sheet.gd:884 |
| M2.12 | `Movement type` | ui/character_sheet.gd:886 |
| M2.13 | `Something it did not have when it was studied. Study it again to read it.` | ui/character_sheet.gd:903 |
| M2.14 | `Phase` | ui/character_sheet.gd:912 |
| M2.15 | `It has changed since it was studied. Study it again to read what is new.` | ui/character_sheet.gd:914 |
| M2.16 | `New` | ui/character_sheet.gd:920 |
| M2.17 | `not read` | ui/character_sheet.gd:928 |
| M2.18 | `base <number>: <number> devoured` *(also wording doc 10.6: answer there)* | ui/character_sheet.gd:984 |
| M2.19 | `Health <number> / <number> ↵ <number> usually: <number> of it devoured, which no heal reaches. It comes back when whatever devoured it gives it up - its belly torn open, or it falls - and when the fight ends.` | ui/character_sheet.gd:991 |
| M2.20 | `Attributes` | ui/character_sheet.gd:1004 |
| M2.21 | ` ↵ The attribute they are built around: <number> at level 1, climbing to <number> at <number>.` | ui/character_sheet.gd:1026 |
| M2.22 | ` ↵ Their second attribute: half their main one, never under <number>.` | ui/character_sheet.gd:1029 |
| M2.23 | `<number>% Damage Mitigation` | ui/character_sheet.gd:1032 |
| M2.24 | ` ↵ Every hit on them is multiplied by <number> / (<number> + Defense): this is <number>% Damage Mitigation, before resistances.` | ui/character_sheet.gd:1033 |
| M2.25 | ` ↵ Their spells are worked out from it, whatever stat the spell names.` | ui/character_sheet.gd:1035 |
| M2.26 | ` ↵ <number> usually: <number> from what is on them.` | ui/character_sheet.gd:1037 |
| M2.27 | `base <number>` | ui/character_sheet.gd:1038 |
| M2.28 | `Weapon base` | ui/character_sheet.gd:1043 |
| M2.29 | `Weapon base <number> ↵ A skill's base is weapon base + <…> x its stat.` | ui/character_sheet.gd:1044 |
| M2.30 | `Castings` | ui/character_sheet.gd:1128 |
| M2.31 | `<…>: <number> of <number> castings left` | ui/character_sheet.gd:1164 |
| M2.32 | `<…>: <number> of <number> castings left, outside a fight` | ui/character_sheet.gd:1173 |
| M2.33 | `<…>: <number> of <number> castings left, spent before any gate` | ui/character_sheet.gd:1186 |
| M2.34 | `<…>: <number> of <number> uses left until a short rest` | ui/character_sheet.gd:1198 |
| M2.35 | `<…> (usually <…>)` | ui/character_sheet.gd:1235 |
| M2.36 | `Weak to` | ui/character_sheet.gd:1250 |
| M2.37 | `<…>: <number>% Damage Mitigation against it` | ui/character_sheet.gd:1257 |
| M2.38 | `<…>: +<number>% Output Efficiency against them` | ui/character_sheet.gd:1257 |
| M2.39 | `Passive Skills` | ui/character_sheet.gd:1294 |
| M2.40 | `New  ·  ` | ui/character_sheet.gd:1308 |
| M2.41 | `Invisible ↵ ` | ui/character_sheet.gd:1361 |
| M2.42 | `Hidden ↵ ` | ui/character_sheet.gd:1363 |
| M2.43 | `State` | ui/character_sheet.gd:1370 |
| M2.44 | `Active now` | ui/character_sheet.gd:1459 |
| M2.45 | `Not active` | ui/character_sheet.gd:1459 |
| M2.46 | `Gear` | ui/character_sheet.gd:1634,1641 |
| M2.47 | `<…> ↵ Defense <number> for them now. ↵  ↵ Their own, worn while nothing better is. Press to choose from the stash.` | ui/character_sheet.gd:1657 |
| M2.48 | `Nothing worn. Press to choose from the stash.` | ui/character_sheet.gd:1660 |
| M2.49 | `Wear <…>` | ui/character_sheet.gd:1680 |
| M2.50 | `Take off` | ui/character_sheet.gd:1687 |
| M2.51 | `Nothing in the stash fits.` | ui/character_sheet.gd:1692 |
| M2.52 | `<number> of <number>, until the next long rest` | ui/character_sheet.gd:1746 |
| M2.53 | `; always, and not counted: <…>` | ui/character_sheet.gd:1748 |
| M2.54 | `Prepared` | ui/character_sheet.gd:1749 |
| M2.55 | `Outside a fight` | ui/character_sheet.gd:1924 |
| M2.56 | `also a reaction` | ui/character_sheet.gd:1935 |
| M2.57 | `On themselves` | ui/character_sheet.gd:1939 |
| M2.58 | `Range <number>-<number>` | ui/character_sheet.gd:1943 |
| M2.59 | `Range <number>` | ui/character_sheet.gd:1945 |
| M2.60 | `their own` | ui/character_sheet.gd:1959 |
| M2.61 | `mends <number>% of <…> health` | ui/character_sheet.gd:1961 |
| M2.62 | ` + <number>% of <…> health` | ui/character_sheet.gd:1963 |
| M2.63 | `<…> while tethered` | ui/character_sheet.gd:1970 |
| M2.64 | `<…> <number> turn<…>` | ui/character_sheet.gd:1974 |
| M2.65 | `Tether <number>` | ui/character_sheet.gd:1978 |
| M2.66 | `<number> use<…> a short rest` | ui/character_sheet.gd:1981 |
| M2.67 | `a main action` | ui/character_sheet.gd:2121 |
| M2.68 | `Secondary actions` | ui/character_sheet.gd:2126 |
| M2.69 | `beside the main one` | ui/character_sheet.gd:2126 |
| M2.70 | `opens at level <number>` | ui/character_sheet.gd:2139 |
| M2.71 | `<number> of <number> castings left` | ui/character_sheet.gd:2144 |
| M2.72 | `<number> casting<…> a fight` | ui/character_sheet.gd:2144 |
| M2.73 | `Not yet read` | ui/character_sheet.gd:2151 |
| M2.74 | `taken up since it was studied` | ui/character_sheet.gd:2151 |
| M2.75 | `All` | ui/character_sheet.gd:2196 |
| M2.76 | `from level <number>` | ui/character_sheet.gd:2237 |
| M2.77 | `not learned` | ui/character_sheet.gd:2245 |
| M2.78 | `not prepared` | ui/character_sheet.gd:2251 |
| M2.79 | `no castings left` | ui/character_sheet.gd:2257 |
| M2.80 | `about <number> before Defense` | ui/character_sheet.gd:2286 |
| M2.81 | `heals <number><…>` | ui/character_sheet.gd:2290 |
| M2.82 | `Learn it - uses <…>'s <…>` | ui/character_sheet.gd:2314 |
| M2.83 | `Learned from its spellbook, or by taking a Gate Nade of it apart.` | ui/character_sheet.gd:2335 |
| M2.84 | `Unlocks only` | ui/character_sheet.gd:2405 |
| M2.85 | `Chapter <…>` | ui/character_sheet.gd:2413 |
| M2.86 | `levels <number> to <number>` | ui/character_sheet.gd:2414 |
| M2.87 | `Next at level <number>` | ui/character_sheet.gd:2457 |
| M2.88 | `[color=#<…>]<number> health[/color]` | ui/character_sheet.gd:2529 |
| M2.89 | `[color=#<…>]+<number> health[/color] (<number>)` | ui/character_sheet.gd:2531 |
| M2.90 | `[color=#<…>]<…> open[/color]: <number> casting<…>` | ui/character_sheet.gd:2554 |
| M2.91 | `[color=#<…>]<…>[/color]: <number> castings (+<number>)` | ui/character_sheet.gd:2556 |
| M2.92 | `[color=#<…>]Chooses a path[/color]: <…><…>` | ui/character_sheet.gd:2567 |
| M2.93 | ` or ` | ui/character_sheet.gd:2567 |
| M2.94 | ` - took <…>` | ui/character_sheet.gd:2568 |
| M2.95 | `[color=#<…>]Passive[/color]: <…>` | ui/character_sheet.gd:2585 |
| M2.96 | `[color=#<…>]<…>[/color]: passive <…>` | ui/character_sheet.gd:2600 |
| M2.97 | `[color=#<…>]<…><…>[/color] grows stronger: <…>` | ui/character_sheet.gd:2614 |
| M2.98 | `lingering x<…>` | ui/character_sheet.gd:2623 |
| M2.99 | `<number> turns` | ui/character_sheet.gd:2625 |
| M2.100 | `mends <number>% of health` | ui/character_sheet.gd:2629 |
| M2.101 | `x<…> to everybody within <number> of who it lands on<…>` | ui/character_sheet.gd:2631 |
| M2.102 | `, shoved <number>` | ui/character_sheet.gd:2632 |
| M2.103 | `[color=#<…>]<…>[/color]: ` | ui/character_sheet.gd:2657 |
| M2.104 | `[color=#<…>]<…>[/color]` | ui/character_sheet.gd:2660 |
| M2.105 | `<…><…> can be learned (its spellbook, or a Gate Nade of it)` | ui/character_sheet.gd:2662 |
| M2.106 | `<…><…>, a spell` | ui/character_sheet.gd:2663 |
| M2.107 | `Level <number>` | ui/character_sheet.gd:2690 |
| M2.108 | `[color=#<…>]-[/color]` | ui/character_sheet.gd:2732 |
| M2.109 | `<…> open` | ui/character_sheet.gd:2772 |
| M2.110 | `<number> casting<…>` | ui/character_sheet.gd:2773 |
| M2.111 | `<…> open: <number> castings` | ui/character_sheet.gd:2773 |
| M2.112 | `can be learned` | ui/character_sheet.gd:2781 |
| M2.113 | `stronger: ` | ui/character_sheet.gd:2790 |
| M2.114 | `<…> grows stronger ↵ <…> ↵  ↵ <…>` | ui/character_sheet.gd:2791 |
| M2.115 | `<…> passive` | ui/character_sheet.gd:2797 |
| M2.116 | `Chooses a path:` | ui/character_sheet.gd:2801 |
| M2.117 | `Skills: ` | ui/character_sheet.gd:2842 |
| M2.118 | `Passives: ` | ui/character_sheet.gd:2848 |
| M2.119 | `Past <…>, nothing is remembered.` | ui/character_sheet.gd:2856 |
| M2.120 | `<number> at level 1, <number> at level <number>` | ui/codex_page.gd:25 |
| M2.121 | `<…>. Health <…>. Movement <number>, initiative <number>.` | ui/codex_page.gd:26 |
| M2.122 | `Resists <…>.` | ui/codex_page.gd:38 |
| M2.123 | `Weak to <…>.` | ui/codex_page.gd:40 |
| M2.124 | `Immune to <…>.` | ui/codex_page.gd:48 |
| M2.125 | `Uses <…>.` | ui/codex_page.gd:54 |
| M2.126 | `Takes <number> turns a round.` | ui/codex_page.gd:59 |
| M2.127 | `Never breaks.` | ui/codex_page.gd:61 |
| M2.128 | `Breaks at nerve <number>, and then <…>.` | ui/codex_page.gd:63 |
| M2.129 | `If it gets away, it comes back <number> rounds later<…>.` | ui/codex_page.gd:65 |
| M2.130 | ` - and not alone` | ui/codex_page.gd:66 |
| M2.131 | `It must not get away: if it does, the fight is lost.` | ui/codex_page.gd:68 |
| M2.132 | `Can never be taken alive.` | ui/codex_page.gd:70 |
| M2.133 | `Leads their side: when they fall, the rest lose heart.` | ui/codex_page.gd:72 |
| M2.134 | `Fights for money - <number> gold buys them out of a fight.` | ui/codex_page.gd:74 |
| M2.135 | `Bound to <…> - a binding that can be rewritten.` | ui/codex_page.gd:76 |
| M2.136 | `<…> (broken, it <…>)` | ui/codex_page.gd:80 |
| M2.137 | `Can be broken: <…>.` | ui/codex_page.gd:82 |
| M2.138 | `It fights the same way to the end.` | ui/codex_page.gd:102 |
| M2.139 | `At <number>% health: <…>.` | ui/codex_page.gd:106 |
| M2.140 | `it changes` | ui/codex_page.gd:106 |
| M2.141 | `takes up <…>` | ui/codex_page.gd:110 |
| M2.142 | `<number> turns a round` | ui/codex_page.gd:112 |
| M2.143 | `calls for help` | ui/codex_page.gd:114 |
| M2.144 | `the arena turns on you` | ui/codex_page.gd:116 |
| M2.145 | ` It <…>.` | ui/codex_page.gd:118 |
| M2.146 | `Stagger: ` | ui/codex_page.gd:122 |
| M2.147 | `These two don't connect.` | ui/journal.gd:162 |
| M2.148 | `Already worked out: <…>.` | ui/journal.gd:164 |
| M2.149 | `Worked out: <…>.` | ui/journal.gd:166 |
| M2.150 | `Show something` | ui/journal.gd:262 |
| M2.151 | `Journal` | ui/journal.gd:262,626 |
| M2.152 | `Pick a clue, or something from the bag, and show it.` | ui/journal.gd:269 |
| M2.153 | `Pick two clues and Connect them to work something out.` | ui/journal.gd:270,629 |
| M2.154 | `Show it` | ui/journal.gd:328 |
| M2.155 | `Show nothing` | ui/journal.gd:330 |
| M2.156 | `Enemy Codex` | ui/journal.gd:333,626,631 |
| M2.157 | `Next page` | ui/journal.gd:335,717 |
| M2.158 | `Connect` | ui/journal.gd:338 |
| M2.159 | `Close` | ui/journal.gd:340 |
| M2.160 | `Nothing written down yet.` | ui/journal.gd:361 |
| M2.161 | `Something you knew is gone.` | ui/journal.gd:375 |
| M2.162 | `<number> things you knew are gone.` | ui/journal.gd:375 |
| M2.163 | `In the bag` | ui/journal.gd:382 |
| M2.164 | `Worked out` | ui/journal.gd:409 |
| M2.165 | `Pick something to read it.` | ui/journal.gd:419 |
| M2.166 | `Worked out from: <…> and <…>` | ui/journal.gd:429 |
| M2.167 | `Worked out: <…>` | ui/journal.gd:496 |
| M2.168 | `New clue: <…>` | ui/journal.gd:496 |
| M2.169 | `A page for every enemy - written when Enfina or Prometheus study one. A boss has a second page, once it has shown more of itself.` | ui/journal.gd:628 |
| M2.170 | `Clues` | ui/journal.gd:631 |
| M2.171 | `   (<number> of <number> pages)` | ui/journal.gd:675 |
| M2.172 | `Not yet studied` | ui/journal.gd:682 |
| M2.173 | `<number> of <number> written up.` | ui/journal.gd:685 |
| M2.174 | `Pick an enemy to read their page.` | ui/journal.gd:695 |
| M2.175 | `Page <number> of <number>` | ui/journal.gd:706 |
| M2.176 | ` - the next is written once they have shown more of themselves` | ui/journal.gd:708 |
| M2.177 | `First page` | ui/journal.gd:717 |
| M2.178 | `New - written since you last read the codex.` | ui/journal.gd:782 |
| M2.179 | `New since you last read it: ↵ ` | ui/journal.gd:791 |
| M2.180 | `Built around` | ui/journal.gd:812 |
| M2.181 | `The attribute they are built around: <number> at level 1, climbing to <number> at <number>.` | ui/journal.gd:814 |
| M2.182 | `Their second attribute: half their main one, never under <number>.` | ui/journal.gd:817 |
| M2.183 | `These are the defaults, and subject to change: a skill that inflicts this can carry its own duration, and any damage it deals scales with whoever inflicted it.` | ui/glossary_panel.gd:26 |
| M2.184 | `Back` | ui/glossary_panel.gd:94 |
| M2.185 | `Glossary` | ui/glossary_panel.gd:114 |
| M2.186 | `Character intros` | ui/glossary_panel.gd:116,126 |
| M2.187 | `Passive Skills` | ui/glossary_panel.gd:120,177 |
| M2.188 | `Conditions` | ui/glossary_panel.gd:138 |
| M2.189 | `The Gates` | ui/glossary_panel.gd:151 |
| M2.190 | `their file in data/characters/ or data/enemies/, under Glossary Text` | ui/glossary_panel.gd:193 |
| M2.191 | `[b]Defaults[/b]` | ui/glossary_panel.gd:202 |
| M2.192 | `Lasts <number> of the afflicted's own turns, and is gone as <…>.` | ui/glossary_panel.gd:203 |
| M2.193 | `the next one starts` | ui/glossary_panel.gd:205 |
| M2.194 | `the last one ends` | ui/glossary_panel.gd:205 |
| M2.195 | `Movement <number> tile(s).` | ui/glossary_panel.gd:211 |
| M2.196 | `Accuracy <number>.` | ui/glossary_panel.gd:213 |
| M2.197 | `Defense <number>%, for as long as it lasts.` | ui/glossary_panel.gd:215 |
| M2.198 | `Every skill they use reaches <number> tile(s), however far it normally goes.` | ui/glossary_panel.gd:217 |
| M2.199 | `Blown up to <number> tile(s) across the map at the start of each of their turns.` | ui/glossary_panel.gd:219 |
| M2.200 | `taking their turn at all` | ui/glossary_panel.gd:222 |
| M2.201 | `secondary actions` | ui/glossary_panel.gd:226 |
| M2.202 | `reacting when somebody leaves their reach` | ui/glossary_panel.gd:228 |
| M2.203 | `closing on their nearest enemy` | ui/glossary_panel.gd:230 |
| M2.204 | `Stops them ` | ui/glossary_panel.gd:232 |
| M2.205 | `Lasts as long as the grip: until they break free with their main action, or whoever holds them lets go, is not beside them, or either of them is teleported, shoved or thrown.` | ui/glossary_panel.gd:234 |
| M2.206 | `[b]How it works[/b]` | ui/glossary_panel.gd:245,281 |
| M2.207 | `Reaches the tile beside them.` | ui/glossary_panel.gd:247 |
| M2.208 | `Reaches <number> to <number> tiles.` | ui/glossary_panel.gd:249 |
| M2.209 | `A melee move.` | ui/glossary_panel.gd:250 |
| M2.210 | `A ranged move.` | ui/glossary_panel.gd:250 |
| M2.211 | `Catches everything within <number> tile(s) of where it lands.` | ui/glossary_panel.gd:252 |
| M2.212 | `Cast through the <…>.` | ui/glossary_panel.gd:254 |
| M2.213 | `Costs no gate.` | ui/glossary_panel.gd:256 |
| M2.214 | `Only ever a reaction: it is never used on your own turn.` | ui/glossary_panel.gd:258 |
| M2.215 | `Spent from the <…> action.` | ui/glossary_panel.gd:260 |
| M2.216 | `Comes at level <number>.` | ui/glossary_panel.gd:262 |
| M2.217 | `Never misses: it lands in full on anyone whose <…> it beats, and as a graze on anyone it does not.` | ui/glossary_panel.gd:264 |
| M2.218 | `Hits <number>% of the time.` | ui/glossary_panel.gd:266 |
| M2.219 | `Goes straight through <number>% of the target's Defense.` | ui/glossary_panel.gd:268 |
| M2.220 | `Goes off on its own when <…>.` | ui/glossary_panel.gd:270 |
| M2.221 | `The Mimic cannot copy it.` | ui/glossary_panel.gd:272 |
| M2.222 | `<…>. Never chosen - it is simply part of who has it.` | ui/glossary_panel.gd:282 |
| M2.223 | `[b]Who has it[/b]` | ui/glossary_panel.gd:291 |
| M2.224 | `[i]Nothing written here yet. Write it in <…>.[/i]` | ui/glossary_panel.gd:450 |
| M2.225 | `Prisoners` | ui/interrogation_panel.gd:47 |
| M2.226 | `Taken alive. Question them, then let them go or hand them over to the watch.` | ui/interrogation_panel.gd:52 |
| M2.227 | `Done` | ui/interrogation_panel.gd:68 |
| M2.228 | `<number> taken` | ui/interrogation_panel.gd:91 |
| M2.229 | `knocked out` | ui/interrogation_panel.gd:91 |
| M2.230 | `Question` | ui/interrogation_panel.gd:97 |
| M2.231 | `Let go` | ui/interrogation_panel.gd:102 |
| M2.232 | `Hand over` | ui/interrogation_panel.gd:107 |
| M2.233 | `They have nothing worth telling.` | ui/interrogation_panel.gd:138 |
| M2.234 | `Handed over to the watch.` | ui/interrogation_panel.gd:153 |
| M2.235 | `Let go.` | ui/interrogation_panel.gd:153 |

Yours:
- M2.1:
- M2.2:
- M2.3:
- M2.4:
- M2.5:
- M2.6:
- M2.7:
- M2.8:
- M2.9:
- M2.10:
- M2.11:
- M2.12:
- M2.13:
- M2.14:
- M2.15:
- M2.16:
- M2.17:
- M2.18:
- M2.19:
- M2.20:
- M2.21:
- M2.22:
- M2.23:
- M2.24:
- M2.25:
- M2.26:
- M2.27:
- M2.28:
- M2.29:
- M2.30:
- M2.31:
- M2.32:
- M2.33:
- M2.34:
- M2.35:
- M2.36:
- M2.37:
- M2.38:
- M2.39:
- M2.40:
- M2.41:
- M2.42:
- M2.43:
- M2.44:
- M2.45:
- M2.46:
- M2.47:
- M2.48:
- M2.49:
- M2.50:
- M2.51:
- M2.52:
- M2.53:
- M2.54:
- M2.55:
- M2.56:
- M2.57:
- M2.58:
- M2.59:
- M2.60:
- M2.61:
- M2.62:
- M2.63:
- M2.64:
- M2.65:
- M2.66:
- M2.67:
- M2.68:
- M2.69:
- M2.70:
- M2.71:
- M2.72:
- M2.73:
- M2.74:
- M2.75:
- M2.76:
- M2.77:
- M2.78:
- M2.79:
- M2.80:
- M2.81:
- M2.82:
- M2.83:
- M2.84:
- M2.85:
- M2.86:
- M2.87:
- M2.88:
- M2.89:
- M2.90:
- M2.91:
- M2.92:
- M2.93:
- M2.94:
- M2.95:
- M2.96:
- M2.97:
- M2.98:
- M2.99:
- M2.100:
- M2.101:
- M2.102:
- M2.103:
- M2.104:
- M2.105:
- M2.106:
- M2.107:
- M2.108:
- M2.109:
- M2.110:
- M2.111:
- M2.112:
- M2.113:
- M2.114:
- M2.115:
- M2.116:
- M2.117:
- M2.118:
- M2.119:
- M2.120:
- M2.121:
- M2.122:
- M2.123:
- M2.124:
- M2.125:
- M2.126:
- M2.127:
- M2.128:
- M2.129:
- M2.130:
- M2.131:
- M2.132:
- M2.133:
- M2.134:
- M2.135:
- M2.136:
- M2.137:
- M2.138:
- M2.139:
- M2.140:
- M2.141:
- M2.142:
- M2.143:
- M2.144:
- M2.145:
- M2.146:
- M2.147:
- M2.148:
- M2.149:
- M2.150:
- M2.151:
- M2.152:
- M2.153:
- M2.154:
- M2.155:
- M2.156:
- M2.157:
- M2.158:
- M2.159:
- M2.160:
- M2.161:
- M2.162:
- M2.163:
- M2.164:
- M2.165:
- M2.166:
- M2.167:
- M2.168:
- M2.169:
- M2.170:
- M2.171:
- M2.172:
- M2.173:
- M2.174:
- M2.175:
- M2.176:
- M2.177:
- M2.178:
- M2.179:
- M2.180:
- M2.181:
- M2.182:
- M2.183:
- M2.184:
- M2.185:
- M2.186:
- M2.187:
- M2.188:
- M2.189:
- M2.190:
- M2.191:
- M2.192:
- M2.193:
- M2.194:
- M2.195:
- M2.196:
- M2.197:
- M2.198:
- M2.199:
- M2.200:
- M2.201:
- M2.202:
- M2.203:
- M2.204:
- M2.205:
- M2.206:
- M2.207:
- M2.208:
- M2.209:
- M2.210:
- M2.211:
- M2.212:
- M2.213:
- M2.214:
- M2.215:
- M2.216:
- M2.217:
- M2.218:
- M2.219:
- M2.220:
- M2.221:
- M2.222:
- M2.223:
- M2.224:
- M2.225:
- M2.226:
- M2.227:
- M2.228:
- M2.229:
- M2.230:
- M2.231:
- M2.232:
- M2.233:
- M2.234:
- M2.235:

### M3. Menus, options, saves and the end of a fight

| # | Now | Where |
|---|---|---|
| M3.1 | `The Tools` | ui/main_menu.gd:97 |
| M3.2 | `Get into the vault - the guard walking the corridor has the key. Throw pebbles to draw guards off, hide behind the crates, lift the key from his pocket, and listen for the guards you cannot see.` | ui/main_menu.gd:99 |
| M3.3 | `The Watch` | ui/main_menu.gd:102 |
| M3.4 | `A statue that never stops turning and sees through anything, a hound that smells you through walls, and a captain whose shout brings the whole barracks.` | ui/main_menu.gd:104 |
| M3.5 | `Get Enfina out. She can be seen as easily as you can, so every hiding place has to hold you both.` | ui/main_menu.gd:109 |
| M3.6 | `Find a priest's robes. The priest at the checkpoint will want a word, the hall guard will not look twice - and the door guard sees through any disguise.` | ui/main_menu.gd:114 |
| M3.7 | `Lights Out` | ui/main_menu.gd:117 |
| M3.8 | `A dark archive: put the lamps out, creep (Ctrl) over gravel and glass, lift the key from a sleeping porter and read who walks where - then steal the ledger. Guards notice a lamp gone out or a door left open.` | ui/main_menu.gd:119 |
| M3.9 | `Supper Time` | ui/main_menu.gd:122 |
| M3.10 | `Poison the aide's supper or dart him, plant a letter in the empty study, and overhear the guards in the hall - who check on each other. The cook runs for help if she sees you.` | ui/main_menu.gd:124 |
| M3.11 | `The Checkpoint` | ui/main_menu.gd:127 |
| M3.12 | `The camp is on edge. In priest's robes, a word (E beside one) calms the guards they fool - and the view on the ground shows who they fool. Lift the quartermaster's bombs, then ambush the gate (F) or slip round by the ditch.` | ui/main_menu.gd:129 |
| M3.13 | `The Familiar` | ui/main_menu.gd:132 |
| M3.14 | `Alithia's familiar (G) slips through grates nobody else fits through - scout the archive from the crawlspace, and mind the arcane ward, which feels magic through walls. Tab swaps back to the party, E sends it to her shoulder. Break the cracked wall with a spell or Cyrus's bomb - loudly. A glyph guards the archive door: let Prometheus learn InstaHack from his book first.` | ui/main_menu.gd:134 |
| M3.15 | `Not a puzzle: everything light can do, to walk round and look at. A sundial runs the clock and the calendar, signs say what each thing is and how it is placed, and there is a fight in the dark to try projectiles, fire, a Phantom Wall and the rest in.` | ui/main_menu.gd:139 |
| M3.16 | `The Wanderer's Quarter` | ui/main_menu.gd:142 |
| M3.17 | `Wandering, to walk round: N opens the map (click to pin; an arrow points the way), secrets to find (notes, stashes, a cracked wall, marks only Cyrus's eyes or a lamp show), a ledge and its ladder, a door barred from the far side, a pond that freezes and a lane that floods, people keeping hours, a foe on the roam, rest spots to travel between by Iris's rainbow, things that talk, and an archive that will not stay put. Sleep by the yard's fire to dream.` | ui/main_menu.gd:144 |
| M3.18 | `Stay out of the guards' sight - what they can see is tinted on the ground. Move with WASD, dash with Shift. The bar along the top shows everything else you can do, and its key.` | ui/main_menu.gd:150 |
| M3.19 | `Messengers of Truth` | ui/main_menu.gd:268 |
| M3.20 | `Continue` | ui/main_menu.gd:285 |
| M3.21 | `Load Game` | ui/main_menu.gd:289 |
| M3.22 | `Play` | ui/main_menu.gd:293 |
| M3.23 | `Players` | ui/main_menu.gd:297 |
| M3.24 | `Arena Mode` | ui/main_menu.gd:300 |
| M3.25 | `Stealth Stages` | ui/main_menu.gd:303,336 |
| M3.26 | `Clues Demo` | ui/main_menu.gd:304 |
| M3.27 | `Dungeon Demo` | ui/main_menu.gd:305 |
| M3.28 | `Town Demo` | ui/main_menu.gd:306 |
| M3.29 | `Card Game` | ui/main_menu.gd:308 |
| M3.30 | `Glossary` | ui/main_menu.gd:311 |
| M3.31 | `Exit` | ui/main_menu.gd:312 |
| M3.32 | `Where to begin` | ui/main_menu.gd:320 |
| M3.33 | `Resolution` | ui/main_menu.gd:429 |
| M3.34 | `Volume` | ui/main_menu.gd:430 |
| M3.35 | `Comfort` | ui/main_menu.gd:431 |
| M3.36 | `Back` | ui/main_menu.gd:576 |
| M3.37 | `Restart Stage` | ui/pause_ui.gd:109 |
| M3.38 | `Save Game` | ui/pause_ui.gd:118 |
| M3.39 | `Load Game` | ui/pause_ui.gd:124 |
| M3.40 | `Party Management` | ui/pause_ui.gd:130 |
| M3.41 | `Comfort` | ui/pause_ui.gd:166,294 |
| M3.42 | `Back` | ui/pause_ui.gd:301 |
| M3.43 | `Glossary` | ui/pause_ui.tscn:36 |
| M3.44 | `Arena Mode` | ui/pause_ui.tscn:44 |
| M3.45 | `Main Menu` | ui/pause_ui.tscn:48 |
| M3.46 | `Return` | ui/level_select.gd:60 |
| M3.47 | `PARTY LOST` | ui/level_select.gd:123 |
| M3.48 | `Everyone has fallen. Reset to fight again.` | ui/level_select.gd:126 |
| M3.49 | `Everybody whole.` | ui/level_select.gd:131 |
| M3.50 | `Save Game` | ui/save_load_panel.gd:41 |
| M3.51 | `Load Game` | ui/save_load_panel.gd:41 |
| M3.52 | `Yes` | ui/save_load_panel.gd:60 |
| M3.53 | `No` | ui/save_load_panel.gd:65 |
| M3.54 | `Back` | ui/save_load_panel.gd:70 |
| M3.55 | `Write over this save?` | ui/save_load_panel.gd:107 |
| M3.56 | `Load it? Anything since the last save is lost.` | ui/save_load_panel.gd:111 |
| M3.57 | `Saved.` | ui/save_load_panel.gd:143 |
| M3.58 | `It could not be saved.` | ui/save_load_panel.gd:143 |
| M3.59 | `Defeat` | ui/result_ui.gd:47,53 |
| M3.60 | `Draw` | ui/result_ui.gd:49 |
| M3.61 | `Victory` | ui/result_ui.gd:51 |
| M3.62 | `Continue` | ui/result_ui.gd:59 |
| M3.63 | `Finish` | ui/result_ui.gd:75 |
| M3.64 | `Start the dungeon again` | ui/result_ui.gd:75 |
| M3.65 | `<…> cleared` | ui/result_ui.gd:77 |
| M3.66 | `On to the next fight (no rest)` | ui/result_ui.gd:82 |
| M3.67 | `Party: ` | ui/result_ui.gd:172 |
| M3.68 | `Search the fallen (<number>)` | ui/result_ui.gd:278 |
| M3.69 | `Taken: <…>.` | ui/result_ui.gd:283 |
| M3.70 | `There is no room in anybody's bag for what is left.` | ui/result_ui.gd:283 |
| M3.71 | `Question the prisoners (<number>)` | ui/result_ui.gd:297 |
| M3.72 | `Victory` | ui/result_ui.tscn:31 |
| M3.73 | `Back to Level Select` | ui/result_ui.tscn:42 |
| M3.74 | `Main Menu` | ui/result_ui.tscn:46 |
| M3.75 | `Rest` | ui/rest_panel.gd:68 |
| M3.76 | `Inventory` | ui/rest_panel.gd:94 |
| M3.77 | `Visit <…>` | ui/rest_panel.gd:101 |
| M3.78 | `Done` | ui/rest_panel.gd:106 |
| M3.79 | `Continue` | ui/rest_panel.gd:106 |
| M3.80 | `Main menu` | ui/rest_panel.gd:114 |
| M3.81 | `A short rest: everybody standing gets back <number>% of what they lost. Nobody fallen gets up by themselves, and no gates come back. Whatever was not used, they still carry.` | ui/rest_panel.gd:125 |
| M3.82 | `Everyone is back to full health. Whatever was not used, they still carry.` | ui/rest_panel.gd:126 |
| M3.83 | `Party: ` | ui/rest_panel.gd:131 |
| M3.84 | `<…> (dead)` | ui/rest_panel.gd:141 |
| M3.85 | `The fallen` | ui/rest_panel.gd:161 |
| M3.86 | `Nobody standing can cast Resuscitate: they stay down.` | ui/rest_panel.gd:172 |
| M3.87 | `<…> can bring one back with Resuscitate, for a casting through <…> (gates: <…>). Up with <number>% of their health and rested like everybody else - and <number>% weaker until a long rest.` | ui/rest_panel.gd:174 |
| M3.88 | `Resuscitate <…>` | ui/rest_panel.gd:181 |
| M3.89 | `Meditate? <…> can bring back gates spent.` | ui/rest_panel.gd:224 |
| M3.90 | `Recover <…>'s gates?` | ui/rest_panel.gd:224 |
| M3.91 | `<number> point<…> to spend: <…>. <…>` | ui/rest_panel.gd:233 |
| M3.92 | `Meditate` | ui/rest_panel.gd:261 |
| M3.93 | `Recover gates` | ui/rest_panel.gd:261 |
| M3.94 | `<number> point<…> each` | ui/rest_panel.gd:280 |
| M3.95 | `<…> costs <number>` | ui/rest_panel.gd:323,327 |
| M3.96 | `Once until the next long rest - this rest, or a later short one.` | ui/rest_panel.gd:334 |
| M3.97 | `This can be done at only one rest in the whole dungeon - this one, or a later one.` | ui/rest_panel.gd:337 |
| M3.98 | `This can be done at <number> rests in the dungeon, and <number> <…> left.` | ui/rest_panel.gd:338 |
| M3.99 | `<…>'s gates: <…>.` | ui/rest_panel.gd:390 |
| M3.100 | `Points left: <number> of <number>` | ui/rest_panel.gd:426 |
| M3.101 | `Inventory` | ui/inventory_ui.gd:86 |
| M3.102 | `<number> gold` | ui/inventory_ui.gd:140 |
| M3.103 | `No <…> worn. Press, then press one in the stash to put it on.` | ui/inventory_ui.gd:200 |
| M3.104 | `Stash:` | ui/inventory_ui.gd:211 |
| M3.105 | `Put in the stash` | ui/inventory_ui.gd:233 |
| M3.106 | `Press a pouch or a baldric, then this, to take it off - what is in it goes into the other containers.` | ui/inventory_ui.gd:234 |
| M3.107 | `A <…> swaps for a <…>, not a <…>` | ui/inventory_ui.gd:255 |
| M3.108 | `Press a pouch or a baldric first.` | ui/inventory_ui.gd:282 |
| M3.109 | `A baldric slot - whatever is here comes into battle.` | ui/inventory_ui.gd:353 |
| M3.110 | `Press <…> on a slot` | ui/inventory_ui.gd:417 |
| M3.111 | `Click a slot` | ui/inventory_ui.gd:417 |
| M3.112 | `<…>, then another, to move or swap - including into somebody else's bag. ↵ ` | ui/inventory_ui.gd:418 |
| M3.113 | `The baldric is what comes with you into a fight; press a container's name, then another's or one in the stash, to change it.    <…> or <…> to close.` | ui/inventory_ui.gd:419 |
| M3.114 | `Store` | ui/store_screen.gd:54 |
| M3.115 | `Leave` | ui/store_screen.gd:82 |
| M3.116 | `<number> gold` | ui/store_screen.gd:141 |
| M3.117 | `Nothing the store would buy.` | ui/store_screen.gd:160 |
| M3.118 | `<…> - stash` | ui/store_screen.gd:198 |
| M3.119 | `Nobody in the party can use it` | ui/store_screen.gd:256 |
| M3.120 | `For ` | ui/store_screen.gd:257 |
| M3.121 | `Sheets` | ui/prepare_spells.gd:116 |
| M3.122 | `Character sheets` | ui/prepare_spells.gd:116 |
| M3.123 | `Glossary` | ui/prepare_spells.gd:118,118 |
| M3.124 | `Same` | ui/prepare_spells.gd:120 |
| M3.125 | `Same as last time` | ui/prepare_spells.gd:120 |
| M3.126 | `Done` | ui/prepare_spells.gd:122,122 |
| M3.127 | `<…>: prepare spells` | ui/prepare_spells.gd:163 |
| M3.128 | `Prepared spells are the ones they can cast until the next long rest. A locked spell stays prepared through it.` | ui/prepare_spells.gd:169 |
| M3.129 | ` ↵ Always prepared, over and above these and not counted among them: <…>.` | ui/prepare_spells.gd:172 |
| M3.130 | `Lock` | ui/prepare_spells.gd:231 |
| M3.131 | `Locked, it stays prepared through the next long rest. Take the lock off at a long rest to let it go.` | ui/prepare_spells.gd:233 |
| M3.132 | `Prepared <number> of <number>` | ui/prepare_spells.gd:258 |
| M3.133 | `They can prepare <number> at this level: let one go first.` | ui/prepare_spells.gd:266,283 |
| M3.134 | `<…> is locked: take the lock off first.` | ui/prepare_spells.gd:272 |
| M3.135 | `You can look through the character sheets and the glossary meanwhile.` | ui/prepare_spells.gd:325 |
| M3.136 | `Waiting for <…> to choose their spells` | ui/prepare_spells.gd:340 |
| M3.137 | ` and ` | ui/prepare_spells.gd:340 |
| M3.138 | `Back` | ui/prepare_spells.gd:400 |
| M3.139 | `<…> changes path` | ui/subclass_picker.gd:53 |
| M3.140 | `<…> chooses a path` | ui/subclass_picker.gd:53 |
| M3.141 | `Rested, a path can be changed - until the party fights again. After that, only at the next long rest.` | ui/subclass_picker.gd:58 |
| M3.142 | `One of three, kept until a long rest. Each teaches new things now and more at later levels.` | ui/subclass_picker.gd:59 |
| M3.143 | `Take this path` | ui/subclass_picker.gd:75 |
| M3.144 | `Back` | ui/subclass_picker.gd:80 |
| M3.145 | `Later` | ui/subclass_picker.gd:86 |
| M3.146 | `Choose <…>` | ui/subclass_picker.gd:119 |
| M3.147 | `Their path now` | ui/subclass_picker.gd:122 |
| M3.148 | `<…> - level <number>` | ui/subclass_picker.gd:145 |
| M3.149 | `<…> (passive) - level <number>` | ui/subclass_picker.gd:148 |
| M3.150 | `Turn to the path of the <…>?` | ui/subclass_picker.gd:154 |
| M3.151 | `Take the path of the <…>? It holds until a long rest.` | ui/subclass_picker.gd:154 |
| M3.152 | `Screen shake` | ui/comfort.gd:20 |
| M3.153 | `How hard a heavy blow, a blast or thunder rattles the view` | ui/comfort.gd:20 |
| M3.154 | `How bright the screen's flashes are: lightning, a killing blow, a white-out` | ui/comfort.gd:21 |
| M3.155 | `Camera sway` | ui/comfort.gd:22 |
| M3.156 | `How much the view trails behind the party, looks ahead and leans into a blow` | ui/comfort.gd:22 |
| M3.157 | `How hard a controller rumbles. Nothing on a keyboard` | ui/comfort.gd:23 |
| M3.158 | `Slow motion` | ui/comfort_dials.gd:20 |
| M3.159 | `The world slowing for a moment at a last blow, a boss felled, a stagger` | ui/comfort_dials.gd:21 |
| M3.160 | `Card game: fast` | ui/comfort_dials.gd:28 |
| M3.161 | `The card game plays its cards and blows out at twice the speed` | ui/comfort_dials.gd:29 |
| M3.162 | `Very slow` | ui/game_settings.gd:14 |
| M3.163 | `Very fast` | ui/game_settings.gd:14 |
| M3.164 | `Fake fullscreen` | ui/game_settings.gd:138 |
| M3.165 | `The game takes the screen over - switching to another window takes a moment` | ui/game_settings.gd:140 |
| M3.166 | `A borderless window covering the whole screen - switching away is instant` | ui/game_settings.gd:141 |
| M3.167 | `A window, at whichever size is picked below` | ui/game_settings.gd:142 |
| M3.168 | `Display: <…>` | ui/window_mode_picker.gd:50 |
| M3.169 | `The buttons, portraits and log of a fight and a map, at <number>%` | ui/ui_scale_picker.gd:29 |
| M3.170 | `Interface size: <…>` | ui/ui_scale_picker.gd:49 |
| M3.171 | `Music` | ui/volume_sliders.gd:16 |
| M3.172 | `Sound effects` | ui/volume_sliders.gd:17 |
| M3.173 | `Figures lit as shapes` | ui/figure_shapes_toggle.gd:8 |
| M3.174 | `The light falls on each figure as on a shape worked out from its picture. Off, as on a flat picture` | ui/figure_shapes_toggle.gd:9 |
| M3.175 | `Skip  >>` | ui/dialogue_balloon.gd:426 |
| M3.176 | `Skip to the end of the conversation. Everything it does still happens.` | ui/dialogue_balloon.gd:427 |
| M3.177 | `Skip the rest of this conversation? ↵ Everything it does still happens.` | ui/dialogue_balloon.gd:526 |
| M3.178 | `Skip` | ui/dialogue_balloon.gd:537 |
| M3.179 | `Keep reading` | ui/dialogue_balloon.gd:544 |

Yours:
- M3.1:
- M3.2:
- M3.3:
- M3.4:
- M3.5:
- M3.6:
- M3.7:
- M3.8:
- M3.9:
- M3.10:
- M3.11:
- M3.12:
- M3.13:
- M3.14:
- M3.15:
- M3.16:
- M3.17:
- M3.18:
- M3.19:
- M3.20:
- M3.21:
- M3.22:
- M3.23:
- M3.24:
- M3.25:
- M3.26:
- M3.27:
- M3.28:
- M3.29:
- M3.30:
- M3.31:
- M3.32:
- M3.33:
- M3.34:
- M3.35:
- M3.36:
- M3.37:
- M3.38:
- M3.39:
- M3.40:
- M3.41:
- M3.42:
- M3.43:
- M3.44:
- M3.45:
- M3.46:
- M3.47:
- M3.48:
- M3.49:
- M3.50:
- M3.51:
- M3.52:
- M3.53:
- M3.54:
- M3.55:
- M3.56:
- M3.57:
- M3.58:
- M3.59:
- M3.60:
- M3.61:
- M3.62:
- M3.63:
- M3.64:
- M3.65:
- M3.66:
- M3.67:
- M3.68:
- M3.69:
- M3.70:
- M3.71:
- M3.72:
- M3.73:
- M3.74:
- M3.75:
- M3.76:
- M3.77:
- M3.78:
- M3.79:
- M3.80:
- M3.81:
- M3.82:
- M3.83:
- M3.84:
- M3.85:
- M3.86:
- M3.87:
- M3.88:
- M3.89:
- M3.90:
- M3.91:
- M3.92:
- M3.93:
- M3.94:
- M3.95:
- M3.96:
- M3.97:
- M3.98:
- M3.99:
- M3.100:
- M3.101:
- M3.102:
- M3.103:
- M3.104:
- M3.105:
- M3.106:
- M3.107:
- M3.108:
- M3.109:
- M3.110:
- M3.111:
- M3.112:
- M3.113:
- M3.114:
- M3.115:
- M3.116:
- M3.117:
- M3.118:
- M3.119:
- M3.120:
- M3.121:
- M3.122:
- M3.123:
- M3.124:
- M3.125:
- M3.126:
- M3.127:
- M3.128:
- M3.129:
- M3.130:
- M3.131:
- M3.132:
- M3.133:
- M3.134:
- M3.135:
- M3.136:
- M3.137:
- M3.138:
- M3.139:
- M3.140:
- M3.141:
- M3.142:
- M3.143:
- M3.144:
- M3.145:
- M3.146:
- M3.147:
- M3.148:
- M3.149:
- M3.150:
- M3.151:
- M3.152:
- M3.153:
- M3.154:
- M3.155:
- M3.156:
- M3.157:
- M3.158:
- M3.159:
- M3.160:
- M3.161:
- M3.162:
- M3.163:
- M3.164:
- M3.165:
- M3.166:
- M3.167:
- M3.168:
- M3.169:
- M3.170:
- M3.171:
- M3.172:
- M3.173:
- M3.174:
- M3.175:
- M3.176:
- M3.177:
- M3.178:
- M3.179:

### M4. Maps, stealth, the clock and the calendar

| # | Now | Where |
|---|---|---|
| M4.1 | `Hop over the barrel beside you to the other side.` | ui/stealth_bar.gd:100 |
| M4.2 | `Start the fight here, on your terms: every guard who hadn't noticed you loses their first turn.` | ui/stealth_bar.gd:105 |
| M4.3 | `Creep` | ui/stealth_bar.gd:112 |
| M4.4 | `Stealth mode: walk slowly, without a sound, and no guard who cannot see you notices you - across gravel, puddles and broken glass too. Walking without it near a guard, he does, walls or no walls. <…>.` | ui/stealth_bar.gd:113 |
| M4.5 | `Push the stick only a little way, or click to keep it on` | ui/stealth_bar.gd:114 |
| M4.6 | `<…>, or click, turns it on and off` | ui/stealth_bar.gd:114 |
| M4.7 | `Patience` | ui/stealth_bar.gd:115 |
| M4.8 | `Hold it (or <…>) and time runs twice as fast - for waiting out a patrol. Let go and it is back to normal.` | ui/stealth_bar.gd:116 |
| M4.9 | `Vault` | ui/stealth_bar.gd:117 |
| M4.10 | `Take down` | ui/stealth_bar.gd:118 |
| M4.11 | `Left click` | ui/stealth_bar.gd:118,273,277,282 |
| M4.12 | `Pick pocket` | ui/stealth_bar.gd:119 |
| M4.13 | `Right click` | ui/stealth_bar.gd:119,285 |
| M4.14 | `Ambush` | ui/stealth_bar.gd:120 |
| M4.15 | `Hide` | ui/stealth_bar.gd:121 |
| M4.16 | `Wear it` | ui/stealth_bar.gd:167,392 |
| M4.17 | ` ↵ On the map while you point at it: grey - fooled by it, amber - would stop you with questions, purple - sees through it.` | ui/stealth_bar.gd:168 |
| M4.18 | `Changing into <…> <number>s` | ui/stealth_bar.gd:171 |
| M4.19 | `Stirring in <…> <number>s` | ui/stealth_bar.gd:173 |
| M4.20 | `Invisible <…>` | ui/stealth_bar.gd:175 |
| M4.21 | `Disguised as <…>` | ui/stealth_bar.gd:178 |
| M4.22 | `somebody else` | ui/stealth_bar.gd:178 |
| M4.23 | `Hidden` | ui/stealth_bar.gd:180 |
| M4.24 | `Creeping` | ui/stealth_bar.gd:182 |
| M4.25 | `Walking openly` | ui/stealth_bar.gd:182 |
| M4.26 | ` in the dark` | ui/stealth_bar.gd:184 |
| M4.27 | `How on edge the guards are. Wary and Alarmed guards walk quicker, look wider and grow sure quicker. It never settles by itself - a word with a guard your disguise fools (<…> beside one) settles it a level.` | ui/stealth_bar.gd:193 |
| M4.28 | ` A body was found: it will not settle below <…>.` | ui/stealth_bar.gd:195 |
| M4.29 | `Unseen` | ui/stealth_bar.gd:196 |
| M4.30 | `Nobody has so much as begun to notice you yet.` | ui/stealth_bar.gd:198 |
| M4.31 | `Aiming <…> - <…> or <…><…>` | ui/stealth_bar.gd:208 |
| M4.32 | ` (D-pad: next)` | ui/stealth_bar.gd:208 |
| M4.33 | `Aiming <…> - click<…>` | ui/stealth_bar.gd:210 |
| M4.34 | ` (<…>: next)` | ui/stealth_bar.gd:210 |
| M4.35 | `Throw <…> x<number> (<…>)` | ui/stealth_bar.gd:212 |
| M4.36 | `Throw it at a guard within <number> tiles you can see. <…>` | ui/stealth_bar.gd:214 |
| M4.37 | `Throw it somewhere within <number> tiles you can see; guards within <number> tiles of where it lands go to look.` | ui/stealth_bar.gd:216 |
| M4.38 | ` While aiming, the D-pad's left and right pick the thing to throw.` | ui/stealth_bar.gd:220 |
| M4.39 | ` While aiming, <…> again picks the next thing to throw.` | ui/stealth_bar.gd:222 |
| M4.40 | ` Thrown from a hiding spot, anybody who can see the spot sees you do it.` | ui/stealth_bar.gd:223 |
| M4.41 | `Aim this instead. <…>` | ui/stealth_bar.gd:243 |
| M4.42 | `Listening <number>s` | ui/stealth_bar.gd:249 |
| M4.43 | `Ears <number>s` | ui/stealth_bar.gd:252 |
| M4.44 | `Ears` | ui/stealth_bar.gd:255 |
| M4.45 | `Hear every guard through the walls for <number> seconds.` | ui/stealth_bar.gd:257 |
| M4.46 | `Dash <number>s` | ui/stealth_bar.gd:262 |
| M4.47 | `Dash` | ui/stealth_bar.gd:262 |
| M4.48 | `A burst of <number> tiles, then <number> seconds to recover. Anyone who sees it grows sure <number> times as fast, and guards within <number> tiles hear it.` | ui/stealth_bar.gd:263 |
| M4.49 | `<…> to knock them out. It is heard: guards within <number> tiles come to look, and one who sees them lying there raises the alarm.` | ui/stealth_bar.gd:272 |
| M4.50 | `Hide body` | ui/stealth_bar.gd:277 |
| M4.51 | `Drop body` | ui/stealth_bar.gd:277 |
| M4.52 | `Into the hiding spot beside you - out of sight, but a guard who comes within a couple of tiles of it will notice. Nobody can hide there any more.` | ui/stealth_bar.gd:278 |
| M4.53 | `Leave them here. Stand beside a free hiding spot to hide them in it instead.` | ui/stealth_bar.gd:279 |
| M4.54 | `Drag body` | ui/stealth_bar.gd:282 |
| M4.55 | `Pick them up and drag them after you, at half your pace. Any guard who sees you at it knows you at once.` | ui/stealth_bar.gd:283 |
| M4.56 | `<…> to lift what they carry, without them noticing.` | ui/stealth_bar.gd:285 |
| M4.57 | `Take the disguise off and slip back out of sight` | ui/stealth_bar.gd:290 |
| M4.58 | `Through the <…>'s eyes` | ui/stealth_bar.gd:295 |
| M4.59 | `Only Cyrus, or somebody invisible, can go unnoticed: anybody else walking near a guard is noticed, walls or no walls. Standing still, nobody is.` | ui/stealth_bar.gd:305 |
| M4.60 | `Let the <…> go` | ui/stealth_bar.gd:322 |
| M4.61 | `<…> switches between the <…> and the party; <…>, while steering it, sends it to <…>'s shoulder.` | ui/stealth_bar.gd:324 |
| M4.62 | `Times noticed` | ui/stealth_scorecard.gd:62 |
| M4.63 | `Bodies found` | ui/stealth_scorecard.gd:66 |
| M4.64 | `Pockets picked` | ui/stealth_scorecard.gd:67 |
| M4.65 | `Continue` | ui/stealth_scorecard.gd:79 |
| M4.66 | `Spells` | ui/outside_moves_panel.gd:84 |
| M4.67 | `Items` | ui/outside_moves_panel.gd:86 |
| M4.68 | `Out of combat only` | ui/outside_moves_panel.gd:90 |
| M4.69 | `Only the spells for outside a fight.` | ui/outside_moves_panel.gd:93 |
| M4.70 | `Ready` | ui/outside_moves_panel.gd:99 |
| M4.71 | `Click a move to hold it back for a guard stepping into its reach, into an area you mark, or being hit. Whoever readies it has to keep that in sight, or it is lost.` | ui/outside_moves_panel.gd:102 |
| M4.72 | `Stay` | ui/outside_moves_panel.gd:110 |
| M4.73 | `The leader stays where they are, and the next of the party leads. Walk back up to them to bring them along again.` | ui/outside_moves_panel.gd:111 |
| M4.74 | `Those waiting walk over to the leader by the shortest, safest way they know: over ground the party has seen, round the traps it knows of, keeping from the guards it can see. What they do not know of, they walk into.` | ui/outside_moves_panel.gd:125 |
| M4.75 | `Tab` | ui/outside_moves_panel.gd:185 |
| M4.76 | `Call` | ui/outside_moves_panel.gd:214 |
| M4.77 | `No out-of-combat spells.` | ui/outside_moves_panel.gd:325 |
| M4.78 | `No skills.` | ui/outside_moves_panel.gd:325 |
| M4.79 | `No spells.` | ui/outside_moves_panel.gd:325 |
| M4.80 | `Nothing to throw that hurts.` | ui/outside_moves_panel.gd:325 |
| M4.81 | `Only where guards watch` | ui/outside_moves_panel.gd:404 |
| M4.82 | `Noise: ` | ui/outside_moves_panel.gd:406 |
| M4.83 | `Paid through the <…>, a casting for each it hides` | ui/outside_moves_panel.gd:409 |
| M4.84 | `<…> first, then <…>` | ui/outside_moves_panel.gd:413 |
| M4.85 | `Paid through the ` | ui/outside_moves_panel.gd:414 |
| M4.86 | `Invisible: ` | ui/outside_moves_panel.gd:423 |
| M4.87 | `The first since a long rest is free` | ui/outside_moves_panel.gd:428 |
| M4.88 | `Once it is out, <…> goes to it and back, and <…>, steering it, sends it to <…>'s shoulder` | ui/outside_moves_panel.gd:429 |
| M4.89 | `<…> - for when?` | ui/outside_ready_choice.gd:26 |
| M4.90 | `Cancel` | ui/outside_ready_choice.gd:39 |
| M4.91 | `A guard steps into its reach` | ui/outside_ready_choice.gd:50 |
| M4.92 | `A guard steps into a cone you point` | ui/outside_ready_choice.gd:51 |
| M4.93 | `<…> is hit` | ui/outside_ready_choice.gd:55 |
| M4.94 | `Which spell?` | ui/outside_spell_choice.gd:33 |
| M4.95 | `Cancel` | ui/outside_spell_choice.gd:63 |
| M4.96 | `Invisibility - who?` | ui/invisibility_picker.gd:33 |
| M4.97 | `Cancel` | ui/invisibility_picker.gd:72 |
| M4.98 | `Cast` | ui/invisibility_picker.gd:106 |
| M4.99 | `Choose somebody to hide` | ui/invisibility_picker.gd:107 |
| M4.100 | `<number> of <…>'s <number> castings of <…> - unseen for <…>, until they do something to a guard. Hounds still smell them.` | ui/invisibility_picker.gd:116 |
| M4.101 | `Click to put a pin down, again to take it up    <…> or <…> to close` | ui/map_screen.gd:151 |
| M4.102 | `Secrets found: <number> of <number>    Seen: <number>%` | ui/map_screen.gd:160 |
| M4.103 | `Seen: <number>%` | ui/map_screen.gd:161 |
| M4.104 | `Nothing in the way.` | ui/calendar_panel.gd:28 |
| M4.105 | `A soft, pale light. Nothing changes in a fight.` | ui/calendar_panel.gd:29 |
| M4.106 | `Grey, and the shadows soft. Nothing changes in a fight.` | ui/calendar_panel.gd:30 |
| M4.107 | `A light rain: steps are heard further on a map, prints are left in the mud, whoever starts a turn under it is Soaked, and fire on the ground burns out sooner.` | ui/calendar_panel.gd:31 |
| M4.108 | `Thick: in a fight whoever can hide is lost past 3 tiles; on a map a guard sees only as far as he would in a Dim Area. Close by, both see as ever.` | ui/calendar_panel.gd:32 |
| M4.109 | `A hard rain: steps are drowned on a map, whoever starts a turn under it is Soaked, and fire on the ground burns out sooner.` | ui/calendar_panel.gd:33 |
| M4.110 | `Snow lies and deepens through the day: deep snow costs twice to walk, Frozen lasts longer in the cold, and steps leave prints.` | ui/calendar_panel.gd:34 |
| M4.111 | `Rain and hail: whoever starts a turn under it is Soaked, and Frozen lasts longer in the cold.` | ui/calendar_panel.gd:35 |
| M4.112 | `A hard rain with wind: lightning strikes in a fight out of doors, marked a round ahead; Soaked; steps drowned.` | ui/calendar_panel.gd:36 |
| M4.113 | `A strong wind: what flies goes twice as far along it and half as far across it, and fliers are blown unless they land.` | ui/calendar_panel.gd:37 |
| M4.114 | `Wind and sand: what flies as in a wind, and thick, so whoever can hide is lost past a few tiles.` | ui/calendar_panel.gd:38 |
| M4.115 | `Wind and snow: what flies as in a wind; thick; the snow lies deep; the cold.` | ui/calendar_panel.gd:39 |
| M4.116 | `The heat of the day: Burn lasts a turn longer.` | ui/calendar_panel.gd:40 |
| M4.117 | `Ash falling and lying. A grey sky.` | ui/calendar_panel.gd:41 |
| M4.118 | `Bands of light across the sky, by night.` | ui/calendar_panel.gd:42 |
| M4.119 | `A rainbow, by day.` | ui/calendar_panel.gd:43 |
| M4.120 | `The sun darkened.` | ui/calendar_panel.gd:44 |
| M4.121 | `The Calendar` | ui/calendar_panel.gd:85 |
| M4.122 | `The month` | ui/calendar_panel.gd:91 |
| M4.123 | `The weathers` | ui/calendar_panel.gd:91 |
| M4.124 | `Close` | ui/calendar_panel.gd:99 |
| M4.125 | `Day <number>: <…>, <…>. <…>, <…>; <…>.` | ui/calendar_panel.gd:144 |
| M4.126 | `<…>, year <number>` | ui/calendar_panel.gd:219 |
| M4.127 | ` (set)` | ui/calendar_panel.gd:279 |
| M4.128 | `Now: <…>. <…>` | ui/calendar_panel.gd:314 |
| M4.129 | `<…> (day <number>): <…><…>. <…> The moon: <…>.` | ui/calendar_panel.gd:318 |
| M4.130 | `, set by a scene` | ui/calendar_panel.gd:319 |
| M4.131 | `Go to this day` | ui/calendar_panel.gd:323 |
| M4.132 | `The clock never runs back` | ui/calendar_panel.gd:323 |
| M4.133 | ` ↵ Only ever by a scene: it never comes by itself.` | ui/calendar_panel.gd:367 |
| M4.134 | ` ↵ Held for <number> days, whatever the hour, until the day's own is asked for again.` | ui/calendar_panel.gd:368 |
| M4.135 | `The day's own weather again (<…>)` | ui/calendar_panel.gd:374 |
| M4.136 | `Go round every weather (<number> seconds each)` | ui/calendar_panel.gd:379 |
| M4.137 | `<…>   (<number> of <number>)` | ui/calendar_panel.gd:401 |
| M4.138 | `Any key stops it.` | ui/calendar_panel.gd:445 |
| M4.139 | `Day <number>  <…>` | ui/clock_face.gd:52 |
| M4.140 | `A wind blowing <…>.` | ui/clock_face.gd:80 |
| M4.141 | `A strong wind blowing <…>: what flies goes twice as far <…> or <…>, and half as far <…> or <…>.` | ui/clock_face.gd:82 |
| M4.142 | `Day <number>    <…>` | ui/time_passing.gd:71 |
| M4.143 | `<…> asks to steer the <…>` | ui/familiar_request.gd:30 |
| M4.144 | `<…>, <…>'s familiar is yours to give.` | ui/familiar_request.gd:35 |
| M4.145 | `Allow` | ui/familiar_request.gd:44 |
| M4.146 | `Refuse` | ui/familiar_request.gd:49 |

Yours:
- M4.1:
- M4.2:
- M4.3:
- M4.4:
- M4.5:
- M4.6:
- M4.7:
- M4.8:
- M4.9:
- M4.10:
- M4.11:
- M4.12:
- M4.13:
- M4.14:
- M4.15:
- M4.16:
- M4.17:
- M4.18:
- M4.19:
- M4.20:
- M4.21:
- M4.22:
- M4.23:
- M4.24:
- M4.25:
- M4.26:
- M4.27:
- M4.28:
- M4.29:
- M4.30:
- M4.31:
- M4.32:
- M4.33:
- M4.34:
- M4.35:
- M4.36:
- M4.37:
- M4.38:
- M4.39:
- M4.40:
- M4.41:
- M4.42:
- M4.43:
- M4.44:
- M4.45:
- M4.46:
- M4.47:
- M4.48:
- M4.49:
- M4.50:
- M4.51:
- M4.52:
- M4.53:
- M4.54:
- M4.55:
- M4.56:
- M4.57:
- M4.58:
- M4.59:
- M4.60:
- M4.61:
- M4.62:
- M4.63:
- M4.64:
- M4.65:
- M4.66:
- M4.67:
- M4.68:
- M4.69:
- M4.70:
- M4.71:
- M4.72:
- M4.73:
- M4.74:
- M4.75:
- M4.76:
- M4.77:
- M4.78:
- M4.79:
- M4.80:
- M4.81:
- M4.82:
- M4.83:
- M4.84:
- M4.85:
- M4.86:
- M4.87:
- M4.88:
- M4.89:
- M4.90:
- M4.91:
- M4.92:
- M4.93:
- M4.94:
- M4.95:
- M4.96:
- M4.97:
- M4.98:
- M4.99:
- M4.100:
- M4.101:
- M4.102:
- M4.103:
- M4.104:
- M4.105:
- M4.106:
- M4.107:
- M4.108:
- M4.109:
- M4.110:
- M4.111:
- M4.112:
- M4.113:
- M4.114:
- M4.115:
- M4.116:
- M4.117:
- M4.118:
- M4.119:
- M4.120:
- M4.121:
- M4.122:
- M4.123:
- M4.124:
- M4.125:
- M4.126:
- M4.127:
- M4.128:
- M4.129:
- M4.130:
- M4.131:
- M4.132:
- M4.133:
- M4.134:
- M4.135:
- M4.136:
- M4.137:
- M4.138:
- M4.139:
- M4.140:
- M4.141:
- M4.142:
- M4.143:
- M4.144:
- M4.145:
- M4.146:

### M5. Playing together

| # | Now | Where |
|---|---|---|
| M5.1 | `Party Management` | ui/players_panel.gd:59 |
| M5.2 | `Players` | ui/players_panel.gd:59 |
| M5.3 | `Done` | ui/players_panel.gd:96 |
| M5.4 | `Keyboard and mouse` | ui/players_panel.gd:143 |
| M5.5 | `Pad <number><…>` | ui/players_panel.gd:145 |
| M5.6 | `Press one of the other player's characters to ask for them, or one of yours in their row to offer them. It changes once they agree - in a fight, as soon as the fight allows.` | ui/players_panel.gd:163 |
| M5.7 | `Each player picks who they steer of the party as it stands; anybody nobody picks is Player 1's.` | ui/players_panel.gd:165 |
| M5.8 | `Each player picks who they steer; anybody nobody picks is Player 1's.` | ui/players_panel.gd:166 |
| M5.9 | `Player <number>` | ui/players_panel.gd:208 |
| M5.10 | `Not playing yet` | ui/players_panel.gd:214 |
| M5.11 | `Waiting for the host's game` | ui/players_panel.gd:250 |
| M5.12 | `or from another machine, over the network` | ui/players_panel.gd:251 |
| M5.13 | `<…> on <…>` | ui/players_panel.gd:265 |
| M5.14 | `another pad` | ui/players_panel.gd:265 |
| M5.15 | `a pad` | ui/players_panel.gd:265 |
| M5.16 | `Press <…>, or Enter on the keyboard, to join` | ui/players_panel.gd:267 |
| M5.17 | `Press <…> to join` | ui/players_panel.gd:268 |
| M5.18 | `Over the network` | ui/players_panel.gd:296 |
| M5.19 | `Leave` | ui/players_panel.gd:309 |
| M5.20 | `Kick <…> out?` | ui/players_panel.gd:315 |
| M5.21 | `Kick out` | ui/players_panel.gd:320,333 |
| M5.22 | `Keep` | ui/players_panel.gd:325 |
| M5.23 | `Send <…>'s machine out of the game` | ui/players_panel.gd:335 |
| M5.24 | `<…> steers <…>` | ui/players_panel.gd:351 |
| M5.25 | `Over a network` | ui/net_panel.gd:32 |
| M5.26 | `Host` | ui/net_panel.gd:44 |
| M5.27 | `Host a game` | ui/net_panel.gd:44 |
| M5.28 | `Look` | ui/net_panel.gd:45 |
| M5.29 | `Look for games` | ui/net_panel.gd:45,160 |
| M5.30 | `Code or address, as the host's screen shows it` | ui/net_panel.gd:57 |
| M5.31 | `Join` | ui/net_panel.gd:63 |
| M5.32 | `Leave` | ui/net_panel.gd:67 |
| M5.33 | `Leave the game` | ui/net_panel.gd:67,199 |
| M5.34 | `Could not listen for games on this network: <…>.` | ui/net_panel.gd:112 |
| M5.35 | `Copied <…> - send it to the other player.` | ui/net_panel.gd:144 |
| M5.36 | `Looking for games...` | ui/net_panel.gd:160 |
| M5.37 | `Copy <…>` | ui/net_panel.gd:172 |
| M5.38 | `Puts <…> on the clipboard, to paste to the other player` | ui/net_panel.gd:173 |
| M5.39 | `Copy code <…>` | ui/net_panel.gd:181 |
| M5.40 | `The code for <…>, to send to the other player. It is the address written another way: they still have to be able to reach it.` | ui/net_panel.gd:182 |
| M5.41 | `Stop hosting` | ui/net_panel.gd:186 |
| M5.42 | `Hosting. On this network the other player finds this game with Look for games, or types <…>.` | ui/net_panel.gd:188 |
| M5.43 | ` or ` | ui/net_panel.gd:189 |
| M5.44 | `this machine's address` | ui/net_panel.gd:189 |
| M5.45 | `Asking the router to open the game to the internet...` | ui/net_panel.gd:192 |
| M5.46 | `Over the internet, the other player types <…>:<number>.` | ui/net_panel.gd:194 |
| M5.47 | `The router would not open the game to the internet. To play over the internet, both install a virtual LAN app - Tailscale, ZeroTier or Radmin VPN - join the same network in it, and join by the address it gives this machine.` | ui/net_panel.gd:196 |
| M5.48 | `Joined the game at <…>. The host's screen decides where everybody is.` | ui/net_panel.gd:200 |
| M5.49 | `Stop` | ui/net_panel.gd:202 |
| M5.50 | `Joining <…>...` | ui/net_panel.gd:203 |
| M5.51 | `Host a game for another player on this network, or join theirs.` | ui/net_panel.gd:205 |
| M5.52 | `No game heard on this network yet.` | ui/net_panel.gd:213 |
| M5.53 | `Join <…>  (<…>)` | ui/net_panel.gd:222 |
| M5.54 | `Another version of the game` | ui/net_panel.gd:227 |
| M5.55 | `Choose whom you play` | ui/character_choice.gd:38 |
| M5.56 | `You have joined <…>'s game. Pick who you play; <…> keeps the rest. To change it later, ask in the pause menu's Party Management.` | ui/character_choice.gd:50 |
| M5.57 | `There is only <…> in the party - <…> plays them for now.` | ui/character_choice.gd:78 |
| M5.58 | `Done` | ui/character_choice.gd:85 |
| M5.59 | `<…> keeps at least one of the party.` | ui/character_choice.gd:109 |
| M5.60 | `<…> asks to play <…>` | ui/steer_request.gd:39 |
| M5.61 | `<…> offers you <…>` | ui/steer_request.gd:39 |
| M5.62 | `<…> would be <…>'s to steer, on the map and in fights.` | ui/steer_request.gd:46 |
| M5.63 | `Agree` | ui/steer_request.gd:54 |
| M5.64 | `Refuse` | ui/steer_request.gd:60 |
| M5.65 | `Choose together - the answer you both pick is taken.` | ui/conversation_mirror.gd:138 |
| M5.66 | `The other player is reading.` | ui/conversation_mirror.gd:140 |
| M5.67 | `Press <…> to go on` | ui/conversation_mirror.gd:142 |
| M5.68 | `Waiting for the other player to choose...` | ui/conversation_mirror.gd:168 |

Yours:
- M5.1:
- M5.2:
- M5.3:
- M5.4:
- M5.5:
- M5.6:
- M5.7:
- M5.8:
- M5.9:
- M5.10:
- M5.11:
- M5.12:
- M5.13:
- M5.14:
- M5.15:
- M5.16:
- M5.17:
- M5.18:
- M5.19:
- M5.20:
- M5.21:
- M5.22:
- M5.23:
- M5.24:
- M5.25:
- M5.26:
- M5.27:
- M5.28:
- M5.29:
- M5.30:
- M5.31:
- M5.32:
- M5.33:
- M5.34:
- M5.35:
- M5.36:
- M5.37:
- M5.38:
- M5.39:
- M5.40:
- M5.41:
- M5.42:
- M5.43:
- M5.44:
- M5.45:
- M5.46:
- M5.47:
- M5.48:
- M5.49:
- M5.50:
- M5.51:
- M5.52:
- M5.53:
- M5.54:
- M5.55:
- M5.56:
- M5.57:
- M5.58:
- M5.59:
- M5.60:
- M5.61:
- M5.62:
- M5.63:
- M5.64:
- M5.65:
- M5.66:
- M5.67:
- M5.68:

## Unsure who wrote them

I can't say for sure who wrote these. Most were there in git's first commit (2026-09-09), when the interface was much smaller. The
four stage descriptions on the title screen read like yours.

On each **Yours** line, write "mine" to tell me it is yours and keep it, or write new wording. A line you leave empty stays as it is.

### N8. From The interface (`ui/`)

| # | Name | Text | Now | Where | Which way I lean |
|---|---|---|---|---|---|
| N8.1 |  | text | `Skills` | ui/combat_ui.gd:1207,1255 | from before git; can't tell |
| N8.2 |  | text | `Hit chance: <number>%` | ui/combat_ui.gd:2593 | from before git; can't tell |
| N8.3 |  | text | `Targets: <…>` | ui/combat_ui.gd:2612 | from before git; can't tell |
| N8.4 |  | text | `Area: <…>` | ui/combat_ui.gd:2620 | from before git; can't tell |
| N8.5 |  | text | `Requires a clear line of sight` | ui/combat_ui.gd:2628 | from before git; can't tell |
| N8.6 |  | text | `Effects:` | ui/combat_ui.gd:2633 | from before git; can't tell |
| N8.7 |  | text | `Line, length <number>, width <number>` | ui/combat_ui.gd:2692 | from before git; can't tell |
| N8.8 |  | text | `Cone, length <number>` | ui/combat_ui.gd:2694 | from before git; can't tell |
| N8.9 |  | text | `Radius <number>` | ui/combat_ui.gd:2696 | from before git; can't tell |
| N8.10 |  | text | `Heal: <number>-<number>` | ui/combat_ui.gd:2771 | from before git; can't tell |
| N8.11 |  | text | `Dispels <…> <…> effects` | ui/combat_ui.gd:2816 | from before git; can't tell |
| N8.12 |  | text | `Pushes target back <number> tile(s)` | ui/combat_ui.gd:2848 | from before git; can't tell |
| N8.13 |  | text | `Pulls target towards caster, up to <number> tile(s)` | ui/combat_ui.gd:2859 | from before git; can't tell |
| N8.14 |  | text | `Movement` | ui/ui.tscn:232 | from before git; can't tell |
| N8.15 |  | text | `End Turn` | ui/ui.tscn:253 | from before git; can't tell |
| N8.16 |  | text | `Select Target` | ui/ui.tscn:292 | from before git; can't tell |
| N8.17 |  | text | `Health` | ui/character_sheet.gd:938 | from before git; can't tell |
| N8.18 |  | text | `Skills` | ui/character_sheet.gd:2121 | from before git; can't tell |
| N8.19 |  | text | `Skills` | ui/glossary_panel.gd:156 | from before git; can't tell |
| N8.20 |  | text | `An introduction to the world and a tutorial stage.` | ui/main_menu.gd:65 | reads like yours |
| N8.21 |  | text | `Narrative and gameplay team dynamics with an intermediate stage.` | ui/main_menu.gd:72 | reads like yours |
| N8.22 |  | text | `A difficult stage.` | ui/main_menu.gd:78 | reads like yours |
| N8.23 |  | text | `Narrative snippet of mid to end game.` | ui/main_menu.gd:84 | reads like yours |
| N8.24 |  | text | `Options` | ui/main_menu.gd:309 | from before git; can't tell |
| N8.25 |  | text | `Pause` | ui/pause_ui.tscn:31 | from before git; can't tell |
| N8.26 |  | text | `Options` | ui/pause_ui.tscn:40 | from before git; can't tell |
| N8.27 |  | text | `Options` | ui/pause_ui.tscn:72 | from before git; can't tell |
| N8.28 |  | text | `Skills` | ui/outside_moves_panel.gd:82 | from before git; can't tell |

Yours (write "mine" to keep it as it is and tell me it is yours):
- N8.1:
- N8.2:
- N8.3:
- N8.4:
- N8.5:
- N8.6:
- N8.7:
- N8.8:
- N8.9:
- N8.10:
- N8.11:
- N8.12:
- N8.13:
- N8.14:
- N8.15:
- N8.16:
- N8.17:
- N8.18:
- N8.19:
- N8.20:
- N8.21:
- N8.22:
- N8.23:
- N8.24:
- N8.25:
- N8.26:
- N8.27:
- N8.28:
