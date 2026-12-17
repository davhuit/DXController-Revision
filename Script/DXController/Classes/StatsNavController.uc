//=============================================================================
// StatsNavController — Revision port: D-pad navigation for Revision's stats
// screens (Main menu → Stats): RevStatsMenu, RevGlobalStatsMenu,
// RevAchievementsMenu, and RevChallengeMenu (Story/Survival choice).
//
// All four share one shape: a MenuUIListWindow in a scroll area, a pair
// of arrow buttons that switch the category shown (stat type, achievement
// type, difficulty), and the bottom action bar (other stats pages, Back).
//
// List (default state):
//   D-pad up/down   walk the rows; down past the last row enters the bar.
//   D-pad left/right, LB/RB   previous / next category (the arrows).
//   Right stick     scroll the list.
// Action bar:
//   D-pad left/right walks the buttons, A presses, D-pad up back to list.
//=============================================================================
class StatsNavController extends MenuNavController;

const ScrollDeadzone  = 10.0;
const ScrollThreshold = 500.0;

var MenuUIListWindow lst;
var ButtonWindow     arrowLeft;
var ButtonWindow     arrowRight;

var bool                     bInActionBar;
var MenuUIActionButtonWindow actionBtns[5];
var int                      actionBtnCount;
var int                      actionBtnIdx;
var float                    scrollAccum;

// The screen's own fields, by class (they are not on a common parent).
function FindWidgets()
{
    lst = None;
    arrowLeft = None;
    arrowRight = None;
    if (RevStatsMenu(screen) != None)
    {
        lst = RevStatsMenu(screen).lstStats;
        arrowLeft = RevStatsMenu(screen).btnLeftArrow;
        arrowRight = RevStatsMenu(screen).btnRightArrow;
    }
    else if (RevGlobalStatsMenu(screen) != None)
    {
        lst = RevGlobalStatsMenu(screen).lstStats;
        arrowLeft = RevGlobalStatsMenu(screen).btnLeftArrow;
        arrowRight = RevGlobalStatsMenu(screen).btnRightArrow;
    }
    else if (RevAchievementsMenu(screen) != None)
    {
        lst = RevAchievementsMenu(screen).lstAchievements;
        arrowLeft = RevAchievementsMenu(screen).btnLeftArrow;
        arrowRight = RevAchievementsMenu(screen).btnRightArrow;
    }
    else if (RevChallengeMenu(screen) != None)
    {
        lst = RevChallengeMenu(screen).lstChallenges;
        arrowLeft = RevChallengeMenu(screen).btnLeftArrow;
        arrowRight = RevChallengeMenu(screen).btnRightArrow;
    }
}

function InitFocus()
{
    bInActionBar = false;
    scrollAccum = 0.0;
    FindWidgets();
    if (lst == None)
        return;     // widgets not built yet — Tick retries
    if (lst.GetNumRows() > 0 && lst.GetFocusRow() < 0)
        lst.SetRow(lst.IndexToRowId(0), True, True);
    focused = lst;
}

function PressArrow(int dir)
{
    if (dir < 0 && arrowLeft != None && arrowLeft.bIsSensitive)
        arrowLeft.PressButton();
    else if (dir > 0 && arrowRight != None && arrowRight.bIsSensitive)
        arrowRight.PressButton();
}

function bool EnterActionBar()
{
    local int primaryIdx;

    class'ActionBarNav'.static.CollectButtons(
        MenuUIWindow(screen), actionBtns, actionBtnCount);
    if (actionBtnCount == 0)
        return false;
    primaryIdx = class'ActionBarNav'.static.FindPrimaryIndex(
        MenuUIWindow(screen), actionBtns, actionBtnCount);
    if (primaryIdx < 0)
        primaryIdx = 0;
    bInActionBar = true;
    actionBtnIdx = primaryIdx;
    SetFocus(actionBtns[actionBtnIdx]);
    return true;
}

function LeaveActionBar()
{
    bInActionBar = false;
    ClearFocus();
    focused = lst;
}

function bool HandleDPad(int dx, int dy)
{
    local int prev;

    if (lst == None)
        FindWidgets();

    if (bInActionBar)
    {
        if (dx < 0)
            actionBtnIdx = class'ActionBarNav'.static.MoveLeft(actionBtns, actionBtnCount, actionBtnIdx);
        else if (dx > 0)
            actionBtnIdx = class'ActionBarNav'.static.MoveRight(actionBtns, actionBtnCount, actionBtnIdx);
        if (dx != 0 && actionBtnIdx >= 0 && actionBtnIdx < actionBtnCount)
            SetFocus(actionBtns[actionBtnIdx]);
        if (dy < 0 && lst != None)
            LeaveActionBar();
        return true;
    }

    if (dx != 0)
    {
        PressArrow(dx);
        return true;
    }
    if (dy == 0)
        return true;

    if (lst == None || lst.GetNumRows() <= 0)
    {
        if (dy > 0)
            EnterActionBar();
        return true;
    }

    prev = lst.GetFocusRow();
    if (dy > 0)
        lst.MoveRow(MOVELIST_Down, True, True);
    else
        lst.MoveRow(MOVELIST_Up, True, True);
    if (lst.GetFocusRow() == prev && dy > 0)
        EnterActionBar();
    return true;
}

function bool HandleActivate(byte button)
{
    // 200 = A, 204 = LB, 205 = RB (literal bytes: EInputKey is not in
    // scope from controllers).
    if (button == 204 || button == 205)
    {
        if (!bInActionBar && button == 204)
            PressArrow(-1);
        else if (!bInActionBar)
            PressArrow(1);
        return true;
    }
    if (button == 200 && bInActionBar && actionBtnIdx >= 0
        && actionBtnIdx < actionBtnCount && actionBtns[actionBtnIdx] != None
        && actionBtns[actionBtnIdx].bIsSensitive)
        actionBtns[actionBtnIdx].PressButton();
    return true;
}

function bool HandleScroll(float ry)
{
    local ScrollAreaWindow winScroll;

    if (lst == None || bInActionBar)
        return false;
    if (Abs(ry) < ScrollDeadzone)
    {
        scrollAccum = 0.0;
        return false;
    }
    scrollAccum += ry;
    if (Abs(scrollAccum) < ScrollThreshold)
        return true;
    winScroll = ScrollAreaWindow(lst.GetParent().GetParent());
    if (winScroll != None && winScroll.vScale != None)
    {
        if (scrollAccum > 0.0)
            winScroll.vScale.MoveThumb(MOVETHUMB_StepUp);
        else
            winScroll.vScale.MoveThumb(MOVETHUMB_StepDown);
    }
    scrollAccum = 0.0;
    return true;
}

// Rows draw their own highlight; buttons have their stock cue.
function bool GetFocusedRect(out float x, out float y, out float w, out float h)
{
    return false;
}

function BuildHints()
{
    if (bInActionBar)
        AddHint("a", "Select");
    else
    {
        AddHint("dpad", "Browse");
        if (arrowLeft != None || arrowRight != None)
        {
            AddHint("lb", "Prev category");
            AddHint("rb", "Next category");
        }
        AddHint("rs", "Scroll");
    }
    AddHint("b", "Back");
}

defaultproperties
{
    bAllowRepeat=True
}
