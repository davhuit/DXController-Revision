//=============================================================================
// SaveGameNavController — gamepad nav for MenuScreenSaveGame.
//
// Primary action: "SAVE"   (the Save Game button).
// Secondary:      "DELETE" (the Delete Game button).
//
// MenuScreenSaveGame overlays an edit control on the focused list row,
// repositioned by the engine's ListSelectionChanged callback. Our
// MoveRow(..., True, True) in the base class triggers that callback
// the same way a mouse click does — no special handling needed.
//
// Revision port: Y opens the on-screen keyboard on that edit control, to
// change the name of the save. Saving (A) uses what it then contains.
//=============================================================================
class SaveGameNavController extends ListScreenNavController;

function InitListAndButtons()
{
    local MenuScreenSaveGame s;

    s = MenuScreenSaveGame(screen);
    if (s == None)
        return;

    lst          = s.lstGames;
    primaryBtn   = class'ActionBarNav'.static.FindByKey(s, "SAVE");
    secondaryBtn = class'ActionBarNav'.static.FindByKey(s, "DELETE");
}

function ControllerRootWindow GetRoot()
{
    if (screen == None)
        return None;
    return ControllerRootWindow(screen.GetRootWindow());
}

// The sticks and the triggers do not go through the keyboard: without this, they would change the
// row under it, and the name being typed would be lost.
function bool IsTyping()
{
    local ControllerRootWindow root;

    root = GetRoot();
    return (root != None) && (root.keyboard != None) && root.keyboard.bOpen;
}

function bool HandleScroll(float ry)
{
    if (IsTyping())
        return true;
    return Super.HandleScroll(ry);
}

function bool HandleTrigger(int side, float value)
{
    if (IsTyping())
    {
        pageDir = 0;
        return false;
    }
    return Super.HandleTrigger(side, value);
}

function bool HandleActivate(byte button)
{
    local MenuScreenSaveGame s;
    local ControllerRootWindow root;

    if (button == 203)      // Y
    {
        s = MenuScreenSaveGame(screen);
        root = GetRoot();
        if ((s != None) && (root != None) && (s.editName != None) && (s.clipName != None)
            && s.clipName.IsVisible())
        {
            pageDir = 0;
            root.OpenKeyboard(s.editName, screen, "SAVE NAME", "", true);   // lower case allowed
        }
        return true;
    }
    return Super.HandleActivate(button);
}

// An empty name cannot be saved: the screen greys its button out.
function KeyboardClosed()
{
    local MenuScreenSaveGame s;

    s = MenuScreenSaveGame(screen);
    if (s != None)
        s.EnableButtons();
}

function BuildHints()
{
    AddHint("a", primaryHintLabel);
    AddHint("x", secondaryHintLabel);
    AddHint("y", "Edit name");
    AddHint("rs", "Browse");
    AddHint("lt", "Page up");
    AddHint("rt", "Page down");
    AddHint("b", "Back");
}

defaultproperties
{
    primaryHintLabel="Save"
    secondaryHintLabel="Delete"
}
