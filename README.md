# Fermi

*Where is everybody?*

A first-person horror game set on a real farm in limestone country. You come home on the ninth day your father has been missing. Something on the property hunts by sound, and it brings the silence with it.

**Build 1.2** has the prologue, Chapters 1 to 4, and a free roam mode with six times of day, a fog control and entities on or off. Chapters 5 to 7 are written in [the master script](docs/MASTER_SCRIPT.md) but not built yet.

Play it with headphones, in the dark.

## Getting it

Every push builds the game for Android, Windows and Linux. Open the **Actions** tab, pick the newest run, and download the one you want from **Artifacts**. Pushing a tag such as `v0.1.0` also makes a release with all three attached.

The Android build is signed with the public test key in `ci/`, so it installs by sideloading. Make a private key before you put it in a store.

## Controls

| | Keyboard and mouse | Gamepad | Touch |
|---|---|---|---|
| Move | WASD | Left stick | Left thumb |
| Look | Mouse | Right stick | Right thumb |
| Use, pick up | E or left click | A | Use button |
| Flashlight | F | Y | Light button |
| Hold your breath | Space | Left bumper | Breath button |
| Crouch | C | B | Crouch button |
| Run | Shift | Left stick click | Run button |
| Throw | Q or right click | X | Throw button |
| Bag | Tab | Back | Bag button |
| Pause | Esc | Start | Pause button |

## How to stay alive

- Watch the needle. That is how much noise you are making.
- Move when the wind is up. Stop when it drops.
- When the world goes quiet, it is close. Hold your breath.
- What saves you in the field will kill you in the barn.
- Watch the cat. Watch the vultures.
- If something is standing up that shouldn't be, get down.

## Working on it

Open the `game` folder in **Godot 4.9-dev1** or newer. The first import takes a minute or two.

| Folder | What is in it |
|---|---|
| `game/` | The Godot project |
| `game/scripts/story.gd` | The chapters, in order |
| `game/scripts/world.gd` | Builds the farm |
| `game/scripts/woods.gd` | The woods, the track and the fire pit |
| `game/scripts/dread.gd` | Decides what is waiting for you, and when |
| `game/tests/` | `play` runs the story start to finish, `walk` walks every route on foot, `extras` plays the cottage door, fetch and every small fright, `shots` renders views |
| `docs/MASTER_SCRIPT.md` | Story, entities, chapters, features and build plan |
| `tools/` | The Python that made the buildings, land, creatures, textures and sound. The scripts expect their source downloads in `/home/claude`, so treat them as a record of how things were made |

Run a test with `godot --headless --fixed-fps 60 --path game res://tests/walk.tscn`.

See [CREDITS.md](CREDITS.md) for everyone whose work is in here.
