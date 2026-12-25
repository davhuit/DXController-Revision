//=============================================================================
// DXCMenuChoice_EUTimeStamps
//
// Bug fix (not a gamepad feature): Restore Defaults did not put this row back to the
// value of a new installation (Off). It is saved with OK, like any other change.
// ControllerRootWindow.MutateNewChild swaps it in.
//=============================================================================
class DXCMenuChoice_EUTimeStamps extends RFMenuChoice_EUTimeStamps;

function ResetToDefault()
{
    SetValue(defaultValue);
}

defaultproperties
{
}
