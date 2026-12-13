# Evergrove authoring guide · Godot 4.7.2

The orchard and encounter remain the designer's. None of these steps are applied to existing scenes automatically.
Use a scratch terrain scene to try the workflow. The game grid and terrain atlas cells are 256 × 256 world pixels.
The gameplay TileMap's layer 0 remains authoritative. Keep the terrain origin, tile coordinates and scale identical in the exploration and combat versions. Prefer instancing the same terrain in both.

## 1. Terraces

1. Select the gameplay TileMap. Add a **TerrainKit** child at the origin and turn **Guide** on. Sky blue ▲ marks raised ground, gold ↑ a painted climb point, ◇ a transparent blocker, ▰ a low opaque blocker and ■ a tall one. These marks are editor-only. Hide the guide when judging art.
2. In TerrainKit choose the atlas **Source Id** and add the atlas coordinates of the healthy grass, dry grass or dirt tiles to **Cells**. These are coordinates in the source image, not map positions. Select **Raised**. Supply an unused project path ending in `.tres` in **New File**. Use **Write new TileSet copy**. Nothing in the original atlas or placed map changes. Use a project-relative path such as `res://maps/tilesets/terrace_trial.tres`.
3. Inspect the new TileSet before assigning it. The original source IDs, alternatives and coordinates stay intact. The newest alternative for each selected cell retains base custom data including Cost, Burns, Water and Deadly. The changed properties are Blocks, Stands and Lift. Use ordinary walkable land as the source. Paint the alternative manually in the TileMap palette. Repeating the operation on the *new* TileSet adds another alternative.
4. Add a **TerraceEdge** directly under the TileMap, centred on one raised tile. For stairs climbing north, set **Access** to Stairs and **Foot** to South. The foot must be an adjacent walkable lower tile. A red marker means the pair is invalid. The crossing only grants ascent from the foot onto that upper tile. Ramps follow the same rule. A wider staircase uses one pair per lane. Choose **Surface** for artwork oriented uphill toward the top of the image. Existing climb costs, Cyrus's independent climbing ability and descent rules still apply. Avoid placing a Ladder or an unrestricted Climb point at a directional crossing if side access is unwanted.
5. For a retaining wall, set **Access** to None. Assign **Retaining Face** on the raised tile. The renderer draws a face on the exposed south edge only, stretched to the actual difference in lift. **Cascade** adds a transparent image over that face. Use an animated texture for flow. This is purely visual and creates no water, damage, path or movement rule. Use one TerraceEdge for all options on the same tile.

A **Ledge** is a visual lip. It does not impose a new movement rule. The original **Ladder** works at either end of an exploration step. Combat also has its existing Climb tiles, climb points and separate floors. Do not use a floor change for an ordinary single terrace.

## 2. Fences, trees and ground decoration

Use TerrainKit with a spare, dedicated atlas cell whose picture matches its intended behavior. New alternatives share the base picture. Check the custom data before painting. To make several types in sequence, work on the last copy, always writing to a new file.

| Need | Configuration | What the player can do |
| --- | --- | --- |
| Solid fence or tall trunk | Solid Fence or Tall, Blocks [0, 1], negative Lift | Cannot walk, fly or look through it, even from a terrace |
| Open fence | Open Fence, Blocks [0, 3] | No walking. Sight passes through, and it can be flown over |
| Low opaque obstacle | Existing barrel-style Blocks [0, 2] with Stands on | Blocks ordinary ground sight. A raised endpoint sees over it |
| Breakable fence in combat | A fence variant with Health chosen by the designer | Existing tile destruction rules apply. Review Name and Physical in the new TileSet |
| Persistent breakable obstruction on a watched map | **BreakableWall** with **Look** on a clear floor tile | Blocks sight and movement. When broken it stays broken. Keep the underlying tile walkable |
| Decorative tree, arch, roof | **DepthPiece**, set Kind and Picture | Visual sorting, movement and fading only. Place a separate solid tile at a solid trunk |
| Leaves, flowers, moss, debris and roots | **GroundOverlay** | Decorative only |

For transparent ground art, add **GroundOverlay** as a child of the TileMap. Keep its transform at identity and use a separate TileSet with the same tile size and layout. Paint transparent atlas cells on it, using one layer per independently editable pass. Leave physics, navigation and occluders out of that atlas. Use unmodified, single-cell stamps. The depth renderer draws the stamps on raised tops too. Keep interactive or destructible objects separate. Use a BattleObjectDefinition for combat interactions.

**Replacing an atlas.** To swap artwork at identical coordinates, set TerrainKit's **Replacement** and leave Cells empty. The replacement needs the same full image dimensions, grid, margins, separation and cell meanings. Write a new copy, then test it on a scratch map. For a rearranged atlas, repack the new images into the old coordinates or keep the original atlas source and add the new one alongside it. Automatic remapping of arbitrary rearrangements is not provided. Never delete or renumber a source while maps reference it.

## 3. What a Ranger sees

A raised watcher or target can see over a low obstacle, whichever end is high. A standing barrel is low cover, not a terrace. A missing tile, a closed door or a tall wall interrupts the line. Guard detection and the displayed cone read the same visible cells. Darkness, weather, disguises and hiding still apply. A dog smells and a magic sensor senses by their existing rules. A clear visual line is only one part of detection. Moving openly near a guard can still attract attention through cover.

## 4. Preparing a fight

- Put **StealthSetup** on the exploration map. Set **Battle Terrain** to the matching terrain. If only the characters already present should participate, leave Backup empty. Existing arrival settings still apply.
- Use **Guard** with **Combatant Key** set to the intended enemy. Empty **Patrol** holds a post. Set **Facing Degrees** and turn **Looks Around** off for a fixed gaze. For occasional glances enable it and set **Glance Every** above zero, plus Glance Degrees and Glance Seconds. Zero with Looks Around enabled sweeps instead. For patrols put **Waypoint** nodes along the terrace and enter their Point Names in Patrol. Guard routing uses the actor grid. Keep the patrol on its intended terrace and playtest the path. Actor routing does not enforce player-only climbing restrictions.
- Put one **HidingSpot** on each tile intended to conceal one person. Adjacent guards, searching guards and dogs still matter. The artwork of a hedge does not make it a hiding spot by itself.
- Try Ctrl or Creep with the party, then try **Scout with Cyrus**. The others wait where they stand. Return and Call preview the route before confirmation. Gold is the route, red is currently watched terrain known to the party. A moving patrol can change that risk.
- Compare a normal approach, an ambush and a takedown. A knocked-out guard stays out until recovered. Only unaware first-round guards get existing surprise. Combat skips deployment and starts at actual occupied cells, including valid raised cells. A duplicate cell or missing or blocked battle cell still needs a free fallback. Test both ends of a separated party and check the matching terrain if someone lands elsewhere.

## 5. Creature art

On a CombatantDefinition assign a new **FigureCanvas** to **Figure Canvas**. Blank keeps the existing artwork and size behavior. **World Size** is the intended rectangular frame size in world pixels at the creature's native size. One zero dimension preserves aspect ratio. Both zero use the old sizing. **Ground Anchor** is the normalized point in the source image that should land on the ground, measured from the top left. The default (0, 0) means bottom centre. A point at (0.5, 0.9) leaves ten percent of the picture below the foot line. Use a consistent canvas and pivot across animations. Facing mirrors the anchor.

| Mechanical size | Recommended source canvas |
| --- | --- |
| Tiny | 128 × 128 |
| Small | 256 × 256 |
| Human | 384 × 384 |
| Large | 768 × 768 |
| Enormous | 1024 × 1024, flexible |
| Monstrous | 2048–3072 px, potentially modular |
| Gigantic | Custom, potentially modular |

These are authoring resolutions. They do not set a footprint. For a higher-resolution replacement keep World Size and Ground Anchor fixed. An appearance in **CharacterLook** may supply its own Figure Canvas. Erysichthon's **Belly Canvas** can override the regular calibration when swollen. Keep his normalized eye point and belly artwork aligned to the same landmarks across both appearances. BodyPartDefinition tiles and the belly effect's tile centre remain mechanical. A new picture never moves a hitbox. Preview the SpawnMarker footprint and test both facings, both forms, idle, attack, targeting, shadows and the character sheet. Existing creatures have no new values assigned.

## 6. Rotten Fruit

Place **OrchardFruit** as an exploration interactable. Keep **Automatic** and **Only Once** off. Its ordinary interaction radius determines how close the player comes to examine it. The message reads the throw skill's range from the existing fruit resource. It gives no item and creates no attack. Keep the boss's battle fruit separate. Study of that battle object contains encounter information.

## Verification

Run `tests/run.sh sneak openly heights depth tallsprite rottenfruit erysichthon glutton` and the complete `tests/run.sh`. The test terrains exist in memory. The designer's orchard is never used as a fixture.
