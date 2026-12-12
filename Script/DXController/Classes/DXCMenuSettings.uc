//=============================================================================
// DXCMenuSettings -- Deus Ex: Revision port of DXController's MenuSettings edit.
//
// DXController adds "Controller" and "Autosave" buttons to the Settings menu by
// editing DeusEx.MenuSettings. Revision replaces that screen with
// Revision.RevMenuSettings (its own button list in NewButtonNames, ending with
// "Revision" / "Previous Menu"), and its DeusEx.u cannot be rebuilt. This
// subclass inserts the two buttons before "Previous Menu";
// ControllerRootWindow.MutateNewChild swaps it in.
//=============================================================================
class DXCMenuSettings extends RevMenuSettings;

var localized string ControllerButtonName;
var localized string AutoSaveButtonName;

event InitWindow()
{
    local int last, i, step;
    local S_MenuButton prevButton;

    // Find the last button ("Previous Menu") in Revision's list.
    last = -1;
    for (i = 0; i < ArrayCount(NewButtonNames); i++)
        if (NewButtonNames[i] != "")
            last = i;

    if (last >= 1 && last + 2 < ArrayCount(NewButtonNames))
    {
        step = buttonDefaults[last].Y - buttonDefaults[last - 1].Y;
        if (step <= 0)
            step = 36;
        prevButton = buttonDefaults[last];

        // Shift "Previous Menu" down two slots, insert ours in its place.
        NewButtonNames[last + 2] = NewButtonNames[last];
        buttonDefaults[last + 2] = prevButton;
        buttonDefaults[last + 2].Y = prevButton.Y + 2 * step;

        NewButtonNames[last] = ControllerButtonName;
        buttonDefaults[last].Y = prevButton.Y;
        buttonDefaults[last].Action = MA_MenuScreen;
        buttonDefaults[last].Invoke = Class'MenuScreenController';

        NewButtonNames[last + 1] = AutoSaveButtonName;
        buttonDefaults[last + 1].Y = prevButton.Y + step;
        buttonDefaults[last + 1].Action = MA_MenuScreen;
        buttonDefaults[last + 1].Invoke = Class'MenuScreenAutoSave';

        ClientHeight += 2 * step;
    }
    Super.InitWindow();
}

defaultproperties
{
    ControllerButtonName="Controller"
    AutoSaveButtonName="Autosave"
}
