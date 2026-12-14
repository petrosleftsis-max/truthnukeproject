# Truth Studio

Truth Studio is an optional Godot 4.7.2 editor plugin. Enable **Project → Project Settings → Plugins → Truth Studio**, then select **Truth Studio** beside the main editor tabs. If it is missing, let the editor finish importing first. Enabling it changes your local project settings. Keep the editor's project.godot change out of commits.

## Start with a disposable area

1. **New → Map**. Enter a fresh path in an existing folder, for example `res://maps/studio_practice.tscn`. Keep shared terrain checked and include StealthSetup if you need guards. The planning rectangle is a guide. The wizard creates an empty area, places an entry point and links an independent terrain scene. Set the entry on walkable ground after painting.
2. Open the **_terrain.tscn** scene to edit the shared ground. Switch to **Map** and press **Check map**. Select the terrain layer. Choose **Palette**, sample a floor, choose **Rectangle**, then Alt + left click two corners in 2D. Right click cancels an unfinished selection. Use Godot Undo and Redo to verify the result. Save the terrain and reopen the exploration scene.
3. Set the entry, add a guard, and check the route and sight line below. Save the scene. Select **Play here** and Alt + click a walkable tile. Check the map path and launch **Explore**. The first launch can take several minutes while the private copy imports. Use F9 to inspect the live state.
4. Save any changes you want to keep. New files are real project content. Undo handles viewport edits, not file creation. Delete unwanted trial assets in Godot only after checking **References**.

### Protection and storage

**Protect** and **Unprotect** update the shared list in `docs/designer_protected.json`. Evergrove starts protected. The entire art folder and drawing formats everywhere have permanent Studio protection. See [artist safety and batch saves](artist_safety.md). Check linked terrain and resources separately. Protection constrains Studio actions on listed paths. Native Godot tools, Inspector, file editors and Git can still change them. Assistants must consult the list and ask before editing designer-owned scenes. A missing or malformed list blocks protected write paths.

**Refresh** rebuilds the disk index. **Check map** rereads the open scene. Save before comparing, copying or testing. Favourites, collections, statuses, review notes, presets and coverage are local to `.godot/`. Back up that data before clearing Godot's cache. A local status or wording vote does not change the design ledger.

## Find and organise content (A1–4, I1–7)

- Press **Ctrl + Shift + Space** to focus library search. Filter by folder category, path, name or dialogue text. Home includes recent and protected files. Select an entry, type a collection name and use **± Collection** to group it without moving files.
- **Open** uses native Godot editors or the FileSystem dock. **References** shows outgoing links and possible users. **Compare** picks two entries. Use **Create from** to duplicate a resource under a new filename. Embedded definitions are independent. Linked assets are still shared. Check the destination folder and every inherited reference.
- **Health** flags possible missing assets, duplicated keys, text format issues, suspect random calls and unmatched flags. Review hits before acting. Quoted names can collide and computed keys can be invisible. A potentially unused file may be needed at runtime.
- For a rename, save and close edited resources first. Open **References → Rename impact report**. Only clean tracked data resources qualify for the Git patch workflow. Enter a lowercase identifier, review every affected line and check old saves, scripts, string keys and external tools separately. Applying the patch changes working files outside Undo. It does not stage or commit. Stop if anything is ambiguous. Review the Git diff, reload and run the relevant suites. There is no automatic save migration.

## Build and inspect maps (B1–14)

Map Studio lives below the **2D** viewport. It uses the first TileMap as terrain. Select the layer in the panel. **Eye** and **Lock** change editor state on the node. **Solo** isolates a view temporarily. **Restore** returns to the previous view. After native edits refresh with **Check map**. Use **Select** for normal Godot interaction.

- Use the view menu for movement, elevation, cover, vision, patrol, interactions, environment, lights, sound, threat, camera or diagnostics. Choose a reported issue to locate it. These are authoring guides. Check live weather, lighting, scene transitions and dynamic blockers in Playtest. **Story → World links** includes scene dependencies as well as possible travel links.
- **Sample** takes an existing tile. **Palette** adds an atlas sample. Repeat a sample to give it more weight. Clear samples before switching sets. Choose compatible variants with matching gameplay data. **Line** and **Rectangle** use two clicks. **Terrain path** needs Godot terrain connectivity configured on the chosen tile. It uses a right-angle route and rejects incompatible changes. Use Line for unconfigured art.
- **Scatter** is for aligned GroundOverlay decorations. Use Seed and % for repeatable placement. See [Evergrove editor tools](evergrove_editor.md) for elevated variants, terrace edges, overlay setup and texture replacement.
- For **Copy region**, **Move region** or **Cut cells**, select two corners. Paste with another Alt + click. Check the destination and transform first. Occupied cells on one layer are involved. Move stays on that layer. Directional nodes, connected scenes and other layers are separate. Check orientation and collision after a transform.
- Select placed props and **Save assembly** under a fresh scene path. Pick that scene in the library, use **Use library selection**, then **Place scene**. A creature selection can supply a key for guard or encounter placement. The placement silhouette estimates scale. When saving an assembly, type its new res:// path in the placement field before pressing Save assembly.
- **Measure** takes start and end tiles. Compare Ordinary, Climber and Avoid sight. Distance and path cost answer different questions. Avoid sight checks current exposure, without predicting guard movement while the party walks.
- **Listen** estimates the strongest placed 2D source at a tile. Verify the full mix in game.

## Guards and encounters (C1–10, D1–6)

1. In an exploration scene enter a creature key such as `ranger`, choose **Place guard**, and Alt + click. Set facing and behaviour in the native Inspector. Select that guard, click **Bind selected guard**, then add **Patrol point** tiles in order. The tool creates named waypoints and appends their names. Leave a stationary guard's patrol empty.
2. Check **Vision** and **Patrol**. Scrub time, advance one second or play. Terrain sight calls StealthSight. Timing, sensor behaviour, animation and glances are illustrative. Launch **Scout** for real detection. **Ambush preview** lets F9 inspect the encounter the current watchers would build. Check who joins, surprise and positions with separated companions and an unconscious guard.
3. Select an encounter resource. Review side counts, base health, initiative, escape tiles and late arrivals. **Open placement editor** uses the existing encounter editor. Assign the encounter there, enter a creature key and use **Spawn** in Map Studio. New markers start on the enemy side. Adjust side, level and reinforcement details in the Inspector, drag the markers and use the placement editor's validation and save controls.
4. Use **Threat** as a static range estimate. It can include support skills. Check live threats in the sandbox. Configure omissions, surprise, positions, combat seed or boss phase to test a specific start. The party field sets campaign state. Encounter spawns still come from the encounter.
5. On a boss definition inspect existing phases or **Add phase**. Edit thresholds in the Inspector. Sandbox phase zero starts normally. Later indices move the boss to a health threshold and call the existing phase checks. This cannot recreate the history of earlier turns.

## Skills and creatures (E1–10, F1–7)

- **New → Skill** offers a blank definition or a filtered list of real examples. The filter looks for patterns in saved text. If a family has no match, select a specific source in the library and choose **Create from**. Use a unique filename key in the proper database folder.
- Inspect sections and edit actual properties in Godot's Inspector. Click an effect to inspect it, duplicate or move it with the row controls, or add an effect or rank. Save the resource explicitly. Review triggers, rank requirements, references and description at each level.
- Hover over the range diagram to preview reach and area on open ground. Set the level to preview the rank modifier and the standard main stat. You can then change stat, weapon and defense separately. Use **Try in isolation** with a caster, opponent and real encounter terrain for the live skill check. Reactions, allies, summons and contextual conditions may require a full encounter.
- Select a creature and change the preview level. Check base progression, branches, passives, skills and body parts. Compare related definitions using **Compare** on each. Passive editing uses the Inspector. F9 can show an offensive plan for the current actor. It does not explain every enemy decision.

## Conversations, quests and review (G1–8, H1–5, L1–5)

Select a .dialogue file to trace explicit jumps. **Inspect** includes a line number. Copy snippets into Dialogue Manager, save there and refresh. **Play from this section** opens a setup you can prefill with flags, quests and clues. Compare alternate paths. Observed lines are matched by text, so repeated or interpolated lines may mislead. The graph cannot infer all runtime conditions or identify every speaker or translation error.

**Story** lists possible flag setters and readers, conversations, a quest timeline and world links. Check file references and chapter ordering against your intended sequence. Select a quest to inspect its steps, journal text and endings. Add a step or ending and edit its fields in the Inspector. Run **Quest tests** and play the actual branches. The graph does not prove that every ending is reachable.

**Help** links to project guides and shows declarations and comments from selected scripts. **Review** reads working changes, the design ledger and wording. Record a local opinion or copy the review for discussion. This does not rewrite designer wording, grant design approval, stage changes or publish anything.

## Artwork and audio (J1–6)

Select a numbered image to preview its whole sequence with **Preview numbered frames**. Save new animation references under `res://animations/`. Select an image to check dimensions and art slots, compare two images with the blend control or preview a sprite strip. Enter frame dimensions, start, count, playback rate and loop setting. Save the preview as a **new SpriteFrames** resource. Use **Preview frames** with a different name to add another clip from that sheet. Reusing the name updates its draft. Remove a clip by entering its name and clicking **Remove named clip**. Save the combined resource before leaving the page and assign it explicitly.

On a creature preview, play, pause, step and flip. Check regular and swollen appearances. Gold marks the ground anchor, blue the footprint, red a body part and aqua the eyes. Choose the anchor or eye tool before clicking. Save the definition in the Inspector. Check mirrored sprites, targeting, effects and shadows in game before approving artwork. The preview does not render every combat effect.

For a terrain TileSet, preview a complete replacement atlas using matching coordinates. Save a new copy. Changed coordinates require a reviewed migration. Select sound files to audition them or use **Listen** on a map.

## Playtests and automated tests (K1–8)

Use Git Bash on Windows with Godot's matching `_console.exe` beside the editor. Studio calls Bash, copies saved files and imports them in a temporary project. Local save data uses **Truth Studio sandbox**. The private copy omits the same large audio folders as the harness. Run one job at a time. Avoid running the full tests concurrently from a terminal.

- Use full `res://` paths for map, dialogue and encounter. Enter comma-separated database keys for lists and integer `x,y` for tiles. Leave optional fields blank for defaults. Give a setup a name and **Save setup locally** to repeat it.
- **Explore**, **Scout**, **Ambush preview**, **Dialogue**, **Encounter** and **Skill** launch an interactive game. **Simulate** uses the game's offensive planner for party actions and normal enemy turns. Runs advance the seed. Read the log for actions, damage, healing, gates, turns and unresolved trials. A turn cap or a stalled trial can produce an unresolved result. These trials cannot establish player difficulty.
- **F6** writes a text report and a screenshot when graphics are available. **F7** takes an in-memory exploration checkpoint. **F8** restores that campaign snapshot. It does not rewind combat. **F9** toggles the live report. **F10** restarts the setup. Add your reproduction steps when sharing a report.
- Enter suite names separated by spaces. Use **Run listed**, **All**, **Retry failed** or **Show report**. The same terminal commands are `bash tests/run.sh studio` and `bash tests/run.sh`. See [the harness guide](../tests/README.md). The editor panel shows the tail of `.godot/truth_run.log`. Consult the full log for earlier errors. Local reports are named `truth_bug_*` and observed dialogue is recorded in `truth_coverage.json` there.

## Scope of this trial

The numbered groups above track the approved editor proposals. They are at different stages. Map transforms currently cover a single cell layer. Placement uses click tools and existing draggable markers. Inspector-backed editing still requires manual saves. Static checks, graph links, patrol and threat previews are estimates. Automatic atlas coordinate remapping, full conditional branch coverage, complete AI explanations and visual parity with all live effects remain open. No gameplay values or authored scenes are supplied by the plugin.

### Repeating the headless checks

Use a disposable copy with the plugin enabled, a custom user directory named `Truth Studio sandbox` and Godot 4.7.2 console. Set `MOT_STUDIO_SMOKE=1` for that process only. Run `godot --headless --editor --path <copy> --quit-after 200`. Inspect the log for script errors and the markers `STUDIO SHEET`, `STUDIO UNDO OK`, `STUDIO VIEWPORT` and `STUDIO SMOKE DONE`. The brush check edits one empty cell in memory in the copied template, undoes it and never saves. Keep these environment variables out of normal play.
