//=============================================================================
// DXCMenuSettings -- Deus Ex: Revision port of DXController's MenuSettings edit.
//
// DXController adds "Controller" and "Autosave" buttons to the Settings menu by
// editing DeusEx.MenuSettings. Revision replaces that screen with
// Revision.RevMenuSettings (its own button list in NewButtonNames, ending with
// "Revision" / "Previous Menu"), and its DeusEx.u cannot be rebuilt. This
// subclass inserts the two buttons after "Revision" and moves "Previous Menu"
// down; ControllerRootWindow.MutateNewChild swaps it in.
//
// Revision's CreateMenuButtons loops over 12 slots but NewButtonNames has 11,
// so a full list makes it read past the end (a ghost button appeared at the
// top). It is replaced here by a bounded copy.
//=============================================================================
class DXCMenuSettings extends RevMenuSettings;

const ButtonStep = 36;  // vertical spacing of the stock menu buttons

var localized string ControllerButtonName;
var localized string AutoSaveButtonName;

event InitWindow()
{
    local int last, i;
    local S_MenuButton prevButton;

    // Last button of Revision's list ("Previous Menu").
    last = -1;
    for (i = 0; i < ArrayCount(NewButtonNames); i++)
        if (NewButtonNames[i] != "")
            last = i;

    if (last >= 1 && last + 2 < ArrayCount(NewButtonNames))
    {
        prevButton = buttonDefaults[last];

        // "Previous Menu" moves down two slots, keeping its gap below the list.
        NewButtonNames[last + 2] = NewButtonNames[last];
        buttonDefaults[last + 2] = prevButton;
        buttonDefaults[last + 2].Y = prevButton.Y + 2 * ButtonStep;

        // Ours go right after the previous button (normal spacing).
        NewButtonNames[last] = ControllerButtonName;
        buttonDefaults[last].Y = buttonDefaults[last - 1].Y + ButtonStep;
        buttonDefaults[last].Action = MA_MenuScreen;
        buttonDefaults[last].Invoke = Class'MenuScreenController';

        NewButtonNames[last + 1] = AutoSaveButtonName;
        buttonDefaults[last + 1].Y = buttonDefaults[last - 1].Y + 2 * ButtonStep;
        buttonDefaults[last + 1].Action = MA_MenuScreen;
        buttonDefaults[last + 1].Invoke = Class'MenuScreenAutoSave';

        ClientHeight += 2 * ButtonStep;
    }
    Super.InitWindow();
}

function CreateMenuButtons()
{
    local int i;

    for (i = 0; i < ArrayCount(NewButtonNames) && i < ArrayCount(winButtons); i++)
    {
        if (NewButtonNames[i] == "")
            break;
        winButtons[i] = MenuUIMenuButtonWindow(winClient.NewChild(Class'MenuUIMenuButtonWindow'));
        winButtons[i].SetButtonText(NewButtonNames[i]);
        winButtons[i].SetPos(buttonXPos, buttonDefaults[i].Y);
        winButtons[i].SetWidth(buttonWidth);
    }
}

defaultproperties
{
    ControllerButtonName="Controller"
    AutoSaveButtonName="Autosave"
}
