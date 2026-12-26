//=============================================================================
// DXCMenuChoice_ItemRefusal
//
// Fixes a Revision bug (not a gamepad feature): this button closes its own page to open
// Item Refusal, but returned nothing, so the game went on looking for a window to
// handle the click, from one that was already gone. It could crash.
// ControllerRootWindow.MutateNewChild swaps it in.
//=============================================================================
class DXCMenuChoice_ItemRefusal extends RevMenuChoice_ItemRefusal;

function bool ButtonActivated(Window buttonPressed)
{
    Super.ButtonActivated(buttonPressed);
    return True;
}

event bool BoxOptionSelected(Window button, int buttonNumber)
{
    Super.BoxOptionSelected(button, buttonNumber);
    return True;
}

defaultproperties
{
}
