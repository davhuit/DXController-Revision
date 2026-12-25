//=============================================================================
// DXCMenuChoice_FOV
//
// Bug fix (not a gamepad feature): Restore Defaults did not put this row back to the
// value of a new installation (86). It is saved with OK, like any other change.
// ControllerRootWindow.MutateNewChild swaps it in.
//=============================================================================
class DXCMenuChoice_FOV extends RFMenuChoice_FOV;

function ResetToDefault()
{
    SetValue(defaultValue);
}

defaultproperties
{
}
