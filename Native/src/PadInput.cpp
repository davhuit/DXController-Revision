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
static long __stdcall PadWndProc(void* h, unsigned Msg, unsigned W, long L);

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
	// (en memoire seulement : rien n'est ecrit dans l'ini du joueur).
	void ApplyJoyBindings()
	{
		static const TCHAR* Joy[][2] =
		{
			{TEXT("Joy1"),TEXT("Jump")}, {TEXT("Joy2"),TEXT("ReloadWeapon")}, {TEXT("Joy3"),TEXT("ParseRightClick")},
			{TEXT("Joy4"),TEXT("SwitchAmmo")}, {TEXT("Joy5"),TEXT("")},
			// Provisoire, en attendant la partie script du mod (qui gere les gachettes) : RB = tir.
			{TEXT("Joy6"),TEXT("ParseLeftClick|Fire")},
			{TEXT("Joy7"),TEXT("TogglePlayerMenuWindow")}, {TEXT("Joy8"),TEXT("ShowMainMenu")},
			{TEXT("Joy9"),TEXT("")}, {TEXT("Joy10"),TEXT("")}, {TEXT("Joy11"),TEXT("")}, {TEXT("Joy12"),TEXT("")},
			{TEXT("Joy13"),TEXT("")}, {TEXT("Joy14"),TEXT("")}, {TEXT("Joy15"),TEXT("")}, {TEXT("Joy16"),TEXT("")},
			{TEXT("JoyPovUp"),TEXT("ActivateBelt 1")}, {TEXT("JoyPovLeft"),TEXT("ActivateBelt 2")},
			{TEXT("JoyPovRight"),TEXT("ActivateBelt 3")}, {TEXT("JoyPovDown"),TEXT("ActivateBelt 4")},
			{TEXT("JoyX"),TEXT("Axis aStrafe")}, {TEXT("JoyY"),TEXT("Axis aBaseY")},
			{TEXT("JoyU"),TEXT("Axis aTurn")}, {TEXT("JoyV"),TEXT("Axis aLookUp")},
			{TEXT("JoyZ"),TEXT("")}, {TEXT("JoyR"),TEXT("")},
		};
		for (INT i = 0; i < ARRAY_COUNT(Joy); i++)
		{
			EInputKey Key;
			if (FindKeyName(Joy[i][0], Key))
				Bindings[Key] = Joy[i][1];
		}
	}

	void Init(UViewport* InViewport)
	{
		// Sous-classe => section [DXCRev.PadInput] ; on recharge les touches du joueur
		// depuis [Extension.InputExt], comme la classe d'origine.
		LoadConfig(0, XInputExt::StaticClass());
		XInputExt::Init(InViewport);
		ApplyJoyBindings();

		bPollPending = bSendingHold = bEngineSendsHold = 0;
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
		if (GPad == this) { Unhook(); GPad = NULL; }
		if (Pad)
		{
			if (UEngine* E = GetEngine()) Pad->Poll(E, Viewport, false); // relache tout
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
		// Demande une lecture de la manette avant la prochaine image.
		if (GHookWnd && !bPollPending)
			bPollPending = PostMessageW(GHookWnd, PAD_POLL_MSG, 0, 0) != 0;

		// IST_Hold pour les boutons manette tenus, si le pilote de fenetre ne le fait pas.
		if (!bEngineSendsHold && DeltaSeconds > 0.f && GetForegroundWindow() == GHookWnd)
		{
			UEngine* E = GetEngine();
			bSendingHold = 1;
			for (INT i = 0; E && i < IK_MAX; i++)
				if (IsJoyKey(i) && KeyDownTable[i])
					E->InputEvent(Viewport, (EInputKey)i, IST_Hold, DeltaSeconds);
			bSendingHold = 0;
		}
		XInputExt::ReadInput(DeltaSeconds, Ar);
	}

	UBOOL Process(FOutputDevice& Ar, EInputKey iKey, EInputAction State, FLOAT Delta)
	{
		if (State == IST_Hold && !bSendingHold && !bEngineSendsHold && IsJoyKey(iKey))
		{
			bEngineSendsHold = 1;
			GLog->Logf(TEXT("DXCRev: le pilote envoie deja les IST_Hold manette, on arrete les notres"));
		}
		return XInputExt::Process(Ar, iKey, State, Delta);
	}

	// Appele depuis la boucle de messages, entre deux images.
	void PollNow()
	{
		bPollPending = 0;
		UEngine* E = GetEngine();
		if (Pad && E && Viewport)
			Pad->Poll(E, Viewport, GetForegroundWindow() == GHookWnd);
	}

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
	return CallWindowProcW(GOldProc, h, Msg, W, L);
}
