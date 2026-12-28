//=============================================================================
// DXCHUDConWindowFirst -- Deus Ex: Revision port.
//
// The box of the sentences said while the game goes on, without a conversation. Mistakes in the
// translated dialogues are corrected here too, see DXCConWindowActive.FixSpeech.
// ControllerRootWindow.MutateNewChild swaps it in.
//=============================================================================
class DXCHUDConWindowFirst extends HUDConWindowFirst;

function DisplayText(string text, Actor speakingActor)
{
    Super.DisplayText(class'DXCConWindowActive'.static.FixSpeech(text, conPlay), speakingActor);
}

function AppendText(string text)
{
    Super.AppendText(class'DXCConWindowActive'.static.FixSpeech(text, conPlay));
}

defaultproperties
{
}
