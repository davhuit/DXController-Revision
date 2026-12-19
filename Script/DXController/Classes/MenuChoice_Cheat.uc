//=============================================================================
// MenuChoice_Cheat -- one Off/On row of the Cheats page. MenuScreenCheats says
// which cheat the row is for (Setup). The rows show the player's real state and
// call the game's own cheat commands, so nothing is saved here.
//=============================================================================
class MenuChoice_Cheat extends MenuUIChoiceEnum;

const CHEAT_MASTER    = 0;      // allows the others (bCheatsEnabled)
const CHEAT_GHOST     = 1;
const CHEAT_INVISIBLE = 2;
const CHEAT_GOD       = 3;

var int cheat;
var MenuScreenCheats page;

function Setup(MenuScreenCheats newPage, int newCheat, string label, string help)
{
    page = newPage;
    cheat = newCheat;
    HelpText = help;
    btnAction.SetButtonText(label);
}

function bool IsCheatOn(int which)
{
    if (which == CHEAT_MASTER)
        return Player.bCheatsEnabled;
    if (which == CHEAT_GHOST)
        return Player.IsInState('CheatFlying');
    if (which == CHEAT_INVISIBLE)
        return !Player.bDetectable;
    return (Player.ReducedDamageType == 'All');
}

function ToggleCheat(int which)
{
    if (which == CHEAT_MASTER)
        SetCheatsEnabled(!Player.bCheatsEnabled);
    else if (which == CHEAT_GHOST)
    {
        if (IsCheatOn(CHEAT_GHOST))
            Player.Walk();
        else
            Player.Ghost();
    }
    else if (which == CHEAT_INVISIBLE)
        Player.Invisible(!IsCheatOn(CHEAT_INVISIBLE));
    else
        Player.God();
}

function SetCheatsEnabled(bool bOn)
{
    local int i;

    // The commands do nothing once cheats are off: stop the active ones first.
    if (!bOn)
        for (i = CHEAT_GHOST; i <= CHEAT_GOD; i++)
            if (IsCheatOn(i))
                ToggleCheat(i);

    // "set" also covers the next maps, until the game is closed.
    Player.ConsoleCommand("set" @ string(Player.Class.Name) @ "bCheatsEnabled" @ string(bOn));
    Player.bCheatsEnabled = bOn;
}

function LoadSetting()
{
    if (IsCheatOn(cheat))
        SetValue(1);
    else
        SetValue(0);
    // Greyed out and skipped by the D-pad until cheats are enabled.
    if (cheat != CHEAT_MASTER)
    {
        btnAction.SetSensitivity(Player.bCheatsEnabled);
        SetSensitivity(Player.bCheatsEnabled);
    }
}

// Live-apply: nothing to batch save.
function SaveSetting()
{
}

function CycleNextValue()
{
    if ((cheat != CHEAT_MASTER) && !Player.bCheatsEnabled)
        return;
    ToggleCheat(cheat);
    PlaySound(Sound'Menu_Press', 0.25);
    page.LoadSettings();
}

// Two-state toggle: previous == next.
function CyclePreviousValue()
{
    CycleNextValue();
}

defaultproperties
{
    enumText(0)="Off"
    enumText(1)="On"
}
