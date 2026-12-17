//=============================================================================
// DXCMenuChoice_MouseSensitivity
//
// Fixes a Revision bug (not a gamepad feature).
// Revision's RFMenuChoice_MouseSensitivity.ResetToDefault() sets the
// sensitivity to 1, then calls SetValue(9.0), which passes a value where a
// slider position is expected: the slider lands on the "8" position and the
// sensitivity ends up at 8. The fixed version resets to 3 (the value of a fresh
// Revision install, and of the original Deus Ex) and places the slider on the
// matching position.
// ControllerRootWindow.MutateNewChild swaps it in.
//=============================================================================
class DXCMenuChoice_MouseSensitivity extends RFMenuChoice_MouseSensitivity;

function ResetToDefault()
{
    Player.UpdateSensitivity(defaultValue);
    // LoadSetting puts the slider on the position matching the player's
    // sensitivity (3 -> position 11).
    LoadSetting();
}

defaultproperties
{
    defaultValue=3.0
}
