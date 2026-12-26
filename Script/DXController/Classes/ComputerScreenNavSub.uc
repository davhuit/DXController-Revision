//=============================================================================
// ComputerScreenNavSub — abstract base for per-screen network-terminal
// sub-controllers. NOT registered with ControllerRootWindow; owned by
// NetworkTerminalNavController, instantiated lazily on first encounter
// of each ComputerScreenX class and cached for the dispatcher's lifetime.
//
// Narrower than MenuNavController: no Attach/Detach (the dispatcher's
// own Attach/Detach lifecycle handles registry concerns), no
// bAllowRepeat / subDialogActive (the dispatcher owns those), no
// HandleScroll/HandleScrollX/HandleTrigger (R-stick + triggers, used by
// the Security screen for analog camera pan/zoom; no-op elsewhere).
//
// GetFocusedRect delegates to MenuNavController.HasStockFocusCue for
// the suppress-frame-on-stock-cued-widgets policy.
//=============================================================================
class ComputerScreenNavSub extends Object abstract;

var ComputerUIWindow screen;
var Window focused;
var int    focusIndex;

var int    checkedRow;      // row last looked up in the notes, see SyncDatavault

function OnEnter(ComputerUIWindow s)
{
    screen = s;
    focused = None;
    focusIndex = -1;
    checkedRow = -1;
}

function OnLeave()
{
    screen = None;
    focused = None;
    focusIndex = -1;
}

// Open the gamepad on-screen keyboard for a text field on this screen.
// Called from sub-controllers' A-on-text-field handlers; `label` is the
// keyboard panel's prompt text (e.g. "ENTER USERNAME").
// startLabel (Revision port): when set, the keyboard legend shows Start
// on its own with that label (login fields: "Confirm", Start moves on).
function OpenKeyboardFor(MenuUIEditWindow field, string label,
                         optional string startLabel)
{
    local ControllerRootWindow root;

    if (field == None || screen == None)
        return;
    root = ControllerRootWindow(screen.GetRootWindow());
    if (root != None)
        root.OpenKeyboard(field, screen, label, "", false, startLabel);
}

// dx/dy in {-1, 0, +1}. Return true to consume.
// Revision port: the on-screen keyboard closed on this screen; reason is
// "B", "Start", "Esc"... Default: nothing.
function KeyboardClosed(string reason)
{
}

function bool HandleDPad(int dx, int dy)
{
    return false;
}

// button is the gamepad byte. Sub-controllers see 200 (A), 202 (X),
// 203 (Y), 209 (R-stick click). The dispatcher intercepts 201 (B),
// 204 (LB), 205 (RB) before delegation.
function bool HandleActivate(byte button)
{
    return false;
}

// Per-frame work, pumped by NetworkTerminalNavController.NavTick with
// the frame delta. Default: nothing. Sub-controllers that need
// per-frame work (failed-login re-sync, analog camera integration)
// override.
function OnTick(float deltaSeconds)
{
}

// R-stick Y-axis (camera pitch on the Security screen). Return true to
// consume. No-op default.
function bool HandleScroll(float v)
{
    return false;
}

// R-stick X-axis (camera yaw on the Security screen). Return true to
// consume. No-op default.
function bool HandleScrollX(float v)
{
    return false;
}

// Analog trigger (camera zoom on the Security screen). side: 0 = LT,
// 1 = RT. Return true to consume. No-op default.
function bool HandleTrigger(int side, float value)
{
    return false;
}

// Zero any cached analog deflection. Called by the dispatcher when the
// active pane leaves Computer and on teardown, so a stale stick value
// can't keep driving the camera. No-op default.
function ClearAxisCache()
{
}

// Contribute screen-specific button-legend hints by calling
// nav.AddHint(...). Return true if hints were added (the dispatcher
// then skips its generic legend), false to fall through. No-op default.
function bool BuildHints(MenuNavController nav)
{
    return false;
}

// Per the design's focus-indicator policy: return false (no frame)
// when focused is a widget whose own focus/selection cue is visible.
// The class registry lives on MenuNavController.HasStockFocusCue —
// called as a cross-class static here because ComputerScreenNavSub
// doesn't inherit from MenuNavController.
// Revision port addition: Revision's Email / Bulletins screens add an "Add to
// datavault" button (not in the original game). A on the list presses it for
// the message on display; the button bar is also reachable with D-pad down.
function bool CanAddToDatavault(MenuUIActionButtonWindow btn)
{
    return btn != None && btn.bIsSensitive;
}

// Revision lets the same bulletin be added again each time it is selected. Greys the button
// out if the text on display is already in the notes. Every frame, looked up once per row.
function SyncDatavault(MenuUIActionButtonWindow btn, int rowId, string shown)
{
    local DeusExRootWindow root;
    local DeusExPlayer p;
    local DeusExNote note;

    if (!CanAddToDatavault(btn) || (rowId == checkedRow) || (shown == ""))
        return;
    checkedRow = rowId;
    root = DeusExRootWindow(screen.GetRootWindow());
    if (root != None)
        p = DeusExPlayer(root.parentPawn);
    if (p == None)
        return;
    for (note = p.FirstNote; note != None; note = note.next)
        if (note.text == shown)
        {
            btn.SetSensitivity(False);
            return;
        }
}

// The button of the bar that is neither a nor b: "Add to datavault" on the
// Email / Bulletins screens, whose other buttons are Logout and Special
// Options. The screens' own btnAddLog must not be named: the Vanilla gameplay
// style's DeusEx.u has no such property, and a direct reference would keep
// this package from loading there.
function MenuUIActionButtonWindow OtherBarButton(
    MenuUIActionButtonBarWindow bar,
    MenuUIActionButtonWindow a,
    MenuUIActionButtonWindow b)
{
    local int i;
    local MenuUIActionButtonWindow btn;

    if (bar == None)
        return None;
    for (i = 0; i < ArrayCount(bar.actionButtons); i++)
    {
        btn = bar.actionButtons[i].btn;
        if (btn != None && btn != a && btn != b)
            return btn;
    }
    return None;
}

// LB (dir -1) / RB (dir +1) on the Computer pane: a sub may use them first
// (return true); otherwise the terminal switches panes as before.
function bool HandleShoulder(int dir)
{
    return false;
}

// Tail of a full terminal legend for subs that own the strip (BuildHints
// returning true). lbLabel / rbLabel: the sub's own use of LB / RB, or ""
// when it passes them on (then the pane-switch label, if another terminal
// pane exists). Ends with B. The terminal controller still appends
// "Y Hack" while hacking is possible.
function AddTerminalTailHints(MenuNavController nav, string lbLabel, string rbLabel)
{
    local NetworkTerminalNavController tn;
    local bool bPanes;

    tn = NetworkTerminalNavController(nav);
    bPanes = tn != None && (tn.IsPanePresent(1) || tn.IsPanePresent(2));
    if (lbLabel != "")
        nav.AddHint("lb", lbLabel);
    else if (bPanes)
        nav.AddHint("lb", "Prev pane");
    if (rbLabel != "")
        nav.AddHint("rb", rbLabel);
    else if (bPanes)
        nav.AddHint("rb", "Next pane");
    nav.AddHint("b", "Back");
}

function bool GetFocusedRect(out float x, out float y, out float w, out float h)
{
    local Window root;
    local float lx, ly;

    if (focused == None || class'MenuNavController'.static.HasStockFocusCue(focused))
        return false;

    root = focused.GetRootWindow();
    lx = 0;
    ly = 0;
    focused.ConvertCoordinates(focused, lx, ly, root, x, y);
    w = focused.width;
    h = focused.height;
    return true;
}

// Atomically write `focused` and sync engine focus to it. Parallel
// to MenuNavController.SetFocus — same body, but lives here because
// ComputerScreenNavSub doesn't inherit from MenuNavController.
function SetFocus(Window w)
{
    focused = w;
    if (w != None && screen != None)
        screen.SetFocusWindow(w);
    else if (screen != None)
        screen.SetFocusWindow(screen);
}

// Drop `focused` and detach engine focus from any button. Use this
// on transitions to non-stock-cued targets (e.g. moving onto a
// camera viewport from a choice row in the security terminal).
function ClearFocus()
{
    focused = None;
    if (screen != None)
        screen.SetFocusWindow(screen);
}
