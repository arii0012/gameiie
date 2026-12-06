# AFTERLIGHT

A touch-first atmospheric exploration game built with Godot 4.

## Current prototype

The first playable foundation is a compact top-down exploration slice set in the Silent District. The player searches for six signal fragments while moving through a stylized neon city.

### Controls
- **Touch:** drag the virtual stick in the lower-left area to move.
- **Tap:** use the pulse dash.
- **Desktop:** WASD or arrow keys to move; click to dash.

### Run
1. Install Godot 4.3 or newer.
2. Import this folder as a project.
3. Open and run `scenes/main.tscn` (or press F6 after opening the project).

## Direction

The planned game is a premium-feeling mobile adventure with a restrained sci-fi art direction: deep navy environments, mint signal light, subtle atmospheric motion, readable touch controls and short exploration sessions.

Planned systems include district progression, a persistent shelter, equipment upgrades, narrative discoveries, sound design, accessibility options and Android export.

## Technical notes

- Godot 4 / GDScript
- Landscape mobile layout
- GL Compatibility renderer for broad mobile GPU support
- No external asset dependencies in the initial prototype


## NEON FALL RPG expansion

The project direction has expanded into a story-driven cyberpunk RPG. See [Campaign & Systems Bible](docs/CAMPAIGN_AND_SYSTEMS.md) for the five-act, ~20-hour campaign target, cast, endings, progression, equipment slots and production milestones.

### New prototype systems
- Touch-friendly cyberpunk inventory overlay with Inventory, Crafting, Shop and Vendor tabs.
- Item detail panel with rarity, type, effects, value and stack information.
- Operative status strip and equipment action area.
- Initial deterministic crafting catalogue in `data/crafting_recipes.json`, including medical supplies, armor, power cells and neural implants.

Open the inventory in the running prototype using the **INVENTORY** button. The crafting, shop and vendor tabs currently provide interface prototypes and design previews; full item transactions, recipe execution, save/load and campaign quest logic remain future implementation work.


## Settings and Android CI

The in-game gear button opens the settings panel. Preferences are stored in `user://afterlight_settings.cfg`.

- **Audio:** Master, Music and SFX mixer buses with independent volume sliders.
- **Display:** Battery Saver / Balanced / High / Ultra quality presets, 30 / 60 / 90 / 120 FPS or Unlimited, screen shake and atmospheric particle toggles.
- **Interface:** adjustable HUD scale.
- **Controls:** left- or right-handed movement stick placement, plus a readout of desktop test keys.

The settings UI, inventory panel and item detail changes use short tweens. The city adds a moving scan sweep and a dash cooldown ring. Audio sliders create separate Music and SFX buses; actual playback content still needs to be added and routed to those buses.

### Android build

GitHub Actions runs a headless Godot project import, exports a debug Android APK and uploads it as an Actions artifact. Push a tag such as `v0.1.0` to publish a GitHub Release with the APK attached. The Android preset targets arm64-v8a and requires no signing secrets for a debug APK.

The workflow has been added, but its first hosted run must pass before the APK or Release can be called verified.
