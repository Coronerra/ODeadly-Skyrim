Scriptname ODS_Bathing extends Quest
{O'Deadly Skyrim 1.3.0 module: Bathing (K_BATH 13), its own script. Attached to ODS_MainQuest next to ODS_Main. Triggers come only from a bathing mod, found at run time and never a master: Dirt and Blood, or Bathing in Skyrim (including its Renewed edition). With neither installed the feature is switched off. Settings and old state variables live in ODS_Main (bBath, fBathChance, bBathPlayer, bBathFollowers, bBathSpawn); this script keeps its own short-lived state. By That Guy (Coronerra).}

; 0.2 BATHING (restored to the 1.2.0 behaviour, now in a module script).
; Dirt and Blood: every real wash runs Dirty_BathingQuest.PlayBatheAnimation, which keeps the actor in
; Dirty_BathingActors for the whole bath and applies Dirty_SoapEffectSpell (lather). The player and
; follower aliases listen for that effect (Watching state) and the form list confirms. Swimming and
; rain never call PlayBatheAnimation and are not hooked.
; Bathing in Skyrim: mod events BiS_BatheEvent_<player FormID> and the effects mzinPlayBathingAnimationEffect
; (0x02C) / mzinPlayBathingAnimationFollowerEffect (0x02F) mark a wash START; BiS_WashActorFinish
; (actor, wash prop, soap) marks the end. Both mods installed: one roll per wash.
; The Renewed edition: its plugin file name and effect ids could not be checked here, so every known
; plugin name is tried and the same mod events / local ids are assumed; if they differ the module
; simply sees nothing (a missing plugin or form lookup is harmless).
; Every IsMinor() check of 1.2.0 is kept; StageWithFade -> StartEncounter -> StartThread runs the final
; SceneHasMinor sweep before OThreadBuilder.Start.

bool bWarned = false
bool bPend = false          ; a rolled bath is waiting for the wash to end
bool bDone = false          ; BiS_WashActorFinish seen for the subject
float fLastRoll = -10.0     ; game time of the last roll (one roll per wash, even with both mods)
Actor kSubj
Actor kCo
FormList kDnBList           ; Dirty_BathingActors (soft)
MagicEffect kBisFx1
MagicEffect kBisFx2
MagicEffect[] kFx           ; wash-start effects the aliases listen for
string sBiS = ""            ; plugin file name of the Bathing in Skyrim edition that is loaded ("" = none)

ODS_Main Property M
	ODS_Main Function Get()
		return (Self as Quest) as ODS_Main
	EndFunction
EndProperty

bool Function Ok()
	If M
		return true
	EndIf
	If !bWarned
		bWarned = true
		Debug.Trace("[ODeadlySkyrim] ODS_Bathing: ODS_Main is not on this quest (mismatched ESP?); Bathing does nothing")
	EndIf
	return false
EndFunction

; ---------- which bathing mod is there (soft detection, no masters) ----------
bool Function DnBOK()
	return Ok() && M.ModLoaded("Dirt and Blood - Dynamic Visuals.esp")
EndFunction

; every known plugin name of Bathing in Skyrim and its Renewed edition; the first one loaded wins
string Function FindBiS()
	If !Ok()
		return ""
	EndIf
	string[] n = new string[6]
	n[0] = "Bathing in Skyrim.esp"
	n[1] = "Bathing in Skyrim - Renewed.esp"
	n[2] = "Bathing in Skyrim Renewed.esp"
	n[3] = "Bathing in Skyrim - Renewed.esl"
	n[4] = "Bathing in Skyrim Renewed.esl"
	n[5] = "Bathing in Skyrim - Renewed.esm"
	int i = 0
	While i < n.Length
		If M.ModLoaded(n[i])
			return n[i]
		EndIf
		i += 1
	EndWhile
	return ""
EndFunction

bool Function BiSOK()
	return FindBiS() != ""
EndFunction

bool Function BathModOK()
	return DnBOK() || BiSOK()
EndFunction

MagicEffect[] Function FxList()
	return kFx
EndFunction

; ---------- soft forms (game load, master on, MCM toggle) ----------
Function BathResolve()
	If !Ok()
		return
	EndIf
	MagicEffect[] t = new MagicEffect[8]
	kFx = t
	kDnBList = None
	kBisFx1 = None
	kBisFx2 = None
	If DnBOK()
		kDnBList = ODS_DnB.BathingActors()
		MagicEffect[] d = ODS_DnB.WashEffects()
		int j = 0
		While d && j < d.Length
			AddFx(d[j])
			j += 1
		EndWhile
	EndIf
	sBiS = FindBiS()
	If sBiS != ""
		kBisFx1 = Game.GetFormFromFile(0x0000002C, sBiS) as MagicEffect   ; mzinPlayBathingAnimationEffect
		kBisFx2 = Game.GetFormFromFile(0x0000002F, sBiS) as MagicEffect   ; mzinPlayBathingAnimationFollowerEffect
		AddFx(kBisFx1)
		AddFx(kBisFx2)
	EndIf
	M.Log("soft: Dirt and Blood " + DnBOK() + " (list " + kDnBList + "), Bathing in Skyrim " + sBiS)
EndFunction

Function AddFx(MagicEffect fx)
	If fx && kFx.Find(fx) < 0
		int i = kFx.Find(None)
		If i >= 0
			kFx[i] = fx
		EndIf
	EndIf
EndFunction

; ---------- registration: only while master + Bathing are on and a bathing mod is present ----------
Function BathRegister()
	If !Ok()
		return
	EndIf
	bPend = false
	UnregisterForModEvent("BiS_WashActorFinish")
	UnregisterForModEvent("BiS_BatheEvent_" + M.PlayerRef.GetFormID())
	If M.bMaster && M.bBath && BiSOK()
		RegisterForModEvent("BiS_WashActorFinish", "OnBiSWashFinish")
		RegisterForModEvent("BiS_BatheEvent_" + M.PlayerRef.GetFormID(), "OnBiSBathePlayer")
	EndIf
EndFunction

Function BathAbort()
	bPend = false
	bDone = true
	kSubj = None
	kCo = None
	If M
		UnregisterForModEvent("BiS_WashActorFinish")
		UnregisterForModEvent("BiS_BatheEvent_" + M.PlayerRef.GetFormID())
	EndIf
EndFunction

Event OnBiSBathePlayer(bool abDoPlayerTeammates)
	OnBathStart(M.PlayerRef, 2)
EndEvent

Event OnBiSWashFinish(Form akActor, Form akWashProp, bool abUsedSoap)
	If bPend && akActor == kSubj
		bDone = true
	EndIf
EndEvent

bool Function StillBathing(Actor a)
	If a == None
		return false
	EndIf
	If kDnBList && kDnBList.HasForm(a)
		return true
	EndIf
	If kBisFx1 && a.HasMagicEffect(kBisFx1)
		return true
	EndIf
	return kBisFx2 && a.HasMagicEffect(kBisFx2)
EndFunction

; alias event: an effect in kFx was applied to the player or a follower
Function OnFxApplied(Actor a, MagicEffect fx)
	If !Ok() || !M.bMaster || !M.bBath || a == None || fx == None
		return
	EndIf
	If kBisFx1 && (fx == kBisFx1 || fx == kBisFx2)
		OnBathStart(a, 2)
	ElseIf kDnBList == None || kDnBList.HasForm(a)
		OnBathStart(a, 1)
	EndIf
EndFunction

Actor Function FindCoBather(Actor a)
	Actor[] near = OActorUtil.GetActorsInRangeV2(a, 1500.0, false, true, false)
	int i = 0
	While i < near.Length
		Actor b = near[i]
		If b && b != a && !b.IsDead() && M.IsHumanoid(b) && !M.IsMinor(b) && StillBathing(b)
			return b
		EndIf
		i += 1
	EndWhile
	return None
EndFunction

Function OnBathStart(Actor a, int src)
	If !Ok() || !M.Ready() || !M.bBath || a == None || M.IsMinor(a)
		return
	EndIf
	float now = Utility.GetCurrentGameTime()
	If bPend || (now - fLastRoll) < 0.03
		return      ; one roll per wash, even with both bath mods installed
	EndIf
	If a == M.PlayerRef
		If !M.bBathPlayer
			return
		EndIf
	ElseIf !M.bBathFollowers || !M.IsFollowerActor(a) || M.IsProtected(a) || a.GetDistance(M.PlayerRef) > 4000.0
		return
	EndIf
	fLastRoll = now
	If M.iForceMode == M.K_BATH
		M.iForceMode = 0
		M.Log("bath: debug force")
	ElseIf M.bBusy || M.OtherBusy(false) || M.CooldownActive()
		return
	ElseIf Utility.RandomFloat(0.0, 100.0) >= M.fBathChance
		M.Log("bath: " + a.GetDisplayName() + " washes, no roll hit")
		return
	EndIf
	If M.bBusy || M.OtherBusy(false)
		return
	EndIf
	int ep = M.mv_iEpoch
	M.bBusy = true
	bPend = true
	bDone = false
	kSubj = a
	kCo = FindCoBather(a)
	M.Log("bath: roll hit for " + a.GetDisplayName() + " (source " + src + "), waiting for the wash to finish")
	; let the bath mod finish its own animation / redress before the scene; wait until the wash has
	; really ended, however long the bath animation is, but never longer than BATH_WAIT_CAP seconds
	Utility.Wait(2.0)
	float waited = 0.0
	While M.Alive(ep) && !bDone && waited < M.BATH_WAIT_CAP && StillBathing(a)
		Utility.Wait(1.5)
		waited += 1.5
	EndWhile
	bPend = false
	If !M.Alive(ep)
		return
	EndIf
	If !bDone && StillBathing(a)
		M.Log("bath: " + a.GetDisplayName() + " still bathing after " + (waited as int) + " s, scene skipped")
		kSubj = None
		kCo = None
		M.bBusy = false
		return
	EndIf
	If kCo == None
		kCo = FindCoBather(a)
	EndIf
	Utility.Wait(M.BATH_SETTLE)      ; let the bath mod re-equip clothes and give back controls
	M.StageWithFade(M.K_BATH, ep, false)
EndFunction

bool Function BathPartnerOK(Actor p, Actor vic)
	If p == None || p == vic || p.IsDead() || p.IsDisabled() || M.IsMinor(p) || OActor.IsInOStim(p) || M.IsStaged(p)
		return false
	EndIf
	If StillBathing(p)
		return false      ; never pull someone out of a bath that is still running
	EndIf
	If p == M.PlayerRef
		return M.bBathPlayer
	EndIf
	return M.IsHumanoid(p) && M.NamedOK(p) && !M.IsProtected(p) && !p.IsInCombat()
EndFunction

bool Function StageBath(int ep)
	If !Ok()
		return false
	EndIf
	Actor vic = kSubj
	kSubj = None
	If vic == None || !M.IsValidVictim(vic, M.bBathPlayer, M.bBathFollowers, false)
		M.Log("bath: subject not valid")
		return false
	EndIf
	Actor partner = None
	bool forced = false
	; 1. someone already in the wash (a follower bathing with you, or you with them)
	If BathPartnerOK(kCo, vic) && M.PairScene(kCo, vic, false) != ""
		partner = kCo
	EndIf
	; 2. real people nearby: companions first, then strangers who would
	Actor[] near = OActorUtil.GetActorsInRangeV2(vic, 3000.0, false, true, true)
	int i = 0
	While partner == None && i < near.Length && M.Alive(ep)
		Actor a = near[i]
		If (a == M.PlayerRef || M.IsFollowerActor(a)) && BathPartnerOK(a, vic) && M.PairScene(a, vic, false) != ""
			partner = a
		EndIf
		i += 1
	EndWhile
	string sit = ODS_Text.T("bath.sit", "{vn} is bathing near {where}.", "", "", vic.GetDisplayName(), M.WhereName())
	i = 0
	While partner == None && i < near.Length && M.Alive(ep)
		Actor b = near[i]
		If b && b != M.PlayerRef && !M.IsFollowerActor(b) && BathPartnerOK(b, vic) && M.BaseEligible(b) && (M.bGuardAttackers || !M.IsGuardActor(b))
			If M.PairScene(b, vic, true) != "" && M.WouldAct(b, vic, M.K_BATH, sit, ep)
				partner = b
				forced = true
			EndIf
		EndIf
		i += 1
	EndWhile
	; 3. only now spawn
	If partner == None && M.bBathSpawn
		partner = M.TrySpawn(M.ODS_PoolBandit, vic, true, ep)
		forced = partner != None
	EndIf
	If partner == None
		M.Log("bath: nobody nearby with a scene")
		return false
	EndIf
	kCo = partner
	M.AddAttacker(partner)
	M.AddVictim(vic)
	If forced
		return M.StartEncounter(true, "odangerous,aggressive,bath", ep)
	EndIf
	return M.StartEncounter(false, "odangerous,bath", ep)
EndFunction
