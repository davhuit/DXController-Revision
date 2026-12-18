//=============================================================================
// GoalsNavController — gamepad navigation for PersonaScreenGoals.
//
// Three gamepad-focusable targets, cycled D-pad up/down with wrap-around:
//
//   focusIndex 0 — winGoals : the goals text area (a TileWindow inside a
//                             PersonaScrollAreaWindow). RS scrolls it.
//   focusIndex 1 — chkShowCompletedGoals : the "Display completed goals"
//                             checkbox. A toggles it.
//   focusIndex 2 — winNotes : the notes text area (same shape as
//                             winGoals). RS scrolls it.
//
// `focused` is set to the Window of the active target — the scroll area
// for the text targets, the checkbox itself — so the inherited
// GetFocusedRect draws the MenuFocusOverlay frame around it. Because
// `focused` becomes non-None, the base Attach / Tick deferred-init logic
// sets bFocusInitDone automatically; this controller does not set it.
//
//   focusIndex 3 — Revision port: the button row under the notes, left
//                  to right Delete Note / Add Note / Datacubes /
//                  Literature / Emails / Other (the last four are the note
//                  filters Revision adds; the Vanilla gameplay style only
//                  has the first two). D-pad left/right picks one.
//
// Revision port: notes can be edited with the mod's on-screen keyboard.
// In the notes area, D-pad up/down steps through the notes (leaving the
// area past the first / last one); A edits the selected note, X adds a
// note and opens the keyboard on it, Y deletes the selected note (the
// stock confirmation box, if enabled, works with the pad). The search box
// and the fullscreen button are still skipped.
//
// Scroll path: TileWindow.GetParent().GetParent() -> PersonaScrollAreaWindow.
// MoveThumb direction: MOVETHUMB_StepUp = scroll content up; positive ry
// = stick pushed up = StepUp.
//
// See docs/superpowers/specs/2026-05-17-persona-screen-nav-fixes-design.md
//=============================================================================
class GoalsNavController extends MenuNavController;

// Accumulator for R-stick smooth scroll. One step fires per
// ScrollThreshold units of accumulated axis input.
const ScrollDeadzone  = 10.0;    // raw axis units; ignore small deflections
const ScrollThreshold = 500.0;   // accumulated units before one MoveThumb step

var float scrollAccum;
var int filterIndex;   // 0..5 = Delete Note, Add Note, Datacubes, Literature, Emails, Other (screen order)
var PersonaNotesEditWindow selNote;   // note selected in the notes area
var PersonaNotesEditWindow kbdNote;  // note open in the on-screen keyboard
var PersonaNotesEditWindow noteWins[64];  // CollectNotes result
var int numNotes;
var Window focusSink;   // invisible focus parking spot (see ParkFocus)

const NUM_TARGETS = 4;

// ----------------------------------------------------------------------
// TargetWindow — the Window for a focusIndex: the scroll area for the
// text targets (0, 2), the checkbox for target 1. Returns None if the
// screen or the target window is not built yet.
// ----------------------------------------------------------------------

function Window TargetWindow(int idx)
{
    local PersonaScreenGoals s;

    s = PersonaScreenGoals(screen);
    if (s == None)
        return None;

    if (idx == 0)
    {
        if (s.winGoals == None)
            return None;
        return s.winGoals.GetParent().GetParent();   // PersonaScrollAreaWindow
    }
    if (idx == 1)
        return s.chkShowCompletedGoals;
    if (idx == 2)
    {
        if (s.winNotes == None)
            return None;
        return s.winNotes.GetParent().GetParent();    // PersonaScrollAreaWindow
    }
    if (idx == 3)
        return FilterButton(filterIndex);
    return None;
}

// ----------------------------------------------------------------------
// Notes (Revision port)
// ----------------------------------------------------------------------

// The note windows shown in winNotes, in display order (creation order),
// into noteWins / numNotes.
function CollectNotes()
{
    local PersonaScreenGoals s;
    local Window w;

    numNotes = 0;
    s = PersonaScreenGoals(screen);
    if (s == None || s.winNotes == None)
        return;
    for (w = s.winNotes.GetBottomChild(); w != None && numNotes < 64; w = w.GetHigherSibling())
        if (PersonaNotesEditWindow(w) != None)
            noteWins[numNotes++] = PersonaNotesEditWindow(w);
}

function int NoteIndex(PersonaNotesEditWindow w)
{
    local int i;

    for (i = 0; i < numNotes; i++)
        if (noteWins[i] == w)
            return i;
    return -1;
}

// Select a note: overlay frame around it, and the screen's current note
// (for Delete). NO engine focus: a focused note edit field swallows every
// pad key (D-pad, B...), which locked the screen. The on-screen keyboard
// writes into the note without it, and KeyboardClosed saves it.
function SelectNote(PersonaNotesEditWindow w)
{
    local PersonaScreenGoals s;

    selNote = w;
    focused = w;
    s = PersonaScreenGoals(screen);
    if (s != None)
    {
        s.currentNoteWindow = w;
        s.EnableButtons();
        ParkFocus(s);
    }
}

// Keep engine focus OFF the note edit fields (they swallow every pad key,
// so the on-screen keyboard got no input and could not even be closed) and
// off the buttons when the pad is elsewhere (their white "focused" text
// stayed on after leaving the button row). The screen itself refuses focus
// (not selectable), so focus goes to an invisible, selectable, 1-pixel
// child window created for that (verified in game). Add Note only as a
// logged last resort.
function ParkFocus(PersonaScreenGoals s)
{
    if (s == None)
        return;
    if (focusSink == None || !IsDescendantOf(s, focusSink))
    {
        focusSink = s.NewChild(class'Window');
        if (focusSink != None)
        {
            // A zero-size window may be refused focus: give it one pixel
            // in the top-left corner (draws nothing).
            focusSink.SetPos(0, 0);
            focusSink.SetSize(1, 1);
            focusSink.SetSensitivity(true);
            focusSink.SetSelectability(true);
            focusSink.Show();
        }
    }
    if (focusSink != None && s.SetFocusWindow(focusSink))
        return;
    class'DXControllerDebug'.static.NavLog("DXC-NAV goals: focus park fell back to Add Note");
    if (s.btnAddNote != None)
        s.SetFocusWindow(s.btnAddNote);
}

// Back to the notes area as a whole (no note selected).
function SelectNotesArea()
{
    selNote = None;
    ParkFocus(PersonaScreenGoals(screen));
    focused = TargetWindow(2);
}

// D-pad up/down inside the notes area. Returns false at the edge (the
// caller then leaves the area).
function bool StepNote(int dy)
{
    local int i;

    CollectNotes();
    if (numNotes == 0)
        return false;
    i = NoteIndex(selNote);
    if (i < 0)
    {
        // Entering the list: first note going down, last going up.
        if (dy > 0)
            SelectNote(noteWins[0]);
        else
            SelectNote(noteWins[numNotes - 1]);
        return true;
    }
    i += dy;
    if (i < 0 || i >= numNotes)
        return false;
    SelectNote(noteWins[i]);
    return true;
}

function bool IsUserNote(PersonaNotesEditWindow w)
{
    return w != None && w.GetNote() != None && w.GetNote().bUserNote;
}

function EditNote(PersonaNotesEditWindow w)
{
    local ControllerRootWindow root;

    // Only the player's own notes are editable (game notes, emails,
    // datacubes... are read-only in Revision too).
    if (w == None || screen == None || !IsUserNote(w))
        return;
    root = ControllerRootWindow(screen.GetRootWindow());
    if (root == None)
        return;
    kbdNote = w;
    ParkFocus(PersonaScreenGoals(screen));
    root.OpenKeyboard(w, screen, "EDIT NOTE", "", true);   // lower case allowed
}

function AddNoteAndEdit()
{
    local PersonaScreenGoals s;
    local PersonaNotesEditWindow before[64];
    local int nb, i, j;
    local bool bOld;

    s = PersonaScreenGoals(screen);
    if (s == None || s.btnAddNote == None || !s.btnAddNote.bIsSensitive)
        return;
    CollectNotes();
    nb = numNotes;
    for (i = 0; i < nb; i++)
        before[i] = noteWins[i];
    s.btnAddNote.PressButton();
    ParkFocus(s);   // stock AddNote focuses the new note (see SelectNote)
    CollectNotes();
    // The new note is the one window that was not there before.
    for (i = 0; i < numNotes; i++)
    {
        bOld = false;
        for (j = 0; j < nb; j++)
            if (before[j] == noteWins[i])
                bOld = true;
        if (!bOld)
        {
            SelectNote(noteWins[i]);
            noteWins[i].SetText("");   // stock "New Note" placeholder
            EditNote(noteWins[i]);
            return;
        }
    }
}

function DeleteSelectedNote()
{
    local PersonaScreenGoals s;

    s = PersonaScreenGoals(screen);
    if (s == None || selNote == None || s.btnDeleteNote == None)
        return;
    // Delete acts on the screen's current note (set by engine focus).
    s.currentNoteWindow = selNote;
    if (s.btnDeleteNote.bIsSensitive)
        s.btnDeleteNote.PressButton();
}

// The keyboard closed on a note: save it now (the screen otherwise saves
// when focus leaves the note).
function KeyboardClosed()
{
    local PersonaScreenGoals s;

    s = PersonaScreenGoals(screen);
    if (s != None && kbdNote != None && IsDescendantOf(s, kbdNote))
        s.SaveNote(kbdNote);
    kbdNote = None;
}

// A deleted note window goes away under us (after the confirmation box,
// too): fall back to the notes area.
function NavTick(float deltaSeconds)
{
    local PersonaScreenGoals s;

    s = PersonaScreenGoals(screen);
    if (s != None && selNote != None && !IsDescendantOf(s, selNote))
    {
        selNote = None;
        if (focusIndex == 2)
            focused = TargetWindow(2);
    }
    if (s != None && selNote != None && focusIndex == 2)
        ScrollNoteIntoView(s);

    // While the pad drives the notes (a note selected or in the keyboard),
    // never leave engine focus on a note field (stock code focuses notes,
    // e.g. a new one, possibly after our own call).
    if (s != None && (selNote != None || kbdNote != None)
        && PersonaNotesEditWindow(s.GetFocusWindow()) != None)
        ParkFocus(s);
}

// Visible part of the notes list (the scroll area's clip window), in root
// coordinates.
function bool NotesClipRect(PersonaScreenGoals s, out float x, out float y,
                            out float w, out float h)
{
    local Window clip;

    if (s == None || s.winNotes == None)
        return false;
    clip = s.winNotes.GetParent();
    if (clip == None)
        return false;
    clip.ConvertCoordinates(clip, 0, 0, clip.GetRootWindow(), x, y);
    w = clip.width;
    h = clip.height;
    return true;
}

// Bring the selected note's top into the visible part of the list, a few
// scroll steps per frame (the list may not re-layout instantly).
function ScrollNoteIntoView(PersonaScreenGoals s)
{
    local PersonaScrollAreaWindow winScroll;
    local float cx, cy, cw, ch, nx, ny;
    local int i;

    winScroll = PersonaScrollAreaWindow(TargetWindow(2));
    if (winScroll == None || winScroll.vScale == None)
        return;
    for (i = 0; i < 8; i++)
    {
        if (!NotesClipRect(s, cx, cy, cw, ch))
            return;
        selNote.ConvertCoordinates(selNote, 0, 0, selNote.GetRootWindow(), nx, ny);
        if (ny < cy)
            winScroll.vScale.MoveThumb(MOVETHUMB_StepUp);
        else if (ny + 12.0 > cy + ch)   // at least the first line visible
            winScroll.vScale.MoveThumb(MOVETHUMB_StepDown);
        else
            return;
    }
}

// Frame around the selected note, cut to the visible part of the list
// (a long note, e.g. an email, is much taller than the list).
function bool GetFocusedRect(out float x, out float y, out float w, out float h)
{
    local PersonaScreenGoals s;
    local float cx, cy, cw, ch, x2, y2;

    if (focusIndex != 2 || selNote == None || focused != selNote)
        return Super.GetFocusedRect(x, y, w, h);
    s = PersonaScreenGoals(screen);
    if (!Super.GetFocusedRect(x, y, w, h) || !NotesClipRect(s, cx, cy, cw, ch))
        return false;
    x2 = FMin(x + w, cx + cw);
    y2 = FMin(y + h, cy + ch);
    x = FMax(x, cx);
    y = FMax(y, cy);
    w = x2 - x;
    h = y2 - y;
    return w > 2 && h > 2;
}

// The button row, left to right: Delete Note, Add Note, then Revision's note
// filters. The filters are found in the button bar (which lays its children
// out from the top one down) instead of by name: the Vanilla gameplay style's
// DeusEx.u has no such properties, and a direct reference would keep this
// package from loading there.
function PersonaActionButtonWindow FilterButton(int i)
{
    local PersonaScreenGoals s;
    local Window w;
    local int n;

    s = PersonaScreenGoals(screen);
    if (s == None)
        return None;
    if (i == 0)
        return s.btnDeleteNote;
    if (i == 1)
        return s.btnAddNote;
    if (s.btnAddNote == None || s.btnAddNote.GetParent() == None)
        return None;
    n = 2;
    for (w = s.btnAddNote.GetParent().GetTopChild(); w != None; w = w.GetLowerSibling())
    {
        if (PersonaActionButtonWindow(w) == None
            || w == s.btnDeleteNote || w == s.btnAddNote)
            continue;
        if (n == i)
            return PersonaActionButtonWindow(w);
        n++;
    }
    return None;
}

// Buttons in the row: 6, or 2 in the Vanilla gameplay style.
function int NumFilterButtons()
{
    local int n;

    n = 2;
    while (n < 6 && FilterButton(n) != None)
        n++;
    return n;
}

// ----------------------------------------------------------------------
// InitFocus — start on the goals text area.
//
// Leaves `focused` None if the goals scroll area is not built yet, so
// the Tick deferred-init retry runs again next frame; once `focused` is
// set, the base marks bFocusInitDone and the retry stops.
// ----------------------------------------------------------------------

function InitFocus()
{
    scrollAccum = 0.0;
    filterIndex = 1;   // button row starts on Add Note
    selNote = None;
    kbdNote = None;
    focusIndex = 0;
    focused = TargetWindow(0);
}

// ----------------------------------------------------------------------
// HandleDPad — cycle focus through the three targets with wrap-around.
// ----------------------------------------------------------------------

function bool HandleDPad(int dx, int dy)
{
    local Window w;
    local int n;

    if (dy == 0)
    {
        // Left/right only matter on the filter button row.
        if (focusIndex == 3 && dx != 0)
        {
            n = NumFilterButtons();
            filterIndex = (filterIndex + dx + n) % n;
            w = FilterButton(filterIndex);
            if (w != None)
                SetFocus(w);
        }
        return true;
    }

    // Notes area: step through the notes first, leave past the edges.
    if (focusIndex == 2 && StepNote(dy))
        return true;
    if (focusIndex == 2)
        SelectNotesArea();

    // Targets wrap around. UScript % keeps the sign of the dividend, so
    // add NUM_TARGETS before the mod to handle dy = -1.
    focusIndex = (focusIndex + dy + NUM_TARGETS) % NUM_TARGETS;
    scrollAccum = 0.0;   // reset accumulator when switching targets

    // Entering the notes area selects the nearest note directly.
    if (focusIndex == 2 && StepNote(dy))
        return true;

    w = TargetWindow(focusIndex);
    if (w != None)
    {
        // Buttons take engine focus (stock highlight); the text areas and
        // the checkbox keep the overlay frame as before.
        if (focusIndex == 3)
            SetFocus(w);
        else
        {
            ParkFocus(PersonaScreenGoals(screen));
            focused = w;
        }
    }
    // else: target window not in the tree yet — focusIndex advanced but
    // `focused` is left on the previous target. TargetWindow returns None
    // only before the screen is fully built; PersonaScreenGoals populates
    // winGoals/winNotes in InitWindow before this controller attaches, so
    // this branch is not expected to be reached during normal navigation.

    class'DXControllerDebug'.static.NavLog(
        "DXC-NAV FOCUS goals idx=" $ string(focusIndex));
    return true;
}

// ----------------------------------------------------------------------
// HandleScroll — R-stick Y scrolls the focused text area only.
// ----------------------------------------------------------------------

function bool HandleScroll(float ry)
{
    local PersonaScreenGoals s;
    local PersonaScrollAreaWindow winScroll;
    local TileWindow target;

    s = PersonaScreenGoals(screen);
    if (s == None)
        return false;

    // Only the text areas scroll; the checkbox (focusIndex 1) does not.
    if (focusIndex == 0)
        target = s.winGoals;
    else if (focusIndex == 2)
        target = s.winNotes;
    else
        return false;

    if (target == None)
        return false;

    if (Abs(ry) < ScrollDeadzone)
    {
        scrollAccum = 0.0;
        return false;
    }

    // Positive ry = stick pushed up = scroll content up = StepUp.
    scrollAccum += ry;
    if (Abs(scrollAccum) < ScrollThreshold)
        return true;

    winScroll = PersonaScrollAreaWindow(target.GetParent().GetParent());
    if (winScroll == None || winScroll.vScale == None)
    {
        scrollAccum = 0.0;
        return false;
    }

    if (scrollAccum > 0.0)
        winScroll.vScale.MoveThumb(MOVETHUMB_StepUp);
    else
        winScroll.vScale.MoveThumb(MOVETHUMB_StepDown);

    scrollAccum = 0.0;
    return true;
}

// ----------------------------------------------------------------------
// HandleActivate — A toggles the checkbox when it is focused.
//
// 200 = IK_Joy1 (A). PressButton() is the same path the keyboard uses
// (CLAUDE.md "Button activation idiom"); on a ToggleWindow it flips the
// toggle and fires the screen's ToggleChanged -> PopulateGoals(). Other
// buttons, and A on a text area, are consumed no-ops.
// ----------------------------------------------------------------------

function bool HandleActivate(byte button)
{
    local PersonaScreenGoals s;

    if (focusIndex == 2)
    {
        if (button == 200)        // A: edit the selected note
            EditNote(selNote);
        else if (button == 202)   // X: new note
            AddNoteAndEdit();
        else if (button == 203)   // Y: delete the selected note
            DeleteSelectedNote();
        return true;
    }
    if (button == 200 && focusIndex == 3)
    {
        // Add Note: create it and open the keyboard on it (as X does).
        // Delete Note acts on the last selected note (the screen's current
        // note); the filters just press.
        if (filterIndex == 1)
            AddNoteAndEdit();
        else if (FilterButton(filterIndex) != None && FilterButton(filterIndex).bIsSensitive)
            FilterButton(filterIndex).PressButton();
        return true;
    }
    if (button == 200 && focusIndex == 1)
    {
        s = PersonaScreenGoals(screen);
        if (s != None && s.chkShowCompletedGoals != None
            && s.chkShowCompletedGoals.bIsSensitive)
            s.chkShowCompletedGoals.PressButton();
    }
    return true;
}

// ----------------------------------------------------------------------
// BuildHints — context-dependent legend, rebuilt each frame.
// ----------------------------------------------------------------------

function BuildHints()
{
    AddHint("dpad", "Switch area");
    if (focusIndex == 1)
        AddHint("a", "Toggle");
    else if (focusIndex == 3)
    {
        if (filterIndex == 0)
            AddHint("a", "Delete note");
        else if (filterIndex == 1)
            AddHint("a", "New note");
        else
            AddHint("a", "Show notes");
    }
    else if (focusIndex == 2)
    {
        if (IsUserNote(selNote))
            AddHint("a", "Edit note");
        AddHint("x", "New note");
        if (selNote != None)
            AddHint("y", "Delete note");
        AddHint("rs", "Scroll");
    }
    else
        AddHint("rs", "Scroll");
    AddHint("lb", "Prev tab");
    AddHint("rb", "Next tab");
    AddHint("b", "Close");
}

defaultproperties
{
    // Three-item focus cycler, not a list — single-press only, so a held
    // D-pad does not spin through targets at the engine key-repeat rate.
    bAllowRepeat=False
}
