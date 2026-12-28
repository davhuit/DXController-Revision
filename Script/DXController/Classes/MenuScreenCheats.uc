//=============================================================================
// MenuScreenCheats -- the Gameplay Assists -> Cheats page (Revision port): the
// game's own cheats, without the console.
//
// Background: MenuCheatsBackground_1..4 (assets/gen-menu-bg.py); ClientWidth/
// Height/helpPosY/choiceStartY and the number of choices here MUST match that
// generator page spec.
//=============================================================================
class MenuScreenCheats extends MenuUIScreenWindow;

var localized string cheatText[12];
var localized string cheatHelp[12];
var localized string titleHelp;     // of the first row, on the title screen

// Runs before LoadSettings. The rows are created in order.
function CreateChoices()
{
    local Window c;
    local int i;

    // The game turns them off on each map, and DXCPlayer only turns them back on once you
    // move: without this, the title screen showed Off for a setting that was On.
    if (Class'GameplaySettings'.Default.CheatsEnabled && (player.Level.NetMode == NM_Standalone))
        player.bCheatsEnabled = True;

    Super.CreateChoices();
    for (c = winClient.GetBottomChild(False); c != None; c = c.GetHigherSibling(False))
    {
        if ((MenuChoice_Cheat(c) != None) && (i < ArrayCount(cheatText)))
        {
            if ((i == 0) && !IsInGame())
                MenuChoice_Cheat(c).Setup(Self, i, cheatText[i], titleHelp);
            else
                MenuChoice_Cheat(c).Setup(Self, i, cheatText[i], cheatHelp[i]);
            i++;
        }
    }
}

// Not on the title screen.
function bool IsInGame()
{
    local DeusExLevelInfo info;

    info = player.GetLevelInfo();
    return (info != None) && (info.MissionNumber >= 0);
}

// See MenuChoice_Cheat.CanUse.
function bool CanOpenPages()
{
    return player.bCheatsEnabled && IsInGame();
}

// Also called when Enable cheats changes.
function LoadSettings()
{
    Super.LoadSettings();
    EnableActionButton(AB_Other, CanOpenPages(), "WEAPONS");
    EnableActionButton(AB_Other, CanOpenPages(), "ITEMS");
    EnableActionButton(AB_Other, CanOpenPages(), "AUGS");
}

function ProcessAction(string actionKey)
{
    if (((actionKey == "WEAPONS") || (actionKey == "ITEMS") || (actionKey == "AUGS")) && !CanOpenPages())
        return;
    if (actionKey == "WEAPONS")
        root.InvokeMenuScreen(Class'MenuScreenCheatWeapons');
    else if (actionKey == "ITEMS")
        root.InvokeMenuScreen(Class'MenuScreenCheatItems');
    else if (actionKey == "AUGS")
        root.InvokeMenuScreen(Class'MenuScreenCheatAugs');
    else
        Super.ProcessAction(actionKey);
}

// From its row.
function OpenLevels()
{
    root.InvokeMenuScreen(Class'MenuScreenCheatLevels');
}

defaultproperties
{
    Title="Cheats"
    ClientWidth=400
    ClientHeight=480
    choiceStartY=9
    choiceVerticalGap=35
    helpPosY=428
    actionButtons(0)=(Action=AB_Other,Text="|&Weapons",Key="WEAPONS")
    actionButtons(1)=(Align=HALIGN_Right,Action=AB_OK)
    actionButtons(2)=(Action=AB_Other,Text="|&Items",Key="ITEMS")
    actionButtons(3)=(Action=AB_Other,Text="|&Augs",Key="AUGS")
    choices(0)=Class'DXController.MenuChoice_Cheat'
    choices(1)=Class'DXController.MenuChoice_Cheat'
    choices(2)=Class'DXController.MenuChoice_Cheat'
    choices(3)=Class'DXController.MenuChoice_Cheat'
    choices(4)=Class'DXController.MenuChoice_Cheat'
    choices(5)=Class'DXController.MenuChoice_Cheat'
    choices(6)=Class'DXController.MenuChoice_Cheat'
    choices(7)=Class'DXController.MenuChoice_Cheat'
    choices(8)=Class'DXController.MenuChoice_Cheat'
    choices(9)=Class'DXController.MenuChoice_Cheat'
    choices(10)=Class'DXController.MenuChoice_Cheat'
    choices(11)=Class'DXController.MenuChoice_Cheat'
    titleHelp="Cheats can only be turned on once a game is started. Your last choice comes back there."
    cheatText(0)="Enable cheats"
    cheatText(1)="God mode"
    cheatText(2)="Ghost"
    cheatText(3)="Invisible"
    cheatText(4)="Amphibious"
    cheatText(5)="Third-person view"
    cheatText(6)="Unlimited ammo"
    cheatText(7)="All skills"
    cheatText(8)="Skill points"
    cheatText(9)="Credits"
    cheatText(10)="Go to a level"
    cheatText(11)="Survival wave"
    cheatHelp(0)="Allows the cheats below. While it is On, your saves say CHEATS ENABLED. Using a cheat blocks the achievements."
    cheatHelp(1)="You take no damage."
    cheatHelp(2)="Fly and go through walls. Turn it off in an open area, or you may get stuck."
    cheatHelp(3)="Nobody can see or hear you."
    cheatHelp(4)="You never run out of air under water."
    cheatHelp(5)="The camera stays behind you. It turns off by itself after each loading, and when you die."
    cheatHelp(6)="The weapon in your hands never runs out of ammo. You still have to reload."
    cheatHelp(7)="Every skill at its highest level."
    cheatHelp(8)="115900 skill points, to spend as you like."
    cheatHelp(9)="Sets your money to 100000 credits."
    cheatHelp(10)="Opens the list of the levels."
    cheatHelp(11)="Survival mode, once the waves have started. Right goes to the next wave, left to the previous one."
    clientTextures(0)=Texture'DXController.MenuCheatsBackground_1'
    clientTextures(1)=Texture'DXController.MenuCheatsBackground_2'
    clientTextures(2)=Texture'DXController.MenuCheatsBackground_3'
    clientTextures(3)=Texture'DXController.MenuCheatsBackground_4'
    textureRows=2
    textureCols=2
}
