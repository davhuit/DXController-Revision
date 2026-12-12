//=============================================================================
// DXCConWindowActive -- Deus Ex: Revision port.
//
// Revision's conversation window (RF.RFConWindowActive) returns true from
// VirtualKeyPressed for every key it does not handle, so gamepad buttons never
// bubble up to ControllerRootWindow.VirtualKeyPressed and the
// ConversationNavController never sees them (stock ConWindowActive let them
// through). This subclass lets the gamepad slots through and keeps Revision's
// handling for everything else. ControllerRootWindow.MutateNewChild swaps it in.
//
// It also carries DXController's ConWindowActive edit: the conversation window
// shows the mouse cursor when choices appear and when it closes; on the gamepad
// that cursor must stay hidden. Revision's DeusEx.u cannot be rebuilt, so
// instead of gating the ShowCursor(True) calls, the cursor is hidden again right
// after them while the root reports gamepad cursor mode.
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

function RehideCursorOnGamepad()
{
    local ControllerRootWindow croot;

    croot = ControllerRootWindow(GetRootWindow());
    if (croot != None && croot.IsGamepadCursorMode())
        croot.ShowCursor(False);
}

function AddButton(ConChoiceWindow newButton)
{
    Super.AddButton(newButton);
    RehideCursorOnGamepad();
}

event DestroyWindow()
{
    Super.DestroyWindow();
    RehideCursorOnGamepad();
}
