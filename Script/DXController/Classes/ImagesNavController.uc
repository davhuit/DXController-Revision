//=============================================================================
// ImagesNavController — gamepad navigation for PersonaScreenImages.
//
// PersonaScreenImages presents a PersonaListWindow (lstImages) containing one
// row per DataVaultImage the player carries. Selecting a row fires the screen's
// ListSelectionChanged event, which calls SetImage() to display the chosen
// image on the right panel. No per-row button children exist; all selection
// state is managed by the ListWindow's native row API.
//
// D-pad up/down walks lstImages one row at a time with wrap-around.
//
// Revision port: the notes on the images, which needed the mouse. X adds one:
// a small frame moves over the image (D-pad or either stick), A writes the note
// there with the on-screen keyboard, B gives up. D-pad left/right goes from one
// note of the image to the next; then A edits it and Y deletes it. Without a
// note selected, A is the Show Notes checkbox, and Y deletes the only note, or
// selects one first.
//=============================================================================
class ImagesNavController extends MenuNavController;

const PLACE_STEP   = 8.0;       // D-pad, in pixels of the image
const PLACE_SPEED  = 0.012;     // sticks
const PLACE_MARGIN = 20.0;      // from the right and bottom edges
const PLACE_SIZE   = 14.0;      // larger than a new note's frame, not to mix them up

var bool bPlacing;              // choosing where the new note goes
var float placeX, placeY;       // in the image
var PersonaImageNoteWindow selNote;
var PersonaImageNoteWindow kbdNote;     // open in the on-screen keyboard
var int placeMoves;             // for the log
var bool bFocusLogged;

// ----------------------------------------------------------------------
// InitFocus — select the first image row on attach.
//
// SetRow fires ListSelectionChanged → SetImage, so the right panel
// immediately shows the first image without requiring an extra button press.
// ----------------------------------------------------------------------

function InitFocus()
{
    local PersonaScreenImages s;
    local int firstRowId;

    focused = None;
    focusIndex = 0;
    bPlacing = false;
    selNote = None;
    kbdNote = None;

    s = PersonaScreenImages(screen);
    if (s == None || s.lstImages == None)
        return;                       // screen not built yet — retry next frame
    if (s.lstImages.GetNumRows() <= 0)
        return;                       // list not populated yet — retry next frame

    firstRowId = s.lstImages.IndexToRowId(0);
    // bSelect=True, bClearRows=True → selects and scrolls into view.
    // Fires ListSelectionChanged → SetImage on the screen.
    s.lstImages.SetRow(firstRowId, True, True);

    // List is populated and the first row selected; one-time init done.
    // Without this the Tick retry would re-run InitFocus every frame
    // (focused stays None on list screens) and snap selection to row 0.
    bFocusInitDone = True;
}

// ----------------------------------------------------------------------
// Notes (Revision port)
// ----------------------------------------------------------------------

function PersonaImageWindow ImageWindow()
{
    if (PersonaScreenImages(screen) == None)
        return None;
    return PersonaScreenImages(screen).winImage;
}

// Deleted with its window when the image changes: never use selNote without this.
function bool IsNoteLive(PersonaImageNoteWindow note)
{
    return (note != None) && IsDescendantOf(ImageWindow(), note);
}

// The note after this one (dir 1) or before (-1), None past the ends. From None: the first, or
// the last.
function PersonaImageNoteWindow NextNote(PersonaImageNoteWindow from, int dir)
{
    local Window w;
    local PersonaImageNoteWindow previous;
    local bool bFound;

    if (ImageWindow() == None)
        return None;
    bFound = (from == None);
    // False: the hidden ones too, for A to show them again.
    for (w = ImageWindow().GetBottomChild(False); w != None; w = w.GetHigherSibling(False))
        if (PersonaImageNoteWindow(w) != None)
        {
            if ((dir > 0) && bFound)
                return PersonaImageNoteWindow(w);
            if (w == from)
            {
                if (dir < 0)
                    return previous;
                bFound = true;
            }
            previous = PersonaImageNoteWindow(w);
        }
    if ((dir < 0) && (from == None))
        return previous;
    return None;
}

// No engine focus on a note: its field swallows every key of the pad, see GoalsNavController.
function ParkFocus()
{
    local PersonaScreenImages s;

    s = PersonaScreenImages(screen);
    if ((s != None) && (s.lstImages != None))
        s.SetFocusWindow(s.lstImages);
}

// For the log: what has the focus, and where the frame is.
function LogState(string what)
{
    local string focusName;

    if (ImageWindow() == None)
        return;
    if ((screen != None) && (screen.GetFocusWindow() != None))
        focusName = string(screen.GetFocusWindow().Class);
    Log("DXC-IMAGES " $ what $ " placing=" $ string(bPlacing) $ " x=" $ string(int(placeX))
        $ " y=" $ string(int(placeY)) $ " moves=" $ string(placeMoves) $ " note=" $ string(selNote != None)
        $ " width=" $ string(int(ImageWindow().width)) $ " focus=" $ focusName);
}

// The screen's current note is the one Delete Note acts on.
function SelectNote(PersonaImageNoteWindow note)
{
    selNote = note;
    if (ImageWindow() != None)
        ImageWindow().currentNoteWindow = note;
    ParkFocus();
    if (PersonaScreenImages(screen) != None)
        PersonaScreenImages(screen).EnableButtons();
}

function EditNote(PersonaImageNoteWindow note)
{
    local ControllerRootWindow root;

    root = ControllerRootWindow(screen.GetRootWindow());
    if (root == None)
        return;
    kbdNote = note;
    ParkFocus();
    root.OpenKeyboard(note, screen, "EDIT NOTE", "", true);     // lower case allowed
}

function StartPlacing()
{
    local PersonaScreenImages s;

    s = PersonaScreenImages(screen);
    if ((s == None) || (s.winImage == None) || (s.winImage.GetImage() == None))
        return;
    // It would not be seen.
    if (!s.winImage.bShowNotes)
        s.chkShowNotes.PressButton();
    SelectNote(None);
    placeX = s.winImage.imageSizeX * 0.5;
    placeY = s.winImage.imageSizeY * 0.5;
    placeMoves = 0;
    bFocusLogged = false;
    bPlacing = true;
    LogState("start");
}

function MovePlace(float dx, float dy)
{
    local PersonaImageWindow winImage;

    winImage = ImageWindow();
    if (winImage == None)
        return;
    placeX = FClamp(placeX + dx, 0.0, winImage.imageSizeX - PLACE_MARGIN);
    placeY = FClamp(placeY + dy, 0.0, winImage.imageSizeY - PLACE_MARGIN);
    placeMoves++;
    if (placeMoves == 1)
        LogState("move");
}

// What PersonaImageWindow does when the image is clicked.
function PlaceNote()
{
    local PersonaScreenImages s;
    local DataVaultImageNote note;
    local PersonaImageNoteWindow winNote;

    LogState("place");
    bPlacing = false;
    s = PersonaScreenImages(screen);
    if ((s == None) || (s.winImage == None) || (s.winImage.GetImage() == None))
        return;
    note = s.player.CreateDataVaultImageNoteObject();
    if (note == None)
        return;
    note.posX = int(placeX);
    note.posY = int(placeY);
    note.noteText = "";
    s.winImage.GetImage().AddNote(note);
    winNote = PersonaImageNoteWindow(s.winImage.NewChild(Class'PersonaImageNoteWindow'));
    if (winNote == None)
        return;
    winNote.SetNote(note);
    SelectNote(winNote);
    EditNote(winNote);
}

// None selected: the only note, as the mouse does with the last one used. With several, one is
// only selected, to see which one goes away.
function PressDelete()
{
    local PersonaImageNoteWindow last;

    if (!IsNoteLive(selNote))
    {
        selNote = None;
        if ((ImageWindow() == None) || !ImageWindow().bShowNotes)
            return;
        last = NextNote(None, -1);
        if (last == None)
            return;
        SelectNote(last);
        if (NextNote(last, -1) != None)
            return;
    }
    DeleteSelectedNote();
}

function DeleteSelectedNote()
{
    if (!IsNoteLive(selNote))
        return;
    ImageWindow().currentNoteWindow = selNote;
    PersonaScreenImages(screen).DeleteNote();
    SelectNote(None);
}

// Saved now: the screen only does it when focus leaves the note. An empty one goes away.
function KeyboardClosed()
{
    local PersonaImageNoteWindow note;

    note = kbdNote;
    kbdNote = None;
    LogState("keyboard closed");
    if (!IsNoteLive(note) || (note.GetNote() == None))
        return;
    note.GetNote().noteText = note.GetText();
    if (note.GetText() == "")
    {
        selNote = note;
        DeleteSelectedNote();
    }
}

function NavTick(float deltaSeconds)
{
    if ((selNote != None) && !IsNoteLive(selNote))
        selNote = None;
    // Same as in GoalsNavController: the focus can come back to a note by itself.
    if ((screen != None) && (PersonaImageNoteWindow(screen.GetFocusWindow()) != None)
        && (ControllerRootWindow(screen.GetRootWindow()) != None)
        && (ControllerRootWindow(screen.GetRootWindow()).cursorMode == 0))
    {
        if (!bFocusLogged)
            LogState("focus on a note");
        bFocusLogged = true;
        ParkFocus();
    }
}

// ----------------------------------------------------------------------
// HandleDPad — move list focus up or down, with wrap.
//
// MoveRow(MOVELIST_Down) does nothing when already on the last row, so
// we detect wrap by comparing focusIndex before and after and jumping to
// the opposite end when no movement occurred.
// ----------------------------------------------------------------------

function bool HandleDPad(int dx, int dy)
{
    local PersonaScreenImages s;
    local PersonaImageNoteWindow note;
    local int prevRowId, newRowId, newIndex, numRows;

    if (bPlacing)
    {
        MovePlace(dx * PLACE_STEP, dy * PLACE_STEP);
        return true;
    }

    s = PersonaScreenImages(screen);
    if (s == None || s.lstImages == None)
        return true;

    if (dx != 0)
    {
        if ((s.winImage == None) || !s.winImage.bShowNotes)
            return true;
        if (!IsNoteLive(selNote))
            selNote = None;
        note = NextNote(selNote, dx);
        if (note == None)
            note = NextNote(None, dx);      // around
        SelectNote(note);
        return true;
    }
    if (dy == 0)
        return true;

    numRows = s.lstImages.GetNumRows();
    if (numRows <= 0)
        return true;

    selNote = None;
    prevRowId = s.lstImages.GetFocusRow();

    if (dy > 0)
        s.lstImages.MoveRow(MOVELIST_Down, True, True);
    else
        s.lstImages.MoveRow(MOVELIST_Up, True, True);

    newRowId = s.lstImages.GetFocusRow();

    // If focus didn't move, we're at an edge — wrap to the other end.
    if (newRowId == prevRowId)
    {
        if (dy > 0)
            s.lstImages.MoveRow(MOVELIST_Home, True, True);
        else
            s.lstImages.MoveRow(MOVELIST_End, True, True);

        newRowId = s.lstImages.GetFocusRow();
    }

    newIndex = s.lstImages.RowIdToIndex(newRowId);
    focusIndex = newIndex;
    // focused is not a Window child in this screen; keep it None: the frame
    // is only for the notes, see GetFocusedRect.
    focused = None;

    class'DXControllerDebug'.static.NavLog("DXC-NAV FOCUS images row=" $ string(focusIndex));
    return true;
}

// The right stick moves the new note's place. Up is positive.
function bool HandleScroll(float ry)
{
    if (!bPlacing)
        return false;
    MovePlace(0.0, -ry * PLACE_SPEED);
    return true;
}

function bool HandleScrollX(float rx)
{
    if (!bPlacing)
        return false;
    MovePlace(rx * PLACE_SPEED, 0.0);
    return true;
}

function bool HandleLeftStick(float lx, float ly)
{
    if (!bPlacing)
        return false;
    MovePlace(lx * PLACE_SPEED, -ly * PLACE_SPEED);
    return true;
}

// ----------------------------------------------------------------------
// GetFocusedRect — the place of a new note, or the selected note.
//
// Nothing for the images: lstImages is a native ListWindow; its rows are not
// Window objects, and the list renders its own focus highlight.
// ----------------------------------------------------------------------

function bool GetFocusedRect(out float x, out float y, out float w, out float h)
{
    local PersonaImageWindow winImage;

    winImage = ImageWindow();
    if (winImage == None)
        return false;
    if (bPlacing)
    {
        winImage.ConvertCoordinates(winImage, placeX, placeY, winImage.GetRootWindow(), x, y);
        w = PLACE_SIZE;
        h = PLACE_SIZE;
        return true;
    }
    if (!IsNoteLive(selNote))
        return false;
    selNote.ConvertCoordinates(selNote, 0, 0, selNote.GetRootWindow(), x, y);
    w = selNote.width;
    h = selNote.height;
    return true;
}

// ----------------------------------------------------------------------
// HandleActivate — 200 = IK_Joy1 (A), 202 = X, 203 = Y. All consumed.
// ----------------------------------------------------------------------

function bool HandleActivate(byte button)
{
    local PersonaScreenImages s;

    if (bPlacing)
    {
        if (button == 200)
            PlaceNote();
        return true;
    }
    if (button == 202)
        StartPlacing();
    else if (button == 203)
        PressDelete();
    else if (button == 200)
    {
        if (IsNoteLive(selNote))
            EditNote(selNote);
        else
        {
            s = PersonaScreenImages(screen);
            if ((s != None) && (NextNote(None, 1) != None) && s.chkShowNotes.bIsSensitive)
                s.chkShowNotes.PressButton();
        }
    }
    return true;
}

// B: only gives up the new note.
function bool HandleBack()
{
    if (!bPlacing)
        return false;
    LogState("cancel");
    bPlacing = false;
    return true;
}

function BuildHints()
{
    if (bPlacing)
    {
        AddHint("dpad", "Move");
        AddHint("ls", "Move");
        AddHint("a", "Place");
        AddHint("b", "Cancel");
        return;
    }
    if ((NextNote(None, 1) != None) && ImageWindow().bShowNotes)
        AddHint("dpad", "Choose a note");
    if (IsNoteLive(selNote))
    {
        AddHint("a", "Edit note");
        AddHint("x", "New note");
        AddHint("y", "Delete note");
    }
    else
    {
        if (NextNote(None, 1) != None)
        {
            if (ImageWindow().bShowNotes)
                AddHint("a", "Hide notes");
            else
                AddHint("a", "Show notes");
        }
        if ((ImageWindow() != None) && (ImageWindow().GetImage() != None))
            AddHint("x", "New note");
        if ((NextNote(None, 1) != None) && ImageWindow().bShowNotes)
            AddHint("y", "Delete note");
    }
    AddHint("lb", "Prev tab");
    AddHint("rb", "Next tab");
    AddHint("b", "Close");
}

defaultproperties
{
    bAllowRepeat=True
}
