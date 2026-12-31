//=============================================================================
// MedBotHealthNavController — gamepad nav for HUDMedBotHealthScreen.
//
// HUDMedBotHealthScreen extends PersonaScreenHealth and sets
// bShowHealButtons=False, so the six body-region buttons are display-
// only on this screen. Only btnHealAll is interactable, so we focus it;
// D-pad right opens the Augmentations tab (Revision port).
// AllowsMenuToggle stays true (inherited): the
// screen inherits PersonaScreenBaseWindow's Escape→CancelScreen path,
// so B routes through the root's standard Escape-synthesis to close.
//
// SetFocus drives the vanilla focus-text-color cue on btnHealAll
// (PersonaBorderButtonWindow.SetButtonMetrics uses IsFocusWindow to
// pick colText[1] over colText[0]). The MenuFocusOverlay frame is
// suppressed by the base GetFocusedRect because PersonaBorderButtonWindow
// is in MenuNavController.HasStockFocusCue — one indicator, not two.
//=============================================================================
class MedBotHealthNavController extends MenuNavController;

// See RechargeNavController.ShortRechargingText.
var localized string ShortRechargingText;

function InitFocus()
{
    local HUDMedBotHealthScreen s;

    if ((ShortRechargingText != "") && (HUDMedBotHealthScreen(screen) != None))
        HUDMedBotHealthScreen(screen).MedBotRechargingLabel = ShortRechargingText;

    s = HUDMedBotHealthScreen(screen);
    if (s == None)
        return;
    if (s.btnHealAll == None)
        return;
    SetFocus(s.btnHealAll);
}

function bool HandleDPad(int dx, int dy)
{
    local HUDMedBotHealthScreen s;

    // Revision port: left / right follows the bar at the top of the window,
    // Health - Augmentations - Exit. Without an Augmentations tab (HumanRev
    // gameplay style), right goes straight to Exit and left comes back.
    if (dx > 0)
    {
        if (!SwitchMedBotTab() && MedBotExitButton() != None)
            SetFocus(MedBotExitButton());
    }
    else if (dx < 0 && focused != None && focused == MedBotExitButton())
    {
        s = HUDMedBotHealthScreen(screen);
        if (s != None && s.btnHealAll != None)
            SetFocus(s.btnHealAll);
    }
    return true;
}

function bool HandleActivate(byte button)
{
    // A = IK_Joy1 = 200. Other buttons (X/Y/R-stick): consume, no-op.
    if (button != 200)
        return true;

    if (focused != None && ButtonWindow(focused) != None && focused.bIsSensitive)
        ButtonWindow(focused).PressButton();
    return true;
}

function BuildHints()
{
    if (focused != None && focused == MedBotExitButton())
        AddHint("a", "Select");
    else
        AddHint("a", "Heal");
    AddMedBotTabHints();
    AddHint("b", "Close");
}

defaultproperties
{
    bAllowRepeat=False
}
