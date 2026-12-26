//=============================================================================
// ListScreenNavController — abstract base for list-shape menu screens.
//
// Shared by MenuScreenLoadGame, MenuScreenSaveGame, MenuScreenThemesLoad,
// MenuScreenThemesSave. All four have:
//   - One MenuUIListWindow.
//   - A bottom action button bar with at least one AB_Other-keyed
//     button ("LOAD" or "SAVE"). Load/Save games additionally have
//     a "DELETE" button.
//
// Subclasses override InitListAndButtons() to populate `lst`,
// `primaryBtn`, and (optionally) `secondaryBtn` from their screen-
// specific field names.
//
// D-pad up/down: walk rows via MenuUIListWindow.MoveRow with edge wrap.
// A button:      press primaryBtn  (e.g. Load / Save / Apply Theme).
// X button:      press secondaryBtn if bound (Load/Save Game: Delete).
// Y:             consumed, no-op.
// R-stick:       walks the rows too, faster when pushed further, no wrap.
// LT / RT:       page up / page down (hold to keep going).
//=============================================================================
class ListScreenNavController extends MenuNavController
    abstract;

// Same values as StatsNavController.
const TriggerOn       = 500.0;
const TriggerOff      = 300.0;
const PageFirstDelay  = 0.4;    // seconds before a held trigger repeats
const PageRepeatDelay = 0.15;   // seconds between repeats

const StickOn         = 350.0;  // -1000..1000
const StickSlowDelay  = 0.25;   // seconds between two rows, stick just past StickOn
const StickFastDelay  = 0.07;   // the same, stick fully pushed

var float rowTimer;             // time left before the stick moves again
var int   pageDir;              // -1 = LT held, +1 = RT held, 0 = none
var float pageTimer;            // time left before the next page

var MenuUIListWindow         lst;
var MenuUIActionButtonWindow primaryBtn;
var MenuUIActionButtonWindow secondaryBtn;

// Legend labels, set per subclass in defaultproperties. primaryHintLabel
// is the A-button effect; secondaryHintLabel is the X-button effect, or
// "" when the subclass has no secondaryBtn (Themes Load/Save).
var string primaryHintLabel;
var string secondaryHintLabel;

// Subclasses override to populate lst, primaryBtn, secondaryBtn from
// `screen`. The base class never names a concrete screen type.
function InitListAndButtons();

// InitFocus selects row 0 only if the list is non-empty AND the list
// wasn't already pointed at a row by the screen (e.g., MenuScreenLoadGame
// calls SetFocusWindow(lstGames) but doesn't choose a row — GetFocusRow
// can return -1). We mark `focused = lst` as a sentinel once selection
// succeeds: that stops ControllerRootWindow.Tick from re-calling
// InitFocus every frame (Tick gates on `focused == None`). Without the
// sentinel, Tick would reset the row to 0 on every frame, making D-pad
// navigation appear dead — every press would advance one row, then the
// next Tick would slam it back to 0.
function InitFocus()
{
    InitListAndButtons();
    if (lst == None || lst.GetNumRows() <= 0)
        return;     // not ready yet — Tick will retry

    // Only seed selection if no row is currently focused. If the user
    // (or the screen's own InitWindow) already chose a row, leave it.
    if (lst.GetFocusRow() < 0)
        lst.SetRow(lst.IndexToRowId(0), True, True);

    focused = lst;
    focusIndex = lst.RowIdToIndex(lst.GetFocusRow());
}

function bool HandleDPad(int dx, int dy)
{
    local int prev, cur;

    if (dy == 0 || lst == None || lst.GetNumRows() <= 0)
        return true;

    prev = lst.GetFocusRow();
    if (dy > 0)
        lst.MoveRow(MOVELIST_Down, True, True);
    else
        lst.MoveRow(MOVELIST_Up, True, True);
    cur = lst.GetFocusRow();

    if (cur == prev)        // edge — wrap to the other end
    {
        if (dy > 0)
            lst.MoveRow(MOVELIST_Home, True, True);
        else
            lst.MoveRow(MOVELIST_End, True, True);
    }

    focusIndex = lst.RowIdToIndex(lst.GetFocusRow());
    // Leave `focused` as the sentinel (lst) so Tick doesn't reset us.
    class'DXControllerDebug'.static.NavLog(
        "DXC-NAV FOCUS list row=" $ string(focusIndex));
    return true;
}

function bool HandleActivate(byte button)
{
    // A = IK_Joy1 = 200; X = IK_Joy3 = 202. Literal byte values
    // because EInputKey isn't in scope from Object subclasses
    // (CLAUDE.md "EInputKey is not in scope from controllers").
    if (button == 200 && primaryBtn != None && primaryBtn.bIsSensitive)
    {
        primaryBtn.PressButton();
        return true;
    }
    if (button == 202 && secondaryBtn != None && secondaryBtn.bIsSensitive)
    {
        secondaryBtn.PressButton();
        return true;
    }
    return true;            // consume Y / R-stick
}

function Detach()
{
    rowTimer = 0.0;
    pageDir = 0;
    Super.Detach();
}

// Stick up is positive. The value includes the right stick sensitivity: take it out.
function bool HandleScroll(float ry)
{
    local float push;

    if (lst == None || lst.GetNumRows() <= 0)
        return false;
    ry /= FMax(0.1, Class'ControllerSettings'.Default.StickScaleRight);
    if (Abs(ry) < StickOn)
    {
        rowTimer = 0.0;
        return false;
    }
    if (rowTimer > 0.0)
        return true;
    push = FMin(1.0, (Abs(ry) - StickOn) / (1000.0 - StickOn));
    rowTimer = StickSlowDelay + push * (StickFastDelay - StickSlowDelay);
    if (ry > 0.0)
        lst.MoveRow(MOVELIST_Up, True, True);
    else
        lst.MoveRow(MOVELIST_Down, True, True);
    focusIndex = lst.RowIdToIndex(lst.GetFocusRow());
    return true;
}

function MovePage(int dir)
{
    if (lst == None || lst.GetNumRows() <= 0)
        return;
    if (dir < 0)
        lst.MoveRow(MOVELIST_PageUp, True, True);
    else
        lst.MoveRow(MOVELIST_PageDown, True, True);
    focusIndex = lst.RowIdToIndex(lst.GetFocusRow());
}

// Always returns false: the console still zeroes the gameplay trigger.
function bool HandleTrigger(int side, float value)
{
    local int dir;

    if (side == 0)
        dir = -1;
    else
        dir = 1;

    if (value >= TriggerOn && pageDir != dir)
    {
        pageDir = dir;
        pageTimer = PageFirstDelay;
        MovePage(dir);
    }
    else if (value < TriggerOff && pageDir == dir)
        pageDir = 0;
    return false;
}

function NavTick(float deltaSeconds)
{
    if (rowTimer > 0.0)
        rowTimer -= deltaSeconds;
    if (pageDir == 0)
        return;
    pageTimer -= deltaSeconds;
    if (pageTimer <= 0.0)
    {
        pageTimer = PageRepeatDelay;
        MovePage(pageDir);
    }
}

// Rows aren't Window objects, so the focus overlay can't draw a frame
// around them — the native list draws its own highlight.
function bool GetFocusedRect(out float x, out float y, out float w, out float h)
{
    return false;
}

// A presses primaryBtn, X presses secondaryBtn (when bound). B backs out
// of the menu screen via the root window's Escape synthesis. Labels come
// from the per-subclass defaultproperties.
function BuildHints()
{
    AddHint("a", primaryHintLabel);
    if (secondaryHintLabel != "")
        AddHint("x", secondaryHintLabel);
    AddHint("rs", "Browse");
    AddHint("lt", "Page up");
    AddHint("rt", "Page down");
    AddHint("b", "Back");
}

defaultproperties
{
    bAllowRepeat=True
}
