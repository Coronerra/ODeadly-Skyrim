# AI_CONTEXT: how O'Deadly Skyrim works (1.3.0)

For AI assistants, bots and modders who want to understand or extend this mod. Everything written by That Guy (Coronerra) is MIT. Third-party APIs belong to their authors (see LICENSE). Older per-version notes (0.x to 1.2.0) are in CHANGELOG.md; the beast / vampire lord / Pathogen design is in the add-on's own AI_CONTEXT.md (O'Deadly Beasts).

## 1. What it is

One toggleable engine for OStim + SkyrimNet. Vanilla events (sleep, wait, jail, inns, defeat, trespass, roads, wilderness) can start a scene with the people who are actually there, including followers. Master switch OFF by default; every module OFF until turned on (night attacks excepted inside the master); panic key undoes everything. O'Deadly IS a SkyrimNet mod: all SkyrimNet integration stays, gated by `SNetOK()`.

## 2. Hard rules

- Adults only. `IsMinor()` (IsChild, OStim's check, race name) on every role path, plus the final `SceneHasMinor(a1, a2, site)` sweep right before every `OThreadBuilder.Start` (`StartThread`, `ODS_Rescue.TryFollowerRescue`; the add-on repeats it before its own starts). Never weaken; a missing check is a review FIX.
- Master default OFF. Panic key / master off: `AbortAll` aborts scenes, deletes spawns, returns gold, clears calming/essential flags, purges pending SkyrimNet dialogue, cancels timers, sends `ODeadly_Panic`, leaves the switch OFF.
- Optional mods are soft-detected at run time and never masters: SkyrimNet, Mihail's Killer Rabbit (`mihailkillerbunny.esp`), Saturalia (`ccvsvsse001-winter.esl`), Dirt and Blood and Bathing in Skyrim (Bathing only; `ODS_DnB` interface script), iActions (`ODS_IActions`, gated JContainers read), OCum, ZaZ, ODangerousNights (events wait half a day after its night attack), Blood and OStim (Dark Gift feeding scene), Sacrosanct (`ODS_Vamp`, Dark Gift turn), SexLab Defeat (`SexLabDefeat.esp`, plain presence check: the player's own defeat stands down), official DLC (Dawnguard, Dragonborn, HearthFires lookups). Required frameworks: SKSE, OStim, SkyUI, PapyrusUtil, powerofthree's Papyrus Extender, JContainers.
- Never put the owner's private character name anywhere. Public text says "forcefully taking", never the r-word.
- No polling. Event-driven; bounded single updates only while a short state is active.

## 3. Plugin and files

- `ODeadlySkyrim.esp`: ESL, master `Skyrim.esm` only, built by `tools/mkesp.py`, checked by `tools/verify.py`. 32 records, HEDR next ID 0x82E. Main quest `ODS_MainQuest` (0x800: `ODS_Main`, extra scripts `ODS_Rescue`, `ODS_Bathing`, `ODS_DarkGift`, 12 aliases), MCM quest 0x801, spawn pools (0x810-0x81E), messages (0x81F-0x823, 0x829, 0x82D), `ODS_SatQuest` 0x82B (alias `Agrane`, `ODS_SatAlias`).
- **Placeholders kept for FormID stability** (no script attached since 1.3.0): `ODS_HeatQuest` 0x82A, `ODS_PathoQuest` 0x82C, `ODS_HeatPackFaction` 0x824, `ODS_PoolHeatWolf` 0x825, `ODS_HeatAllow1-3` 0x826-0x828, `ODS_HeatChoice` 0x829, `ODS_BloodGiftChoice` 0x82D, `ODS_BeastPreyChoice` 0x822, `ODS_BeastClaimChoice` 0x823, `ODS_WildChoice` 0x821, `ODS_PoolWerewolf` 0x811 and the creature / vampire pools. O'Deadly Beasts reuses some through its master link.
- Scripts: `ODS_Main`, `ODS_MCM`, `ODS_PlayerAlias`, `ODS_FollowerAlias`, `ODS_AttackerAlias`, `ODS_VictimAlias`, `ODS_SatAlias`, modules `ODS_Rescue`, `ODS_Bathing`, `ODS_DarkGift` (extra scripts on the main quest), helper `ODS_Text` (reads `Data/SKSE/Plugins/ODeadlySkyrim/narration.json`; keys listed in `narration_keys.tsv` in the package, Grok owns the values).
- SkyrimNet pack `SKSE/Plugins/SkyrimNet/external/coronerra.odeadly/` (manifest 1.3.0, `would_act.prompt`).
- Log `Data/SKSE/Plugins/ODeadlySkyrim.log`, prefix `[ODeadlySkyrim]` (add-ons write to it through `ApiLog`). Done event: `ODeadlySkyrim_Done(Int kind, Form victim, Form attacker, Bool spawned, Bool intervened, Bool consensual)`.
- Not for Oldrim or VR; SE/AE.

## 4. Engine and modules

One event at a time, 4-hour default cooldown, abort check at every step. Triggers: sleep start/stop, Sleep/Wait menu, location change, bleedout, OStim thread start/end/scene-changed, `ostim_actor_orgasm`, the panic key, one-shot timers.

Kinds in `ODS_Main`: K_ATTACK 1, CHEAT 2, JAIL 3, INN 4, SPIKED 5, DEFEAT 6, TRESPASS 7, ROAD 8, CREATURE 9 (removed), BETRAYAL 10, VAMPIRE 11, MORNING 12, BATH 13 (module `ODS_Bathing`), INNSHARE 14, DARKGIFT 15 (module `ODS_DarkGift`), SAVIOR 16, BUNNYFIGHT 17, CRWILD 18 (removed), WEREWOLF 19, BEASTPREY 20, BEASTCLAIM 21 (19-21 are reserved for add-ons, see section 6). Removed kinds keep their numbers.

**Bathing (`ODS_Bathing`, extra script on `ODS_MainQuest`, restored to the 1.2.0 behaviour)**: no trigger exists in vanilla, so it needs one of two optional mods, found at run time (`ModLoaded`, never masters): Dirt and Blood (`ODS_DnB` global interface script reads `Dirty_BathingQuest`: the `Dirty_BathingActors` list and the effects of `Dirty_SoapEffectSpell`) or Bathing in Skyrim (mod events `BiS_BatheEvent_<player FormID>` and `BiS_WashActorFinish`, effects 0x02C / 0x02F; every known plugin name of the original and the Renewed edition is tried by `FindBiS()`, ids and events of the Renewed edition are assumed identical and could not be checked). `BathResolve()` (from `ResolveSoft`) builds the effect list; `ODS_Main.UpdateWatchers` puts the player / follower aliases into their "Watching" state (`OnMagicEffectApply` -> `ODS_Main.OnFxApplied` -> `ODS_Bathing.OnFxApplied`); `BathRegister()` registers the BiS mod events only while `bMaster && bBath` and a BiS edition is present. `OnBathStart`: one roll per wash, bounded wait while the actor is still bathing (`BATH_WAIT_CAP`), `BATH_SETTLE`, then `StageWithFade(K_BATH)` -> `ODS_Main.StageBath` forwarder -> `ODS_Bathing.StageBath` (co-bather, companions, strangers who would, then a spawned bandit; forced = aggressive). With neither mod the MCM option is locked and the installed-mods list shows both. `BathAbort()` from `AbortAll`. Stub `tools/stubs/Dirty_BathingQuest.psc` is compile-only and never shipped.

**Dark Gift (1.3.0, `ODS_DarkGift`)**: roll stays in `RollKinds` (`ch[K_DARKGIFT]`, sleep only); `StageDarkGift` picks a nearby non-follower vampire (`IsVampire`, vanilla keyword) with a scene or spawns one from `ODS_PoolVampire`, then `StartEncounter` with ordinary scene picking (no special feeding scene); `DarkGiftAftermath` (from `Aftermath`) gives vanilla Sanguinare Vampiris (0x0B8780) unless `DiseaseResist >= 100` or already a vampire. No vampire lord / Beast Form content.

Kept modules: night attacks, cheating spouse, caught in the act, follower betrayal, imprisonment/barracks, inns (patrons, spiked, shared room), defeat, follower rescue (`ODS_Rescue`, humanoid attackers only), trespass, travel/roads, Savior Complex, Killer Rabbit vs Vigilants (needs `mihailkillerbunny.esp`), Join in (K_CHEAT / K_INNSHARE), vampire seduction (present vampires), morning after (vanilla + DLC drinks, `ODS_AlcoholVanilla`, name check), watched from a distance, climax fauna (modes 0 off, 1 vanilla hares, 2 Killer Rabbit), blackmail/rumours, Saturalia.

Saturalia: `SatModOK()` = `ccvsvsse001-winter.esl`; Agrane Peryval ref 0x826 of that plugin; date from vanilla globals; folded into `ScheduleGameTime`; `ODS_SatQuest` alias walk; works without any add-on (helpers `NameOf` etc. stay in `ODS_Main`).

Location categories come from vanilla keywords/cell names; SkyrimNet places (beta 29+) win when tagged.

## 5. Save safety rules (follow them)

1. Never remove, rename, retype or move an `ODS_Main` variable or property. Unused ones are marked `; unused since 1.3.0` and stay. Do not turn a variable into an Auto property or the reverse.
2. State used by modules / add-ons is reached through full `mv_<name>` Get/Set properties at the end of `ODS_Main` (no Auto, no storage). Settings are Auto properties read directly.
3. Event handlers and functions called from other scripts keep name and signature in `ODS_Main`.
4. Do not name a local `m` in a module script (property `M`; Papyrus is case-insensitive). Timers go through `M.RegisterForSingleUpdate`.
5. Never write `arr == None` / `arr = None` for arrays (Caprica): use `If !arr` and a never-assigned script variable.
6. Caprica doc comments `{...}` end at the first `}`.
7. Update advice: update with no O'Deadly event running.

## 6. API for O'Deadly Beasts (and other add-ons)

Reach the engine with `Game.GetFormFromFile(0x800, "ODeadlySkyrim.esp") as ODS_Main` (or a property filled in your ESP). All on `ODS_Main`:

- `int ApiVersion()` returns 130.
- `bool ApiReady()` master on + OStim present.
- `bool ApiTryLock(int kind)` / `Function ApiUnlock()` the one-event-at-a-time lock (`bBusy`, honours `OtherBusy`); `bool ApiCooldownActive()`, `int ApiEpoch()`.
- `Function ApiLog(string s)`; `Function Note(string t)` (corner notification).
- `bool ApiIsMinor(Actor a)`; `bool ApiSceneHasMinor(Actor a1, Actor a2, string site)`; `bool ApiSceneHasMinorList(Actor[] acts, Actor[] dom, string site)` (true = refuse).
- `string ApiText(key, fallback, pn, an, vn, where, x1, x2, x3)` O'Deadly's narration file. Add-ons keep their own file.
- Kinds 19-21: `ApiSetExt(startText, wakeText, noShake, beastName, kindName)` before `StartEncounter`, `ApiClearExt()`. `IsExtKind(kind)`. `ODS_Main` holds no beast wording; start/wake/log/Savior-victory text for those kinds comes from what the add-on handed over (`sExtStart`, `sExtWake`, ...).
- The encounter engine functions stay public (`StartEncounter`, `StartThread`, `Aftermath`, `Intervene`, `SaviorRescue`, `WatchRoadFight`, `TalkNet`, `NameOf`, `IsFollowerActor`, `IsProtected`, ...).
- Mod event `ODeadly_Panic` (no arguments), sent by `AbortAll` through `SendPanicEvent()`: add-ons register for it on every load and clean up (no polling).

## 7. 1.3.0 update and hand-over

`MigrateTo130()` (from `OnGameLoaded`, once per save, `bMig130Done`): stops a heat event (scene, summoned werewolves, marker), stops the old `ODS_HeatQuest` / `ODS_PathoQuest` (aliases cleared), aborts a staged encounter of a removed kind, switches off the removed hook options, cancels the game-time timer, logs what it did. It does NOT clear the moved options or the Pathogen state: O'Deadly Beasts reads them once (old settings through the old Auto properties; Pathogen state through the `mv_` array accessors; StorageUtil keys on actors keep their names) and then sets `mv_bBeastsMigrated` true. O'Deadly itself ignores them from then on. Orphaned script instances of `ODS_HeatWolfAlias`, `ODS_PathoAlias`, `ODS_Heat`, `ODS_Bridges` may log warnings; harmless. MCM `GetVersion` is 19. `bBath` / `bDarkGift` and their settings are NOT switched off by the migration.

## 8. Known limits

- Defeat of the player needs "keep the player alive" or they die normally. No hook for vanilla arrest dialogue.
- Follower rescue starts OStim while combat continues nearby.
- Savior / Join in need installed OStim scenes for the exact cast.
- Butterflies are vanilla critters; some clean up early.
- Not tested in game (1.3.0).

## 9. Rebuild

```
python3 tools/mkesp.py build/ODeadlySkyrim.esp
python3 tools/verify.py build/ODeadlySkyrim.esp
CAPRICA=/path/to/caprica IMPORTS=/path/to/import1:/path/to/import2 ./tools/compile.sh
python3 tools/scrub.py build/Scripts/*.pex
```

Import folders: vanilla/SKSE, SkyUI SDK (`SKI_ConfigBase` with `SetInputOptionValue`), OStim Standalone, PapyrusUtil, Papyrus Extender, SkyrimNet API. `tools/stubs/` holds compile-only stand-ins (`MiscUtil`, `Dirty_BathingQuest`), never shipped.

## 10. Credit and publishing

Public credit "That Guy (Coronerra)". No personal names, home paths or machine names in shipped files. Feedback: GitHub Issues. Do not treat a Nexus listing as authorized unless the author says so.

## 11. Per-version module notes (from the 1.2.0 AI_CONTEXT)

The notes below are the per-version module descriptions of 1.2.0 for the modules that are still in this mod. Where they name a function that now lives in a module script (`ODS_Rescue`, `ODS_Bathing`, `ODS_DarkGift`), `ODS_Main` keeps a forwarder with the old name. Beast Form, Bitch in Heat, vampire follower, lore beast and Blood Born Pathogen notes are in O'Deadly Beasts' AI_CONTEXT.

### 0.2 modules (all OFF by default; kinds 12-15 in `ODS_Main`)

| Module | Kind | Trigger / hook |
|---|---|---|
| Morning after | `K_MORNING` 12 | Own drink counter: player alias `OnObjectEquipped` for potions. Alcohol = `iActions_AlcoholList` (iActions.esp 0x000006; iActions also adds its `extra_alcohol.json` entries to it), the JSON read directly via JContainers, DLC drinks, `ODS_AlcoholVanilla`, then a narrow name check. N drinks in the window arms it; `OnSleepStart` rolls (bypasses the hourly rolls for that sleep); `OnSleepStop` stages. Partner preference by `iActions_DrunkFaction` (0x000002) rank tier (plastered / blackout first), then `IsDrunk`, then any eligible adult; then an optional stranger. Player and partner are moved to a random nearby bed (`OFurniture.FindFurniture`) and a furniture scene is used when one exists. |
| Bathing | `K_BATH` 13 | Dirt and Blood: `Dirty_BathingQuest` (0x000DC3) → `Dirty_BathingActors` form list and the effects of `Dirty_SoapEffectSpell`, which `PlayBatheAnimation`/`Lather` applies at the start of every real wash (not swimming, not rain). Bathing in Skyrim (ESL): mod event `BiS_BatheEvent_<player FormID>` and the effects `mzinPlayBathingAnimationEffect` (0x02C) / `mzinPlayBathingAnimationFollowerEffect` (0x02F) mark a start; `BiS_WashActorFinish(Form actor, Form washProp, Bool soap)` marks the end. One roll per wash even with both mods (short game-time dedupe). Stages after the wash ends (bounded wait). Partner order: co-bather, companions, strangers who would (`WouldAct`), optional spawned stranger. |
| Inns full: shared room | `K_INNSHARE` 14 | Hourly sleep roll in an inn with at least one adult follower within 1500 units. Player + follower or follower + follower, consensual, on a bed when free. Separate from `K_INN` / `K_SPIKED`. |
| Watched from a distance | — | `ostim_thread_start` (any thread) outdoors with the player or a follower in it. Real non-hostile adult 1000+ units away first (line of sight preferred), else an optional spawned hunter 2200-3200 units away (removed after 2 minutes). `SkyrimNetApi.DirectNarration` + a persistent memory with compass direction, distance, who, scene name and whether it looked willing; reaction is leave, call out, or come closer (`PathToReference`). |
| Dark Gift | `K_DARKGIFT` 15 | Hourly sleep roll. Vampire nearby first, else `ODS_PoolVampire`. Blood and OStim: one of its 2-actor feeding scenes (ordered by sex). Aftermath: `DiseaseResist >= 100` or already a vampire = nothing; Sacrosanct loaded = `PlayerVampireQuestScript.VampireChange` on vanilla `PlayerVampireQuest` (0x0EAFD5), which Sacrosanct overrides; otherwise vanilla Sanguinare Vampiris (0x0B8780). Own toggle for the infection. |
| Climax fauna (easter egg) | — | `ostim_actor_orgasm` with the player in the thread, 1 hour cooldown. Menu `iFaunaMode`: 0 Off, 1 vanilla, 2 Killer Rabbit of Caerbannog (`KillerBunnyOK()` = `ModLoaded("mihailkillerbunny.esp")`). Hares (`ODS_PoolFauna`) are still `PlaceAtMe`'d disabled in a ring with Aggression 0; in mode 2 each copy is `SetRace` to `mihailkillerbunny_race` (0x00000800) then `QueueNiNodeUpdate` before Enable. The unique cave NPC (`mihailkillerbunny_NPC` 0x803, and its ghost 0x994) is never `PlaceAtMe`'d. If the race form is missing, mode 2 falls back to vanilla hares. Butterflies (`ODS_PoolButterfly`) moved with `TranslateTo` for ~20 s then deleted; after the thread ends the hares get Aggression 2 and `StartCombat`, all deleted 60 s later. Last option in the MCM (`GetVersion` 5). Old `bFauna` on becomes mode 1 via `MigrateFaunaMode`. |

### 0.4 Climax fauna: Killer Rabbit of Caerbannog (`iFaunaMode`, default 0)

Soft-detect only: `KillerBunnyOK()` / `KillerBunnyRace()`. No master, no shipped Mihail files, no `SetEssential` on his unique ActorBase. `SyncFaunaFlag()` keeps `bFauna` as `iFaunaMode > 0` so existing force-button / panic / delete paths still work. Debug "Climax fauna (next climax)" still requires fauna on. SkyrimNet `DirectNarration` names the Killer Rabbits of Caerbannog only when the race was actually applied. MCM: `faunaOpts` menu, option 2 labelled "(not installed)" and rejected with a message when the plugin is missing. Listed under Installed mods. SkyrimNet pack `0.4.0`.
### 0.3 Follower rescue (mid-battle; `bRescue`, OFF by default)

Side thread, not a staged encounter: it never sets `bBusy`, never calls `StageDefeat`, `Pacify`, `CalmFollowers` or `AddSecondVictim`, and never puts the player in the scene.

- Trigger: `ODS_FollowerAlias.OnEnterBleedout` → `OnActorBleedout` → `TryFollowerRescue` before the Defeat path. Conditions: `Ready()`, `bRescue`, no rescue running, not `bBusy`; follower (`IsFollowerActor`), adult, not on the protect list, guard rule, local gender filter `iRescueGender` (0 both, 1 female, 2 male; `iVictimGender` untouched); player alive, not in bleedout, not in OStim; 1 game hour since the last rescue; `fRescueChance` (50). `FillFollowerAliases` also fills the follower aliases while `bRescue` is on.
- Attacker: first actor within 1500 units of the follower who is not a follower, not in bleedout, hostile to the player or follower, `BaseEligible` (adult, `NamedOK`), `CreatureAllowed`, guard rule, and has an aggressive scene with the follower (`SceneForSet`, forced).
- Calming only the pair: attacker Aggression 0 (old value saved), `StopCombat`, `StopCombatAlarm`, added to `PlayerFaction` if not already in it (so followers stop attacking it); not ghosted. Follower: `StopCombat`, health to 50%, `ActorBase.SetProtected(true)` for the scene only if it was neither essential nor protected. One bounded `Wait(1.0)`, then `OThreadBuilder` with `NoPlayerControl`, `NoFurniture`, `UndressActors`, the normal duration range and metadata `odangerous,aggressive,follower_rescue`.
- The attacker goes into `Extra3Alias` (`ODS_AttackerAlias`, only used by 4-attacker group encounters, which cannot start while a rescue runs). `ODS_AttackerAlias` asks `IsRescueAlias(self)`: player `OnHit` / `OnActivate` → `RescueOutcome(1)` (rescued), `OnDeath` → `RescueOutcome(2)`; otherwise the old `Intervene()`.
- `ostim_thread_end` for the rescue thread id → `RescueOutcome(0)` (not in time). The player going into bleedout during a rescue also counts as not in time, then the normal player path runs. `RescueRelease` stops the thread, clears the alias, restores faction and aggression, sends the attacker back into combat with the player, removes the temporary protected flag and gives the follower 50% health. Panic / master off (`AbortAll`) and game load release without SkyrimNet text.
- While it runs: `OtherBusy()` is true (O'Deadly encounters wait), another downed follower bleeds out normally, and `OnOStimThreadStart` skips the caught / watched checks.
### 0.6 startup fix (`ODS_Main`, `ODS_MCM`; no new records)

- The protected-NPC list property is `ProtectedForms` (`IsProtected`, `ToggleProtected`, MCM `PageProtected`). The 0.5 property was dropped and is never read; on update that list starts empty.
- `InitArrays` creates the runtime arrays first (`kAtt`, `kVic`, `kSpawned`, `fOldAgg`, `fOldConf`, `bAddedFac`, `kPacified`, `fPacAgg`, `bCalmed`, `fDrinkTimes`, `kFauna`), then the settings arrays (`ProtectedForms`, `OvrLoc`, `OvrAtk`, `OvrCheat`, `OvrJail`, `PlaceNames`, `PlaceCats`), each checked on its own, then `MigrateFaunaMode()`.
- Never write `arr == None`, `arr != None` or `arr = None` for an array: Caprica compiles the `None` literal to a cast into an array-typed temp, which the Skyrim VM rejects ("Cannot cast from None to Form[]"). Test with `If !arr`, build through a local (`Form[] t = new Form[64]` then `arr = t`), and clear with a never-assigned script variable of the same type (`kNoActors`, `kNoForms`, MCM `oNoInts`).
- Scene actor lists come from `NewActorArray(n)` (literal `new Actor[1..8]`, exact length); `OActorUtil.CreateArray` is not used. `OActorUtil.Sort`, `ToArray` and `GetActorsInRangeV2` still are. MCM `GetVersion` 7. SkyrimNet pack 0.6.0.

### 0.7 rest timing and bath timing (`ODS_Main` only; no new records)

- Nothing is moved, spawned or staged while a sleep or wait is running or the Sleep/Wait Menu is open. Other mods track that window: NPC AI Position Fix sinks `TESMoveAttachDetachEvent` from sleep/wait start until the menu closes and repositions those actors on stop, so actors we spawned and later deleted there caused a crash on the next save.
- `OnSleepStart` only rolls (`MorningCheck`, then `HandleRest` -> `RollKinds`) and stores `bRestPending` / `iRestKind` / `iRestEpoch` with `bBusy` held. `OnSleepStop(abInterrupted)` -> `RunPendingRest`, with `OnMenuClose` (when `bSleptThisMenu`) as a fallback; flags are cleared before any wait, so it runs once. If the sleep was interrupted, or `Alive(iRestEpoch)` fails, the event is dropped and `bBusy` freed. `RestSettle` = bounded `WaitMenuMode` loop until the menu closes (`REST_MENU_CAP` 10 s), then `Utility.Wait(REST_SETTLE)` 1 s, before `StageWithFade(kind, ep, true)`. Waits do `RestSettle` too. The morning after uses the same path.
- `StageWithFade(fromRest)` waits up to 5 s for `GetSitState() == 0`, and only calls `PlayerRef.MoveTo(PlayerRef)` if the player is still in the bed.
- Pending rest state is cleared by `OnGameLoaded`, `AbortAll`, and at the next `OnSleepStart` if stale.
- Bath: `OnBathStart` waits while `StillBathing` up to `BATH_WAIT_CAP` 150 s (skips the scene if still bathing), then `BATH_SETTLE` 2.5 s; `BathPartnerOK` rejects anyone still bathing. SkyrimNet pack 0.7.0.

### 0.8 scene actors leave furniture (`ODS_Main` only; no new records)

- `LeaveFurniture(acts)` runs in `StartThread` (and before the rescue thread) before `OThreadBuilder.Create`: non-player actors with `GetSitState() != 0` or `GetSleepState() != 0` get `MoveTo(self)` + `EvaluatePackage()`, a bounded wait (16 x 0.25 s) for `GetSitState() == 0`, then one more nudge. Runs for bed scenes (`kFurn`) too; OStim seats them on the bed. Activating a victim (intervention) is unchanged. SkyrimNet pack 0.8.0.

### 0.9 Savior Complex and Killer Rabbit vs Vigilants (`ODS_Main`, `ODS_MCM`; new lists and one message)

Two independent wilderness-road modules, OFF by default, each with its own toggle and chance (`bSavior` / `fSaviorChance` 2.0, `bBunnyFight` / `fBunnyFightChance` 2.0). Kinds `K_SAVIOR` 16 and `K_BUNNYFIGHT` 17. They share `TravelWanted()` / `OnUpdateGameTime` / wait `RollKinds` with Travel & roads (checked first). `RoadEventPlaceOK()` requires outdoors, location category 5 (wilderness), no `LocTypeCity` / `LocTypeTown` in the location tree, and no unique essential/protected NPC within 4000 (`QuestNPCNearby`). Adults only (`IsMinor`). Panic / master off (`AbortAll` -> `ClearRoadEvent`) wakes anyone left unconscious and deletes spawns. No `ActorBase.SetEssential`. MCM `GetVersion` 8. SkyrimNet pack 0.9.0. 0.8 furniture fix is unchanged.

- **Savior Complex.** Spawned only: traveler from `ODS_PoolTraveler` (vanilla hunter `0x73FBE`, farmer templates `0xBD759` / `0xBD75E`, WE farmers `0x1034E4` / `0x1034E6`), bandit from `ODS_PoolBandit`. Needs `PairScene` for the pair. `StartEncounter` metadata `odangerous,aggressive,savior`. `StartText` / `DirectNarration` state plainly what the bandit is doing to the traveler (blunt wording on purpose, so the AI is not left to guess). `ODS_SaviorChoice.Show()`: 0 Watch, 1 Join in, 2 Rescue. Choice is also sent to SkyrimNet (`TalkNet`). Watch: scene continues, player is not added. Join: `bSaviorJoining` suppresses `Aftermath` while the first thread is stopped, then a 3-actor `SceneForSet` (bandit + player attacking the traveler); if none exists, it falls back to watch. Rescue (or `Intervene` / activate-or-hit while watching): stop the thread, bandit `StartCombat` on the player, `bRoadFight` + 1 s `OnUpdate` (`WatchRoadFight`). On bandit death, the traveler thanks the player via SkyrimNet (`SaviorVictory`). Victim health is topped up during the fight so they are not killed in the crossfire. Spawns go through `kSpawned` and the usual cleanup.
- **Killer Rabbit vs Vigilants.** Locked without `KillerBunnyOK()`. Two Vigilants from `ODS_PoolVigilant` (generic `0x10C44E`... templates from the UESP list; never Keeper Carcette `0xBFB55` or other unique Vigilants). Bunny: vanilla hare from `ODS_PoolFauna`, `SetRace(KillerBunnyRace())` + `QueueNiNodeUpdate()`, same as climax fauna; Mihail's unique cave NPC is never `PlaceAtMe`'d. Combat starts; Vigilants at low health are `SetUnconscious(true)` (they are "losing") rather than flagged essential. Player can kill the rabbit. `BunnyResolved`: if the rabbit dies, unconscious Vigilants are woken, survivors thank the player and are embarrassed; SkyrimNet is told who won. If the rabbit wins (player dead, fled, or timeout with both Vigilants down), that is narrated instead. `ClearRoadEvent` always clears unconscious flags.

Scene engine additions: a module can preselect a scene and furniture (`sPreScene`, `kFurn`); `StartThread` then uses `OThreadBuilder.SetFurniture` instead of `NoFurniture`. Spawned or hostile participants are calmed for non-forced scenes too and their aggression is restored afterwards.
- **Join in** (`bJoinIn`, `fJoinChance` 100, `bJoinTakeOver` true). `StageWithFade` calls `MaybeOfferJoin(ep)` after a successful `Dispatch`. Only for `K_CHEAT`, `K_INNSHARE`, `K_BATH`, only non-forced, unpaired, 1 attacker + 1 victim, player not in the scene, one participant is the spouse (`IsSpouse`) or a follower. `ODS_JoinChoice.Show()`: 0 Watch, 1 Join in, 2 Stop them (`Intervene`). Join: a 3-actor `SceneForSet([other, player], [lover], forced=false)` is found first; else (take-over toggle) `SceneForSet([player], [lover])`; else the player keeps watching. Then `bSaviorJoining` suppresses `Aftermath`, the thread is stopped and a new one started with metadata `odangerous,cheating,joined`. `iJoinChoice` 2 = threesome, 3 = take-over (`kJoinOther` = the partner pushed aside). `TalkNet` and the memory (`JoinMemoryText`) say plainly that the player walked in and joined / took over. `CaughtCheck` and `Intervene` ignore the joined scene. Never for forced or creature scenes.
- **Saturalia** (`bSaturalia` off, `bSatCountdown` on, `bSatGifts` on, `iSatVisits` 3, debug `bForceSat`). Soft: `SatModOK()` = `ccvsvsse001-winter.esl` loaded (`GetLightModByName`). Agrane Peryval = ref `0x826` (ACHR) of base `0x80B` in that plugin; the Saturalia hat is ARMO `0x806`. Date from the vanilla globals GameMonth (0x36, zero-based, Evening Star = 11), GameDay (0x37), GameYear (0x35), GameHour (0x38). No new timer: `fSatDue` is folded into `ScheduleGameTime()` (the existing single `RegisterForSingleUpdateGameTime`), armed by `RefreshTimers` when `SatWanted()`, handled first in `OnUpdateGameTime` (`SatTick`). `SatScheduleNext`: 12 h before 21 Evening Star, 6 h around it, midnight on the 24th, 1.5-2.5 h between 08:00 and 21:00 on the 25th, just after midnight once the day's visits are used, 2 h while he is away on another day. Countdown: 22/23/24 (and "Today is Saturalia" on 25) once per day per year (`iSatCountKey` = year*100+day) as a `RegisterShortLivedEvent("odeadly_saturalia", "world_event", ...)` (TTL 72 real minutes = one game day at timescale 20) plus a persistent event when SkyrimNet logging is on. Visit (`SatTryVisit`): player out of combat, not busy, not in OStim, not in jail/barracks; location not `LocTypeJail`/`LocTypeDungeon`/`LocTypePlayerHouse`/`LocTypeCastle`; interiors need `LocTypeInn` or `LocTypeStore`, exteriors `LocTypeCity`/`LocTypeTown`/`LocTypeSettlement` in the tree. 1-3 targets within 2000 of the player: alive, enabled, not hostile, not in combat, adult (`IsMinor`), humanoid, not in beast form, not in OStim, not asleep, not this mod's spawn. First move records his cell and position (`kSatHomeCell`, `fSatHome*`), then `MoveTo` 1200-1800 (interiors 500-900) behind the player, `MoveToNearestNavmeshLocation`, up to 4 tries for no line of sight. `ODS_SatQuest` (0x82B) alias `Agrane` with `ODS_SatAlias` runs the latent `PathToReference` per target on its own thread; `SatGive` adds the gift (sweetroll 0x64B3D, Nord mead 0x34C5D / Black-Briar 0x2C35A, a garnet/amethyst/ruby/sapphire/emerald, or the CC hat) with `AddItem(..., abSilent=true)` and `TalkNet` narration + memory. Combat stops the walk. `SatSendHome`: `MoveToMyEditorLocation()`, alias cleared, quest stopped; at the first check after the 25th (delayed up to 04:00 if the player is looking at him), on load when away and not the 25th (or mid-walk), on panic / master off. Agrane is never killed, disabled or made non-essential.
