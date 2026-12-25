//=============================================================================
// DXCMenuChoice_GameplayMode
//
// Fixes a Revision bug (not a gamepad feature). Gameplay Style and Map Type each
// rewrite the whole list of the game's folders, from the list read when the screen was
// opened, and each with its own Restart message: with both changed at once, one of the
// two was lost. When both are changed, this one now writes them together, with a single
// message, and DXCMenuChoice_Maps does nothing. With only one changed, Revision's own
// code runs as before.
// ControllerRootWindow.MutateNewChild swaps it in.
//=============================================================================
class DXCMenuChoice_GameplayMode extends RevMenuChoice_GameplayMode;

var localized string BothTitle;
var localized string BothMessage;

function SaveSetting()
{
    local RevMenuChoice_Maps maps;

    RestartTitle = Default.RestartTitle;
    RestartMessage = Default.RestartMessage;
    maps = FindMaps();
    if ((CurrentValue != OldValue) && (maps != None) && (maps.CurrentValue != maps.OldValue))
    {
        ChangeMaps(maps.CurrentValue);
        RestartTitle = BothTitle;
        RestartMessage = BothMessage;
    }
    Super.SaveSetting();
}

function RevMenuChoice_Maps FindMaps()
{
    local Window w;

    for (w = GetParent().GetTopChild(); w != None; w = w.GetLowerSibling())
        if (RevMenuChoice_Maps(w) != None)
            return RevMenuChoice_Maps(w);
    return None;
}

// What RevMenuChoice_Maps does, in this choice's own copy of the lists.
// 0: Vanilla, 1: Revision, 2: Revision 2 (over the Revision maps).
function ChangeMaps(int newMaps)
{
    local int i;

    for (i = 0; i < PathsNum; i++)
    {
        if ((Paths[i].Ext == "dx")
            && ((Paths[i].Path == "..\\Maps\\") || (Paths[i].Path == "..\\EchelonMaps\\")))
        {
            Paths[i].Path = "";
            Paths[i].Ext = "";
        }
    }
    RemoveOverrideLocalizationPath("GOTYMapTranslations");
    if (newMaps == 0)
        AddOverrideLocalizationPathToTop("..\\System\\GOTYMapTranslations\\");
    else
    {
        AddMapsToTop("..\\Maps\\");
        if (newMaps == 2)
            AddMapsToTop("..\\EchelonMaps\\");
    }
}

function AddMapsToTop(string newPath)
{
    local int i;

    // The style can add two more.
    if (PathsNum >= ArrayCount(Paths) - 2)
        return;
    for (i = PathsNum; i > 0; i--)
        Paths[i] = Paths[i - 1];
    Paths[0].Path = newPath;
    Paths[0].Ext = "dx";
    PathsNum++;
}

defaultproperties
{
    BothTitle="Gameplay Style and Map Type"
    BothMessage="To change Gameplay Style and Map Type you need to restart the game. THIS SHOULD ONLY BE DONE BEFORE STARTING A NEW GAME. Do you want to restart the game?"
}
