//=============================================================================
// DXCMenuScreenOptions
//
// Bug fix (not a gamepad feature): on the Options screen, Restore Defaults did nothing on
// Gameplay Style and Map Type, put four rows back to their last saved value, and turned
// New Game Plus and Weather Effects off. Every row now gets the value of a new
// installation. Nothing is saved before OK, so Cancel works too.
// ControllerRootWindow.MutateNewChild swaps it in.
//=============================================================================
class DXCMenuScreenOptions extends RevMenuScreenOptions;

function ResetToDefaults()
{
    local Window w;

    for (w = winClient.GetTopChild(); w != None; w = w.GetLowerSibling())
    {
        if (MenuUIChoice(w) == None)
            continue;
        if (RevMenuChoice_GameplayMode(w) != None)
        {
            RevMenuChoice_GameplayMode(w).SetValue(0);      // Normal
            RevMenuChoice_GameplayMode(w).HelpText = RevMenuChoice_GameplayMode(w).HelpTexts[0];
        }
        else if (RevMenuChoice_Maps(w) != None)
            RevMenuChoice_Maps(w).SetValue(1);              // Revision
        else if ((RevMenuChoice_NewGamePlus(w) != None) || (RevMenuChoice_Weather(w) != None))
            MenuUIChoiceEnum(w).SetValue(1);                // On
        else if ((MenuChoice_WeaponAutoReload(w) != None) || (MenuChoice_HeadBob(w) != None)
            || (MenuChoice_Crosshairs(w) != None))
            MenuUIChoiceEnum(w).SetValue(0);                // Enabled, Visible
        else
            MenuUIChoice(w).ResetToDefault();
    }
}

defaultproperties
{
}
