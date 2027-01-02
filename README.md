# Fermi

*Where is everybody?*

A first-person horror game set on a real farm in limestone country. You come home on the ninth day your father has been missing. Something on the property hunts by sound, and it brings the silence with it.

**Build 1.7** is the whole story: the prologue, seven chapters and four endings. There is also a free roam mode with six times of day, a fog control and entities on or off, and a harder game that opens once you have seen an ending. [The master script](docs/MASTER_SCRIPT.md) has all of it, endings included, so play it first.

Play it with headphones, in the dark.

## Getting it

**[Download the newest Android build](https://github.com/woodlandwhitt/Fermi/releases/latest/download/Fermi-android.apk)**, or see [every release](https://github.com/woodlandwhitt/Fermi/releases). Open the file on your phone. Android will ask you to allow installs from the app you downloaded it with. It needs Android 7.0 or newer.

Every push to `main` that touches the game runs every test, builds it on GitHub, and publishes the APK as a release named `build-N`. The same run builds Windows and Linux: open the **Actions** tab, pick the run, and look under **Artifacts**.

The Android build is signed with the public test key in `ci/`, so it installs by sideloading. Make a private key before you put it in a store.

## Controls

| | Keyboard and mouse | Gamepad | Touch |
|---|---|---|---|
| Move | WASD | Left stick | Left thumb |
| Look | Mouse | Right stick | Right thumb |
| Use, pick up | E or left click | A | Use button |
| Flashlight (in the cave, tap the recorder) | F | Y | Light button |
| Hold your breath | Space | Left bumper | Breath button |
| Crouch | C | B | Crouch button |
| Run | Shift | Left stick click | Run button |
| Throw | Q or right click | X | Throw button |
| Fresh batteries | R | Right bumper | Reload button, when it runs low |
| Bag | Tab | Back | Bag button |
| Pause | Esc | Start | Pause button |

## How to stay alive

- Watch the needle. That is how much noise you are making.
- Move when the wind is up. Stop when it drops.
- When the world goes quiet, it is close. Hold your breath.
- What saves you in the field will kill you in the barn.
- Watch the cat. Count the cats. Watch the buzzards. Watch which way its head is turned.
- Don't hide in the same place twice. It remembers.
- If something is standing up that shouldn't be, get down.
- Stuck? Tap something in the bag to use it where you are standing. Wait a while and the task will say more.

## The neural networks

The thing in the house, the people in the field and the director each run on a small neural network, on your device, with no internet. None of them is told where you are. They were trained in simulation (`tools/mind/`), and the hunter goes on learning while you play: hide in the same wardrobe twice and it will look there first. **Settings, Make it forget me** puts it back to how it was born. **Settings, Show me what it's thinking** draws its guesses on the screen. Section 5 of the [master script](docs/MASTER_SCRIPT.md) explains how they work.

## Working on it

Open the `game` folder in **Godot 4.9-dev1** or newer. The first import takes a minute or two.

| Folder | What is in it |
|---|---|
| `game/` | The Godot project |
| `game/scripts/story.gd` | The chapters, in order |
| `game/scripts/world.gd` | Builds the farm |
| `game/scripts/woods.gd` | The woods, the track and the fire pit |
| `game/scripts/film.gd` | The opening |
| `game/scripts/dread.gd`, `nerves.gd` | Decides what is waiting for you, and learns what works |
| `game/scripts/hush.gd`, `mind.gd` | The thing in the house, and the neural network it thinks with |
| `game/scripts/cave.gd`, `sink.gd`, `deck.gd` | The cave, what happens in it, and the recorder that is the only light there |
| `game/scripts/answer.gd` | The last chapter and the endings |
| `game/scripts/pack.gd` | The network the people in the field and the deer share |
| `tools/mind/` | Training for all of them, with the results it was checked against |
| `game/tests/` | `play` runs the story start to finish (`-- x`), plays each ending (`-- seven answer`, `silence`, `stand` or `listen`), and does things in the wrong order on purpose (`-- rush`, `fusefirst`, `tapefirst`, `wander`, `dark`), `fit` checks that nothing on the screen covers anything else, `through` looks for creatures inside walls, doors and furniture, `birds` checks the vultures, `cpu` times every frame, `clear` checks the trees by the tree house don't run through anything, `walk` walks every route and every staircase, `tricks` springs every scare once and checks it cleans up after itself, `extras` plays the cottage door, fetch and the other small moments, `holes` looks in every direction from everywhere you can stand for a wall or floor that isn't being drawn, `float` finds things resting on nothing, `hunt` and `packtest` set the creatures on pretend players, `look` photographs any spot |
| `docs/MASTER_SCRIPT.md` | Story, entities, chapters, features and build plan |
| `tools/` | The Python that made the buildings, land, creatures, textures and sound. The scripts expect their source downloads in `/home/claude`, so treat them as a record of how things were made |

Run a test with `godot --headless --fixed-fps 60 --path game res://tests/walk.tscn`.

See [CREDITS.md](CREDITS.md) for everyone whose work is in here.
