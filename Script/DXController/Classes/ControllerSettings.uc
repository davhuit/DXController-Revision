//=============================================================================
// ControllerSettings — config shell for [DXController.ControllerSettings].
//
// `config(DeusEx)` puts the keys in DeusEx.ini; UE1's `var config` writes
// to [Package.ClassName] which here gives [DXController.ControllerSettings].
// The launcher reads from the same section, initializes any missing keys
// with its baked-in defaults, and writes them back on startup so the
// .ini is always complete by the time we read.
//
// No defaultproperties — defaults are owned entirely by the launcher
// constructor (CGamepad::CGamepad in launcher/src/Gamepad.cpp). Mirroring
// them on the script side would be a divergence trap.
//=============================================================================
class ControllerSettings extends Object
    config
    abstract;

var config int    StickDeadzoneLeft, StickDeadzoneRight;
var config string StickCurveLeft, StickCurveRight;
var config float  StickCurvePowerLeft, StickCurvePowerRight;
var config float  StickCurveExpoLeft,  StickCurveExpoRight;
var config float  StickCurveSigmoidSteepnessLeft, StickCurveSigmoidSteepnessRight;
var config float  StickCurveSigmoidMidpointLeft,  StickCurveSigmoidMidpointRight;
var config float  StickCurveSigmoidStrengthLeft,  StickCurveSigmoidStrengthRight;
var config float  StickScaleRight;
var config bool   InvertLookY;

// Revision port: on the very first launch, DXCRev.dll writes the defaults in the ini after
// this class has read it: everything is 0 here, and changing one row of the Controller page
// saved all the zeros. These two are never 0 otherwise. The command writes the defaults and
// reads them again; it also repairs the settings of those who had saved the zeros.
static function Repair(PlayerPawn p)
{
    if ((p != None) && ((Default.StickCurvePowerLeft < 0.05) || (Default.StickScaleRight < 0.05)))
    {
        Log("DXController: stick settings missing, defaults restored");
        p.ConsoleCommand("GamepadResetDefaults");
    }
}
