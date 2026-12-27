//=============================================================================
// MenuScreenCheatList -- the pages under Cheats (Revision port): Weapons, Items,
// Augmentations, Levels. 12 rows at a time, the pages are changed in place (LB/RB or
// the buttons). The subclasses say how many rows there are and fill them.
//
// Same size, rows and background as MenuScreenCheats.
//=============================================================================
class MenuScreenCheatList extends MenuUIScreenWindow
    abstract;

const ROWS = 12;

// For the lists that never change. A row is an action (see
// MenuChoice_CheatWeapon.SetupAction) or an item.
var string           actionList[48];
var Class<Inventory> itemList[48];
var localized string itemLabel[48];     // when the item's own name is too long

var localized string pageTitle;
var int listPage;

function int CountRows()
{
    local int i;

    while ((i < ArrayCount(itemList)) && ((actionList[i] != "") || (itemList[i] != None)))
        i++;
    return i;
}

function SetupRow(MenuChoice_CheatWeapon row, int i)
{
    if (actionList[i] != "")
        row.SetupAction(actionList[i]);
    else
        row.SetupItem(itemList[i], itemLabel[i]);
}

function int CountPages()
{
    return Max(1, (CountRows() + ROWS - 1) / ROWS);
}

// Runs before LoadSettings.
function CreateChoices()
{
    Super.CreateChoices();
    SetupRows();
}

function SetupRows()
{
    local Window c;
    local int i, count;

    count = CountRows();
    i = listPage * ROWS;
    for (c = winClient.GetBottomChild(False); c != None; c = c.GetHigherSibling(False))
    {
        if (MenuChoice_CheatWeapon(c) != None)
        {
            MenuChoice_CheatWeapon(c).page = Self;
            if (i < count)
                SetupRow(MenuChoice_CheatWeapon(c), i);
            else
                MenuChoice_CheatWeapon(c).SetupEmpty();
            i++;
        }
    }
    SetTitle(pageTitle $ " (" $ string(listPage + 1) $ "/" $ string(CountPages()) $ ")");
}

function ProcessAction(string actionKey)
{
    if ((actionKey == "NEXTPAGE") || (actionKey == "BACKPAGE"))
    {
        if (actionKey == "NEXTPAGE")
            listPage = (listPage + 1) % CountPages();
        else
            listPage = (listPage + CountPages() - 1) % CountPages();
        SetupRows();
        LoadSettings();
        // The focus stays on the same row, but it is about something else now.
        if ((currentChoice != None) && (winHelp != None))
            winHelp.SetText(currentChoice.helpText);
    }
    else
        Super.ProcessAction(actionKey);
}

defaultproperties
{
    ClientWidth=400
    ClientHeight=480
    choiceStartY=9
    choiceVerticalGap=35
    helpPosY=428
    actionButtons(0)=(Action=AB_Other,Text="|&Back Page",Key="BACKPAGE")
    actionButtons(1)=(Align=HALIGN_Right,Action=AB_OK)
    actionButtons(2)=(Action=AB_Other,Text="|&Next Page",Key="NEXTPAGE")
    choices(0)=Class'DXController.MenuChoice_CheatWeapon'
    choices(1)=Class'DXController.MenuChoice_CheatWeapon'
    choices(2)=Class'DXController.MenuChoice_CheatWeapon'
    choices(3)=Class'DXController.MenuChoice_CheatWeapon'
    choices(4)=Class'DXController.MenuChoice_CheatWeapon'
    choices(5)=Class'DXController.MenuChoice_CheatWeapon'
    choices(6)=Class'DXController.MenuChoice_CheatWeapon'
    choices(7)=Class'DXController.MenuChoice_CheatWeapon'
    choices(8)=Class'DXController.MenuChoice_CheatWeapon'
    choices(9)=Class'DXController.MenuChoice_CheatWeapon'
    choices(10)=Class'DXController.MenuChoice_CheatWeapon'
    choices(11)=Class'DXController.MenuChoice_CheatWeapon'
    clientTextures(0)=Texture'DXController.MenuCheatsBackground_1'
    clientTextures(1)=Texture'DXController.MenuCheatsBackground_2'
    clientTextures(2)=Texture'DXController.MenuCheatsBackground_3'
    clientTextures(3)=Texture'DXController.MenuCheatsBackground_4'
    textureRows=2
    textureCols=2
}
