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

const CINEMATIC_MARGIN = 0.15;      // of the width, on each side

var string cutAfter[32];            // see CutLine
var localized string fixFrom[64];   // see FixLine, filled by the translations only
var localized string fixTo[64];
var localized string voiceLine[64]; // see FixVoiceLine
var localized string voiceText[64];

// Scenes the player only watches (the intro): the subtitles went from one edge of the
// screen to the other before going to the next line, with a word or two left there.
function CreateSpeechWindow()
{
    if (bForcePlay && (winSpeech == None) && (lowerConWindow != None))
        lowerConWindow.SetMargins(GetRootWindow().width * CINEMATIC_MARGIN, 2);
    Super.CreateSpeechWindow();
}

function DisplayText(string text, Actor speakingActor)
{
    text = FixLine(FixVoiceLine(text));
    if (bForcePlay)
        text = CutLine(text);
    Super.DisplayText(text, speakingActor);
}

function AppendText(string text)
{
    Super.AppendText(FixLine(text));
}

// Whole lines of the translation which are not at their place: they do not say what is heard.
// voiceLine is the conversation, the number of the recorded voice and the beginning of the
// wrong text ("MoleConvos 269 Eh bien"), as the same text can be right somewhere else.
function string FixVoiceLine(string text)
{
    local int i;
    local string line;
    local ConEventSpeech speech;

    if ((voiceLine[0] == "") || (conPlay == None) || (conPlay.con == None))
        return text;
    speech = ConEventSpeech(conPlay.currentEvent);
    if ((speech == None) || (speech.conSpeech == None))
        return text;
    line = Caps(string(conPlay.con.conName) @ string(speech.conSpeech.soundID) @ text);
    for (i = 0; (i < ArrayCount(voiceLine)) && (voiceLine[i] != ""); i++)
        if (Left(line, Len(voiceLine[i])) == Caps(voiceLine[i]))
            return voiceText[i];
    return text;
}

// Mistakes in the translated dialogues of the game (in DXController.<lang>, this section):
// corrected here when shown, the files of the translation are not modified.
function string FixLine(string text)
{
    local int i, pos;

    for (i = 0; (i < ArrayCount(fixFrom)) && (fixFrom[i] != ""); i++)
    {
        pos = InStr(text, fixFrom[i]);
        if (pos >= 0)
            text = Left(text, pos) $ fixTo[i] $ Mid(text, pos + Len(fixFrom[i]));
    }
    return text;
}

// Where to go to the next line in the long subtitles of the intro, chosen by hand. The
// others, and the translations, are left to the game.
function string CutLine(string text)
{
    local int i, pos;
    local string rest;

    for (i = 0; (i < ArrayCount(cutAfter)) && (cutAfter[i] != ""); i++)
    {
        pos = InStr(text, cutAfter[i]);
        if (pos >= 0)
        {
            pos += Len(cutAfter[i]);
            rest = Mid(text, pos);
            while (Left(rest, 1) == " ")
                rest = Mid(rest, 1);
            if (rest != "")
                text = Left(text, pos) $ CR() $ rest;
        }
    }
    return text;
}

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

defaultproperties
{
    cutAfter(0)="for the Ambrosia vaccine,"
    cutAfter(1)="pile up in the streets."
    cutAfter(2)="enough vaccine to go around,"
    cutAfter(3)="They can smell their death,"
    cutAfter(4)="go as quietly as you think --"
    cutAfter(5)="I have someone in place, though."
    cutAfter(6)="as is our electronic sentience."
    cutAfter(7)="order again, a new age."
}
