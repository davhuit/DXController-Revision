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

// Runs before LoadSettings. The rows are created in order.
function CreateChoices()
{
    local Window c;
    local int i;

    Super.CreateChoices();
    for (c = winClient.GetBottomChild(False); c != None; c = c.GetHigherSibling(False))
    {
        if ((MenuChoice_Cheat(c) != None) && (i < ArrayCount(cheatText)))
        {
            MenuChoice_Cheat(c).Setup(Self, i, cheatText[i], cheatHelp[i]);
            i++;
        }
    }
}

// Also called when Enable cheats changes: no Weapons page while cheats are off.
function LoadSettings()
{
    Super.LoadSettings();
    EnableActionButton(AB_Other, player.bCheatsEnabled, "WEAPONS");
}

function ProcessAction(string actionKey)
{
    if (actionKey == "WEAPONS")
        root.InvokeMenuScreen(Class'MenuScreenCheatWeapons');
    else
        Super.ProcessAction(actionKey);
}

defaultproperties
{
    Title="Cheats"
    ClientWidth=400
    ClientHeight=480
    choiceStartY=14
    helpPosY=440
    actionButtons(0)=(Action=AB_Other,Text="|&Weapons",Key="WEAPONS")
    actionButtons(1)=(Align=HALIGN_Right,Action=AB_OK)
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
    cheatText(0)="Enable cheats"
    cheatText(1)="Ghost"
    cheatText(2)="Invisible"
    cheatText(3)="God mode"
    cheatText(4)="Unlimited ammo"
    cheatText(5)="Full ammo"
    cheatText(6)="All items"
    cheatText(7)="Heal and recharge"
    cheatText(8)="All skills"
    cheatText(9)="All augmentations"
    cheatText(10)="Credits"
    cheatText(11)="Spawn an enemy"
    cheatHelp(0)="Allows the cheats below, until you turn it off. Using one turns off achievements for the current playthrough."
    cheatHelp(1)="Fly and go through walls. Turn it off in an open area, or you may get stuck."
    cheatHelp(2)="Nobody can see or hear you."
    cheatHelp(3)="You take no damage."
    cheatHelp(4)="The weapon in your hands never runs out of ammo. You still have to reload."
    cheatHelp(5)="Fills every ammo type used by the weapons you carry."
    cheatHelp(6)="Drops one of each item in front of you: medkit, lockpick, multitool, weapon mods..."
    cheatHelp(7)="Full health and full bioelectric energy."
    cheatHelp(8)="Every skill at its maximum level."
    cheatHelp(9)="Every augmentation at its maximum level."
    cheatHelp(10)="Sets your money to 100000 credits."
    cheatHelp(11)="An armed NSF terrorist, a few steps ahead with his back to you."
    clientTextures(0)=Texture'DXController.MenuCheatsBackground_1'
    clientTextures(1)=Texture'DXController.MenuCheatsBackground_2'
    clientTextures(2)=Texture'DXController.MenuCheatsBackground_3'
    clientTextures(3)=Texture'DXController.MenuCheatsBackground_4'
    textureRows=2
    textureCols=2
}
