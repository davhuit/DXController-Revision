//=============================================================================
// MenuScreenGameplay2 -- second page of MenuScreenGameplay: what goes to the inventory, the
// objective markers, the reload button, the tidying, the bigger inventory,
// the stacks, the cloak and the cells.
//
// Background: MenuGameplay2Background_1 to _4 (assets/gen-menu-bg.py), ten rows.
//=============================================================================
class MenuScreenGameplay2 extends MenuScreenGameplay;

defaultproperties
{
    Title="Gameplay Assists (2/2)"
    ClientHeight=396
    choiceStartY=9
    choiceVerticalGap=35
    helpPosY=356
    actionButtons(3)=(Action=AB_Other,Text="|&Back Page",Key="BACKPAGE")
    choices(0)=Class'DXController.MenuChoice_WalkPickUp'
    choices(1)=Class'DXController.MenuChoice_LootCrates'
    choices(2)=Class'DXController.MenuChoice_StrictRefusal'
    choices(3)=Class'DXController.MenuChoice_ObjectiveMarkers'
    choices(4)=Class'DXController.MenuChoice_NoFullReload'
    choices(5)=Class'DXController.MenuChoice_AutoTidy'
    choices(6)=Class'DXController.MenuChoice_BigBag'
    choices(7)=Class'DXController.MenuChoice_BigStacks'
    choices(8)=Class'DXController.MenuChoice_CloakEscape'
    choices(9)=Class'DXController.MenuChoice_AutoCell'
    clientTextures(0)=Texture'DXController.MenuGameplay2Background_1'
    clientTextures(1)=Texture'DXController.MenuGameplay2Background_2'
    clientTextures(2)=Texture'DXController.MenuGameplay2Background_3'
    clientTextures(3)=Texture'DXController.MenuGameplay2Background_4'
    textureRows=2
    textureCols=2
}
