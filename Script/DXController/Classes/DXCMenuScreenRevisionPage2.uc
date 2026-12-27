//=============================================================================
// DXCMenuScreenRevisionPage2
//
// Fixes a Revision bug (not a gamepad feature): on Next / Back Page, this page closed itself,
// then read one of its own variables to open the next one. It was already freed: the game
// could crash, with the mouse too. See ControllerRootWindow.TurnRevisionPage.
// ControllerRootWindow.MutateNewChild swaps it in.
//=============================================================================
class DXCMenuScreenRevisionPage2 extends RevMenuScreenRevisionPage2;

function ProcessAction(string actionKey)
{
    local ControllerRootWindow r;

    r = ControllerRootWindow(GetRootWindow());
    if ((r != None) && ((actionKey == "NEXTPAGE") || (actionKey == "BACKPAGE"))
        && r.TurnRevisionPage(self, actionKey == "NEXTPAGE"))
        return;         // this window is gone: nothing of it can be read any more
    Super.ProcessAction(actionKey);
}

defaultproperties
{
}
