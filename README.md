# Open-World Android Prototype

An original 3D mobile adventure prototype for Android, built with **Godot 4.3**. The game is being developed around an original gentleman-style protagonist; the character's personal name and final game title remain undecided.

## Current prototype

- Third-person player controller with follow camera
- Procedurally built city block with animated pedestrians, marked avenues, streetlights, trees, and touch movement controls
- Original 3D gentleman-style protagonist with a tailored suit, watch, and basic walk/run animation
- Private estate with exterior grounds, infinity pool, gardens, and an explorable furnished interior
- Riverside park district with walking paths, pond, benches, lighting, and a discovery objective
- Luxury showroom with original, unbranded vehicle displays
- Private aviation hangar with jet and helicopter displays
- Driveable showcase car prototype
- Unlimited fictional-money wallet HUD
- Five discoverable one-time missions:
  - Golden Plaza — ₹5,00,000 reward
  - Elite Motor Gallery — ₹10,00,000 reward
  - Private Aviation Hangar — ₹25,00,000 reward
  - Riverside Park — ₹15,00,000 reward
  - Khandwa Naka District — ₹7,50,000 reward
- Keyboard controls for desktop testing and touch controls for Android

## Planned improvements

- More story missions, collectibles, and explorable city districts
- Higher-quality original character model, animations, and sound
- More interactive vehicles and activities
- Save/load, settings, and performance tuning
- Testing on real Android devices and different screen sizes

## Getting started

1. Install **Godot Engine 4.3 or newer**.
2. Clone or download this repository.
3. In Godot, import `project.godot`.
4. Press **F6/F5** or the Play button.

## Controls

- **Desktop:** WASD / arrow keys to move; Shift to sprint; E to interact.
- **Android:** use the on-screen movement and action controls; drag the screen to rotate the camera.

## Android test build

The GitHub Actions workflow exports a debug APK for device testing. A successful project-check workflow only confirms that the project can be imported and validated; it does not mean the Android APK export succeeded. Download an APK only from a successful **Android APK** workflow run and install it as a test build.

## Project notes

- Engine: Godot 4.3
- Android package: `com.sherubhai.thedon` (legacy technical application ID; a package migration will be planned separately to avoid breaking existing installs)
- Rendering: Mobile-compatible GL Compatibility renderer
- This is a prototype, not a finished commercial release.
