//=============================================================================
// MenuScreenGameplay -- the Settings -> Controller -> Gameplay page (Revision
// port): optional gameplay helpers, all off by default (GameplaySettings).
//
// Same layout as MenuScreenAutoSave. Background: MenuGameplayBackground_1..4
// (assets/gen-menu-bg.py); ClientWidth/Height/helpPosY/choiceStartY and
// the number of choices here MUST match that generator page spec.
//=============================================================================
class MenuScreenGameplay extends MenuUIScreenWindow;

function ResetToDefaults()
{
    local Window c;

    Class'GameplaySettings'.Default.MeleeBackAssist = False;
    Class'GameplaySettings'.Default.StartWithBaton = False;
    Class'GameplaySettings'.Default.ScopeZoomLevels = False;
    Class'GameplaySettings'.Default.AimSnap = False;
    Class'GameplaySettings'.Default.ThirdPersonCover = False;
    Class'GameplaySettings'.Default.QuickItems = False;
    Class'GameplaySettings'.Default.SwapWheels = False;
    Class'GameplaySettings'.Default.KeepInHand = False;
    Class'GameplaySettings'.Default.WalkPickUp = False;
    Class'GameplaySettings'.Default.LootCrates = False;
    Class'GameplaySettings'.Default.AutoKeys = False;
    Class'GameplaySettings'.Default.RadarMode = 0;
    Class'GameplaySettings'.static.StaticSaveConfig();
    for (c = winClient.GetBottomChild(False); c != None; c = c.GetHigherSibling(False))
        if (MenuUIChoice(c) != None)
            MenuUIChoice(c).LoadSetting();
}

// The Cheats button opens its own page.
function ProcessAction(string actionKey)
{
    if (actionKey == "CHEATS")
        root.InvokeMenuScreen(Class'MenuScreenCheats');
    else
        Super.ProcessAction(actionKey);
}

defaultproperties
{
    Title="Gameplay Assists"
    ClientWidth=400
    ClientHeight=480
    choiceStartY=14
    helpPosY=440
    actionButtons(0)=(Action=AB_Reset)
    actionButtons(1)=(Align=HALIGN_Right,Action=AB_OK)
    actionButtons(2)=(Action=AB_Other,Text="|&Cheats",Key="CHEATS")
    choices(0)=Class'DXController.MenuChoice_MeleeBackAssist'
    choices(1)=Class'DXController.MenuChoice_StartWithBaton'
    choices(2)=Class'DXController.MenuChoice_ScopeZoomLevels'
    choices(3)=Class'DXController.MenuChoice_AimSnap'
    choices(4)=Class'DXController.MenuChoice_ThirdPersonCover'
    choices(5)=Class'DXController.MenuChoice_QuickItems'
    choices(6)=Class'DXController.MenuChoice_SwapWheels'
    choices(7)=Class'DXController.MenuChoice_KeepInHand'
    choices(8)=Class'DXController.MenuChoice_WalkPickUp'
    choices(9)=Class'DXController.MenuChoice_LootCrates'
    choices(10)=Class'DXController.MenuChoice_AutoKeys'
    choices(11)=Class'DXController.MenuChoice_Radar'
    clientTextures(0)=Texture'DXController.MenuGameplayBackground_1'
    clientTextures(1)=Texture'DXController.MenuGameplayBackground_2'
    clientTextures(2)=Texture'DXController.MenuGameplayBackground_3'
    clientTextures(3)=Texture'DXController.MenuGameplayBackground_4'
    textureRows=2
    textureCols=2
}
