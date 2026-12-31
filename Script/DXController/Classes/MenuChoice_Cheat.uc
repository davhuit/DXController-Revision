//=============================================================================
// MenuChoice_Cheat -- one row of the Cheats page. MenuScreenCheats says which
// cheat the row is for (Setup). The first rows are Off/On and show the player's
// real state, the others act once (Use, then Done). They call the game's own
// cheat commands, so nothing is saved here.
//=============================================================================
class MenuChoice_Cheat extends MenuUIChoiceEnum;

const CHEAT_MASTER     = 0;     // allows the others (bCheatsEnabled)
const CHEAT_GOD        = 1;
const CHEAT_GHOST      = 2;
const CHEAT_INVISIBLE  = 3;
const CHEAT_AMPHIBIOUS = 4;
const CHEAT_BEHIND     = 5;
const CHEAT_UNLIMITED  = 6;     // last Off/On row
const CHEAT_SKILLS     = 7;
const CHEAT_POINTS     = 8;
const CHEAT_CREDITS    = 9;
const CHEAT_LEVELS     = 10;
const CHEAT_WAVE       = 11;

const VALUE_USE  = 2;
const VALUE_DONE = 3;
const VALUE_OPEN = 4;
const VALUE_NONE = 5;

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
        return !Player.bDetectable && !IsHiddenByGame();
    if (which == CHEAT_BEHIND)
        return Player.bBehindView;
    if (which == CHEAT_AMPHIBIOUS)
        return (DXCPlayer(Player) != None) && DXCPlayer(Player).bAmphibious;
    if (which == CHEAT_UNLIMITED)
        return (DXCPlayer(Player) != None) && DXCPlayer(Player).bUnlimitedAmmo;
    return (Player.ReducedDamageType == 'All');
}

// On the title screen and in the cutscenes, the game itself hides the player from everyone:
// it is not the cheat, and the row showed On for it.
function bool IsHiddenByGame()
{
    return !IsInGame() || Player.IsInState('Interpolating') || Player.IsInState('Paralyzed');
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
    else if (which == CHEAT_BEHIND)
        Player.BehindView(!Player.bBehindView);
    else if (which == CHEAT_AMPHIBIOUS)
    {
        if (DXCPlayer(Player) != None)
            DXCPlayer(Player).SetAmphibious(!IsCheatOn(CHEAT_AMPHIBIOUS));
    }
    else if (which == CHEAT_UNLIMITED)
    {
        if (DXCPlayer(Player) != None)
            DXCPlayer(Player).SetUnlimitedAmmo(!IsCheatOn(CHEAT_UNLIMITED));
    }
    else
        Player.God();
}

function UseCheat()
{
    if (cheat == CHEAT_SKILLS)
        Player.AllSkills();
    else if (cheat == CHEAT_POINTS)
        Player.AllSkillPoints();
    else if (cheat == CHEAT_CREDITS)
        Player.AllCredits();
}

// Survival mode: the game keeps the wave in a flag, and sets it when the player presses
// the button that starts the waves.
function bool IsSurvival()
{
    return (InStr(Caps(string(Player.Level)), "SURVIVAL") >= 0) && Player.flagBase.GetBool('SurvivalStarted');
}

function StepWave(int dir)
{
    DXCPlayer(Player).SetWave(Max(1, Player.flagBase.GetInt('RealWaveNum') + dir));
}

// Not from the title screen.
function bool IsInGame()
{
    local DeusExLevelInfo info;

    info = Player.GetLevelInfo();
    return (info != None) && (info.MissionNumber >= 0);
}

function bool CanUse()
{
    // On the title screen they would only change its own player: the game makes a new one.
    if (!IsInGame())
        return False;
    if (cheat == CHEAT_MASTER)
        return True;
    if (!Player.bCheatsEnabled)
        return False;
    if (cheat == CHEAT_INVISIBLE)
        return !IsHiddenByGame();
    if (cheat == CHEAT_WAVE)
        return IsSurvival();
    return True;
}

function SetCheatsEnabled(bool bOn)
{
    local int i;

    // The commands do nothing once cheats are off: stop the active ones first.
    if (!bOn)
        for (i = CHEAT_GOD; i <= CHEAT_UNLIMITED; i++)
            if (IsCheatOn(i))
                ToggleCheat(i);

    // "set" also covers the next maps, until the game is closed.
    Player.ConsoleCommand("set" @ string(Player.Class.Name) @ "bCheatsEnabled" @ string(bOn));
    Player.bCheatsEnabled = bOn;
    Class'GameplaySettings'.Default.CheatsEnabled = bOn;
    Class'GameplaySettings'.static.StaticSaveConfig();
}

function LoadSetting()
{
    if (cheat == CHEAT_LEVELS)
        SetValue(VALUE_OPEN);
    else if (cheat == CHEAT_WAVE)
    {
        SetValue(VALUE_NONE);
        if (IsSurvival())
            btnInfo.SetButtonText(string(Player.flagBase.GetInt('RealWaveNum')));
    }
    else if (cheat > CHEAT_UNLIMITED)
        SetValue(VALUE_USE);
    else if (IsInGame() && IsCheatOn(cheat))
        SetValue(1);
    else
        SetValue(0);
    // Greyed out and skipped by the D-pad until cheats are enabled. Never the first row: on the
    // title screen it stays Off, and its help says why (MenuScreenCheats.titleHelp).
    if (cheat != CHEAT_MASTER)
    {
        btnAction.SetSensitivity(CanUse());
        SetSensitivity(CanUse());
    }
}

// Live-apply: nothing to batch save.
function SaveSetting()
{
}

function CycleNextValue()
{
    if (!CanUse())
        return;
    PlaySound(Sound'Menu_Press', 0.25);
    if (cheat == CHEAT_LEVELS)
        page.OpenLevels();
    else if (cheat == CHEAT_WAVE)
    {
        StepWave(1);
        LoadSetting();
    }
    else if (cheat > CHEAT_UNLIMITED)
    {
        UseCheat();
        SetValue(VALUE_DONE);
    }
    else
    {
        ToggleCheat(cheat);
        if ((DXCPlayer(Player) != None) && (cheat != CHEAT_MASTER) && !IsHiddenByGame())
            DXCPlayer(Player).NoteCheats();
        page.LoadSettings();
    }
}

// Two-state toggle: previous == next. Left does not use a one-shot cheat.
function CyclePreviousValue()
{
    if (cheat <= CHEAT_UNLIMITED)
        CycleNextValue();
    else if ((cheat == CHEAT_WAVE) && CanUse())
    {
        PlaySound(Sound'Menu_Press', 0.25);
        StepWave(-1);
        LoadSetting();
    }
}

defaultproperties
{
    enumText(0)="Off"
    enumText(1)="On"
    enumText(2)="Use"
    enumText(3)="Done"
    enumText(4)="Open"
    enumText(5)=" "
}
