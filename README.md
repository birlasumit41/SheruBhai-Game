# 🦁 Sheru Bhai: The Don — Open-World Prototype

An original, unofficial fan-made 3D mobile adventure prototype for Android, built with **Godot 4**.

> This is a community-made project, not an official game. It is not affiliated with or endorsed by the Instagram creator. The current prototype uses a placeholder avatar; use of a creator's name, likeness, voice, logos, or other protected material requires permission.

## Current build
- Godot 4 project scaffold
- Third-person 3D player controller
- Follow camera
- Procedurally-created prototype city block
- Touch-friendly on-screen movement controls
- Original stylized lion-mascot placeholder (not a real-person likeness)\n- Three discoverable exploration missions at the golden plaza, elite motor gallery and private aviation hangar, each with a one-time fictional cash reward
- Unlimited-money wallet HUD
- Private jet and helicopter display at a private hangar
- Sprint control for touch and keyboard
- Expanded city ground, streetlights and low-poly trees

## Planned features
- Original character art and animations (subject to permissions)
- Elite showroom with original supercar and superbike placeholders\n- Licensed real-world car and motorcycle collection (subject to permissions)\n- Larger explorable city and interiors
- Elite showroom with original unbranded supercars and superbikes
- Vehicle exploration (driveable vehicle controls planned)
- Expanded story missions, collectibles and rewards
- Save/load and settings
- Android performance and device testing

## Getting started
1. Install **Godot Engine 4.3 or newer**.
2. Clone or download this repository.
3. In Godot, choose **Import** and select `project.godot`.
4. Open the project and press **F6/F5** (or the Play button).

## Controls
- **Desktop:** WASD / arrow keys to move; mouse or touch-drag to orbit camera.
- **Mobile:** use the on-screen directional pad; drag the right side of the screen to rotate the camera.

See [docs/CONTROLS.md](docs/CONTROLS.md) and [ROADMAP.md](ROADMAP.md).

## Project structure
```
project.godot
scenes/Main.tscn
scripts/main.gd
scripts/player.gd
docs/CONTROLS.md
assets/README.md
```

## Android APK
Every push to `main` runs the Android debug export workflow. When it succeeds, open the [Android APK Actions](https://github.com/birlasumit41/SheruBhai-Game/actions/workflows/android-apk.yml), open the latest successful run, and download the `SheruBhai-Android-APK` artifact. The debug APK is for testing; it is not a signed store release. Test on a real Android device before treating the build as ready.

## License
The original code and project documentation are licensed under the MIT License. Third-party assets, creator identity, trademarks, and likenesses are not included in that grant. See [LICENSE](LICENSE).


## Sheru Estate interior
- Enter and exit the mansion using the on-screen ENTER MANSION / EXIT MANSION control.
- Explore an open-roof grand lobby, royal lounge, private cinema, executive office, luxury bedroom and kitchen displays.
- Gold detailing, marble-style flooring, feature wall, chandeliers and premium furniture create the fictional luxury estate.
