# What a map shows by itself, and how to turn it off

The game puts a good deal on a map without being asked: clouds' shadows, mist at night, leaves on the wind, fireflies. Each goes
by the hour, the season and the weather. On a place with pictures of its own they can get in the way: two mists over each other,
or leaves falling where the painter wants none.

Select the **MapSetup** node on the map, open its Light group, and tick what this map should be without under **Leaves Out**. It
holds for the map and for the fights on it. Nothing is ticked on any map today, so every map looks as it did.

| Tick | What it takes off |
| --- | --- |
| Clouds' Shadows | The shadows of clouds passing over the ground. |
| Thin Mist | The light mist of a hazy or a snowy day. |
| Low Mist At Night | The mist that lies in sheltered ground and by water, from dusk until the sun has climbed. |
| Leaves And Petals | Blossom in spring, leaves in autumn, green ones in a summer gale. |
| Birds' Shadows | A flock's shadows going over, by day. |
| Insects And Dust | What hangs in the air at dusk, dawn and noon. |
| Fireflies | On warm, still nights. |
| Moths | Round each lamp after dark. |
| Glow Round Lights | The soft glow round a lamp or a fire after dark. The light it gives stays. |
| Embers And Smoke | What rises from a flame. A window's shaft of light stays. |
| Darker Edges At Night | The view's edges, darker after dusk. |
| Far Lightning | Flashes with no thunder on a summer night before a storm. |
| Reflections Of Lights | Lamps mirrored in water, and in wet ground after rain. |
| Drops And Leaves Near The View | What drifts past close to the eye, large and soft. |
| Dappled Shade Under Trees | The moving shade under a tree's crown. |

**What cannot be ticked, because the rules use it:** rain, snow, hail, sand, ash, a fog thick enough to hide in, the dark, water,
ice, and whatever lies on the ground. A player has to see those to play by them.

To see any of it, play Stealth Stages, stage 9: its sundial goes to any hour, day and weather.

The ticks and their names are an assistant's (2026-12-25), and PROPOSAL. In code: `LightView.Shows` and `LightView.leaves_out`,
`Campaign.map_leaves_out`. A new effect of the view's own gets a name at the end of both lists. Suite `atmos`.
