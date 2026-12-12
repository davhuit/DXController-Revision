//=============================================================================
// DXCConWindowActive -- Deus Ex: Revision port.
//
// Revision's conversation window (RF.RFConWindowActive) returns true from
// VirtualKeyPressed for every key it does not handle, so gamepad buttons never
// bubble up to ControllerRootWindow.VirtualKeyPressed and the
// ConversationNavController never sees them (stock ConWindowActive let them
// through). This subclass lets the gamepad slots through and keeps Revision's
// handling for everything else. ControllerRootWindow.MutateNewChild swaps it in.
//=============================================================================
class DXCConWindowActive extends RFConWindowActive;

event bool VirtualKeyPressed(EInputKey Key, bool bRepeat)
{
    local int k;

    k = Key;
    if ((k >= 0xC8 && k <= 0xD7) || (k >= 0xF0 && k <= 0xF3))  // IK_Joy1..16, D-pad
        return false;
    return Super.VirtualKeyPressed(Key, bRepeat);
}
