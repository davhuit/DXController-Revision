//=============================================================================
// DXCMenuChoice_AdjustBrightness
//
// Revision reloads all the textures (FLUSH) at each step of the slider, to show the
// new brightness: the game freezes for a moment. The presses of the keyboard are kept
// meanwhile, but the gamepad is read once per frame, and a quick press was lost. Here
// the textures are reloaded once, when the slider stops.
// ControllerRootWindow.MutateNewChild swaps it in.
//=============================================================================
class DXCMenuChoice_AdjustBrightness extends RFMenuChoice_AdjustBrightness;

const FLUSH_DELAY = 1.0;        // seconds after the last step: in a level, the freeze is long

var float shownValue;
var float flushTimer;           // 0: nothing to reload

function LoadSetting()
{
    shownValue = float(Player.ConsoleCommand("get" @ configSetting));
    Super.LoadSetting();
}

event bool ScalePositionChanged(Window scale, int newTickPosition,
                                float newValue, bool bFinal)
{
    if (bInitializing || (Abs(GetValue() - shownValue) < 0.001))
        return False;

    shownValue = GetValue();
    Player.ConsoleCommand("set" @ configSetting @ shownValue);
    flushTimer = FLUSH_DELAY;
    bTickEnabled = True;
    return False;
}

event Tick(float deltaSeconds)
{
    if (flushTimer <= 0.0)
        return;
    flushTimer -= deltaSeconds;
    if (flushTimer <= 0.0)
    {
        flushTimer = 0.0;
        bTickEnabled = False;
        Player.ConsoleCommand("FLUSH 1");
    }
}

defaultproperties
{
}
