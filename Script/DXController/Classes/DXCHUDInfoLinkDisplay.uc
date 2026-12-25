//=============================================================================
// DXCHUDInfoLinkDisplay -- Revision port: the instructors of the training name the
// keys of the keyboard and the mouse. With the gamepad in use, the text on screen
// names its buttons instead; the voices cannot follow. The sentences are those of the
// English game: anything else, translations included, is left alone.
// Swapped in by ControllerRootWindow.MutateNewChild.
//=============================================================================
class DXCHUDInfoLinkDisplay extends HUDInfoLinkDisplay;

var string keyText[16];
var string padText[16];

function DisplayText(string newText)
{
    Super.DisplayText(NameButtons(newText));
}

function AppendText(string newText)
{
    Super.AppendText(NameButtons(newText));
}

function string NameButtons(string text)
{
    local ControllerRootWindow croot;
    local int i;

    croot = ControllerRootWindow(GetRootWindow());
    if ((croot == None) || !croot.IsGamepadCursorMode())
        return text;

    for (i = 0; (i < ArrayCount(keyText)) && (keyText[i] != ""); i++)
        text = SwapText(text, keyText[i], padText[i]);

    // The room of the mines: LT turns to them, see DXCPlayer.PickMine.
    if (Class'GameplaySettings'.Default.AimSnap)
        text = SwapText(text, "You will need to move up to the LAM quickly",
            "Hold the LT button to lock your aim on a LAM.  You will need to move up to it quickly");

    // The scope key is between quotes, the light depends on the Swap wheels option.
    text = SwapText(text, "pressing the left bracket key " $ Chr(34) $ "[" $ Chr(34) $ " to turn the scope on",
        "holding the LT button");
    if (Class'GameplaySettings'.Default.SwapWheels)
        text = SwapText(text, "Just press F12, by default.", "Hold the LB button and pick it on the wheel.");
    else
        text = SwapText(text, "Just press F12, by default.", "Hold the RB button and pick it on the wheel.");
    return text;
}

function string SwapText(string text, string from, string to)
{
    local int pos;

    pos = InStr(text, from);
    if (pos < 0)
        return text;
    return Left(text, pos) $ to $ Mid(text, pos + Len(from));
}

defaultproperties
{
    keyText(0)="by clicking the right mouse button.  The right button uses"
    padText(0)="by pressing the X button.  The X button uses"
    keyText(1)="Right-click on the datacube"
    padText(1)="Press the X button on the datacube"
    keyText(2)="You activate the keypad with the right mouse button"
    padText(2)="You activate the keypad with the X button"
    keyText(3)="then click the right mouse button"
    padText(3)="then press the X button"
    keyText(4)="you can press the Tab key by default"
    padText(4)="press the X button with nothing highlighted"
    keyText(5)="pressing the left mouse button"
    padText(5)="pressing the RT button"
    keyText(6)="By default, you look up and use the arrow keys to climb"
    padText(6)="Look up and push the left stick forward to climb"
    keyText(7)="Press F1 at any time"
    padText(7)="Press the Back button at any time"
    keyText(8)="Press F2 to view"
    padText(8)="Use the LB and RB buttons to change tabs, and view"
    keyText(9)="defuse it by right clicking.  A second right click will"
    padText(9)="defuse it by pressing the X button.  Pressing it again will"
}
