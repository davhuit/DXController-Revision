//=============================================================================
// MenuScreenGameplay -- the Settings -> Controller -> Gameplay page (Revision
// port): optional gameplay helpers, all off by default (GameplaySettings). Second page:
// MenuScreenGameplay2.
//
// Same layout as MenuScreenAutoSave. Background: MenuGameplayBackground_1..4
// (assets/gen-menu-bg.py); ClientWidth/Height/helpPosY/choiceStartY and
// the number of choices here MUST match that generator page spec.
//=============================================================================
class MenuScreenGameplay extends MenuUIScreenWindow;

function ResetToDefaults()
{
    Class'GameplaySettings'.Default.MeleeBackAssist = False;
    Class'GameplaySettings'.Default.StartWithBaton = False;
    Class'GameplaySettings'.Default.ScopeZoomLevels = False;
    Class'GameplaySettings'.Default.AimSnap = False;
    Class'GameplaySettings'.Default.ThirdPersonCover = False;
    Class'GameplaySettings'.Default.QuickItems = False;
    Class'GameplaySettings'.Default.SwapWheels = False;
    Class'GameplaySettings'.Default.KeepInHand = False;
    Class'GameplaySettings'.Default.AutoKeys = False;
    Class'GameplaySettings'.Default.RadarMode = 0;
    Class'GameplaySettings'.static.StaticSaveConfig();
    ReloadRows();
}

function ReloadRows()
{
    local Window c;

    for (c = winClient.GetBottomChild(False); c != None; c = c.GetHigherSibling(False))
        if (MenuUIChoice(c) != None)
            MenuUIChoice(c).LoadSetting();
}

// The Cheats button opens its own page. The other one replaces this one, as in Revision's
// own settings: B then goes back to the Controller page from both.
function ProcessAction(string actionKey)
{
    local DeusExRootWindow r;

    r = root;       // this window is gone after PopWindow
    if (actionKey == "CHEATS")
        root.InvokeMenuScreen(Class'MenuScreenCheats');
    else if (actionKey == "NEXTPAGE")
    {
        r.PopWindow();
        r.InvokeMenuScreen(Class'MenuScreenGameplay2');
    }
    else if (actionKey == "BACKPAGE")
    {
        r.PopWindow();
        r.InvokeMenuScreen(Class'MenuScreenGameplay');
    }
    else
        Super.ProcessAction(actionKey);
}

defaultproperties
{
    Title="Gameplay Assists (1/2)"
    ClientWidth=400
    ClientHeight=408
    choiceStartY=14
    helpPosY=368
    actionButtons(0)=(Action=AB_Reset)
    actionButtons(1)=(Align=HALIGN_Right,Action=AB_OK)
    actionButtons(2)=(Action=AB_Other,Text="|&Cheats",Key="CHEATS")
    actionButtons(3)=(Action=AB_Other,Text="|&Next Page",Key="NEXTPAGE")
    choices(0)=Class'DXController.MenuChoice_MeleeBackAssist'
    choices(1)=Class'DXController.MenuChoice_StartWithBaton'
    choices(2)=Class'DXController.MenuChoice_ScopeZoomLevels'
    choices(3)=Class'DXController.MenuChoice_AimSnap'
    choices(4)=Class'DXController.MenuChoice_ThirdPersonCover'
    choices(5)=Class'DXController.MenuChoice_QuickItems'
    choices(6)=Class'DXController.MenuChoice_SwapWheels'
    choices(7)=Class'DXController.MenuChoice_KeepInHand'
    choices(8)=Class'DXController.MenuChoice_AutoKeys'
    choices(9)=Class'DXController.MenuChoice_Radar'
    clientTextures(0)=Texture'DXController.MenuGameplayBackground_1'
    clientTextures(1)=Texture'DXController.MenuGameplayBackground_2'
    clientTextures(2)=Texture'DXController.MenuGameplayBackground_3'
    clientTextures(3)=Texture'DXController.MenuGameplayBackground_4'
    textureRows=2
    textureCols=2
}
