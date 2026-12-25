//=============================================================================
// DXCMenuChoice_Soundtrack
//
// Bug fix (not a gamepad feature): Restore Defaults did not put this row back to the
// value of a new installation (Revision). It is saved with OK, like any other change.
// ControllerRootWindow.MutateNewChild swaps it in.
//=============================================================================
class DXCMenuChoice_Soundtrack extends RevMenuChoice_Soundtrack;

function ResetToDefault()
{
    SetValue(defaultValue);
}

defaultproperties
{
}
