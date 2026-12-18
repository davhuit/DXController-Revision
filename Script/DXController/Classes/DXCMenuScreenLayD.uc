//=============================================================================
// DXCMenuScreenLayD -- Revision port: "Reset to Defaults" on Revision's
// Lay-D Denton Settings screen. Its "All True" button is not a reset:
// Revision ships with every NPC enabled except Morpheus.
// Swapped in by ControllerRootWindow.MutateNewChild.
//=============================================================================
class DXCMenuScreenLayD extends RevMenuScreenLayD;

var bool bScreenReady;

// The stock InitWindow calls ResetToDefaults() just to fill the list: only
// reset for real once the screen is up.
event InitWindow()
{
    Super.InitWindow();
    bScreenReady = true;
}

// The variables are "disabled" flags: True = shown as False in the list.
// Written out here because they are config variables: their class defaults
// follow the player's ini, not Revision's original values.
function ResetToDefaults()
{
    local int i;

    if (bScreenReady)
    {
        for (i = 0; i < ArrayCount(varPawns); i++)
        {
            if (varPawns[i] ~= "bLayD_Morpheus")
                Player.SetPropertyText(varPawns[i], "True");
            else if (varPawns[i] != "")
                Player.SetPropertyText(varPawns[i], "False");
        }
        Player.SaveConfig();
    }
    Super.ResetToDefaults();    // refills the list
}

// Keep the screen's `row` in step with the highlighted row after a refill.
function populateItemList()
{
    Super.populateItemList();
    if (lstItems.GetNumRows() > 0)
        ListSelectionChanged(lstItems, 1, lstItems.GetFocusRow());
}

defaultproperties
{
    actionButtons(4)=(Action=AB_Reset)
}
