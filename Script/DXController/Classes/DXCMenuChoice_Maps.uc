//=============================================================================
// DXCMenuChoice_Maps
//
// Fixes Revision bugs (not a gamepad feature). See DXCMenuChoice_GameplayMode, which
// writes both settings when both are changed. Also, going back and forth between
// Revision and Revision 2 added the same folder to the list each time.
// ControllerRootWindow.MutateNewChild swaps it in.
//=============================================================================
class DXCMenuChoice_Maps extends RevMenuChoice_Maps;

function SaveSetting()
{
    local Window w;
    local RevMenuChoice_GameplayMode style;

    if (CurrentValue == OldValue)
        return;
    for (w = GetParent().GetTopChild(); w != None; w = w.GetLowerSibling())
        if (RevMenuChoice_GameplayMode(w) != None)
            style = RevMenuChoice_GameplayMode(w);
    if ((style != None) && (style.CurrentValue != style.OldValue))
        return;

    // Revision's code puts back the ones it needs.
    RemoveMapPath("..\\Maps\\", "dx");
    RemoveMapPath("..\\EchelonMaps\\", "dx");
    Super.SaveSetting();
}

defaultproperties
{
}
