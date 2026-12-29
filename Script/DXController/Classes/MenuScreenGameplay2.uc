//=============================================================================
// MenuScreenGameplay2 -- second page of MenuScreenGameplay: what goes to the inventory, the
// objective markers and the reload button.
//
// Background: MenuGameplay2Background_1 and _2 (assets/gen-menu-bg.py), five rows.
//=============================================================================
class MenuScreenGameplay2 extends MenuScreenGameplay;

defaultproperties
{
    Title="Gameplay Assists (2/2)"
    ClientHeight=236
    choiceStartY=14
    helpPosY=196
    actionButtons(3)=(Action=AB_Other,Text="|&Back Page",Key="BACKPAGE")
    choices(0)=Class'DXController.MenuChoice_WalkPickUp'
    choices(1)=Class'DXController.MenuChoice_LootCrates'
    choices(2)=Class'DXController.MenuChoice_StrictRefusal'
    choices(3)=Class'DXController.MenuChoice_ObjectiveMarkers'
    choices(4)=Class'DXController.MenuChoice_NoFullReload'
    choices(5)=None
    choices(6)=None
    choices(7)=None
    choices(8)=None
    choices(9)=None
    clientTextures(0)=Texture'DXController.MenuGameplay2Background_1'
    clientTextures(1)=Texture'DXController.MenuGameplay2Background_2'
    clientTextures(2)=None
    clientTextures(3)=None
    textureRows=1
    textureCols=2
}
