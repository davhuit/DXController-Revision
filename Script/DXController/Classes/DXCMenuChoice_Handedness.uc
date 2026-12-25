//=============================================================================
// DXCMenuChoice_Handedness
//
// Bug fix (not a gamepad feature): Restore Defaults did not put this row back to the
// value of a new installation (Right). It is saved with OK, like any other change.
// ControllerRootWindow.MutateNewChild swaps it in.
//=============================================================================
class DXCMenuChoice_Handedness extends RevMenuChoice_Handedness;

function ResetToDefault()
{
    SetValue(defaultValue);
}

defaultproperties
{
}
