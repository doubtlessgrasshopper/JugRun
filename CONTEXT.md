# Jug Run

A roguelite ground-attack game: the player flies a P-47 Thunderbolt over procedurally generated European battlefields, dies often, and grows stronger between attempts.

## Language

### Structure of play

**Tour**:
One attempt, made up of a chain of Missions that get harder and end with a major target. It ends when the player dies or completes the final Mission.
_Avoid_: Run (as a separate concept), campaign, playthrough

**Run**:
Same thing as a Tour. Used only in the genre sense ("roguelike run"); in game text and design docs, prefer Tour.

**Tour Map**:
The branching chart of Missions in a Tour, where the player picks the next Mission. A Tour stays in one Theater and one Season.
_Avoid_: Campaign map, route

**Mission**:
One sortie inside a Tour, flown on one generated map with one or more Objectives.
_Avoid_: Level, stage, sortie

**Airfield**:
The calm stop between Missions, where the player picks a Field Upgrade, repairs, and changes the Loadout.
_Avoid_: Base, hub, shop

**Hangar**:
The screen between Tours, where the player spends Materials on Plane Upgrades and reviews Challenges. It is separate from the Airfield, which comes between Missions inside a Tour.
_Avoid_: Menu, meta screen, base

**RTB Zone**:
The exit area that opens once a Mission's Objectives are complete. Reaching it ends the Mission successfully.
_Avoid_: Extraction, exit, finish line

**Threat**:
How dangerous a Mission currently is. It rises the longer the Mission lasts, bringing more Flak and reinforcements.
_Avoid_: Difficulty, heat, alert level

**Objective**:
A goal that completes a Mission. There are four kinds: Strike, Interdiction, Close Air Support, and Hunt.
_Avoid_: Quest, task

**Strike**:
An Objective to destroy a fixed target, such as a bridge, rail yard, or fuel depot.

**Interdiction**:
An Objective to stop a moving convoy or train before it leaves the map.

**Close Air Support**:
An Objective to protect an allied position from an attack for a set time.
_Avoid_: CAS (outside casual speech), defend

**Hunt**:
An Objective to find and destroy a hidden target.
_Avoid_: Search, seek

**Major Target**:
The large, multi-part final Objective of a Tour, drawn from a small pool for each Theater.
_Avoid_: Boss

**Theater**:
A European region that sets a Mission's map style, targets, and enemy mix (for example, Britain, France, Germany, Russia).
_Avoid_: Zone, biome, front

**Set Piece**:
A hand-built area, such as a village, rail yard, river crossing, or Flak nest, placed onto generated terrain to make up a Mission map.
_Avoid_: Prefab, module, chunk

**Season**:
The time of year a Mission takes place. Each Season changes both the look and one gameplay condition (for example, winter fog).
_Avoid_: Weather (weather is one effect of a Season)

### Progression

**Materials**:
The permanent currency, earned mainly from Objectives and spent on Plane Upgrades. Materials from a Mission count only once that Mission is Banked.
_Avoid_: Resources, scrap, currency

**Banked**:
Said of Materials from a Mission the player survived by reaching the RTB Zone. Banked Materials are kept after dying; Materials from the Mission the player dies in are lost.
_Avoid_: Saved, secured

**Repair**:
Restoring the plane's hull at the Airfield, paid for out of the Materials just Banked.
_Avoid_: Heal

**Plane Upgrade**:
A permanent, levelled improvement to the P-47 bought with Materials, in one of five categories: Engine, Armor, Guns, Hardpoints, Airfield.
_Avoid_: Perk, unlock

**Field Upgrade**:
A temporary improvement that lasts only for the current Tour. The player picks one of three at the Airfield or collects one as a rare drop during a Mission. Field Upgrades come in three rarity tiers; most are plausible crew-chief tweaks, and the rarest tier changes how a Weapon behaves.
_Avoid_: Level-up, buff, card, perk

**Hardship**:
An optional modifier the player can turn on for a Tour, such as stronger Flak or no Repair, in exchange for extra Materials. Unlocked after the first Tour win.
_Avoid_: Difficulty, heat, ascension

**Challenge**:
A long-term achievement goal tracked across Tours, such as destroying 100 tanks. Completing one unlocks a Weapon, a Theater, or a new Field Upgrade that can then be offered.
_Avoid_: Achievement, quest

**Weapon**:
Something the plane can fire or drop (machine guns, rockets, bombs). Weapons other than the Guns are unlocked by Challenges.
_Avoid_: Ordnance (as a general term)

**Guns**:
The eight .50-cal machine guns that are always fitted. They never run out of ammo but can overheat.
_Avoid_: Cannons, primary

**Hardpoint**:
One of three mounting points on the plane for Weapons with limited ammo: left wing, right wing, and centerline.
_Avoid_: Slot, pylon

**Loadout**:
The Weapons fitted to the three Hardpoints, chosen at the Airfield before each Mission.
_Avoid_: Build, kit, config

### Opposition

**Ground Target**:
Any enemy object on the ground that the player can destroy, including targets that fire back (tanks, armored trains).
_Avoid_: Enemy (too broad), mob

**Flak**:
Anti-aircraft fire from ground emplacements. It is a hazard rather than a goal, though its emplacements can be destroyed.
_Avoid_: AA, ack-ack
