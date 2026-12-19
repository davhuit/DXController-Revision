//=============================================================================
// MenuScreenCheats -- the Gameplay Assists -> Cheats page (Revision port): the
// game's own cheats, without the console.
//
// Same size and number of rows as MenuScreenGameplay, so it uses the same
// background.
//=============================================================================
class MenuScreenCheats extends MenuUIScreenWindow;

var localized string cheatText[4];
var localized string cheatHelp[4];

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

defaultproperties
{
    Title="Cheats"
    ClientWidth=400
    ClientHeight=236
    helpPosY=196
    actionButtons(0)=(Align=HALIGN_Right,Action=AB_OK)
    choices(0)=Class'DXController.MenuChoice_Cheat'
    choices(1)=Class'DXController.MenuChoice_Cheat'
    choices(2)=Class'DXController.MenuChoice_Cheat'
    choices(3)=Class'DXController.MenuChoice_Cheat'
    cheatText(0)="Enable cheats"
    cheatText(1)="Ghost"
    cheatText(2)="Invisible"
    cheatText(3)="God mode"
    cheatHelp(0)="Allows the cheats below until you quit the game. Using one turns off achievements for the current playthrough."
    cheatHelp(1)="Fly and go through walls. Turn it off in an open area, or you may get stuck."
    cheatHelp(2)="Nobody can see or hear you."
    cheatHelp(3)="You take no damage."
    clientTextures(0)=Texture'DXController.MenuGameplayBackground_1'
    clientTextures(1)=Texture'DXController.MenuGameplayBackground_2'
    textureRows=1
    textureCols=2
}
