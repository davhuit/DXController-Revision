//=============================================================================
// DXCHUD -- Revision port: the radar of the Human Revolution style in the other
// styles (GameplaySettings.RadarMode, off by default). Revision only creates it in
// that style; it already has a place for it, under the compass.
// Swapped in by ControllerRootWindow.MutateNewChild.
//=============================================================================
class DXCHUD extends RevHUD;

event InitWindow()
{
    Super.InitWindow();
    if (radarDisplay == None)
        radarDisplay = RevHUDRadarDisplay(NewChild(Class'DXCHUDRadarDisplay'));
}

defaultproperties
{
}
