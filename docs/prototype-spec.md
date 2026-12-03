# Jug Run: Prototype Spec

Status: draft · Terms in **bold** are defined in [CONTEXT.md](../CONTEXT.md).

## 1. Purpose

The prototype answers one question: **is the core loop fun?** The loop is fly, attack, reach the **RTB Zone**, **Bank** Materials, upgrade, die, and try again. It is a playable vertical slice, not a demo for showing off content. Art is placeholder-quality but uses the final cel-shaded style, so performance on Steam Deck is measured honestly.

The prototype is done when a tester can play several Tours in a row and the decisions below feel meaningful:

- Whether to stay for bonus targets or head for the RTB Zone
- Which Field Upgrade to pick
- How much to spend on Repair
- Which Loadout to fly

## 2. Scope

### In scope

| Area | Prototype content |
|---|---|
| Theater / Season | France, summer |
| Tour | 3 Missions in a straight line, no branching Tour Map, no Major Target |
| Objectives | **Strike** (fixed target) and **Interdiction** (moving convoy) |
| Opposition | **Flak** emplacements and tanks that fire back |
| Weapons | **Guns**, 500 lb bombs, HVAR rockets |
| Airfield | Field Upgrade pick (1 of 3), Repair, Loadout |
| Meta progression | Materials and two **Plane Upgrade** categories: Engine and Armor |
| Challenges | One working Challenge: destroy 100 tanks to unlock HVAR rockets |
| Saving | Meta progress, plus Tour state at the Airfield |
| Platforms | Windows build and Steam Deck (Linux/Proton) build |

### Out of scope (deferred)

These are all part of the confirmed design but are left out of the prototype:

- **Tour structure:** the branching Tour Map, Major Targets, and other Theaters and Seasons
- **Objectives:** Close Air Support and Hunt
- **Enemies:** fighters
- **Weapons and upgrades:** the other Weapons, the remaining Plane Upgrade categories (Guns, Hardpoints, Airfield), and rarity tiers
- **Optional modes:** Hardship
- **Store and polish:** store integrations, cosmetics, audio polish, and menus beyond what's needed to play

## 3. Player flow

```
Main menu
  └─ Hangar (between Tours): spend Materials on Plane Upgrades, view Challenges
      └─ Start Tour
          └─ Airfield: set Loadout
              └─ Mission 1 → RTB → Airfield (Bank, Field Upgrade, Repair, Loadout)
                  └─ Mission 2 → RTB → Airfield
                      └─ Mission 3 → RTB → Tour Complete → Hangar
          (Death at any point → Tour Over screen → Hangar)
```

The **Hangar** (between Tours) and the **Airfield** (between Missions inside a Tour) are separate screens.

## 4. Systems

The numbers in this section are **starting tuning values**, not final ones.

### 4.1 Flight

- Arcade free flight with no stalls and no spins. The plane always moves forward.
- **Speed:** cruise is 120 m/s. Boost raises it to 160 m/s and has its own meter that refills. Airbrake slows it to 80 m/s.
- **Diving** adds speed, up to 200 m/s. Climbing bleeds speed back toward cruise. This is the Jug's main feel: dive in fast, then zoom back up.
- **Altitude:** minimum 15 m above ground level (the plane can't go lower); maximum 1,500 m. At the ceiling, the plane is gently pushed back down.
- **Map edge:** a soft boundary with a warning. After 5 seconds past the boundary, the plane turns back automatically.
- **Hitting terrain** costs 40% of max HP and bounces the plane upward. It is never instant death.

### 4.2 Camera

- A chase camera behind and slightly above the plane. It lags a little on turns.
- It tilts down to follow during dives, so the target stays on screen.
- Right stick or mouse looks around freely and snaps back when released.

### 4.3 Controls

**Controller (primary):**

| Input | Action |
|---|---|
| Left stick | Steer: pitch, plus roll and yaw blended together |
| RT | Fire Guns |
| LT | Release the selected Hardpoint Weapon |
| LB / RB | Cycle the selected Hardpoint |
| A | Boost |
| B | Airbrake |
| Right stick | Look around |
| Start | Pause |

**Keyboard and mouse (supported):** the mouse steers toward the cursor direction, left click fires Guns, right click releases the selected Weapon, the scroll wheel cycles Hardpoints, Shift is boost and Ctrl is airbrake.

All bindings can be remapped.

### 4.4 Weapons

| Weapon | Behavior | Starting values |
|---|---|---|
| **Guns** | Fire straight ahead and converge at 300 m. No ammo, but they overheat. | 8 barrels. Overheat after 6 s of continuous fire, recover in 3 s. Light damage, good against soft targets. |
| **500 lb bomb** | Drops along a ballistic arc. Shows a predicted-impact marker on the ground. | 2 per Hardpoint. Blast radius 15 m. Kills a tank on a direct hit. |
| **HVAR rocket** | Fires straight. Soft-locks onto a target near the reticle. | 4 per Hardpoint. Kills a tank. Lock range 800 m. |

- Each of the 3 Hardpoints (left wing, right wing, centerline) holds one Weapon type. Ammo is reset at the start of each Mission.
- Aim assist slightly bends Gun fire toward the target nearest the reticle. Its strength can be set from 0 to 100% and defaults to 50%.

### 4.5 Plane health

- One HP bar, starting at 100.
- **Flak** deals area damage in bursts. Tanks fire slow tracer shots that can be dodged.
- Reaching 0 HP means death, which ends the Tour.
- Damage visibly affects the plane (smoke trails at 50% and 25% HP).

### 4.6 Mission

- **Map:** about 4 × 4 km of generated terrain with **Set Pieces** placed on it (see 4.9).
- **Objectives:** one per Mission, either a Strike or an Interdiction.
  - **Strike:** destroy every part of a target cluster, for example a fuel depot made of 6 tanks.
  - **Interdiction:** a convoy of 6–10 vehicles drives along a road toward the map edge. Destroying 70% of it completes the Objective. If too many vehicles escape, the Objective fails, but you can still reach the RTB Zone. A failed Objective pays no Objective Materials.
- **RTB Zone:** opens once the Objective is complete or has failed, and is marked on the screen edge and on the minimap.
- **Bonus targets:** extra Ground Targets placed around the map that pay a small amount of Materials.

### 4.7 Threat

- **Threat** starts at level 0 and rises one level every 90 seconds, up to level 5. Completing the Objective immediately adds +1 level.
- Each Threat level adds:
  - **Flak:** activates more emplacements (dormant ones become active) and raises their accuracy.
  - **Reinforcements:** a tank platoon spawns at every second level.
- A Threat meter is always visible in the HUD.

### 4.8 Materials and economy

| Source | Materials |
|---|---|
| Objective completed | 100 (Mission 1) / 150 (Mission 2) / 200 (Mission 3) |
| Tank destroyed | 5 |
| Flak emplacement destroyed | 8 |
| Soft target destroyed | 2 |

- **Banking:** a Mission's Materials are added to the permanent total only when you reach the RTB Zone. Dying loses that Mission's Materials. Materials Banked earlier in the Tour are kept.
- **Repair:** at the Airfield, each 1 HP restored costs 1 Material, paid out of the Materials Banked from the Mission just flown. You can choose how much to repair. If you can't pay for a full repair, the extra HP simply isn't restored.
- **Plane Upgrades:**

  | Upgrade | Levels | Cost per level | Effect per level |
  |---|---|---|---|
  | Engine | 5 | 150 / 300 / 500 / 800 / 1,200 | +5% cruise speed and boost |
  | Armor | 5 | Same as Engine | +15 max HP |

### 4.9 Map generation

- **Terrain:** generated from a noise heightmap with a seed. Gentle hills, fields and roads.
- **Roads:** a spline road network generated from the seed. Interdiction convoys follow it.
- **Set Pieces:** hand-built scenes placed at valid flat sites. The prototype needs four: a village, a fuel depot (Strike target), a Flak nest, and a crossroads.
- **Determinism:** the same seed always produces the same map. Every Mission shows its seed in debug builds.

### 4.10 Field Upgrades

- At the Airfield after each Mission, you pick 1 of 3 random Field Upgrades.
- During a Mission, a rare drop has a 5% chance when you destroy a Flak emplacement. Flying through it grants a random Field Upgrade.
- The prototype pool has 8 upgrades, all plausible "crew chief tweaks". Examples:
  - **Polished airframe:** +8% speed
  - **Extra belts:** overheating takes 25% longer
  - **Reinforced fuel tank:** +15 max HP
  - **Bomb fin tweak:** blast radius +20%
  - **Rocket rails:** +1 rocket per Hardpoint
  - **Field-stripped:** boost meter refills 30% faster
  - **Gunsight calibration:** Gun damage +10%
  - **Spare parts:** the next Repair costs 50% less

### 4.11 Challenges

- Progress is counted across all Tours and saved immediately after each kill, so it isn't lost if you die mid-Mission.
- The prototype has one Challenge: **destroy 100 tanks**, which unlocks HVAR rockets. Until then, the Loadout can only use 500 lb bombs.
- The Challenge system has to be generic, so new Challenges can be added as data, not code.

### 4.12 Saving

- **Meta save:** Materials, Plane Upgrade levels, Challenge progress and unlocks. Saved after each Mission, after each Hangar purchase, and after Challenge progress.
- **Tour save:** written only at the Airfield. Quitting mid-Mission and reloading starts you back at the Airfield before that Mission, with that Mission's Materials lost. The Tour continues. This is a deliberate choice: it accepts that players can quit to dodge a death, in return for treating handheld players kindly when they have to stop suddenly.
- Save files are local, versioned and human-readable (JSON). The save layer goes through the store-services interface from ADR-0003, which has no store plug-ins in the prototype.

## 5. HUD and UI

- **HUD:** HP bar, Threat meter, Gun heat, selected Hardpoint and ammo, boost meter, Objective text, direction marker for the RTB Zone, minimap, and the Materials earned this Mission (shown as not yet Banked).
- **Reticle:** the convergence circle for the Guns. When bombs are selected, a predicted-impact marker shows on the ground. When rockets are selected, a lock bracket appears.
- **Airfield screen:** three Field Upgrade cards, a Repair slider showing its cost, and a Loadout picker for each Hardpoint.
- **Hangar screen:** Plane Upgrade levels and costs, and Challenge progress.
- **Tour Over and Tour Complete screens:** Missions flown, Materials Banked, Challenge progress gained.
- **Accessibility (in the prototype):**
  - Aim assist strength setting
  - Screen shake on/off
  - Remappable controls
  - Colorblind-safe colors for targets, markers and the impact marker
  - Subtitles: not applicable yet, since there's no dialogue

## 6. Art and audio

- **Style:** cel-shaded with bold outlines and flat color, like a comic book, with a muted summer palette for France.
- **Detail level:** low-poly placeholder models are fine, but they must use the final toon shader and outline method so performance is measured on the real rendering cost.
- **Enemy markings:** Balkenkreuz only (ADR-0001).
- **Audio:** placeholder engine loop, gunfire, explosions and Flak bursts. No music needed.

## 7. Technical constraints

- **Engine:** Godot 4, latest stable 4.x at project start. GDScript only.
- **Single-player only** (ADR-0002). No networking code.
- **No direct store SDK calls** (ADR-0003). Achievements and cloud saves go through one services interface. The prototype ships only the "no store" version of it.
- **Performance:**
  - 60 fps on Steam Deck at native 1280×800, with 40 fps as the hard floor.
  - Check it with the profiler on real hardware at the end of each milestone.
  - Main risks: drawing distance for terrain and Set Pieces, too many active projectiles, and the cost of the outline pass.
- **Data-driven content:** Weapons, Field Upgrades, Challenges, Set Pieces and tuning values live in Godot Resources, not hard-coded, so balancing and later content don't need code changes.
- **Debug tools:** a cheat menu (god mode, add Materials, set Threat level, regenerate the map from a typed seed) and an FPS overlay.

## 8. Milestones

| # | Milestone | Done when |
|---|---|---|
| M1 | **Flight feel** | Flying over a flat test map with the camera and Guns shooting static targets feels good on a controller. Runs at 60 fps on Steam Deck with the toon shader. |
| M2 | **Ground attack** | Bombs, rockets, tanks and Flak work. The plane takes damage, and death works. |
| M3 | **A Mission** | Generated terrain with Set Pieces. Strike and Interdiction Objectives, Threat, the RTB Zone and Banking all work. |
| M4 | **A Tour** | Airfield screen with Field Upgrades, Repair and Loadout. A 3-Mission Tour. Tour Over and Tour Complete screens. |
| M5 | **Meta loop** | Hangar with Engine and Armor upgrades, the tank-kill Challenge that unlocks rockets, and saving. |
| M6 | **Playtest** | Several testers each play 5+ Tours. Tuning pass. Decide whether the core loop is fun. |

## 9. Questions the playtest should answer

1. Does Threat create a real choice between staying and leaving, or does everyone head for the RTB Zone right away?
2. Does paying for Repair out of Banked Materials feel like an interesting trade-off or a punishment?
3. Are 4–8 minute Missions the right length on a handheld?
4. Do bombs with an impact marker feel satisfying from the over-the-shoulder camera?
5. Is 3 Missions enough to tell whether a full 5–6 Mission Tour will work?
