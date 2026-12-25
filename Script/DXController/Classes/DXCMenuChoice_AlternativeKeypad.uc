//=============================================================================
// DXCMenuChoice_AlternativeKeypad
//
// Bug fix (not a gamepad feature): Restore Defaults did not put this row back to the
// value of a new installation (Payphone). It is saved with OK, like any other change.
// ControllerRootWindow.MutateNewChild swaps it in.
//=============================================================================
class DXCMenuChoice_AlternativeKeypad extends RFMenuChoice_AlternativeKeypad;

function ResetToDefault()
{
    SetValue(defaultValue);
}

defaultproperties
{
}
