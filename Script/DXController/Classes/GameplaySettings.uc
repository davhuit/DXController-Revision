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

// Sniper rifle: see ControllerRootWindow.SyncScopeZoom.
var config bool ScopeZoomLevels;

// Gamepad: LT turns the view to the nearest target, see DXCPlayer.StartAimSnap.
var config bool AimSnap;

// Gamepad: D-pad left / right held, camera behind the player round a corner. See
// DXCPlayer.UpdateLeanView.
var config bool ThirdPersonCover;

// Cheats page, first row. The game turns cheats off when a save is loaded:
// DXCPlayer.UpdateRotation turns them on again.
var config bool CheatsEnabled;

defaultproperties
{
    MeleeBackAssist=False
    StartWithBaton=False
    ScopeZoomLevels=False
    AimSnap=False
    ThirdPersonCover=False
    CheatsEnabled=False
}
