Scriptname ODS_PlayerAlias extends ReferenceAlias
{O'Deadly Skyrim 1.3.0: game load, location change and bleedout events for the player. No polling.
One single update a few seconds after a load writes the startup lines to the log. While Morning after or Bathing is on,
the "Watching" state also listens for the player's drinks and for the wash effects of Dirt and Blood / Bathing in Skyrim.}

; kFx / bFx: wash-start effects from the bathing mods (set by ODS_Main). bBeastTick is unused since 1.3.0 (kept so old saves keep their script data).
MagicEffect[] kFx
bool bFx = false
bool bDrinks = false
bool bBeastTick = false

Event OnPlayerLoadGame()
	(GetOwningQuest() as ODS_Main).OnGameLoaded()
	RegisterForSingleUpdate(8.0)      ; 0.5: one late check once the HUD is up
EndEvent

; single update after a load only (never re-registered)
Event OnUpdate()
	ODS_Main m = GetOwningQuest() as ODS_Main
	m.LogStartup()          ; 1.1.2: what was found and what is on, in ODeadlySkyrim.log
EndEvent

Event OnLocationChange(Location akOldLoc, Location akNewLoc)
	(GetOwningQuest() as ODS_Main).OnLocChange(akOldLoc, akNewLoc)
EndEvent

Event OnEnterBleedout()
	(GetOwningQuest() as ODS_Main).OnActorBleedout(GetActorReference())
EndEvent

; called by ODS_Main; the extra events only exist in the Watching state, so they cost nothing when off
Function SetWatch(bool on, bool fx, bool drinks, MagicEffect[] effects)
	kFx = effects
	bFx = fx
	bDrinks = drinks
	If on
		GoToState("Watching")
	Else
		GoToState("")
	EndIf
EndFunction

State Watching
	Event OnObjectEquipped(Form akBaseObject, ObjectReference akReference)
		If bDrinks && (akBaseObject as Potion)
			(GetOwningQuest() as ODS_Main).OnPlayerConsumed(akBaseObject)
		EndIf
	EndEvent

	Event OnMagicEffectApply(ObjectReference akCaster, MagicEffect akEffect)
		If bFx && kFx && akEffect && kFx.Find(akEffect) >= 0
			(GetOwningQuest() as ODS_Main).OnFxApplied(GetActorReference(), akEffect)
		EndIf
	EndEvent
EndState
