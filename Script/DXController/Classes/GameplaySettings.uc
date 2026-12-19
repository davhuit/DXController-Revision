//=============================================================================
// GameplaySettings -- optional gameplay helpers of the Revision port, set on
// the Settings -> Controller -> Gameplay page. Everything is off by default:
// the mod does not change the gameplay unless the player asks for it.
//
// Script only: DXCRev.dll does not read this section.
//=============================================================================
class GameplaySettings extends Object
    config
    abstract;

// See DXCPlayer.TraceShot.
var config bool MeleeBackAssist;

// New games only: see DXCPlayer.ResetPlayer.
var config bool StartWithBaton;

// Sniper rifle: see ControllerRootWindow.SyncScopeZoom. The level (1 weakest,
// 3 the game's own zoom) is remembered, it has no menu row.
var config bool ScopeZoomLevels;
var config int  ScopeZoomLevel;

defaultproperties
{
    MeleeBackAssist=False
    StartWithBaton=False
    ScopeZoomLevels=False
    ScopeZoomLevel=1
}
