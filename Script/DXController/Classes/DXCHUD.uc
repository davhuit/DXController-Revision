//=============================================================================
// DXCHUD -- Revision port: the radar of the Human Revolution style in the other
// styles (GameplaySettings.RadarMode, off by default). Revision only creates it in
// that style; it already has a place for it, under the compass.
// Swapped in by ControllerRootWindow.MutateNewChild.
//=============================================================================
class DXCHUD extends RevHUD;

var DXCHUDObjectives objectives;

event InitWindow()
{
    Super.InitWindow();
    if (radarDisplay == None)
        radarDisplay = RevHUDRadarDisplay(NewChild(Class'DXCHUDRadarDisplay'));
    objectives = DXCHUDObjectives(NewChild(Class'DXCHUDObjectives'));
    objectives.Lower();     // under the other displays
}

event DescendantRemoved(Window descendant)
{
    if (descendant == objectives)
        objectives = None;
    Super.DescendantRemoved(descendant);
}

// The damage icons and the direction of the hits have the same place: put them under
// the radar.
function ConfigurationChanged()
{
    local float w, h;

    Super.ConfigurationChanged();
    if (objectives != None)
        objectives.ConfigureChild(0, 0, width, height);
    if ((radarDisplay != None) && (damageDisplay != None)
        && (DXCHUDRadarDisplay(radarDisplay) != None) && DXCHUDRadarDisplay(radarDisplay).bOurs)
    {
        damageDisplay.QueryPreferredSize(w, h);
        damageDisplay.ConfigureChild(0, radarDisplay.y + radarDisplay.height + 4, w, h);
    }
}

defaultproperties
{
}
