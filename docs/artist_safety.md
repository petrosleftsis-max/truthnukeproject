# Artist protection and batch saves

## Keep an original

**Double-click [Save Artist Work.cmd](../Save%20Artist%20Work.cmd)** in the project folder. Wait for the verified file count. Every run creates a new dated folder in **Messengers of Truth - Art Backups** beside the project, outside Git and Godot. This captures the entire `art/` tree, including drawings, layered sources, animation resources, import settings and future files.

**For a delivery still outside the project**, drop one folder containing the entire batch onto the same shortcut. This backs up that folder only, including subfolders. Choose just the intended delivery. The script copies every file inside. It leaves the delivery in place. Keep private source documents outside the game repository.

- Wait for drawing and export tools to finish saving first. The launcher uses the Windows Python 3 launcher (`py -3`), the standard library and local folders. It rejects links and junctions. No connection to a model or upload service is involved.
- Open the new dated folder and check for **VERIFIED.txt**. **Files** contains the originals in their folder structure. **SHA256SUMS** lists each file and its verified digest. A folder without the verified marker is incomplete. Keep the originals and rerun after resolving the error.
- Each save is a full copy. Earlier versions stay in place. No automatic pruning or overwrite. To recover work, copy the desired version from Files into a fresh folder and inspect it first.
- This is a local copy on the same drive. For disk failure protection keep a second copy of verified backups on a separate drive you control. Store them outside sync or AI-indexed folders if privacy is important.

## Put art on GitHub

You can ask an assistant to commit pictures and push them, as long as it keeps the artist's art apart from the placeholders (the designer, 24 December 2026). It never opens them. It goes by what you tell it.

- **Say who made each picture.** The artist's, or a placeholder: whatever the artist did not draw, your own drawings and anything an assistant made included. If a placeholder came from somewhere else, say where. The repository is public, and not every licence allows that.
- **[art_record.csv](art_record.csv) keeps the answer**, a line for each picture or folder: `artist`, `placeholder` or `unknown`, who made it, and how that is known. A path ending in / covers everything under it that has no line of its own. Correct any line, or tell an assistant to.
- **`unknown` stays uncommitted** until you have said. An assistant does not work it out from a name, a folder or a date. The older pictures marked `unknown` are on GitHub already, so for them it matters only once one changes.
- **A picture that has changed is asked about again**, whatever its line says. The artist's work is saved over a placeholder under the same name.
- **Two kinds of commit**, never mixed: `Artist's art: ...` and `Placeholder art: ...`. When the artist's picture replaces a placeholder, the line in the record changes in the same commit.
- Save a backup first (above). A commit is not a backup of your layered sources.

## Use many frames in Godot

1. Place exported copies in a new animation folder inside `art/`. Keep a shared canvas and a numbered name such as `walk_1.png`, `walk_2.png`, …, `walk_10.png`. Save a backup when the batch is ready.
2. Let Godot import them. Open Truth Studio, press **Refresh** and select any numbered frame. Check the count, first and last names and gap count. The tool groups matching names and extensions in that directory only. Duplicate numbers block the sequence. Numbering gaps are reported and no missing images are invented.
3. Choose the animation name, FPS and loop setting. Click **Preview numbered frames**. The sheet width, height, start and count apply to sprite sheets only. If import or dimensions fail, the draft is not replaced.
4. Save the preview as a **new SpriteFrames** file under `res://animations/`. Choose a new filename for a revision. The resource points to the originals, so keep them at their paths. Assign it manually in the Inspector. Backups preserve the incoming artwork. Save separate game metadata through your usual project workflow.

## What is protected

The entire `art/` tree is automatically protected in Truth Studio. The **Artist protected** label replaces the Unprotect button. Studio also protects common image and drawing extensions and their import settings elsewhere. Adding files requires no checklist. AI instructions in AGENTS.md and CLAUDE.md cover artist work anywhere, including backups. Assistants must never feed originals to models, edit, move, replace or publish them. Since 24 December 2026 they may commit and push them, marked as [above](#put-art-on-github).

These are Studio write checks and repository instructions. Native Godot, Git, other apps and tools with filesystem access still have their ordinary permissions. For strict separation, keep master artwork offline or on an access-controlled drive outside the workspace and supply only exported copies. The backup tool does not change Windows permissions, make a Git commit or transfer files to GitHub.
