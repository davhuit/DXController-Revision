//=============================================================================
// ControllerConsole -- DXController's console, ported to Deus Ex: Revision.
//
// Engine-routed via [Engine.Engine] Console=DXController.ControllerConsole
// in Revision.ini. Extends Revision's console (RevConsole -> RFConsole ->
// Console) instead of the stock one.
//
// Revision ships its DeusEx.u without source, so DXController's additions
// to DeusExPlayer cannot be compiled in. The gamepad state the mod kept on
// the player (trigger/LB/RB latches, last persona screen) lives here instead,
// and the player-side handlers (OnGamepadLeftTrigger etc.) are console
// functions acting on the player through its public API.
//
// Port status: triggers, L-stick click crouch and TogglePlayerMenuWindow.
// Radial wheels, cursor mode and menu navigation come with the root window.
//=============================================================================
class ControllerConsole extends RevConsole;

const GamepadTriggerThreshold = 0.3;

// Former DeusExPlayer additions.
var Class<PersonaScreenBaseWindow> LastPersonaScreen;
var bool bGamepadLeftTriggerHeld, bGamepadRightTriggerHeld;

function bool IsGamepadKey(EInputKey Key)
{
    local int k;
    k = Key;
    if (k >= 0xC8 && k <= 0xD7) return true;  // IK_Joy1..IK_Joy16
    if (k >= 0xF0 && k <= 0xF3) return true;  // D-pad slots
    if (k >= 0xE0 && k <= 0xE3) return true;  // JoyX/Y/Z/R
    if (k == 0xE8 || k == 0xE9) return true;  // JoyU/JoyV
    return false;
}

function DeusExPlayer GetPlayer()
{
    if (Viewport != None)
        return DeusExPlayer(Viewport.Actor);
    return None;
}

// A window of the UI owns the foreground (persona screen, conversation,
// terminal...): triggers must not fire the weapon behind it.
function bool IsAnyUIForeground(DeusExPlayer p)
{
    local DeusExRootWindow root;
    root = DeusExRootWindow(p.rootWindow);
    return root != None && root.GetTopWindow() != None;
}

event bool KeyEvent(EInputKey Key, EInputAction Action, FLOAT Delta)
{
    local DeusExPlayer p;

    p = GetPlayer();
    if (p == None)
        return Super.KeyEvent(Key, Action, Delta);

    if (Action == IST_Axis)
    {
        if (Key == IK_JoyZ)
        {
            if (IsAnyUIForeground(p))
                OnGamepadLeftTrigger(p, 0.0);
            else
                OnGamepadLeftTrigger(p, Delta);
            return false;
        }
        if (Key == IK_JoyR)
        {
            if (IsAnyUIForeground(p))
                OnGamepadRightTrigger(p, 0.0);
            else
                OnGamepadRightTrigger(p, Delta);
            return false;
        }
    }
    else if (Key == IK_Joy9)  // L-stick click: crouch while held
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

    return Super.KeyEvent(Key, Action, Delta);
}

// LT: scope is hold-to-view, laser sight is a press-edge toggle.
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
        return;
    if (w.bHasScope)
    {
        if (w.IsInState('Reload'))
            w.bWasZoomed = nowHeld;
        else if (nowHeld)
            w.ScopeOn();
        else
            w.ScopeOff();
    }
    else if (w.bHasLaser && nowHeld)
    {
        w.LaserToggle();
    }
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
// if a persona screen is already on top, remembers it and closes the menu stack.
exec function TogglePlayerMenuWindow()
{
    local DeusExPlayer p;
    local DeusExRootWindow root;
    local PersonaScreenBaseWindow topPersona;

    p = GetPlayer();
    if (p == None)
        return;
    root = DeusExRootWindow(p.rootWindow);
    if (root == None)
        return;

    topPersona = FindTopPersonaScreen(p);
    if (topPersona != None)
    {
        LastPersonaScreen = topPersona.Class;
        root.ClearWindowStack();
        return;
    }

    if (p.RestrictInput())
        return;

    if (LastPersonaScreen == None)
        LastPersonaScreen = Class'DeusEx.PersonaScreenInventory';
    p.InvokeUIScreen(LastPersonaScreen);
}
