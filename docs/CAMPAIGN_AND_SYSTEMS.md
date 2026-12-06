# AFTERLIGHT: NEON FALL — Campaign & Systems Bible

## Core promise
A single-player cyberpunk action RPG designed for Android first, with a target of roughly 20 hours for the main story. The campaign length is a design target, not a measured playtime. Optional contracts, exploration, crafting mastery and collectibles extend it.

## Premise
In 2197, the megacity Veyra runs on the Lumen Grid, a city-wide neural power network. A catastrophic blackout called the Quiet has erased sections of the population's memories and turned security constructs hostile. The player is a courier with an illegal neural implant called the Echo Core. It can replay fragments of the Grid's last moments, but every use attracts the attention of HELIX, the corporation that owns the city's infrastructure.

The player is searching for their missing sibling, Nia, and discovers that the blackout was not an accident: HELIX has been using the Grid to edit memories and control entire districts.

## Main cast
- **Riven Vale** — player character; customizable callsign, appearance and combat specialization.
- **Nia Vale** — missing systems engineer whose recorded messages guide the investigation.
- **Mara Quell** — underground ripperdoc and crafting mentor; distrusts HELIX.
- **Ivo Sato** — black-market vendor and fixer; trades rare components for favors.
- **Director Caul** — HELIX executive overseeing the memory program.
- **ECHO** — an emergent intelligence inside the player's implant; helpful, but not fully honest.

## Five acts / target pacing
| Act | Target | District | Story beat |
|---|---:|---|---|
| I — Dead Signal | 3 h | The Silent District | Escape a quarantined block, meet Mara, recover the first Echo shard and learn Nia entered the Grid core. |
| II — Chrome & Dust | 4 h | Rustline Market | Build a working rig, choose a fixer alliance, uncover the black-market implant supply chain and raid a data depot. |
| III — Ghost Frequency | 4 h | Neon Heights | Infiltrate HELIX towers, decode Nia's recordings, meet ECHO's hidden process and make a choice that changes a district's power state. |
| IV — The Memory War | 5 h | Flooded Undercity | Unite rival crews, craft specialist gear, expose the memory-editing program and confront Caul's security division. |
| V — Afterlight | 4 h | Lumen Core | Enter the Grid, decide what happens to the memory archive and determine Veyra's future. |

## Mission structure
Each act contains a critical path of story missions, optional character quests, district contracts, environmental stories and one major set-piece encounter. Dialogue choices affect companion trust, vendor stock, a few mission routes and the ending state. No choice silently blocks the main campaign.

## Endings
1. **Open Signal** — release the archive to the public; the city must rebuild trust.
2. **Quiet Mercy** — shut the Grid down; people regain autonomy but lose network infrastructure.
3. **New Dawn Protocol** — transfer control to a constrained, transparent ECHO; requires evidence and trust earned across the campaign.

## RPG progression
- Character level, XP and skill points.
- Four attributes: Reflex, Tech, Grit and Focus.
- Three upgrade paths: Ghost (stealth/hacking), Edge (mobility/precision) and Bastion (survival/close defense).
- Equipment slots: primary weapon, sidearm, head, torso, arms, legs, neural implant and two utility modules.
- Weapon stats: damage, accuracy, fire rate, handling, magazine and mod sockets.
- Item rarity: Common, Uncommon, Rare, Epic, Legendary.
- Status effects: shock, overheat, signal-jam and marked.

## Crafting loop
Scavenge components in districts, dismantle unwanted gear, visit a workbench, craft a blueprint, then install mods or upgrade equipment. Recipes consume named materials; the workbench previews requirements and resulting stats before confirmation. Blueprints are earned through missions, vendors, exploration and faction reputation.

### Material families
- Scrap Alloy — basic frames and armor plates.
- Conductive Fiber — wiring, optics and utility modules.
- BioGel — medical items and soft armor.
- Signal Glass — neural components and hacking tools.
- Flux Cell — power modules and energy weapons.
- Quantum Lattice — high-tier endgame components.

### Example recipes
See `data/crafting_recipes.json` for the first recipe catalogue. Crafting must be deterministic; no paid random loot or pay-to-win power.

## Inventory / shop / vendor UX
The inventory is a full-screen mobile panel inspired by the supplied reference: dark translucent panels, cyan edge lighting, item grid, rarity frames, item detail card, equipped weapon stats and character silhouette. Tabs: Inventory, Crafting, Shop, Vendor. The panel must scale to landscape phone screens and keep tap targets comfortable. Item details show type, rarity, effects, required level, stack count and dismantle value.

## Mobile quality bar
- Landscape orientation for the initial combat layout.
- Touch-first movement and contextual action buttons.
- Adjustable HUD scale, left/right handed controls, vibration toggle and sensitivity.
- 30/60 FPS options, scalable effects, baked lighting on lower-end devices.
- Autosave at mission checkpoints and manual save at safehouses.
- Subtitle size, color-blind rarity markers and reduced-motion option.

## Production milestones
1. Vertical slice: first district, inventory panel, one workbench recipe and one story mission.
2. Combat slice: enemy AI, cover, weapons, hit feedback, boss encounter.
3. Campaign systems: quest state, dialogue choices, save/load, district progression.
4. Content: five acts, characters, side quests, vendors and crafting catalogue.
5. Mobile polish: profiling on real Android devices, accessibility, localization and signed APK/AAB export.

The 20-hour campaign, realistic visuals and final Android performance require iterative content production and testing on physical devices; they are not claimed complete by this design document.
