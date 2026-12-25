//=============================================================================
// DXCMenuChoice_ToggleCrouch
//
// Bug fix (not a gamepad feature): Restore Defaults did not put this row back to the
// value of a new installation (Enabled). It is saved with OK, like any other change.
// ControllerRootWindow.MutateNewChild swaps it in.
//=============================================================================
class DXCMenuChoice_ToggleCrouch extends MenuChoice_ToggleCrouch;

function ResetToDefault()
{
    SetValue(defaultValue);
}

defaultproperties
{
}
