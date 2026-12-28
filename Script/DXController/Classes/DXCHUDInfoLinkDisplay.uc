//=============================================================================
// DXCHUDInfoLinkDisplay -- Revision port: the instructors of the training name the
// keys of the keyboard and the mouse. With the gamepad in use, the text on screen
// names its buttons instead; the voices cannot follow. The sentences are those of the
// English game, then those of the French patch (DXM): anything else is left alone.
// Mistakes in the translated messages are corrected first, see DXCConWindowActive.FixLine.
// Swapped in by ControllerRootWindow.MutateNewChild.
//=============================================================================
class DXCHUDInfoLinkDisplay extends HUDInfoLinkDisplay;

var string keyText[24];
var string padText[24];

function DisplayText(string newText)
{
    Super.DisplayText(NameButtons(class'DXCConWindowActive'.static.FixLine(newText)));
}

function AppendText(string newText)
{
    Super.AppendText(NameButtons(class'DXCConWindowActive'.static.FixLine(newText)));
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
    if (Class'GameplaySettings'.Default.AimSnap)
        text = SwapText(text, "Avance rapidement vers la GLO",
            "Maintiens le bouton LT pour verrouiller ta visée sur une GLO. Avance rapidement vers elle");

    // The scope key is between quotes, the light depends on the Swap wheels option.
    text = SwapText(text, "pressing the left bracket key " $ Chr(34) $ "[" $ Chr(34) $ " to turn the scope on",
        "holding the LT button");
    text = SwapText(text, "en appuyant sur la touche " $ Chr(34) $ ")" $ Chr(34) $ " pour l'activer",
        "en maintenant le bouton LT");
    if (Class'GameplaySettings'.Default.SwapWheels)
        text = SwapText(text, "Just press F12, by default.", "Hold the LB button and pick it on the wheel.");
    else
        text = SwapText(text, "Just press F12, by default.", "Hold the RB button and pick it on the wheel.");
    if (Class'GameplaySettings'.Default.SwapWheels)
        text = SwapText(text, "d'appuyer sur la touche F12, la commande par défaut.", "de maintenir le bouton LB et de le choisir sur la roue.");
    else
        text = SwapText(text, "d'appuyer sur la touche F12, la commande par défaut.", "de maintenir le bouton RB et de le choisir sur la roue.");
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
    keyText(10)="en cliquant droite. Le bouton droit de la souris te permet"
    padText(10)="en appuyant sur le bouton X. Le bouton X te permet"
    keyText(11)="Clique droite sur l'infocube"
    padText(11)="Appuie sur le bouton X devant l'infocube"
    keyText(12)="Clique droite sur le digicode"
    padText(12)="Appuie sur le bouton X devant le digicode"
    keyText(13)="puis appuie sur le bouton droit de la souris"
    padText(13)="puis appuie sur le bouton X"
    keyText(14)="appuie sur la touche de tabulation, la commande par défaut"
    padText(14)="appuie sur le bouton X sans rien viser"
    keyText(15)="et cliquer dessus pour l'enfiler"
    padText(15)="et appuyer sur le bouton RT pour l'enfiler"
    keyText(16)="Par défaut, regarde vers le haut et utilise les touches 'flèches' pour grimper"
    padText(16)="Regarde vers le haut et pousse le stick gauche vers l'avant pour grimper"
    keyText(17)="Appuie sur le touche F1 à tout moment"
    padText(17)="Appuie sur le bouton Back à tout moment"
    keyText(18)="Appuie sur F2 pour afficher"
    padText(18)="Change d'onglet avec les boutons LB et RB pour afficher"
    keyText(19)="en cliquant droite. Clique droite une deuxième fois"
    padText(19)="en appuyant sur le bouton X. Appuie dessus une deuxième fois"
}
