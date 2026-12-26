//=============================================================================
// ToggleListNavController — Revision port: D-pad navigation for Revision's
// On/Off lists: gameplay modifiers (RevMenuModifiers), item refusal
// (RevMenuScreenItemRefusal) and Lay-D Denton NPCs (RevMenuScreenLayD).
//
// Same shape as the stats screens, so it builds on StatsNavController
// (D-pad up/down rows, LT/RT pages, Y to the action bar and back, right
// stick scrolls). No category arrows here. A on a row presses the screen's
// own "Switch" button. X sorts by value (changed entries first) and back.
//
// These screens act on their `row` variable, set by ListSelectionChanged.
// On opening (and after All True / All False) it can be out of step with
// the highlighted row, and Modifiers shows the description of its first
// unsorted entry (Trenchcoat) instead of the highlighted one. SyncRow()
// tells the screen which row is really highlighted.
//=============================================================================
class ToggleListNavController extends StatsNavController;

var bool bByValue;      // list sorted by value (X) instead of by name

function FindWidgets()
{
    lst = None;
    arrowLeft = None;
    arrowRight = None;
    if (RevMenuCustomOptionsBase(screen) != None)
        lst = RevMenuCustomOptionsBase(screen).lstItems;
    else if (RevMenuScreenItemRefusal(screen) != None)
        lst = RevMenuScreenItemRefusal(screen).lstItems;
    else if (RevMenuScreenLayD(screen) != None)
        lst = RevMenuScreenLayD(screen).lstItems;
}

function SyncRow()
{
    if (lst == None || lst.GetNumRows() <= 0)
        return;
    if (lst.GetFocusRow() < 0)
        lst.SetRow(lst.IndexToRowId(0), True, True);
    screen.ListSelectionChanged(lst, 1, lst.GetFocusRow());
}

// X: sort by value, or back to the screen's own order. By value, the
// entries that differ from the default come first: ON on Modifiers, False
// (refused / absent) on the other two. Auto sort is off meanwhile, so a row
// does not jump away when A switches it.
function ToggleSort()
{
    local int rowId;

    if (lst == None || lst.GetNumRows() <= 0)
        return;
    rowId = lst.GetFocusRow();
    bByValue = !bByValue;
    if (bByValue)
    {
        lst.EnableAutoSort(False);
        if (RevMenuCustomOptionsBase(screen) != None)
        {
            lst.SetSortColumn(1, True);     // "ON" sorts after "OFF"
            lst.AddSortColumn(0, False);
        }
        else
        {
            lst.SetSortColumn(2, False);    // "False" sorts before "True"
            lst.AddSortColumn(0, False);
            lst.AddSortColumn(1, False);
        }
        lst.Sort();
        rowId = lst.IndexToRowId(0);
    }
    else
    {
        lst.SetSortColumn(0, False);
        if (RevMenuCustomOptionsBase(screen) == None)
            lst.AddSortColumn(1, False);
        lst.Sort();
        lst.EnableAutoSort(True);
    }
    lst.SetRow(rowId, True, True);
    SyncRow();
}

function InitFocus()
{
    bByValue = false;
    Super.InitFocus();
    if (lst == None)
        return;
    if (lst.GetNumRows() <= 0)
    {
        focused = None;     // rows not filled in yet — Tick retries
        return;
    }
    SyncRow();
}

function bool HandleActivate(byte button)
{
    local MenuUIActionButtonWindow btnSwitch;

    // 200 = A, 202 = X
    if (button == 202)
    {
        if (!bInActionBar)
            ToggleSort();
        return true;
    }
    if (button == 200)
    {
        SyncRow();
        if (!bInActionBar)
        {
            btnSwitch = class'ActionBarNav'.static.FindByKey(
                MenuUIWindow(screen), "SWITCH");
            if (btnSwitch != None && btnSwitch.bIsSensitive)
                btnSwitch.PressButton();
            return true;
        }
    }
    return Super.HandleActivate(button);
}

function BuildHints()
{
    if (bInActionBar)
    {
        Super.BuildHints();
        return;
    }
    AddHint("dpad", "Browse");
    AddHint("a", "Switch");
    if (bByValue)
        AddHint("x", "Sort by name");
    else
        AddHint("x", "Sort by value");
    AddHint("lt", "Page up");
    AddHint("rt", "Page down");
    AddHint("rs", "Scroll");
    AddHint("y", "Go to buttons");
    AddHint("b", "Back");
}

defaultproperties
{
    bAllowRepeat=True
}
