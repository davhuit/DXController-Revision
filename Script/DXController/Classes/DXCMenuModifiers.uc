//=============================================================================
// DXCMenuModifiers -- Revision port: "Reset to Defaults" on Revision's
// Gameplay Modifiers screen (it has none): every modifier back to OFF.
// Swapped in by ControllerRootWindow.MutateNewChild.
//
// Also fixes a Revision bug: after filling the list, the screen showed the
// description of its first unsorted entry (Trenchcoat), not the one of the
// highlighted row.
//=============================================================================
class DXCMenuModifiers extends RevMenuModifiers;

var bool bScreenReady;

// The stock InitWindow calls ResetToDefaults() just to fill the list: only
// reset for real once the screen is up.
event InitWindow()
{
    Super.InitWindow();
    bScreenReady = true;
}

function ResetToDefaults()
{
    local int i;

    if (bScreenReady)
    {
        for (i = 0; i < ArrayCount(varSetting); i++)
            if (varSetting[i] != "")
                Player.SetPropertyText(varSetting[i], "False");
        Player.SaveConfig();
    }
    Super.ResetToDefaults();    // refills the list
}

function populateItemList()
{
    Super.populateItemList();
    if (lstItems.GetNumRows() > 0)
        ListSelectionChanged(lstItems, 1, lstItems.GetFocusRow());
}

defaultproperties
{
    actionButtons(2)=(Action=AB_Reset)
}
