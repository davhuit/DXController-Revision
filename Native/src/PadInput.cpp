// DXCRev.PadInput -- point d'entree de la manette pour Deus Ex: Revision.
//
// Revision.exe est ferme : impossible d'y mettre le lanceur de DXController. A la place,
// ce paquet natif (DXCRev.dll, sans .u) fournit une sous-classe de Extension.InputExt,
// activee par  Input=DXCRev.PadInput  dans [Engine.Engine] de Revision.ini. Le moteur
// charge alors la DLL tout seul.
//
// Ce qui remplace le lanceur :
//  * Lecture de la manette : CGamepad (repris tel quel du lanceur de DXController).
//  * Moment de la lecture : une fois par image, HORS de la mise a jour du niveau. ReadInput
//    (appele pendant la mise a jour) poste un message a la fenetre du jeu ; la boucle de
//    messages le traite avant l'image suivante, comme le clavier et la souris. Injecter
//    pendant la mise a jour fait planter l'interface de Revision (XRootWindow initCount).
//  * IST_Hold : le moteur a besoin d'un evenement "toujours tenu" a chaque image pour les
//    touches tenues. Si le pilote de fenetre ne le fait pas pour les boutons manette, on
//    l'envoie nous-memes (detection automatique, voir Process()).
//  * Commandes console GamepadReload / GamepadSampleCurve / GamepadGetRawMag /
//    GamepadGetInfo (utilisees par l'ecran de reglages du mod) : Exec().
#include "stdafx.h"
#include "Gamepad.h"

IMPLEMENT_PACKAGE(DXCRev);

#define PAD_POLL_MSG (WM_APP + 0x5DC)

class UPadInput;
static UPadInput* GPad     = NULL;
static void*      GHookWnd = NULL;
static long       GOldProc = 0;
static unsigned long long GFocusTime = 0;    // derniere fois que la fenetre du jeu a repris le focus
static long __stdcall PadWndProc(void* h, unsigned Msg, unsigned W, long L);

// Correctif repris du lanceur de DXController (BytePatch.cpp) : dans DeusEx.dll,
// XGameDirectory::GetNewSaveFileIndex ne lit que les 3 derniers chiffres des dossiers
// "SaveNNNN" ; passe Save1000, chaque nouvelle sauvegarde ecrase Save1000. Revision
// utilise le meme DeusEx.dll (verifie). On ne patche que si les octets correspondent
// exactement ; sinon on ne touche a rien.
static void PatchSaveIndex()
{
	static int Done = 0;
	if (Done) return;
	unsigned char* Base = (unsigned char*)GetModuleHandleW(L"DeusEx.dll");
	if (!Base) return; // pas encore charge : on reessaiera
	Done = 1;
	static const unsigned char Exp[] = { 0x66,0xC7,0x40,0x08,0x00,0x00,0x83,0xC0,0x0A };
	static const unsigned char Rep[] = { 0x90,0x90,0x90,0x90,0x90,0x90,0x83,0xC0,0x08 };
	unsigned char* P = Base + 0x17D13; // 0x10017D13 - base preferee 0x10000000
	if (appMemcmp(P, Exp, sizeof(Exp)) != 0)
	{
		GLog->Logf(appMemcmp(P, Rep, sizeof(Rep)) == 0
			? TEXT("DXCRev: correctif sauvegardes >1000 deja en place")
			: TEXT("DXCRev: DeusEx.dll inattendu, correctif sauvegardes >1000 non applique"));
		return;
	}
	unsigned long Old = 0;
	if (!VirtualProtect(P, sizeof(Rep), PAGE_EXECUTE_READWRITE, &Old))
	{
		GLog->Logf(TEXT("DXCRev: VirtualProtect a echoue, correctif sauvegardes >1000 non applique"));
		return;
	}
	appMemcpy(P, Rep, sizeof(Rep));
	VirtualProtect(P, sizeof(Rep), Old, &Old);
	FlushInstructionCache(GetCurrentProcess(), P, sizeof(Rep));
	GLog->Logf(TEXT("DXCRev: correctif sauvegardes >1000 applique (DeusEx.dll)"));
}

static bool IsJoyKey(INT k) { return (k >= IK_Joy1 && k <= IK_Joy16) || (k >= 0xF0 && k <= 0xF3); }

class UPadInput : public XInputExt
{
	DECLARE_CLASS(UPadInput, XInputExt, CLASS_Transient|CLASS_Config)
	static const TCHAR* StaticConfigName() {return TEXT("User");}

	CGamepad* Pad;
	UBOOL     bPollPending;
	UBOOL     bSendingHold;     // vrai pendant que NOUS envoyons des IST_Hold
	UBOOL     bEngineSendsHold; // le pilote de fenetre envoie deja les IST_Hold des boutons manette

	UPadInput() {}

	UEngine* GetEngine() { return Viewport ? Viewport->GetOuterUClient()->Engine : NULL; }

	// Liaisons manette par defaut, identiques a celles qu'impose le lanceur de DXController
	// (en memoire seulement : rien n'est ecrit dans l'ini du joueur). Par numero de touche.
	struct SJoyBinding { INT Key; const TCHAR* Cmd; };
	static const SJoyBinding* JoyBindings(INT& Count)
	{
		static const SJoyBinding B[] =
		{
			{IK_Joy1,TEXT("Jump")}, {IK_Joy2,TEXT("ReloadWeapon")}, {IK_Joy3,TEXT("ParseRightClick")},
			{IK_Joy4,TEXT("SwitchAmmo")}, {IK_Joy5,TEXT("")},
			{IK_Joy6,TEXT("")},
			// TogglePlayerMenuWindow : exec de DXController.ControllerConsole (dans le mod d'origine,
			// de DeusExPlayer).
			{IK_Joy7,TEXT("TogglePlayerMenuWindow")}, {IK_Joy8,TEXT("ShowMainMenu")},
			{IK_Joy9,TEXT("")},
			// Ajout du portage (pas dans DXController) : clic du stick droit en jeu = lacher
			// l objet en main, comme la touche Tab. Dans les menus, le mod garde son usage
			// (inventaire : jeter l objet selectionne).
			{IK_Joy10,TEXT("DropItem")}, {IK_Joy11,TEXT("")}, {IK_Joy12,TEXT("")},
			{IK_Joy13,TEXT("")}, {IK_Joy14,TEXT("")}, {IK_Joy15,TEXT("")}, {IK_Joy16,TEXT("")},
			{IK_JoyPovUp,TEXT("ActivateBelt 1")}, {IK_JoyPovLeft,TEXT("ActivateBelt 2")},
			{IK_JoyPovRight,TEXT("ActivateBelt 3")}, {IK_JoyPovDown,TEXT("ActivateBelt 4")},
			{IK_JoyX,TEXT("Axis aStrafe")}, {IK_JoyY,TEXT("Axis aBaseY")},
			{IK_JoyU,TEXT("Axis aTurn")}, {IK_JoyV,TEXT("Axis aLookUp")},
			{IK_JoyZ,TEXT("")}, {IK_JoyR,TEXT("")},
		};
		Count = ARRAY_COUNT(B);
		return B;
	}
	// Renvoie le nombre de liaisons qu'il a fallu (re)mettre.
	INT ApplyJoyBindings()
	{
		INT Count, Changed = 0;
		const SJoyBinding* B = JoyBindings(Count);
		for (INT i = 0; i < Count; i++)
			if (appStrcmp(*Bindings[B[i].Key], B[i].Cmd) != 0)
			{
				Bindings[B[i].Key] = B[i].Cmd;
				Changed++;
			}
		return Changed;
	}

	// Navigation provisoire dans les menus (en attendant la partie script du mod) : un
	// bouton manette est d'abord propose a l'interface sous la forme d'une touche qu'elle
	// comprend deja. S'il est pris, on s'arrete la ; sinon, il garde son action normale.
	BYTE MenuHeld[256]; // touche clavier envoyee a l'interface pour ce bouton manette (0 = aucune)
	static BYTE MenuKeyFor(INT k)
	{
		switch (k)
		{
			case IK_JoyPovUp:    return IK_Up;
			case IK_JoyPovDown:  return IK_Down;
			case IK_JoyPovLeft:  return IK_Left;
			case IK_JoyPovRight: return IK_Right;
			case IK_Joy1:        return IK_Space;   // A : valider
			case IK_Joy2:        return IK_Escape;  // B : retour
			case IK_Joy8:        return IK_Escape;  // Start
		}
		return 0;
	}
	UBOOL bTempMenuNav; // vrai si la partie script du mod (DXController.u) n'est pas installee
	XRootWindow* GetRoot()
	{
		AActor* A = Viewport ? Viewport->Actor : NULL;
		if (A && A->IsA(APlayerPawnExt::StaticClass()))
			return ((APlayerPawnExt*)A)->rootWindow;
		return NULL;
	}

	void Init(UViewport* InViewport)
	{
		// Sous-classe => section [DXCRev.PadInput] ; on recharge les touches du joueur
		// depuis [Extension.InputExt], comme la classe d'origine.
		LoadConfig(0, XInputExt::StaticClass());
		XInputExt::Init(InViewport);
		GLog->Logf(TEXT("DXCRev: %i liaisons manette mises"), ApplyJoyBindings());
		{
			// Partie script du mod presente ? (Root=DXController.ControllerRootWindow)
			TCHAR RootClass[256] = TEXT("");
			GConfig->GetString(TEXT("Engine.Engine"), TEXT("Root"), RootClass, ARRAY_COUNT(RootClass));
			bTempMenuNav = appStrfind(RootClass, TEXT("DXController.")) == NULL;
			GLog->Logf(TEXT("DXCRev: Root=%s -> navigation provisoire %s"), RootClass, bTempMenuNav ? TEXT("active") : TEXT("desactivee"));
		}
		appMemzero(MenuHeld, sizeof(MenuHeld));

		bPollPending = bSendingHold = bEngineSendsHold = 0;
		LastPoll = BlockUntil = 0;
		bHadFocus = 1;
		bMouseKept = 0; MouseLogs = 0;
		Pad = new CGamepad();
		if (Pad->InitSdl())
			Pad->Init(InViewport);
		GLog->Logf(TEXT("DXCRev: PadInput initialise"));
	}

	void Unhook()
	{
		if (GHookWnd && IsWindow(GHookWnd))
			SetWindowLongW(GHookWnd, GWL_WNDPROC, GOldProc);
		GHookWnd = NULL; GOldProc = 0;
	}

	void Destroy()
	{
		FreeMouse();
		if (GPad == this) { Unhook(); GPad = NULL; }
		if (Pad)
		{
			// Ne plus relacher les boutons ici : le jeu se ferme et la console est peut-etre
			// deja detruite. Avec un bouton tenu (A sur Restart), l'evenement faisait planter
			// la fermeture (General protection fault, ControllerConsole.KeyEvent).
			delete Pad; Pad = NULL;
		}
		XInputExt::Destroy();
	}

	// Une fois par image, pendant la mise a jour du niveau.
	void ReadInput(FLOAT DeltaSeconds, FOutputDevice& Ar)
	{
		void* W = Viewport ? Viewport->GetWindow() : NULL;
		if (W && W != GHookWnd)
		{
			Unhook();
			GPad = this; GHookWnd = W;
			GOldProc = SetWindowLongW(W, GWL_WNDPROC, (long)&PadWndProc);
			GLog->Logf(TEXT("DXCRev: branche sur la fenetre du jeu"));
		}
		PatchSaveIndex();
		// Si quelque chose a recharge les liaisons du joueur, on remet celles du mod.
		if (INT n = ApplyJoyBindings())
			GLog->Logf(TEXT("DXCRev: %i liaisons manette remises (ecrasees entre-temps)"), n);

		// Demande une lecture de la manette avant la prochaine image.
		if (GHookWnd && !bPollPending)
			bPollPending = PostMessageW(GHookWnd, PAD_POLL_MSG, 0, 0) != 0;

		XInputExt::ReadInput(DeltaSeconds, Ar);
	}

	// Tab d'un Alt+Tab ou d'un Windows+Tab (certaines souris l'envoient au clic molette) : Revision
	// met "lacher l'objet en main" sur Tab. On demande a Windows, car le jeu peut avoir rate l'appui
	// sur Alt : au retour dans le jeu, Alt a ete enfonce ailleurs. Le retour en plein ecran fige le
	// jeu ~2 s : tant que PollNow n'a pas vu le focus revenu (bHadFocus), Tab vient d'avant.
	UBOOL IsWindowSwitch()
	{
		if (((GetAsyncKeyState(VK_MENU) | GetAsyncKeyState(VK_LWIN) | GetAsyncKeyState(VK_RWIN)) & 0x8000) != 0)
			return 1;
		if (!bHadFocus || GetForegroundWindow() != GHookWnd)
			return 1;
		unsigned long long Now, Freq;
		QueryPerformanceCounter(&Now); QueryPerformanceFrequency(&Freq);
		return GFocusTime && Now - GFocusTime < Freq / 2;
	}

	UBOOL Process(FOutputDevice& Ar, EInputKey iKey, EInputAction State, FLOAT Delta)
	{
		if (iKey == IK_Tab && State == IST_Press && GHookWnd && IsWindowSwitch())
		{
			GLog->Logf(TEXT("DXCRev: Tab ignore (changement de fenetre)"));
			return 1;
		}
		if (State == IST_Hold && !bSendingHold && !bEngineSendsHold && IsJoyKey(iKey))
		{
			bEngineSendsHold = 1;
			GLog->Logf(TEXT("DXCRev: le pilote envoie deja les IST_Hold manette, on arrete les notres"));
		}
		// Navigation provisoire : seulement si la fenetre racine du mod n'est pas la
		// (DXController.ControllerRootWindow gere elle-meme les boutons manette).
		if (bTempMenuNav && (State == IST_Press || State == IST_Release))
		{
			if (State == IST_Press)
			{
				BYTE MenuKey = MenuKeyFor(iKey);
				XRootWindow* Root = MenuKey ? GetRoot() : NULL;
				if (Root && Root->Process((EInputKey)MenuKey, IST_Press, 0.f))
				{
					MenuHeld[iKey] = MenuKey;
					return 1;
				}
			}
			else if (MenuHeld[iKey])
			{
				if (XRootWindow* Root = GetRoot())
					Root->Process((EInputKey)MenuHeld[iKey], IST_Release, 0.f);
				MenuHeld[iKey] = 0;
				return 1;
			}
		}
		return XInputExt::Process(Ar, iKey, State, Delta);
	}

	// Deux ecrans : Revision lit les mouvements de la souris sans ramener le pointeur de Windows au
	// centre, et ne l'enferme dans l'ecran (ClipCursor) que de temps en temps. Windows leve cette
	// limite a chaque Alt+Tab : le pointeur, invisible, part alors sur l'autre ecran et le clic
	// suivant fait sortir du jeu. On la remet a chaque image si elle manque, en plein ecran
	// seulement, sans toucher a une limite plus petite posee par le jeu.
	void KeepMouse()
	{
		RECT W, C;
		if (!GHookWnd || !Viewport->IsFullscreen() || !GetWindowRect(GHookWnd, &W) || !GetClipCursor(&C))
			return;
		if (W.right - W.left < 320 || W.bottom - W.top < 200)
			return;		// fenetre reduite
		// La notre, mais la resolution a change depuis : a refaire, meme si elle est plus petite.
		const UBOOL bOld = bMouseKept && SameRect(C, Kept) && !SameRect(W, Kept);
		if (!bOld && C.left >= W.left && C.top >= W.top && C.right <= W.right && C.bottom <= W.bottom)
			return;
		if (!ClipCursor(&W))
			return;
		Kept = W;
		bMouseKept = 1;
		if (MouseLogs < 20)
		{
			MouseLogs++;
			GLog->Logf(TEXT("DXCRev: souris libre (%i,%i,%i,%i), gardee dans l'ecran du jeu (%i,%i,%i,%i)"),
				C.left, C.top, C.right, C.bottom, W.left, W.top, W.right, W.bottom);
		}
	}
	// Le jeu n'est plus devant : la souris redevient libre, si c'est nous qui la tenions.
	void FreeMouse()
	{
		RECT C;
		if (bMouseKept && GetClipCursor(&C) && SameRect(C, Kept))
			ClipCursor(NULL);
		bMouseKept = 0;
	}
	static UBOOL SameRect(const RECT& A, const RECT& B)
	{
		return A.left == B.left && A.top == B.top && A.right == B.right && A.bottom == B.bottom;
	}
	RECT  Kept;
	UBOOL bMouseKept;
	INT   MouseLogs;

	// Appele depuis la boucle de messages, entre deux images (une fois par image).
	void PollNow()
	{
		bPollPending = 0;
		unsigned long long Now, Freq;
		QueryPerformanceCounter(&Now); QueryPerformanceFrequency(&Freq);
		FLOAT DeltaSeconds = (LastPoll && Freq) ? (FLOAT)(SQWORD)(Now - LastPoll) / (FLOAT)(SQWORD)Freq : 0.f;
		LastPoll = Now;

		UEngine* E = GetEngine();
		if (!Pad || !E || !Viewport || !Viewport->Actor)
			return;

		// Avant l'attente ci-dessous : au retour d'un Alt+Tab, le premier clic peut venir tout de suite.
		if (GetForegroundWindow() == GHookWnd)
			KeepMouse();
		else
			FreeMouse();

		// Pas d'evenement manette pendant une sauvegarde / un chargement, ni juste apres.
		// Revision sauvegarde automatiquement en debut de mission (et recharge le niveau
		// au passage) : injecter un saut a ce moment faisait planter TickAllActors.
		// Signes : LevelAction != None, ou une image anormalement longue (la sauvegarde
		// bloque le jeu ~0,2 s). On bloque alors la manette 0,5 s.
		ALevelInfo* Lvl = Viewport->Actor->Level;
		if ((Lvl && Lvl->LevelAction != LEVACT_None) || DeltaSeconds > 0.15f)
			BlockUntil = Now + Freq / 2;
		if (Now < BlockUntil)
			return;
		if (DeltaSeconds > 0.1f) DeltaSeconds = 0.1f;
		const UBOOL bFocus = GetForegroundWindow() == GHookWnd;

		// Repris du lanceur de DXController : un Alt-Tab mange le relachement de Alt,
		// qui reste "enfonce" pour le jeu (Echap ne marche plus dans les menus). Au retour
		// du focus, on relache chaque touche Alt/Shift/Ctrl que Windows dit relachee.
		if (bFocus && !bHadFocus)
		{
			GFocusTime = Now;
			static const struct { int Vk; EInputKey Key; } Mods[] =
				{ { VK_MENU, IK_Alt }, { VK_SHIFT, IK_Shift }, { VK_CONTROL, IK_Ctrl } };
			INT n = 0;
			for (INT i = 0; i < 3; i++)
				if ((GetAsyncKeyState(Mods[i].Vk) & 0x8000) == 0)
				{
					E->InputEvent(Viewport, Mods[i].Key, IST_Release);
					n++;
				}
			GLog->Logf(TEXT("DXCRev: focus retrouve, %i touche(s) Alt/Shift/Ctrl relachee(s)"), n);
		}
		bHadFocus = bFocus;

		Pad->Poll(E, Viewport, bFocus);

		// IST_Hold pour les boutons manette tenus, si le pilote de fenetre ne le fait
		// pas. Envoye ici (hors de la mise a jour des acteurs), comme le reste.
		if (!bEngineSendsHold && bFocus && DeltaSeconds > 0.f)
		{
			bSendingHold = 1;
			for (INT i = 0; i < IK_MAX; i++)
				if (IsJoyKey(i) && KeyDownTable[i])
					E->InputEvent(Viewport, (EInputKey)i, IST_Hold, DeltaSeconds);
			bSendingHold = 0;
		}
	}
	unsigned long long LastPoll, BlockUntil;
	UBOOL bHadFocus;

	UBOOL Exec(const TCHAR* Cmd, FOutputDevice& Ar)
	{
		if (Pad)
		{
			if (ParseCommand(&Cmd, TEXT("GamepadReload")))
			{
				Pad->Reload(GetEngine(), Viewport);
				Ar.Logf(TEXT("Gamepad: settings reloaded from [DXController.ControllerSettings], [DXController.GamepadButtonMap] and [DXController.GamepadAxisMap]; pad sensors re-applied"));
				return 1;
			}
			if (ParseCommand(&Cmd, TEXT("GamepadResetDefaults")))
			{
				// Revision port: Controller screen "Restore Defaults".
				Pad->ResetSettingsToDefaults(GetEngine(), Viewport);
				// The script side (ControllerSettings, var config) caches the ini:
				// re-read it so the menu shows the defaults.
				UClass* C = FindObject<UClass>(ANY_PACKAGE, TEXT("ControllerSettings"));
				if (C)
					C->GetDefaultObject()->LoadConfig();
				Ar.Logf(TEXT("Gamepad: [DXController.ControllerSettings] reset to defaults"));
				return 1;
			}
			if (ParseCommand(&Cmd, TEXT("GamepadSampleCurve")))
			{
				TCHAR Side[8];
				if (!ParseToken(Cmd, Side, ARRAY_COUNT(Side), 0)) return 1;
				CGamepad::EStick S;
				if      (appStricmp(Side, TEXT("Left"))  == 0) S = CGamepad::EStick::Left;
				else if (appStricmp(Side, TEXT("Right")) == 0) S = CGamepad::EStick::Right;
				else return 1;
				Pad->SampleCurve(S, appAtoi(Cmd), Ar);
				return 1;
			}
			if (ParseCommand(&Cmd, TEXT("GamepadGetRawMag"))) { Pad->GetRawStickMags(Ar); return 1; }
			if (ParseCommand(&Cmd, TEXT("GamepadGetInfo")))   { Ar.Logf(TEXT("%s"), Pad->GetInfo()); return 1; }
		}
		return XInputExt::Exec(Cmd, Ar);
	}
};
IMPLEMENT_CLASS(UPadInput);

static long __stdcall PadWndProc(void* h, unsigned Msg, unsigned W, long L)
{
	if (Msg == PAD_POLL_MSG)
	{
		if (GPad) GPad->PollNow();
		return 0;
	}
	if (Msg == WM_KILLFOCUS && GPad)
	{
		GPad->bHadFocus = 0;
		GPad->FreeMouse();
	}
	if (Msg == WM_SETFOCUS)
		QueryPerformanceCounter(&GFocusTime);
	return CallWindowProcW(GOldProc, h, Msg, W, L);
}
