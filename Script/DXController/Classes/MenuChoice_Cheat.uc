//=============================================================================
// MenuChoice_Cheat -- one row of the Cheats page. MenuScreenCheats says which
// cheat the row is for (Setup). The first rows are Off/On and show the player's
// real state, the others act once (Use, then Done). They call the game's own
// cheat commands, so nothing is saved here.
//=============================================================================
class MenuChoice_Cheat extends MenuUIChoiceEnum;

const CHEAT_MASTER    = 0;      // allows the others (bCheatsEnabled)
const CHEAT_GHOST     = 1;
const CHEAT_INVISIBLE = 2;
const CHEAT_GOD       = 3;
const CHEAT_UNLIMITED = 4;      // last Off/On row
const CHEAT_AMMO      = 5;
const CHEAT_ITEMS     = 6;
const CHEAT_HEAL      = 7;
const CHEAT_SKILLS    = 8;
const CHEAT_AUGS      = 9;
const CHEAT_CREDITS   = 10;
const CHEAT_ENEMY     = 11;

const VALUE_USE  = 2;
const VALUE_DONE = 3;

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
    if (which == CHEAT_UNLIMITED)
        return (DXCPlayer(Player) != None) && DXCPlayer(Player).bUnlimitedAmmo;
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
    else if (which == CHEAT_UNLIMITED)
    {
        if (DXCPlayer(Player) != None)
            DXCPlayer(Player).SetUnlimitedAmmo(!IsCheatOn(CHEAT_UNLIMITED));
    }
    else
        Player.God();
}

// False if nothing happened.
function bool UseCheat()
{
    if (cheat == CHEAT_AMMO)
        Player.AllAmmo();
    else if (cheat == CHEAT_ITEMS)
        Player.AllItems();
    else if (cheat == CHEAT_HEAL)
    {
        Player.AllHealth();
        Player.AllEnergy();
    }
    else if (cheat == CHEAT_SKILLS)
        Player.AllSkills();
    else if (cheat == CHEAT_AUGS)
        Player.AllAugs();
    else if (cheat == CHEAT_CREDITS)
        Player.AllCredits();
    else if (cheat == CHEAT_ENEMY)
        return SpawnEnemy();
    return True;
}

// Summon gives an unarmed and neutral terrorist: this one is armed and hostile.
// He stands a few steps ahead with his back to the player.
function bool SpawnEnemy()
{
    local ScriptedPawn enemy;
    local rotator facing;

    facing.Yaw = Player.ViewRotation.Yaw;
    enemy = Player.Spawn(Class'Terrorist',,, Player.Location + vector(facing) * 200 + vect(0,0,15), facing);
    if (enemy == None)
        return False;       // no room
    DXCPlayer(Player).PreCheat();       // same mark as the other cheats

    // Given to him when he starts up, on the next tick.
    enemy.AddInitialInventory(Class'WeaponPistol');
    enemy.AddInitialInventory(Class'Ammo10mm', 6);
    enemy.SetAlliance('NSF');
    enemy.ChangeAlly(Player.Alliance, -1, True);
    enemy.SetOrders('Standing');
    return True;
}

function SetCheatsEnabled(bool bOn)
{
    local int i;

    // The commands do nothing once cheats are off: stop the active ones first.
    if (!bOn)
        for (i = CHEAT_GHOST; i <= CHEAT_UNLIMITED; i++)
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
    if (cheat > CHEAT_UNLIMITED)
        SetValue(VALUE_USE);
    else if (IsCheatOn(cheat))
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
    PlaySound(Sound'Menu_Press', 0.25);
    if (cheat > CHEAT_UNLIMITED)
    {
        if (UseCheat())
            SetValue(VALUE_DONE);
    }
    else
    {
        ToggleCheat(cheat);
        page.LoadSettings();
    }
}

// Two-state toggle: previous == next. Left does not use a one-shot cheat.
function CyclePreviousValue()
{
    if (cheat <= CHEAT_UNLIMITED)
        CycleNextValue();
}

defaultproperties
{
    enumText(0)="Off"
    enumText(1)="On"
    enumText(2)="Use"
    enumText(3)="Done"
}
