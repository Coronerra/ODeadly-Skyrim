Scriptname ODS_DarkGift extends Quest
{O'Deadly Skyrim 1.3.0 module: Dark Gift (K_DARKGIFT 15), back as its own script. Attached to ODS_MainQuest next to ODS_Main. A vampire (a normal NPC, or one from ODS_PoolVampire) wakes the player. With Blood and OStim installed the scene is one of its feeding scenes, otherwise ordinary OStim scene picking is used; the aftermath is the vanilla Sanguinare Vampiris disease, or Sacrosanct's own turning when it is installed. Both are soft-detected and never masters. Settings live in ODS_Main (bDarkGift, fDarkGiftChance, bDarkInfect). By That Guy (Coronerra).}

; The hourly sleep roll stays in ODS_Main.RollKinds (ch[K_DARKGIFT]); ODS_Main.Dispatch calls
; StageDarkGift; ODS_Main.Aftermath calls DarkGiftAftermath. Behaviour is the 1.2.0 behaviour. Every IsMinor() check
; of 1.2.0 is kept (IsValidVictim, BaseEligible); StartEncounter -> StartThread runs the final
; SceneHasMinor sweep before OThreadBuilder.Start.

bool bWarned = false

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
		Debug.Trace("[ODeadlySkyrim] ODS_DarkGift: ODS_Main is not on this quest (mismatched ESP?); Dark Gift does nothing")
	EndIf
	return false
EndFunction

; With Blood and OStim installed the wake-up is one of its 2-actor feeding scenes (ordered by sex); without it
; (or without a matching installed scene) ordinary OStim scene picking is used.
bool Function PrepFeedScene(Actor vamp, Actor vic)
	If !M.BaOOK() || M.IsMinor(vamp) || M.IsMinor(vic)
		return false
	EndIf
	Actor[] acts = new Actor[2]
	string[] ids = new string[3]
	If M.IsFemale(vamp) && !M.IsFemale(vic)
		acts[0] = vic
		acts[1] = vamp
		ids[0] = "Anub2PVampireFemaleCowgirlFeed"
		ids[1] = "Gunslicer2PVampire"
		ids[2] = "Anub2PVampireFemaleStandingFeed"
	ElseIf !M.IsFemale(vamp) && M.IsFemale(vic)
		acts[0] = vamp
		acts[1] = vic
		ids[0] = "Anub2PVampireMalePenetrationFeed"
		ids[1] = "Anub2PVampireMaleThighfuckFeed"
		ids[2] = "Anub2PVampireMalePenetrationFeed"
	Else
		return false
	EndIf
	int i = 0
	While i < 3
		If OMetaData.GetActorCount(ids[i]) == 2 && !M.IsKissScene(ids[i])
			M.mv_sPreScene = ids[i]
			M.mv_kSceneActs = acts
			M.mv_kFurn = None
			return true
		EndIf
		i += 1
	EndWhile
	return false
EndFunction

bool Function StageDarkGift(int ep)
	If !Ok()
		return false
	EndIf
	Actor pl = M.PlayerRef
	If !M.IsValidVictim(pl, true, false, false)
		return false
	EndIf
	Actor vamp = None
	Actor[] near = OActorUtil.GetActorsInRangeV2(pl, 3500.0, false, false, true)
	int i = 0
	While i < near.Length && vamp == None && M.Alive(ep)
		Actor a = near[i]
		If a && M.IsHumanoid(a) && M.IsVampire(a) && !M.IsMinor(a) && M.BaseEligible(a, true) && !M.IsFollowerActor(a)
			If M.PairScene(a, pl, false) != "" || M.PairScene(a, pl, true) != ""
				vamp = a
			EndIf
		EndIf
		i += 1
	EndWhile
	If vamp == None
		vamp = M.TrySpawn(M.ODS_PoolVampire, pl, false, ep)
	EndIf
	If vamp == None
		vamp = M.TrySpawn(M.ODS_PoolVampire, pl, true, ep)
	EndIf
	If vamp == None || !M.Alive(ep) || M.IsMinor(vamp)
		M.Log("dark gift: no vampire with a scene")
		return false
	EndIf
	vamp.MoveTo(pl)
	M.AddAttacker(vamp)
	M.AddVictim(pl)
	If PrepFeedScene(vamp, pl)
		M.Log("dark gift: Blood and OStim feeding scene " + M.mv_sPreScene)
		If M.StartEncounter(false, "odangerous,vampire,darkgift,feeding", ep)
			return true
		EndIf
		M.mv_sPreScene = ""
		If M.mv_nAtt == 0
			M.AddAttacker(vamp)
			M.AddVictim(pl)
		EndIf
	EndIf
	If M.StartEncounter(false, "odangerous,vampire,darkgift", ep)
		return true
	EndIf
	If M.mv_nAtt == 0
		M.AddAttacker(vamp)
		M.AddVictim(pl)
	EndIf
	return M.StartEncounter(true, "odangerous,aggressive,vampire,darkgift", ep)
EndFunction

; called from ODS_Main.Aftermath (only for K_DARKGIFT): vanilla Sanguinare Vampiris unless immune
Function DarkGiftAftermath()
	If !Ok() || M.mv_iKind != M.K_DARKGIFT || M.mv_kVictim != M.PlayerRef || !M.bDarkInfect || !M.bMaster
		return
	EndIf
	Actor pl = M.PlayerRef
	string pn = pl.GetDisplayName()
	If pl.GetActorValue("DiseaseResist") >= 100.0 || M.IsVampire(pl)
		M.Log("dark gift: player is immune to disease or already a vampire - nothing infectious")
		return
	EndIf
	If M.SacrosanctOK()
		M.Log("dark gift: turning through Sacrosanct (PlayerVampireQuest)")
		Utility.Wait(2.0)
		If M.bMaster
			ODS_Vamp.TurnPlayer(pl)
		EndIf
	Else
		Spell d = Game.GetFormFromFile(0x000B8780, "Skyrim.esm") as Spell    ; Sanguinare Vampiris
		If d && !pl.HasSpell(d)
			pl.AddSpell(d, false)
		EndIf
		M.ShowMsg("The bite at your throat burns... you feel feverish.")
	EndIf
	Actor att = M.mv_kAttacker
	If M.SNetOK() && M.bSkyrimNetLog && att
		SkyrimNetApi.RegisterPersistentEvent("The vampire " + att.GetDisplayName() + " fed on " + pn + " and left them with the Dark Gift in their blood.", att, pl)
	EndIf
EndFunction
