//=============================================================================
// ControllerConsole — engine Console subclass.
//
// Stateless event forwarder. Intercepts the gamepad events that the
// binding system can't deliver cleanly (axis-to-button for the triggers,
// press+release pair for L-stick click) and forwards them to the pawn.
// Everything else falls through to Super.
//
// Engine-routed via [Engine.Engine] Console=DXController.ControllerConsole
// in DeusEx.ini.
//=============================================================================
class ControllerConsole extends RevConsole;

// --- Deus Ex: Revision port ------------------------------------------------
// Revision ships its DeusEx.u without source, so DXController's additions to
// DeusExPlayer cannot be compiled in. The gamepad state the mod kept on the
// player lives here instead, and the player-side handlers act on the player
// through its public API. Not ported (they need DeusExPlayer function
// overrides): L-stick walk/run threshold and speed scaling, view-rotation
// fractional carry.
const GamepadTriggerThreshold = 0.3;

var Class<PersonaScreenBaseWindow> LastPersonaScreen;
var bool bGamepadLeftTriggerHeld, bGamepadRightTriggerHeld;
var bool bGamepadLBHeld, bGamepadRBHeld;
var int   LeanSide;             // D-pad left (-1) / right (+1) held, standing still
var float LeanPressTime;
var int   WheelItemKey;         // X / Y pressed on the open weapon wheel, until released
var bool  bAltHeld;             // keyboard, see IsAltTab
const LeanHoldTime = 0.2;       // held longer leans, shorter is the belt slot
// Package with the loading screens of the chapters in the game's language, same names as
// Revision's. Set in DXController.frt; empty: Revision's own, in English.
var localized string ChapterScreens;
var float LeftTriggerTime;      // when LT was pressed (snap to target)
const LaserTapTime = 0.25;      // with the snap on, a shorter press toggles the laser
var float GamepadStickX, GamepadStickY, GamepadStickMag;


// True if Key is one of the gamepad slots fed by the launcher's gamepad backend:
// buttons IK_Joy1..16 (0xC8-0xD7), D-pad (0xF0-0xF3), and the stick /
// trigger axes JoyX/Y/Z/R (0xE0-0xE3) + JoyU/V (0xE8-0xE9). KeyEvent is
// the first script entry point for ALL input — mouse (IK_MouseX/Y,
// IK_LeftMouse) and keyboard events arrive here too — so the
// NoticeGamepadActivity hook must whitelist gamepad slots before
// flipping the cursor mode. Mirrors the byte-range gate in
// ControllerRootWindow.VirtualKeyPressed.
function bool IsGamepadKey(EInputKey Key)
{
    local int k;
    k = Key;                                  // EInputKey->int widening assignment
    if (k >= 0xC8 && k <= 0xD7) return true;  // IK_Joy1..IK_Joy16
    if (k >= 0xF0 && k <= 0xF3) return true;  // D-pad slots
    if (k >= 0xE0 && k <= 0xE3) return true;  // JoyX/Y/Z/R (sticks + triggers)
    if (k == 0xE8 || k == 0xE9) return true;  // JoyU/JoyV (right stick)
    return false;
}

// Revision port: +1 for the zoom-in keys, -1 for the zoom-out ones, 0 for any
// other key. By number: Console's own copy of EInputKey is an old one that
// lacks the IK_JoyPov* and IK_MouseWheel* names.
function int ScopeZoomStep(EInputKey Key)
{
    local int k;
    k = Key;
    if (k == 0xF0 || k == 0xEC) return 1;     // D-pad up, mouse wheel up
    if (k == 0xF1 || k == 0xED) return -1;    // D-pad down, mouse wheel down
    return 0;
}

//=============================================================================
// PostRender — draw the console in a larger font so it stays readable.
//
// The launcher's GUI scaling fix (launcher/src/GUIScalingFix.cpp) scales the
// window-system tree by rewriting XRootWindow.hMultiplier/vMultiplier, so the
// HUD, menus and conversations all grow with the chosen scale. The console is
// a separate path: the engine draws Console.PostRender straight onto the raw
// UCanvas, never through XRootWindow, so it stayed at native pixel size and
// rendered microscopic at high resolution.
//
// Stock Console.DrawSingleView (the "press T" typing line) and
// DrawConsoleView (the scrollback output) both draw with C.MedFont — a small
// fixed-pixel bitmap font. Canvas.DrawText is `final native` with no scale
// parameter, so font selection is the only lever (verified in Canvas.uc).
// Rather than reimplement those large stock draw functions, repoint C.MedFont
// to C.LargeFont (the engine's Height=32 TrueType font) for the duration of
// the stock render and restore it after — every console draw that reads
// MedFont (typing line, output lines, short messages) picks up the larger
// font, while big-message draws (DrawLevelAction uses BigFont/LargeFont) are
// untouched. Guard on LargeFont so a missing font falls back to stock.
//=============================================================================
event PostRender(Canvas C)
{
    local Font savedMed;

    if (C != None && C.LargeFont != None)
    {
        savedMed = C.MedFont;
        C.MedFont = C.LargeFont;
        Super.PostRender(C);
        C.MedFont = savedMed;
    }
    else
    {
        Super.PostRender(C);
    }
}

// Revision port: D-pad left / right lean around corners when held, and still pick
// belt slots 2 / 3 with a tap (on release). The game only leans standing still:
// while moving, the slot is picked at once, as before.
function int GetLeanSide(EInputKey Key)
{
    local int k;
    k = Key;                                  // by number, see ScopeZoomStep
    if (k == 0xF2) return -1;
    if (k == 0xF3) return 1;
    return 0;
}

// LB opens the weapon wheel and RB the augmentation wheel, or the other way round
// (GameplaySettings.SwapWheels). Only the wheels: in the menus LB / RB stay the same.
function OpenWheel(ControllerRootWindow root, bool bLB)
{
    if (root.radial == None)
        return;
    if (bLB != Class'GameplaySettings'.Default.SwapWheels)
        root.radial.Open(root.radial.WM_Weapon);
    else
        root.radial.Open(root.radial.WM_Aug);
}

// Something in hand that can be put away. Not a body or an object being carried, which X
// still puts down.
function bool HasItemToPutAway(DeusExPlayer p)
{
    return (p.inHand != None) && !p.inHand.IsA('POVCorpse') && (p.CarriedDecoration == None);
}

// X (ParseRightClick) with nothing highlighted puts the item in hand away: missing an
// object while mashing X loses the weapon. With GameplaySettings.KeepInHand, it no longer
// does, the R-stick click does instead. True if the key was used.
function bool HandleUseKey(DeusExPlayer p, EInputAction Action)
{
    local ControllerRootWindow root;

    root = ControllerRootWindow(p.rootWindow);
    return Class'GameplaySettings'.Default.KeepInHand && (Action == IST_Press)
        && (p.FrobTarget == None) && HasItemToPutAway(p) && !p.RestrictInput()
        && (root != None) && !root.IsAnyUIForeground();
}

// KeepInHand, R-stick click: puts the item in hand away, and the next click takes it back
// if the player still has it. inHandPending: also while the item is going down.
function TogglePutAway(DeusExPlayer p)
{
    local DXCPlayer dp;

    if (!Class'GameplaySettings'.Default.KeepInHand)
        return;
    dp = DXCPlayer(p);
    if (HasItemToPutAway(p) && (p.inHandPending != None))
    {
        if (dp != None)
            dp.PutAwayItem = p.inHand;
        p.PutInHand(None);
    }
    else if ((dp != None) && (p.inHandPending == None) && (p.CarriedDecoration == None)
        && ((p.inHand == None) || (p.inHand == dp.PutAwayItem))
        && (dp.PutAwayItem != None) && (dp.PutAwayItem.Owner == p))
        p.PutInHand(dp.PutAwayItem);
}

// Weapon wheel open (its button held): X uses a medkit, Y a bioelectric cell, without taking
// them in hand (GameplaySettings.QuickItems). True if the key was
// taken: its release must not reach the game.
function bool HandleWheelItem(DeusExPlayer p, EInputKey Key, EInputAction Action)
{
    local ControllerRootWindow root;
    local int k;

    k = Key;
    if ((k != 202) && (k != 203))       // IK_Joy3 (X), IK_Joy4 (Y)
        return False;
    if (WheelItemKey == k)
    {
        if (Action == IST_Release)
            WheelItemKey = 0;
        if (Action != IST_Press)
            return True;
    }
    root = ControllerRootWindow(p.rootWindow);
    if (!Class'GameplaySettings'.Default.QuickItems || (Action != IST_Press)
        || !(bGamepadLBHeld || bGamepadRBHeld)
        || (root == None) || (root.radial == None)
        || !root.radial.bOpen || (root.radial.mode != root.radial.WM_Weapon)
        || root.IsAnyUIForeground() || p.RestrictInput())
        return False;
    WheelItemKey = k;
    if (DXCPlayer(p) != None)
        DXCPlayer(p).UseWheelItem(k == 202);
    return True;
}

// True if the key was used.
function bool HandleLeanKey(DeusExPlayer p, int side, EInputAction Action)
{
    local ControllerRootWindow root;
    local bool bTap;

    root = ControllerRootWindow(p.rootWindow);
    if (LeanSide != 0)
    {
        // Thumb rolled to the other side: its press can come before this one's release.
        if ((Action == IST_Press) && (side != LeanSide))
        {
            LeanSide = side;
            LeanPressTime = p.Level.TimeSeconds;
            return True;
        }
        if ((Action == IST_Release) && (side == LeanSide))
        {
            bTap = (p.Level.TimeSeconds - LeanPressTime < LeanHoldTime);
            LeanSide = 0;
            if (bTap && (root != None) && !root.IsAnyUIForeground())
            {
                if (side < 0)
                    p.ActivateBelt(2);
                else
                    p.ActivateBelt(3);
            }
        }
        return True;
    }
    if ((Action != IST_Press) || (root == None) || root.IsAnyUIForeground()
        || bGamepadLBHeld || bGamepadRBHeld || p.RestrictInput()
        || !p.IsInState('PlayerWalking') || (p.CarriedDecoration != None)
        || (VSize(p.Velocity) >= 10.0))
        return False;
    LeanSide = side;
    LeanPressTime = p.Level.TimeSeconds;
    return True;
}

// -1 left, +1 right, 0 none (DXCPlayer, every frame).
function int GetLean(DeusExPlayer p)
{
    local ControllerRootWindow root;

    if (LeanSide == 0)
        return 0;
    root = ControllerRootWindow(p.rootWindow);
    if ((root == None) || root.IsAnyUIForeground() || (p.Level.TimeSeconds < LeanPressTime))
    {
        LeanSide = 0;
        return 0;
    }
    if (p.Level.TimeSeconds - LeanPressTime < LeanHoldTime)
        return 0;
    return LeanSide;
}

// Revision binds Tab to DropItem: leaving the game with Alt+Tab dropped the item in hand.
// True if this key must not reach the game. By number, see ScopeZoomStep.
function bool IsAltTab(EInputKey Key, EInputAction Action)
{
    local int k;

    k = Key;
    if (k == 0x12)          // IK_Alt
    {
        if (Action == IST_Press)
            bAltHeld = true;
        else if (Action == IST_Release)
            bAltHeld = false;
    }
    return (k == 0x09) && bAltHeld && (Action != IST_Release);      // IK_Tab
}

event bool KeyEvent(EInputKey Key, EInputAction Action, FLOAT Delta)
{
    local DeusExPlayer p;
    local ControllerRootWindow root;

    if (IsAltTab(Key, Action))
        return true;

    if (Viewport != None)
        p = DeusExPlayer(Viewport.Actor);
    if (p == None)
        return Super.KeyEvent(Key, Action, Delta);

    // Revision port of DXController's ComputerUIWindow edit: a physical-keyboard
    // Escape while the gamepad on-screen keyboard is open closes the keyboard
    // only, instead of reaching the terminal (which would close the screen).
    if (Key == IK_Escape && Action == IST_Press
        && ControllerRootWindow(p.rootWindow) != None
        && ControllerRootWindow(p.rootWindow).CloseGamepadKeyboard())
        return true;

    // Notify root window so it can flip from CM_Mouse → CM_Gamepad —
    // but ONLY for genuine gamepad events. KeyEvent also carries mouse
    // and keyboard input; treating mouse-movement axes (IK_MouseX/Y) as
    // gamepad activity makes the title-screen main menu flicker between
    // cursor modes (one mouse motion fires both MouseMoved → CM_Mouse
    // and IK_MouseX/Y axes → here → CM_Gamepad). See IsGamepadKey.
    if (p.rootWindow != None && IsGamepadKey(Key))
    {
        if (ControllerRootWindow(p.rootWindow) != None)
            ControllerRootWindow(p.rootWindow).NoticeGamepadActivity();
    }

    if (Action == IST_Axis)
    {
        // Log L-stick / R-stick events when the radial is open/sticky or a
        // nav controller is active. Filter |Delta|>100 to skip centring
        // noise; only the four player sticks (X/Y/U/V) are interesting.
        // Useful to confirm the Menuing-state forwarder (state block at
        // end of file) is reaching here and the gates below see the
        // expected wheel/nav state.
        if (Abs(Delta) > 100.0
            && (Key == IK_JoyX || Key == IK_JoyY || Key == IK_JoyU || Key == IK_JoyV))
        {
            root = ControllerRootWindow(p.rootWindow);
            if (root != None && root.radial != None
                && (root.radial.bOpen || root.radial.bSticky || root.activeNav != None))
            {
                class'DXControllerDebug'.static.DebugLog(
                    "DXC-AXIS Key=" $ string(Key) $ " Delta=" $ string(int(Delta))
                    $ " bOpen=" $ string(root.radial.bOpen)
                    $ " bSticky=" $ string(root.radial.bSticky)
                    $ " nav=" $ string(root.activeNav != None));
            }
        }

        // Triggers fire the weapon / use tools (RT) and toggle
        // scope-laser (LT). Suppress both while a UI screen owns the
        // foreground — terminals, conversations, keypads and datacubes
        // are pushed bNoPause, so the console never enters state
        // Menuing and this class-scoped handler still runs (the persona
        // menu, which IS in Menuing, already drops triggers via the
        // state override). Force-release (pass 0.0) rather than skip
        // the call, so a trigger physically held when the UI opened
        // doesn't stay latched as bFire / scope state.
        if (Key == IK_JoyZ)
        {
            root = ControllerRootWindow(p.rootWindow);
            // A UI nav controller may claim the trigger (Security-screen
            // camera zoom). It must only claim while its screen owns the
            // foreground — claiming during gameplay would silently drop the
            // trigger. If it consumes, skip the force-zero and suppress
            // binding dispatch.
            if (root != None && root.activeNav != None
                && root.activeNav.HandleTrigger(0, Delta))
                return true;
            if (root != None && root.IsAnyUIForeground())
                OnGamepadLeftTrigger(p, 0.0);
            else
                OnGamepadLeftTrigger(p, Delta);
            return false;
        }
        if (Key == IK_JoyR)
        {
            root = ControllerRootWindow(p.rootWindow);
            // Same nav-controller intercept as IK_JoyZ above.
            if (root != None && root.activeNav != None
                && root.activeNav.HandleTrigger(1, Delta))
                return true;
            if (root != None && root.IsAnyUIForeground())
                OnGamepadRightTrigger(p, 0.0);
            else
                OnGamepadRightTrigger(p, Delta);
            return false;
        }
        if (Key == IK_JoyX || Key == IK_JoyY)
        {
            root = ControllerRootWindow(p.rootWindow);
            // Sticky wheel (belt-assign from a persona screen): L-stick
            // navigates slots. The non-sticky weapon/aug wheels (held
            // with LB/RB during gameplay) deliberately leave L-stick on
            // player movement; their navigation is R-stick (next block).
            // Gate on bSticky to distinguish. Using bOpen (rather than
            // IsViewLocked()) also keeps the post-close grace window —
            // R-stick-only — from holding L-stick away from movement.
            if (root != None && root.radial != None && root.radial.bOpen && root.radial.bSticky)
            {
                if (Key == IK_JoyX)
                    root.radial.UpdateStick(Delta, root.radial.stickY);
                else
                    root.radial.UpdateStick(root.radial.stickX, Delta);
                return true;  // consumed — suppress binding-system movement
            }
        }

        if (Key == IK_JoyX)
        {
            OnGamepadLeftStick(Delta, GamepadStickY);
            root = ControllerRootWindow(p.rootWindow);
            if (root != None && root.activeNav != None)
                return root.activeNav.HandleLeftStick(Delta, 0.0);
            return false;
        }
        if (Key == IK_JoyY)
        {
            OnGamepadLeftStick(GamepadStickX, Delta);
            root = ControllerRootWindow(p.rootWindow);
            if (root != None && root.activeNav != None)
                return root.activeNav.HandleLeftStick(0.0, Delta);
            return false;
        }
        if (Key == IK_JoyU || Key == IK_JoyV)
        {
            // Invariant: when InvertLookY is set, the launcher emits IK_JoyV
            // already negated ("inverted stick" is the on-the-wire meaning of
            // JoyV). This block is the single place that restores raw values
            // for script/UI consumers (radial.UpdateStick, activeNav.
            // HandleScroll below). Any future JoyV consumer must live inside
            // this block, or negate locally with clear intent (as
            // ComputerScreenSecurityNav.OnTick does for its look view).
            // When neither consumer takes the event, control falls through to
            // Super.KeyEvent (~line 329) unconsumed; the binding system reads
            // the native event's own delta for aLookUp, not this local
            // variable, so negating Delta here cannot leak into gameplay look
            // (see ~/git/deusex-native-re/docs/input-chain.md).
            if (Key == IK_JoyV && Class'ControllerSettings'.Default.InvertLookY)
                Delta = -Delta;

            root = ControllerRootWindow(p.rootWindow);
            if (root != None && root.radial != None && root.radial.IsViewLocked())
            {
                // UpdateStick short-circuits when !bOpen, so calling it during
                // the post-close grace window is a no-op past the field write.
                if (Key == IK_JoyU)
                    root.radial.UpdateStick(Delta, root.radial.stickY);
                else
                    root.radial.UpdateStick(root.radial.stickX, Delta);
                return true;  // consumed — suppress binding-system camera-pan
            }

            // No wheel open. If a menu screen owns the focus and its
            // nav controller accepts R-stick scroll, forward and consume.
            if (root != None && root.activeNav != None && Key == IK_JoyV)
            {
                if (root.activeNav.HandleScroll(Delta))
                    return true;  // consumed — suppress binding-system camera-pan
            }
            // Same for R-stick X (Security-screen camera yaw).
            if (root != None && root.activeNav != None && Key == IK_JoyU)
            {
                if (root.activeNav.HandleScrollX(Delta))
                    return true;  // consumed — suppress binding-system camera-pan
            }

            // Revision port: change the aim assist's target. Delta includes
            // the right stick sensitivity: take it out.
            if (Key == IK_JoyU && DXCPlayer(p) != None)
                DXCPlayer(p).OnSnapStick(Delta / (1000.0 * FMax(0.1, Class'ControllerSettings'.Default.StickScaleRight)));
        }
    }
    else if (HandleWheelItem(p, Key, Action))
        return true;
    else if (ScopeZoomStep(Key) != 0)
    {
        // Revision port: sniper zoom levels. While aiming, these keys change
        // the zoom instead of the item in hand; hold / release are swallowed.
        root = ControllerRootWindow(p.rootWindow);
        if (root != None && root.IsScopeZoomActive())
        {
            if (Action == IST_Press)
                root.StepScopeZoom(ScopeZoomStep(Key));
            return true;
        }
    }
    else if (GetLeanSide(Key) != 0)
    {
        if (HandleLeanKey(p, GetLeanSide(Key), Action))
            return true;
    }
    else if (Key == IK_Joy3)
    {
        if (HandleUseKey(p, Action))
            return true;
    }
    else if (Key == IK_Joy10)
    {
        // Revision port: R-stick click. DXCRev.dll binds it to DropItem, but it is
        // too easy to press while aiming and lose the weapon: never drop here, only
        // from the inventory. With KeepInHand, it puts the item in hand away or takes it
        // back. With LT held and a scope added to the weapon, it opens and closes the
        // scope instead.
        root = ControllerRootWindow(p.rootWindow);
        if (root != None && root.IsAnyUIForeground())
            return Super.KeyEvent(Key, Action, Delta);
        if (Action == IST_Press && !p.RestrictInput())
        {
            if (bGamepadLeftTriggerHeld)
            {
                if (HasAimedScope(p))
                    ToggleAimedScope(DeusExWeapon(p.Weapon));
            }
            else if (!bGamepadLBHeld && !bGamepadRBHeld)
                TogglePutAway(p);
        }
        return true;
    }
    else if (Key == IK_Joy9)
    {
        if (Action == IST_Press)
        {
            p.bDuck = 1;
            return true;
        }
        if (Action == IST_Release)
        {
            p.bDuck = 0;
            return true;
        }
    }
    else if (Key == IK_Joy5)
    {
        if (Action == IST_Press)
        {
            // Block wheel-open while any UI screen owns the foreground
            // (conversation, datacube, persona menu, etc.) — otherwise
            // the wheel opens *behind* the UI and the synthesised
            // release on close fires an unintended equip.
            root = ControllerRootWindow(p.rootWindow);
            if (!bGamepadLBHeld && !bGamepadRBHeld && !p.RestrictInput()
                && root != None && !root.IsAnyUIForeground())
            {
                bGamepadLBHeld = true;
                OpenWheel(root, True);
                return true;
            }
            // A UI screen owns the foreground: LB is not the weapon
            // wheel here — it belongs to the active nav controller
            // (e.g. network-terminal LB/RB pane cycling, read in
            // ControllerRootWindow.VirtualKeyPressed). Terminals are
            // pushed bNoPause=True, so the console stays out of
            // state Menuing and this class-scoped handler — not the
            // Menuing override — is what runs; an unconditional
            // return true would consume LB before the window system
            // ever sees it. Fall through to Super.KeyEvent so it
            // reaches VirtualKeyPressed, exactly as A (IK_Joy1) does.
            // (Restricted input / a wheel already held still consume —
            // no nav use there.)
            if (root != None && root.IsAnyUIForeground())
                return Super.KeyEvent(Key, Action, Delta);
            return true;
        }
        if (Action == IST_Release)
        {
            if (bGamepadLBHeld)
            {
                root = ControllerRootWindow(p.rootWindow);
                bGamepadLBHeld = false;
                if (root != None && root.radial != None)
                    root.radial.Close(true);
                return true;
            }
            // No weapon wheel was open (UI foreground gated it off).
            // Mirror the press: pass the release through so press and
            // release stay symmetric for the window system.
            root = ControllerRootWindow(p.rootWindow);
            if (root != None && root.IsAnyUIForeground())
                return Super.KeyEvent(Key, Action, Delta);
            return true;
        }
    }
    else if (Key == IK_Joy6)
    {
        if (Action == IST_Press)
        {
            // Same UI-foreground gate as Joy5 — see comment above.
            root = ControllerRootWindow(p.rootWindow);
            if (!bGamepadLBHeld && !bGamepadRBHeld && !p.RestrictInput()
                && root != None && !root.IsAnyUIForeground())
            {
                bGamepadRBHeld = true;
                OpenWheel(root, False);
                return true;
            }
            // UI foreground: RB belongs to the active nav controller,
            // not the aug wheel — fall through. See the Joy5 press
            // comment for the full rationale.
            if (root != None && root.IsAnyUIForeground())
                return Super.KeyEvent(Key, Action, Delta);
            return true;
        }
        if (Action == IST_Release)
        {
            if (bGamepadRBHeld)
            {
                root = ControllerRootWindow(p.rootWindow);
                bGamepadRBHeld = false;
                if (root != None && root.radial != None)
                    root.radial.Close(true);
                return true;
            }
            // No aug wheel was open — mirror the press, pass through.
            root = ControllerRootWindow(p.rootWindow);
            if (root != None && root.IsAnyUIForeground())
                return Super.KeyEvent(Key, Action, Delta);
            return true;
        }
    }

    return Super.KeyEvent(Key, Action, Delta);
}

// LT: scope is hold-to-view, laser sight is a press-edge toggle (a tap if the
// weapon also has a scope).
// While the weapon reloads, write the LT state into bWasZoomed and let the
// weapon's own restore apply it (ScopeOff on an already-off scope is a no-op).
function OnGamepadLeftTrigger(DeusExPlayer p, float value)
{
    local bool nowHeld;
    local DeusExWeapon w;

    nowHeld = (value >= GamepadTriggerThreshold);
    if (nowHeld == bGamepadLeftTriggerHeld)
        return;
    bGamepadLeftTriggerHeld = nowHeld;
    w = DeusExWeapon(p.Weapon);
    if (w == None)
    {
        // No weapon in hand: mines on the walls only.
        if (nowHeld && Class'GameplaySettings'.Default.AimSnap && (DXCPlayer(p) != None))
            DXCPlayer(p).StartAimSnap();
        return;
    }

    if (nowHeld)
        LeftTriggerTime = p.Level.TimeSeconds;

    // Revision port: snap to target.
    if (Class'GameplaySettings'.Default.AimSnap && DXCPlayer(p) != None)
    {
        if (nowHeld)
            DXCPlayer(p).StartAimSnap();
        if (HasAimedScope(p))
        {
            // R-stick click opens the scope, letting LT go closes it.
            if (!nowHeld)
            {
                if (w.IsInState('Reload'))
                    w.bWasZoomed = False;
                else if (w.bZoomed)
                    w.ScopeOff();
            }
        }
        if (!w.bHasScope || HasAimedScope(p))
        {
            // LT held aims, a tap still toggles the laser.
            if (!nowHeld && w.bHasLaser && (p.Level.TimeSeconds - LeftTriggerTime < LaserTapTime))
                w.LaserToggle();
            return;
        }
    }

    if (w.bHasScope)
    {
        if (w.IsInState('Reload'))
            w.bWasZoomed = nowHeld;
        else if (nowHeld)
            w.ScopeOn();
        else
        {
            w.ScopeOff();
            // Scope and laser on the same weapon: a tap toggles the laser.
            if (w.bHasLaser && (p.Level.TimeSeconds - LeftTriggerTime < LaserTapTime))
                w.LaserToggle();
        }
    }
    else if (w.bHasLaser && nowHeld)
    {
        w.LaserToggle();
    }
}

// Aim assist on, and a scope added to the weapon in hand: LT aims without the
// scope. The sniper rifle and the LAW come with theirs: LT opens it.
function bool HasAimedScope(DeusExPlayer p)
{
    local DeusExWeapon w;

    w = DeusExWeapon(p.Weapon);
    return (w != None) && w.bHasScope && !w.Default.bHasScope
        && Class'GameplaySettings'.Default.AimSnap && (DXCPlayer(p) != None);
}

function ToggleAimedScope(DeusExWeapon w)
{
    if (w.IsInState('Reload'))
        w.bWasZoomed = !w.bWasZoomed;
    else if (w.bZoomed)
        w.ScopeOff();
    else
        w.ScopeOn();
}

// RT mirrors the mouse binding "ParseLeftClick|Fire": ParseLeftClick on the
// press edge (lockpicks, multitools, keys...), plus the held-fire bit.
function OnGamepadRightTrigger(DeusExPlayer p, float value)
{
    local bool nowHeld;

    nowHeld = (value >= GamepadTriggerThreshold);
    if (nowHeld == bGamepadRightTriggerHeld)
        return;
    bGamepadRightTriggerHeld = nowHeld;
    if (nowHeld)
    {
        p.ParseLeftClick();
        p.bFire = 1;
        p.Fire(0.0);
        // One grenade each time: while the button is held, the game throws them all.
        if ((p.Weapon != None) && (DXCPlayer(p) != None) && DXCPlayer(p).IsGrenade(p.Weapon))
            p.bFire = 0;
        // Looking round a corner: a dart starts beside it, not in the wall.
        if (DXCPlayer(p) != None)
            DXCPlayer(p).MoveLeanProjectiles();
    }
    else
    {
        p.bFire = 0;
    }
}

function PersonaScreenBaseWindow FindTopPersonaScreen(DeusExPlayer p)
{
    local DeusExRootWindow root;

    root = DeusExRootWindow(p.rootWindow);
    if (root == None)
        return None;
    return PersonaScreenBaseWindow(root.GetTopWindow());
}

// Back-button target. Opens at LastPersonaScreen (defaulting to Inventory);
// if a persona screen is already on top, closes the menu stack.
exec function TogglePlayerMenuWindow()
{
    local DeusExPlayer p;
    local DeusExRootWindow root;
    local PersonaScreenBaseWindow topPersona;

    if (Viewport != None)
        p = DeusExPlayer(Viewport.Actor);
    if (p == None)
        return;
    root = DeusExRootWindow(p.rootWindow);
    if (root == None)
        return;

    topPersona = FindTopPersonaScreen(p);
    if (topPersona != None)
    {
        // Revision port: LastPersonaScreen is not set here, the root window's
        // DescendantAdded already does it for the real tabs. Closing a medical
        // bot screen with Back used to store that screen: the next Back opened
        // it without a bot, and it closed itself at once.
        root.ClearWindowStack();
        return;
    }

    if (p.RestrictInput())
        return;

    if (LastPersonaScreen == None)
        LastPersonaScreen = Class'DeusEx.PersonaScreenInventory';
    p.InvokeUIScreen(LastPersonaScreen);
}

// DXController cheat: add a configurable amount of skill points instead of
// AllSkillPoints' fixed jump (negative values subtract). Console:
// AddSkillPoints 5000
exec function AddSkillPoints(int numPoints)
{
    local DeusExPlayer p;

    if (Viewport != None)
        p = DeusExPlayer(Viewport.Actor);
    if (p == None || !p.bCheatsEnabled)
        return;
    p.SkillPointsTotal += numPoints;
    p.SkillPointsAvail += numPoints;
}

// Former DeusExPlayer.OnGamepadLeftStick: listen-only tap of the L-stick
// axes (the same stream still drives aStrafe/aBaseY through the bindings).
function OnGamepadLeftStick(float rawX, float rawY)
{
    GamepadStickX = rawX;
    GamepadStickY = rawY;
    GamepadStickMag = FClamp(Sqrt(rawX*rawX + rawY*rawY) / 1000.0, 0.0, 1.0);
}


// Deus Ex: Revision port: stands in for DeusExPlayer.PreTravel ->
// PreTravelNotify. Called before the loading screen is painted.
event PrePaintProgress(string URL, out Vector FlashFog, out Vector FlashScale)
{
    local ControllerRootWindow root;
    local PlayerPawn pp;

    bGamepadLBHeld = false;
    bGamepadRBHeld = false;
    bAltHeld = false;
    LeanSide = 0;
    if (Viewport != None)
        pp = Viewport.Actor;
    if (pp != None && DeusExPlayer(pp) != None)
        root = ControllerRootWindow(DeusExPlayer(pp).rootWindow);
    if (root != None && root.radial != None)
        root.radial.DropActorRefsForTravel();
    Super.PrePaintProgress(URL, FlashFog, FlashScale);
    TranslateChapterScreen();
}

// The titles are drawn in the pictures: takes the same one from ChapterScreens. Without the file,
// or a picture of the same name in it, the one of Revision stays.
function TranslateChapterScreen()
{
    local Texture translated;

    if ((ChapterScreens == "") || (ProgressScreen == None))
        return;
    translated = Texture(DynamicLoadObject(ChapterScreens $ ".LoadingScreens." $ string(ProgressScreen.Name),
        Class'Engine.Texture', true));
    if (translated != None)
        ProgressScreen = translated;
}

// LT / RT in a menu opened during a game: for the menu's own controller only (page up / down
// in the long lists), never for the weapon. See state Menuing below.
function SendMenuTrigger(int side, float value)
{
    local DeusExPlayer p;
    local ControllerRootWindow root;

    if (Viewport != None)
        p = DeusExPlayer(Viewport.Actor);
    if (p != None)
        root = ControllerRootWindow(p.rootWindow);
    if ((root != None) && (root.activeNav != None))
        root.activeNav.HandleTrigger(side, value);
}

//=============================================================================
// state Menuing — selective axis pass-through.
//
// UI-paused state. Entered by PlayerPawn.ShowMenu() from
// DeusExRootWindow.UIPauseGame(), which fires from every PushWindow that
// doesn't pass bNoPause=True (persona screens, conversations launched via
// PushWindow, datacubes, computer terminals).
//
// Stock Console.state Menuing.KeyEvent (Engine/Classes/Console.uc:731)
// short-circuits on Action != IST_Press, dropping every axis event. Per
// UE1 state-scoped dispatch (CLAUDE.md "State-scoped dispatch"), the
// parent's state-scoped function shadows the child's class-scoped
// override, so the IST_Axis branch of ControllerConsole.KeyEvent — the
// sticky-wheel UpdateStick path and the nav-controller HandleScroll
// path — never runs while a Menuing-state menu owns the foreground.
//
// Forward stick axes (X/Y/U/V) to the class-scoped (global) handler so
// those consumers receive their events. Triggers (IK_JoyZ/IK_JoyR) are
// deliberately not forwarded there, only to the menu (SendMenuTrigger): OnGamepadRightTrigger raises bFire and
// OnGamepadLeftTrigger drives scope (hold) / laser (toggle), and Fire()'s RestrictInput()
// guard does not catch the menu-open case (it only fires for
// Interpolating/Dying/Paralyzed). Non-axis events stay on stock Menuing
// semantics: Super.KeyEvent resolves to Console.state Menuing.KeyEvent,
// preserving MainMenu.MenuProcessInput dispatch and the Scrollback
// reset.
//
// This is the same idiom as stock state Typing.KeyEvent at
// Engine/Classes/Console.uc:635, which calls global.KeyEvent so the
// subclass's KeyEvent sees typing-state events.
//=============================================================================
state Menuing
{
    function bool KeyEvent(EInputKey Key, EInputAction Action, FLOAT Delta)
    {
        if (Action == IST_Axis
            && (Key == IK_JoyX || Key == IK_JoyY
             || Key == IK_JoyU || Key == IK_JoyV))
            return global.KeyEvent(Key, Action, Delta);
        if (Action == IST_Axis && Key == IK_JoyZ)
            SendMenuTrigger(0, Delta);
        else if (Action == IST_Axis && Key == IK_JoyR)
            SendMenuTrigger(1, Delta);
        return Super.KeyEvent(Key, Action, Delta);
    }
}
