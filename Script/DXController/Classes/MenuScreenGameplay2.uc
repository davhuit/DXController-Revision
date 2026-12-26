//=============================================================================
// MenuScreenGameplay2 -- second page of MenuScreenGameplay: what goes to the inventory.
//
// Three rows, laid out like MenuScreenAutoSave, whose background it uses. A fourth option
// needs its own tiles (assets/gen-menu-bg.py).
//=============================================================================
class MenuScreenGameplay2 extends MenuScreenGameplay;

function ResetToDefaults()
{
    Class'GameplaySettings'.Default.WalkPickUp = False;
    Class'GameplaySettings'.Default.LootCrates = False;
    Class'GameplaySettings'.Default.StrictRefusal = False;
    Class'GameplaySettings'.static.StaticSaveConfig();
    ReloadRows();
}

defaultproperties
{
    Title="Gameplay Assists (2/2)"
    ClientHeight=200
    choiceStartY=27
    helpPosY=160
    actionButtons(3)=(Action=AB_Other,Text="|&Back Page",Key="BACKPAGE")
    choices(0)=Class'DXController.MenuChoice_WalkPickUp'
    choices(1)=Class'DXController.MenuChoice_LootCrates'
    choices(2)=Class'DXController.MenuChoice_StrictRefusal'
    choices(3)=None
    choices(4)=None
    choices(5)=None
    choices(6)=None
    choices(7)=None
    choices(8)=None
    choices(9)=None
    clientTextures(0)=Texture'DXController.MenuAutoSaveBackground_1'
    clientTextures(1)=Texture'DXController.MenuAutoSaveBackground_2'
    clientTextures(2)=None
    clientTextures(3)=None
    textureRows=1
    textureCols=2
}
