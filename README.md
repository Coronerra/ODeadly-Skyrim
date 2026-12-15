![O'Deadly Skyrim](docs/ODeadly_Skyrim_cover.jpg)

# O'Deadly Skyrim (A SkyrimNet environmental mod)

**v1.3.0**
By **That Guy (Coronerra)**
Skyrim SE / AE · ESL-flagged plugin · Adults only

[Changelog](CHANGELOG.md) · [All releases](https://github.com/Coronerra/ODeadly-Skyrim/releases)

> **Talking to a victim during a scene:** pressing **E** (activate) on a victim counts as you trying to save them. It breaks the scene on purpose, and the attackers may turn on you. If you just want to talk to them, use SkyrimNet (its talk / voice input); that does not interrupt the scene. See [Playing the hero](#playing-the-hero).

**1.3.0 in short:** everything that needed OStim Beast Form (Bitch in Heat, werewolf nights, the beast-form choices, lore beasts), the vampire lord content (vampire followers) and Blood Born Pathogen moved into a separate add-on, **O'Deadly Beasts** (1.0.0, requires O'Deadly Skyrim 1.3.0 or newer, OStim Beast Form optional). Everything else stays here, including the optional soft-detected mod support. O'Deadly now offers a small add-on API and a panic mod event for add-ons. See [the changelog](CHANGELOG.md) for the full list and for how to update from 1.2.x.

Feedback welcome: please report issues on [GitHub Issues](https://github.com/Coronerra/ODeadly-Skyrim/issues) with your Papyrus log.

This repository is the full public source and notes: Papyrus scripts, the plugin, the SkyrimNet decision pack, the compile and plugin-builder tools, the [changelog](CHANGELOG.md), and hook-level details in **[AI_CONTEXT.md](AI_CONTEXT.md)** (start there if you are an AI assistant or a modder extending this). License: [MIT for coronerra's work](LICENSE).

---

I really don't care for most of the features of this mod, but I realized I have a superpower. Because of my messed-up past, I can look at things with a clinical, non-judgmental mind. I saw a lot of what was on LoversLab, so I told my agent to try to make a true all-in-one, environmentally adjusting world for SkyrimNet that should work with any system. Instead of hunting for a million different environmental mods, just one big dark one the end user can tweak to their personal preferences or likings. This is what it gave me.

This was based on the idea of [ODangerous Nights](https://www.patreon.com/posts/166577223). I never downloaded ODangerous Nights, so I have no idea if it is compatible. It is not needed. All I could think was: why are all these mods based on the player being a chick and getting assaulted? Where are the followers? Why not the followers? So many of them are hotter. So from there I added on, and on, and on.

Its intent is to make Skyrim as... whatever as the end user wants. It is 100% based on the standard environment: inns, jails, barracks, roads, camps and the wilderness already in the game. Version 0.2 can also pick up a few popular mods you may already have (iActions, Dirt and Blood, Bathing in Skyrim, Blood and OStim, Sacrosanct), 0.4 can use Mihail's Killer Rabbit of Caerbannog for the climax fauna easter egg, 0.9 can start a Savior Complex or Killer Rabbit vs Vigilants road event, and none of them is required. O'Deadly is a SkyrimNet mod first: with SkyrimNet it narrates, remembers and checks character bios.

If there are any other scenarios you want added that can work without additional mod requirements, I can.

---

## Contents

- [Design goals](#design-goals)
- [What it does](#what-it-does)
- [Playing the hero](#playing-the-hero)
- [Family-safe master switch](#family-safe-master-switch-read-this-first)
- [Requirements](#requirements)
- [Optional (auto-detected)](#optional-auto-detected-never-required-never-masters)
- [Install (MO2)](#install-mo2)
- [How the engine works](#how-the-engine-works)
- [Modules and defaults](#modules-and-defaults)
- [MCM pages](#mcm-pages)
- [Test checklist](#test-checklist)
- [Troubleshooting / log files](#troubleshooting--log-files)
- [Known limits](#known-limits)
- [Repository contents](#repository-contents)
- [Credits](#credits)

## Design goals

- As few hard dependencies as possible, so it stays compatible with a wide range of lists.
- Events can involve the whole world, not only the player: followers and the people already around you.
- Every chance is toggleable and adjustable, from light to very dark.
- You can install it and leave it alone until something actually happens.

## What it does

One engine, one download, every feature on its own toggle, all of it behind one master switch. When the moment is right (you sleep, wait, linger in a cell, travel, or get beaten), a roll can start an OStim scene with the people who are actually around you. If SkyrimNet is installed, it can check a character's bio before they act, narrate what happened, and leave memories and rumours behind.

This is not a prison-only pack and not a nights-only pack. Night attacks, jails, inns, defeat, trespass, roads, relationships and the 0.2 modules (morning after, bathing, shared inn rooms, watched from a distance, Dark Gift and a silly climax easter egg) are all modules of the same engine.

**Adults only.** Children are refused for every role, always. This is not a setting.

Found a problem? Please report it with your Papyrus log (lines start with `[ODeadlySkyrim]`) and which modules you had on.

## Playing the hero

You walk into the inn and find bandits on your follower, mid-scene. Walk up to the victim and press **E** (activate): O'Deadly treats that as you stepping in to save them. The scene breaks on purpose, and the attackers may turn on you, so be ready to fight. (Hitting or activating an attacker works the same way.)

If you only want to talk to the victim, don't press E. Use SkyrimNet instead (its talk / voice input). That does not interrupt the scene.

## Family-safe master switch (read this first)

- The very first MCM option is the **master switch**. It is **OFF by default**. With it off, nothing in this mod ever happens.
- Bind a **Panic key** right under it (unbound by default so it does not steal one of your keys). One press, at any time:
  - stops any scene this mod started (OStim redresses everyone),
  - removes every actor this mod spawned,
  - gives back any gold a robber just took,
  - stops SkyrimNet's NPCs from talking about it right now,
  - turns the whole mod OFF until you switch it on again.
- Turning the master switch OFF in the MCM does exactly the same.
- This covers every module, including all 0.2 modules and the climax fauna easter egg: pending morning-after / bathing rolls are cancelled, a distant watcher and any rabbits or butterflies are removed.
- After a panic you get either nothing or a plain "O'Deadly Skyrim is off." (your choice).
- The default message style is a small corner notification, not a pop-up box.

## Requirements

These are the only hard requirements. The scenarios themselves use vanilla Skyrim locations and events. You do not need ODangerous Nights or a stack of other danger / environment mods — this does the same thing, and so much more.

### Game versions

This mod is **not locked to Skyrim SE 1.5.97**. The plugin is a normal ESL with only `Skyrim.esm` as a master, the scripts are standard Skyrim Papyrus, and there is no SKSE .dll of ours, so nothing in this download is tied to one game executable.

It should run on **Skyrim Special Edition and Anniversary Edition (1.6.x)**, including GOG builds, as long as that setup has matching versions of the requirements below. Use the SKSE64 and Papyrus Extender builds that match your game executable. It was built against SE 1.5.97; AE reports are welcome. It will not work on Skyrim Legendary Edition (Oldrim) or Skyrim VR.

- Skyrim SE or AE + SKSE64
- OStim Standalone (7.5.x, API 7.1+)
- SkyUI (MCM)
- powerofthree's Papyrus Extender (the build that matches your game version)

## Optional (auto-detected, never required, never masters)

- **SkyrimNet** (recommended): start narration, memories, rumours, blackmail, named places (beta 29+), and "would this character do it?" checks against their bio (beta 28+, needs a SkyrimNet decisions provider). Without SkyrimNet the engine still runs, using a built-in character filter instead of bios.
- **Saturalia Holiday Pack** (1.0, Creation Club `ccvsvsse001-winter.esl`): unlocks the Saturalia countdown and Agrane Peryval's gifts.
- **OCum**: messier memories.
- **ZaZ Animation Pack**: jail scenes prefer restraint scenes; made-to-watch narration.
- **OStimNet / OStim Navigator**: better scene tags.
- **NPC AI Position Fix**: works with it from 0.7. Sleep events begin as you wake, after the sleep has finished, so nothing is moved or spawned while that mod is tracking the rest. (0.6 and earlier could crash on the next save after a sleep event.)
- **ODangerousNights**: not needed. This was based on the idea of [ODangerous Nights](https://www.patreon.com/posts/166577223), but I never downloaded it, so I have no idea if they are compatible. If its plugin is present, the engine tries to stay out of the way after an ODN attack (events wait half a day); feedback on that path is welcome.
- **iActions** (0.2): its alcohol list (including its `extra_alcohol.json`) is used to count your drinks, and NPCs it marks as drunk, plastered or blacked out are preferred for the morning after. Without it, vanilla and DLC drinks are recognised.
- **Dirt and Blood** or **Bathing in Skyrim** (0.2): needed for the Bathing module. Only a real wash counts, never swimming or rain. With both installed, one wash still gives one roll. The Renewed edition of Bathing in Skyrim is looked for by several likely plugin file names (the Bathing module is its own script, `ODS_Bathing`).
- **Blood and OStim** (0.2): the Dark Gift becomes a feeding scene.
- **Sacrosanct** (0.2): the Dark Gift turns you through Sacrosanct's own vampirism.
- **JContainers**: only used to read iActions' `extra_alcohol.json` directly (gated: nothing happens without it).
- **[The Killer Rabbit of Caerbannog](https://www.nexusmods.com/skyrimspecialedition/mods/88905)** (0.4 / 0.9, by Mihail): unlocks the third Climax fauna option, which can spawn his killer rabbits after a climax, and the 0.9 Killer Rabbit vs Vigilants road event. The unique rabbit in the Cave of Caerbannog is left alone.
- **SexLab Defeat** (`SexLabDefeat.esp`): if it is installed, a downed player is left to it, so the two mods never both grab you. O'Deadly's Defeat module keeps handling followers. Only the plugin's presence is checked.
- **O'Deadly Beasts** (separate add-on): Bitch in Heat, Blood Born Pathogen, vampire followers, lore beasts, werewolf nights and the beast-form choices for OStim Beast Form users (also soft support for Growl and Sacrosanct there).

None of these mods' files are included, and none of them is a master of this plugin.

## Install (MO2)

1. Install the zip as a mod and enable `ODeadlySkyrim.esp` (ESL-flagged, master Skyrim.esm only).
2. If you were using an earlier Sleep Ambush test build, **disable it**. This mod already contains those features; running both would roll twice.
3. No Pandora / FNIS run needed. A new game is not required.
4. Load order: it is an ESL with no real conflicts. Place it by hand near the end of your plugins; no LOOT needed. **Nolvus users: do not place this plugin below Paper Maps.**
5. Open the MCM, bind the panic key, then turn the master switch on.

Updating from 0.1: overwrite the old files. Settings carry over; the new modules start OFF. The MCM gains a "More encounters" page (it may take a moment to appear on an existing save).

Files: `ODeadlySkyrim.esp`, `Scripts/*.pex`, `Scripts/Source/*.psc`, `SKSE/Plugins/SkyrimNet/external/coronerra.odeadly/` (SkyrimNet decision template, ignored without SkyrimNet).

## How the engine works

Every module goes through the same steps, one event at a time:

1. Master switch on? Module on? Chance roll hits? Not on cooldown (4 game hours by default)? You are not already in combat or another OStim scene?
2. Pick who is at risk: you and/or nearby adult followers, depending on that module's toggles, the victim gender filter, the protect list and Serana protection.
3. Pick who acts: real nearby people first (guards in a jail, patrons in an inn, the owner of the house, the bandit who just beat you). Spawns only where it fits (road bandits). Quest characters (essential / protected unique NPCs) are left alone unless you allow them.
4. With SkyrimNet, peaceful NPCs are checked against their bio: "would this character do this?". Without an answer, a character filter (Morality, how they feel about the victim) decides.
5. OStim must have a suitable installed scene for that exact group. Group scenes fall back to one on one; no scene at all means nothing happens and any spawn is removed.
6. The scene starts, SkyrimNet narrates it, you get a short message.
7. Hit or activate an attacker (or activate a victim) to stop it. Attackers may turn on you; cheating partners do not. Pressing **E** on a victim always counts as a rescue and breaks the scene on purpose. To just talk to someone in a scene, use SkyrimNet's talk / voice input instead; it does not interrupt the scene.
8. Afterwards: spawned actors leave and are cleaned up, a mod event fires (`ODeadlySkyrim_Done(Int kind, Form victim, Form attacker, Bool spawned, Bool intervened, Bool consensual)`), SkyrimNet stores a memory. There are no forgive / confront menus: SkyrimNet and you decide what happens next.

No polling: everything runs from game events (sleep, wait menu, location change, bleedout, OStim events, drink and magic-effect events while the related 0.2 module is on, mod events from the bath mods, the panic key) plus one-shot timers (Saturalia rides the single game-time timer; Agrane's gift walk is one bounded walk per visit). The only waits are short and bounded (for example, a bath that rolled a hit waits for the wash to finish, at most 150 seconds).

If you have SkyrimNet beta 29 or newer, the MCM "This location" page can use SkyrimNet named places. A tagged place wins over vanilla keywords, so you can mark a rented inn room as a player home, or tag a custom cell as a jail or barracks. Untagged spots fall back to normal Skyrim location keywords and cell names.

## Modules and defaults

| Module | Default | Notes |
|---|---|---|
| Master switch | **OFF** | Nothing runs while off. |
| Night attacks | ON (inside the master) | Followers only unless "Player can be a victim". |
| Cheating spouse | OFF | Consensual scenes only. |
| Caught in the act | OFF | Your spouse / a follower walks in on another mod's OStim scene with you. |
| Follower betrayal | OFF | A follower may take advantage of you asleep, drunk or downed. |
| Imprisonment & barracks | OFF | Every hold. Player OFF, followers ON. |
| Inns: drunk patrons take the player | OFF | |
| Inns: spiked drinks | OFF | Player OFF, followers ON. |
| Defeat | OFF | Player OFF, followers ON. |
| Follower rescue (0.3) | OFF | 50% when a follower goes down mid-fight. Downed follower: Both (or Female / Male). |
| Trespass | OFF | Player OFF, followers ON. |
| Travel & roads | OFF | Robbery; may turn into a scene. Player OFF, followers ON. |
| Savior Complex (0.9) | OFF | Rare wilderness-road event: a bandit is forcefully taking a traveler. Watch, join or rescue. |
| Killer Rabbit vs Vigilants (0.9) | OFF, locked without Mihail's Killer Rabbit | Two Vigilants losing to a Killer Rabbit; you can kill it and save them. |
| Join in (1.0) | OFF | Walk in on your spouse / a companion in a consensual scene: watch, join in, or stop them. 100% when possible; take over if no three-person scene. |
| Saturalia (1.0) | OFF, locked without the Saturalia Holiday Pack | Countdown 22-24 Evening Star; on the 25th Agrane Peryval hands out gifts in towns and inns (3 visits). |
| Vampire seduction | OFF | |
| Blackmail / public rumours | OFF | Need SkyrimNet. |
| OCum memories | OFF, locked without OCum | |
| ZaZ restraints | OFF, locked without ZaZ | |
| Group scenes | OFF | 1-3 extra participants (2 by default), so 2-4 attackers. |
| Drunk / skooma modifier | ON | Multiplies chances (x2) only for modules that are already on. |
| Named / essential NPCs | OFF | |
| Morning after (0.2) | OFF | Drink 4+ in 2 game hours, then sleep: 50%. |
| Bathing (0.2) | OFF, locked without Dirt and Blood or Bathing in Skyrim | 15% per wash. Player and followers ON. |
| Inns full: shared room (0.2) | OFF | 4% per hour slept in an inn with your party. |
| Watched from a distance (0.2) | OFF | 25% per outdoor scene, 2 game hour cooldown. |
| Dark Gift (0.2) | OFF | 1% per hour slept. Vampirism ON (unless immune). |
| Climax fauna easter egg (0.2 / 0.4) | OFF | Off, Vanilla rabbits, or Killer Rabbit of Caerbannog if Mihail's mod is detected. 5% per climax, 20 rabbits. Last option in the MCM. |

### Night attacks

- One roll per hour slept (1h+). Optional: waiting counts as sleeping.
- 0.7: the event begins as you wake, once the sleep has finished and the Sleep/Wait menu has closed, not partway through the sleep.
- 8 place categories with separate attack and cheating chances (all can be 0), per-place overrides, and SkyrimNet named places (beta 29+, switches itself off on older SkyrimNet).
- Attackers: real nearby hostiles first, then a spawned bandit.
- Guards: "Nearby guards prevent attacks" ON, guard range 3000, guards as attackers OFF, guards as victims OFF, guards as cheating partners ON. In a jail or barracks, guard blocking is skipped when guards may be attackers.
- Cheating spouse: spouse = vanilla marriage, PlayerMarriedFaction, or (optional) Lover-rank followers. Inn "patrons drunk" SkyrimNet event.

Default chances (% per hour slept):

| Category | Attack | Cheating |
|---|---|---|
| Walled-city player home | 0.0 | 1.0 |
| Other player home | 1.0 | 1.0 |
| Inn | 1.5 | 8.0 |
| City / town | 1.0 | 3.0 |
| Settlement | 3.0 | 3.0 |
| Wilderness | 6.0 | 1.0 |
| Camp | 7.0 | 0.5 |
| Dungeon | 7.0 | 0.5 |

Other defaults: victim range 2000, scene duration 60-120 s.

### Imprisonment & barracks

- Jails in every hold (`LocTypeJail`, or "Jail" / "Prison" in the location or cell name) and guard barracks (`LocTypeBarracks`, or "Barracks" / "Guard House" / "Guardhouse" / "Garrison" in the name). Tag any custom cell on the MCM "This location" page.
- Rolls when you sleep or wait there (10% per hour) or after you have lingered a while (15% per check, every 0.5 game hours). Never the moment you walk through the door.
- Uses the guards who are already there. Optional: copy a guard who is present to fill a group scene.
- "Pay your bounty with your body" (OFF): this works inside jail only. After a jail scene with you, your bounty in that hold is cleared. Vanilla arrest dialogue is not touched.

### Inns

- Drunk patrons can go after the player (3% per hour slept or waited).
- Spiked drinks (3% per hour). Patrons must be awake adults; SkyrimNet / the character filter decides who would.

### Defeat

- Event-based: when you or a follower enter bleedout. 50% chance the winner takes them. Every hostile nearby calms down until you change location.
- The player only bleeds out if essential. "Keep the player alive for defeat" (OFF) makes you essential while Defeat is on; if no defeat scene happens, you die the normal way.
- Follower rescue (0.3, below) is a separate option: when it is on and starts, the fight goes on instead. When it is off, or does not start, this module works exactly as before.
- With SexLab Defeat (`SexLabDefeat.esp`) installed, the player part of this module stands aside, so the two mods never both grab you. Your settings are kept; downed followers are still handled here.

### Trespass

- Sleeping or waiting in a house you do not own: the owner or a resident may find you (8% per hour).

### Travel & roads

- One roll per game hour while outdoors in the wilderness (3%), and per hour waited outdoors (5%).
- A robber takes 25% of your gold into their own pockets (kill them to get it back; it is never deleted). 50% chance it turns into a scene.
- No carriage or fast-travel ambushes.

### Savior Complex (0.9)

- **OFF by default**, behind the master switch and the panic key, adults only. Own toggle and chance (2% per game hour on a wilderness road, and per hour waited outdoors), independent of Travel & roads.
- You come upon a spawned bandit forcefully taking a spawned traveling merchant or traveler (vanilla templates; never a world or quest NPC). It does not fire in interiors, cities or towns, or near a unique essential or protected NPC.
- When it starts, SkyrimNet is told plainly that the bandit is forcefully taking the traveler, so the AI is not left to guess. You then choose: **Watch** (the scene continues; you are not involved), **Join in** (you are added when OStim has a three-person animation; otherwise you stay and watch), or **Rescue** (the scene stops and the bandit turns on you). SkyrimNet is told what you chose. If you save them, the traveler thanks you through SkyrimNet. Pressing E on them, or hitting the bandit, while you were watching also counts as a rescue.
- Spawned actors are cleaned up afterwards.

### Killer Rabbit vs Vigilants of Stendarr (0.9)

- **OFF by default**, behind the master switch and the panic key. Own toggle and chance (2% per game hour / wait hour). Needs [Mihail's The Killer Rabbit of Caerbannog](https://www.nexusmods.com/skyrimspecialedition/mods/88905) (`mihailkillerbunny.esp`); without that plugin the option is locked. None of his files are included, and his plugin is not a master.
- On a wilderness road, two spawned generic Vigilants of Stendarr (vanilla templates only, never Keeper Carcette or other unique Vigilants) are fighting a Killer Rabbit and losing. The rabbit is a vanilla hare reskinned to Mihail's killer-rabbit race, the same method as the climax-fauna option; his unique cave rabbit is never copied or moved. It does not fire in interiors, cities or towns, or near a unique essential or protected NPC.
- You can kill the rabbit. SkyrimNet is told who won. Surviving Vigilants thank you and are embarrassed that a rabbit was beating them. They are knocked unconscious when they are about to lose, not flagged essential, and no essential flags are left on anyone. The panic key wakes anyone who was unconscious and clears the fight.

### Relationships, vampires, aftermath

- Caught in the act, follower betrayal, vampire seduction (uses a vampire already in the lair, no spawns), blackmail later (one time, via SkyrimNet), public rumours after jail / defeat, OCum memories.
- Failed pickpocket and tavern brawl escalation are **not included** (no clean hook); the MCM shows them as locked.

## New in 0.2 (MCM page "More encounters", inn rooms on "Jail & inns")

Every one of these is **OFF by default**, needs the master switch, is stopped by the panic key, and never involves children. Plugin names, form IDs and mod events for the optional integrations are in [AI_CONTEXT.md](AI_CONTEXT.md).

### Morning after

- The mod counts your own drinks. With **iActions** it uses iActions' alcohol list (plus its `extra_alcohol.json`); without it, vanilla, Hearthfire and Dragonborn drinks are recognised.
- More than 3 drinks (4 by default) within 2 game hours, then a sleep later on (within 12 hours): 50% chance you wake up in a random bed nearby with someone, mid-encounter.
- Who: people iActions marks as plastered or blacked out first, then anyone drunk, then any suitable adult nearby. If nobody fits, a stranger (optional).

### Bathing

- Needs **Dirt and Blood** or **Bathing in Skyrim** (either or both). Rolls once when a real wash starts, for you or a follower. Swimming and rain never count.
- The scene starts after the wash is done (0.7: up to 150 seconds, however long the bath animation is), so the bath mod can finish its own animation and redress first. Nobody still in a bath is picked as the partner.
- Who: someone already bathing with you, then your companions, then strangers who would (bio / character check), then an optional stranger.

### Inns full: shared room

- Sleeping in an inn with at least one follower: the party shares one room. 4% per hour slept for an encounter between you and a follower, or between two followers (both on by default). Uses a bed in the room when one is free.
- Separate from the 0.1 drunk patron and spiked drink options, which work as before.

### Watched from a distance

- During any outdoor OStim scene with you or a follower: 25% that a hunter or traveller sees it from a distance (a real person nearby first; optionally a passing hunter).
- SkyrimNet is told where they are (direction and distance), who they saw and what was going on. The watcher then leaves, calls out, or comes closer.

### Dark Gift

- While you sleep (1% per hour), a vampire wakes you with a love scene. A vampire already nearby is used first.
- With **Blood and OStim** it is a feeding scene.
- Afterwards: if you are immune to disease (or already a vampire), nothing infectious happens. Otherwise you contract vampirism, through **Sacrosanct** when it is installed, or the vanilla Sanguinare Vampiris disease when it is not. The vampirism part has its own toggle.

### Climax fauna (easter egg)

- The very last option in the MCM, now a three-way menu: **Off** (default), **Vanilla rabbits**, or **Killer Rabbit of Caerbannog**. 5% after your climax: twenty of them appear in a ring around you, glare, and charge once the scene is over, while a cloud of butterflies swirls around you. Everything vanishes again a minute later. It is exactly as silly as it sounds.
- The third option needs [Mihail's The Killer Rabbit of Caerbannog](https://www.nexusmods.com/skyrimspecialedition/mods/88905) (`mihailkillerbunny.esp`). Without that plugin it is locked and labelled "not installed". None of his files are included, and his plugin is not a master. The unique rabbit in the Cave of Caerbannog is never moved or copied; the burst uses vanilla hares reskinned to his killer-rabbit race. If the race cannot be found, it falls back to vanilla rabbits.


## New in 1.3.0 and 1.2.0 (modules, narration file, add-on API)

- **1.3.0: O'Deadly Beasts.** Bitch in Heat (and its Joining beasts menu), werewolf nights, the beast-form choices, lore beasts, vampire followers and Blood Born Pathogen are in the separate add-on mod O'Deadly Beasts now. The old settings and Pathogen state are copied over once by the add-on. This mod keeps a small API for add-ons (`ApiReady`, `ApiTryLock`, `ApiIsMinor`, `ApiSceneHasMinor`, ...) and sends the mod event `ODeadly_Panic` when the panic key or the master switch stops everything. See [AI_CONTEXT.md](AI_CONTEXT.md).
- **1.2.0: final age check.** Right where every scene is created (the normal encounter and the follower rescue), the actor list is checked once more for children, and the scene is cancelled if one is in it. Children are never part of a scene; there is no toggle.
- **1.2.0: narration file.** The lines O'Deadly sends to SkyrimNet are read from `Data/SKSE/Plugins/ODeadlySkyrim/narration.json`. Edit it in any text editor (keys are fixed, change the values) and reload your save. If the file or a key is missing, a short neutral built-in line is used.
- **Modules.** `ODS_Rescue` (follower rescue), `ODS_Bathing` and `ODS_DarkGift` are separate scripts on the same main quest. Behaviour is the 1.2.0 behaviour.
- **Updating.** Overwrite 1.2.x with 1.3.0. For safety, update with no O'Deadly event running: not in the middle of a scene, a Bitch in Heat visit or a follower rescue. A script paused inside a moved function in a save made mid-event is dropped by the game when it loads; the cleanup on load and the panic key recover any leftover flag.

## New in 1.0 (join in, Saturalia)

Each module is **OFF by default**, has its own MCM toggles and chance slider, needs the master switch, is stopped by the panic key, and never involves children in any role. Optional mods are detected at runtime; none is a master and none of their files are included.

### Join in (MCM > Relationships)

- When one of this mod's consensual scenes involves your spouse or a companion and someone else (cheating spouse, shared inn room, bathing), and you are not in it, you get a choice: **Watch**, **Join in**, or **Stop them**.
- Joining ends the two-person scene and starts a three-person scene with you, your spouse / companion and their partner, if OStim has one for that group. If not, you **take over** instead: their partner steps aside and you take their place (toggle; off means you just keep watching).
- Never offered for forced scenes.
- SkyrimNet is told plainly that you walked in on them and joined, or pushed the other person aside.

### Saturalia (MCM > More encounters, needs the Saturalia Holiday Pack)

- **OFF by default**, locked without the Creation Club Saturalia Holiday Pack (`ccvsvsse001-winter.esl`). Not a master; none of its files are included.
- 22, 23 and 24 Evening Star: once a day, SkyrimNet hears that Saturalia is 3, 2, then 1 day away (and on the 25th, that it is Saturalia).
- 25 Evening Star, 08:00-21:00: a few times (3 by default) when you are out of combat in a town, city, settlement, inn or shop, Agrane Peryval, the merchant from the camp north of Windward Ruins, comes from just out of sight and hands 1-3 adults nearby a small gift (a sweetroll, mead, a gem or a Saturalia hat). SkyrimNet is told, so they can react.
- At midnight (or on the next load after the 25th) he goes back to his camp. Works every year. Never during combat, never into jails, dungeons, castles or homes.
- Uses the same timer the mod already has; nothing polls.

Updating from 0.9: overwrite the old files; settings carry over. Existing plugin records and FormIDs are unchanged. All new options stay off until you turn them on.

## New in 0.9 (Savior Complex and Killer Rabbit vs Vigilants)

Two new wilderness-road events, each with its own MCM toggle (**OFF by default**) and chance slider. They share the existing travel timer (one roll per game hour outdoors, plus waiting). Master switch, panic key and the no-children rule apply. They never use world or quest NPCs, never fire in interiors or towns, and never start next to a unique essential or protected NPC.

- **Savior Complex** (MCM > Danger): a bandit is forcefully taking a traveler. SkyrimNet is told that in plain words when it starts, then you choose to watch, join in, or rescue them, and SkyrimNet is told what you chose. A successful rescue gets a thanks through SkyrimNet.
- **Killer Rabbit vs Vigilants of Stendarr** (MCM > Danger): needs Mihail's Killer Rabbit of Caerbannog (locked without it; none of his files are included). Two Vigilants are losing to the rabbit; you can kill it and save them. SkyrimNet is told who won. No essential flags are left behind.
- Debug tools can force either event now if you are already on a wilderness road, or queue it for the next travel hour / wait.
- Updating from 0.8 or 0.7: overwrite the old files; settings carry over. Existing plugin records and FormIDs are unchanged (0.9 only adds `ODS_PoolTraveler`, `ODS_PoolVigilant`, and `ODS_SaviorChoice`). The two new options stay off until you turn them on. 0.8's furniture fix is included.

## New in 0.8 (nobody stays in bed pose)

- **Fixed:** an NPC who was lying in a bed (for example a partner sleeping next to you), sitting, or asleep could stay in that pose while the scene played around them. Before any scene starts, every NPC in it who is in a bed, bedroll or chair, or asleep, is now taken out of it first. O'Deadly waits up to about 4 seconds for them to get up, then the scene starts. Bed scenes still use the bed: OStim places everyone on it.
- **Not changed, on purpose:** pressing **E** (activate) on a victim during a scene still counts as you trying to save them and breaks the scene, and the attackers may turn on you. To talk to someone in a scene without interrupting it, use SkyrimNet's talk / voice input.
- Nothing else changes: same plugin records and FormIDs (only its description now reads v0.8), same settings and defaults, master switch still OFF. SkyrimNet pack version 0.8.0.
- Updating from 0.7: overwrite the old files; settings carry over.

## New in 0.7 (sleep events and bath timing)

- **Fixed: crash on save with NPC AI Position Fix.** That mod tracks every NPC that is moved or loaded in while you sleep or wait, and repositions them when the rest ends. 0.6 woke you and spawned its sleep-event characters while the sleep was still running, so they ended up on that mod's list and were later removed, which could crash the game on the next save.
- Sleep events now begin as you wake. The roll still happens when you lie down, with the same chances as before, but nothing is moved, spawned or started until the sleep has finished and the Sleep/Wait menu has closed, plus a one-second pause so other mods can finish their own after-rest work. The morning after already worked this way and now waits for the menu too. Wait events also pause a second after the menu closes.
- If something else cuts your sleep short (another mod's event, an attack), the event rolled for that sleep is dropped.
- Loading a save, the panic key or turning the master switch off clears any sleep event that has not started yet.
- **Fixed:** a Bathing scene could start before a long bath had finished. Vanilla Dirt and Blood ends its wash about 25 seconds after the lather, but with [Malignis Animations - BiSR DnB Patch](https://www.nexusmods.com/skyrimspecialedition/mods/166293) a woman's bath runs about 65 seconds (58 s wash, about 6 s drying, then the redress). 0.6 stopped waiting after 60 seconds, so the scene could start while the bath mod was still drying and re-dressing her, and clothes or controls could come back in the middle of the scene.
- One path now covers every bath mod and animation: O'Deadly waits until the actor has really left the bath (Dirt and Blood's bathing list, or Bathing in Skyrim's bathing effect / finish event), up to 150 seconds, then pauses 2.5 seconds so clothes and controls are restored, then stages the scene. If the actor is somehow still bathing after 150 seconds, no scene is started for that wash.
- Someone who is still inside a running bath is never picked as the partner.
- Nothing else changes: same plugin records and FormIDs (only its description now reads v0.7), same settings, defaults and master switch (OFF), and the same kill switch, panic key and adults-only rules. SkyrimNet pack version 0.7.0.
- Updating from 0.6: overwrite the old files; settings carry over.

## New in 0.6 (bug fix: scenes never started)

- **Fixed:** on first load the main script could stop at its first startup step (Papyrus log: "Cannot cast from None to Form[]" in `ODS_Main.InitArrays`). After that no encounter could start ("Cannot access an element of a None array", "Mismatched types assigning to variable named acts", "trespass: no resident with a scene").
- The protected-NPC list is stored under a new name, startup creates the lists scenes need before the MCM lists, and scene actor lists no longer depend on OStim's `OActorUtil.CreateArray`. Scene choice, defaults and every safety rule are unchanged.
- Updating from 0.5: overwrite the old files; settings carry over, except the protected-NPC list (MCM > Protected followers), which must be set again.

## New in 0.4 (Killer Rabbit of Caerbannog climax fauna option)

MCM > More encounters > Climax fauna. Still **Off by default**, behind the master switch and the panic key.

- The old on/off toggle is now Off / Vanilla rabbits / Killer Rabbit of Caerbannog. Chance and rabbit-count sliders are unchanged, and only apply when the option is not Off.
- If you already had the easter egg on, it becomes Vanilla rabbits. The third choice stays locked until `mihailkillerbunny.esp` is loaded.
- Updating from 0.3: overwrite the old files; other settings carry over.


## New in 0.3 (follower rescue)

### Follower rescue (mid-battle)

MCM > Danger > "Follower rescue (mid-battle)". **OFF by default**, behind the master switch and the panic key, adults only.

- When a follower goes down (bleedout) in a fight while you are still standing, there is a chance (50% by default) that one nearby enemy starts taking them right there. Only that enemy and that follower stop fighting; the rest of the fight goes on around you.
- "Downed follower": Both (default), Female or Male. This only applies to this option; the victim gender on the General page is not changed.
- Rescue them: hit that enemy (or kill them). The scene stops, your follower gets back up with some health, and the enemy goes back to fighting you.
- If the scene ends before you get there, both are released the same way and the enemy turns back to the fight.
- Protected followers (Protected followers page) are never picked. Guards only with "guards can be attackers", named NPCs as attackers only with the named-NPC option.
- At most one rescue at a time and one per game hour. While one runs, another follower who goes down just bleeds out as usual, and O'Deadly's other encounters wait.
- It does not need the Defeat module. With Defeat on, a downed follower goes to the rescue first; if the rescue does not start (chance, no enemy with a matching scene), Defeat works as before and ends the fight.
- SkyrimNet: narration when it starts; a memory of whether you pulled them away or did not get there in time.


## MCM pages

General (master switch, panic key, installed mods, scenes, SkyrimNet, modifiers), Night attacks, Relationships (with Join in), Jail & inns (with the shared room option), Danger (defeat, follower rescue, trespass, roads, Savior Complex, Killer Rabbit vs Vigilants, vampires, aftermath), More encounters (morning after, bathing, watched, Dark Gift, Saturalia, and the climax fauna easter egg at the very bottom), This location, Protected followers, Debug. The Beast Form, Bitch in Heat, Blood Born Pathogen and vampire follower pages are in the O'Deadly Beasts menu.

## Test checklist

## Test checklist

1. MCM > General: bind the Panic key, then turn the master switch on.
2. MCM > Debug: enable debug tools and debug notifications.
3. Stand near an adult follower, press "Night attack", sleep 2 hours. A scene should start.
4. Press the panic key during the scene: it must stop at once, spawns vanish, the mod switches off (MCM shows the master OFF).
5. Turn the master back on and try other force buttons (jail needs a jail and a guard; cheating needs your spouse nearby; road robbery: wait 1h outdoors).
6. 0.2 force buttons (turn the module on first): morning after (next sleep), bathing (next real wash), shared room (sleep in an inn with a follower), Dark Gift (next sleep), watched (next outdoor scene), climax fauna (next climax).
8. Follower rescue: turn it on (Danger page) and set the chance to 100, then let a follower go down in a fight with humans. One enemy should start a scene with them while the others keep fighting; hit that enemy to stop it. Try the panic key during one too.
9. 0.9 Savior Complex: turn it on (Danger page), set the chance to 100 or use Debug > "Savior Complex (now if on a road)" while outdoors in the wilderness, away from towns. Confirm the aggressive narration, the Watch / Join in / Rescue box, each choice (including a successful rescue and the thanks), and that the panic key stops it and removes the spawns.
10. 0.9 Killer Rabbit vs Vigilants: requires Mihail's Killer Rabbit of Caerbannog. Turn the option on, then force it on a wilderness road. Confirm the Vigilants are losing, that you can kill the rabbit, that survivors thank you and sound embarrassed, that SkyrimNet is told who won, and that the panic key clears the fight with no leftover essential flags.
11. 1.0 Join in: turn it on (Relationships page) along with cheating spouse, shared room or bathing, and force one of those with your spouse / a companion nearby. Confirm the Watch / Join in / Stop them box, that joining starts a three-person scene (or a take-over), and the SkyrimNet memory.
16. 1.0 Saturalia (Saturalia Holiday Pack): turn it on, stand in a town or inn with adults around and press Debug > "Saturalia gift visit". Agrane should walk up from out of sight and hand out gifts, then be back at his camp a couple of game hours later.
17. Check the Papyrus log for `[ODeadlySkyrim]` lines.

(Checklist items for Beast Form, Bitch in Heat, Blood Born Pathogen and lore beasts are in the O'Deadly Beasts README.)

## Troubleshooting / log files

O'Deadly writes its own log, so you do not need to turn on Papyrus logging:

- **Where:** `Data/SKSE/Plugins/ODeadlySkyrim.log`. With MO2 it lands in `overwrite/SKSE/Plugins/ODeadlySkyrim.log` (Vortex / manual: the game's `Data/SKSE/Plugins`).
- **What it records:** a header every game load (version, game time, real date and time on each line); a startup block a few seconds after loading (SKSE, PapyrusUtil, OStim, powerofthree's Papyrus Extender, JContainers, SkyrimNet, OCum, ZaZ, ODangerousNights, Dirt and Blood, Bathing in Skyrim, iActions, Blood and OStim, Sacrosanct, SexLab Defeat and the other optional mods it found, which modules are on, SkyrimNet settings); then one line per event: rest rolls, each event staged / started / skipped and why, defeat, ambushes, jail, join in, Saturalia, follower rescue, bathing, Dark Gift, SkyrimNet narration and memories, panic key. O'Deadly Beasts writes to the same file with the prefix `[ODeadlyBeasts]`.
- **MCM:** O'Deadly Skyrim > Debug > **Write log file** (ON by default). Turn it off and nothing is written.
- **Size:** one line per event, nothing per frame. The file starts over after 10 game loads (a small counter in `SKSE/Plugins/StorageUtilData/ODeadlySkyrim_log.json`), and one game load writes at most 3000 lines.
- **Needs PapyrusUtil** (already required). Without it nothing is written and nothing errors.
- **Bug reports:** attach `ODeadlySkyrim.log`. If the game crashed, copy the log **before** you load again. Every line also goes to `Papyrus.0.log` (tagged `[ODeadlySkyrim]`) when Papyrus logging is on.

## Known limits

- Barracks / jails that share a location with the rest of the town are only caught by sleeping or waiting there, not by lingering (lingering needs a location change).
- Guard detection is `Actor.IsGuard()` plus "Guard" in the name.
- The SkyrimNet bio check needs a decisions provider; otherwise the character filter is used.
- Morning after counts drinks from the moment the module is on; it cannot see drinks from before.
- Bathing in Skyrim's wash-start event only exists for the player; followers are caught through its bathing effect instead.
- The watcher "comes closer" by walking toward the scene; what they say is up to SkyrimNet.
- With Sacrosanct installed, the Dark Gift turns you right away through Sacrosanct instead of the multi-day disease.
- The fauna butterflies are vanilla critters; some may flutter off early.
- Follower rescue needs an OStim scene for the pair that starts while combat is going on around them; how smoothly that plays depends on your OStim setup and animations. A stray hit from another enemy can still land on the follower during the scene (they are kept from dying if they were not already protected).
- Followers are picked up for bleedout events when you change location (or load, or turn an option on), like the Defeat module; someone who joined you in the same area is covered after the next location change.
- Savior Complex needs an OStim scene for the spawned bandit and traveler. Joining in also needs a three-person scene; without one you stay and watch.
- Join in needs an OStim scene for the three of you (or, for a take-over, for you and your spouse / companion). Without one you keep watching.
- Saturalia: Agrane is placed on the navmesh just out of sight; in small interiors he may appear in the next room. If a fight starts he stops handing out gifts.
- Killer Rabbit vs Vigilants is locked without Mihail's The Killer Rabbit of Caerbannog. The rabbit is as strong as his race makes it; two generic Vigilants are expected to lose without help.
- With SexLab Defeat installed, a downed player is left to it; only its plugin's presence is checked, nothing else of it is used.
- Dark Gift's feeding scene needs Blood and OStim; without it (or without a matching installed scene) ordinary OStim scene picking is used.
- Bathing has no trigger of its own in vanilla Skyrim: it listens to Dirt and Blood's wash effect and to Bathing in Skyrim's mod events and effects, and is locked off without either. The Renewed edition of Bathing in Skyrim is detected by plugin file name only (several likely names are tried); if it uses other events or effects the module sees nothing and does nothing (no errors).

## Repository contents

- `README.md` — these notes (a copy also ships in the zip as `ODeadlySkyrim_README.md`)
- `docs/ODeadly_Skyrim_cover.jpg` — the cover shown at the top of this page
- `CHANGELOG.md` — what changed in each version
- `AI_CONTEXT.md` — engine overview, module kinds, form IDs, events, the add-on API, and how to rebuild
- `LICENSE` — MIT for work by That Guy (Coronerra)
- `src/` — Papyrus source
- `Data/` — `ODeadlySkyrim.esp`, compiled `.pex`, source copy, narration file and the SkyrimNet pack
- `tools/` — Caprica compile script, plugin builder, verifier, and compile-only stubs (the stubs are not in the player zip)
- The installable zip is on the [Releases](https://github.com/Coronerra/ODeadly-Skyrim/releases) page

## Credits

- That Guy (Coronerra).
- This was based on the idea of [ODangerous Nights](https://www.patreon.com/posts/166577223). I never downloaded it, so I have no idea if they are compatible. No ODN files are used; this is not an ODN patch.
- Built on OStim Standalone, SkyUI, PapyrusUtil, powerofthree's Papyrus Extender, JContainers and the SkyrimNet APIs (none of their files are included).
- Optional 0.2 integrations read the public events and forms of iActions, Dirt and Blood, Bathing in Skyrim, Blood and OStim and Sacrosanct. Thanks to their authors; none of their files are included.
- Optional 0.4 Climax fauna support and the 0.9 Killer Rabbit vs Vigilants road event for Mihail's [The Killer Rabbit of Caerbannog](https://www.nexusmods.com/skyrimspecialedition/mods/88905) use only a runtime check for `mihailkillerbunny.esp` and his killer-rabbit race (vanilla hares are reskinned; his unique cave rabbit is never copied). Thanks to Mihail; none of his files are included, and his plugin is not a master.
- Optional 1.0 Saturalia support uses only a runtime check for Bethesda's Creation Club Saturalia Holiday Pack and its merchant's reference. None of its files are included, and it is not a master.

## Other work

Other open-source mods by the same author live under [github.com/Coronerra](https://github.com/Coronerra).
