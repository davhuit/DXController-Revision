//=============================================================================
// DXCMenuChoice_InvertMouse
//
// Bug fix (not a gamepad feature): Restore Defaults did not put this row back to the
// value of a new installation (Disabled). It is saved with OK, like any other change.
// ControllerRootWindow.MutateNewChild swaps it in.
//=============================================================================
class DXCMenuChoice_InvertMouse extends MenuChoice_InvertMouse;

function ResetToDefault()
{
    SetValue(defaultValue);
}

defaultproperties
{
    defaultValue=1
}
