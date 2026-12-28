//=============================================================================
// DXCMenuMain -- Deus Ex: Revision port.
//
// Adds the mod's version below Revision's own, at the bottom of the main menu: it shows
// that the mod is installed, and which version. ControllerRootWindow.MutateNewChild
// swaps it in.
//=============================================================================
class DXCMenuMain extends RevMenuMain;

const DXCVersion = "DXController-Revision v2.0.17";

function ShowVersionInfo()
{
    local Window w;
    local TextWindow version;

    Super.ShowVersionInfo();
    if (RevJCDentonMale(Player) == None)
        return;     // Revision shows its own warning instead
    for (w = GetTopChild(); (w != None) && (version == None); w = w.GetLowerSibling())
        if ((TextWindow(w) != None) && (InStr(TextWindow(w).GetText(), "Deus Ex: Revision v") != -1))
            version = TextWindow(w);
    if (version == None)
        return;

    // The height Revision itself uses for three lines: the legend goes down with it.
    SetHeight(ClientHeight + 35);
    version.AppendText(CR() $ DXCVersion);
}

defaultproperties
{
}
