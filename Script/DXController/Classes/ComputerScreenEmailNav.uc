//=============================================================================
// ComputerScreenEmailNav — sub-controller for ComputerScreenEmail.
//
// Rows: [SortHeaderRow(btnHeaderFrom, btnHeaderSubject), lstEmail,
//        ActionBarRow(btnSpecial?, btnLogout)].
// SortHeaderRow primary: btnHeaderFrom. ActionBarRow primary: btnLogout.
//
// btnHeaderFrom/btnHeaderSubject are MenuUIListHeaderButtonWindow which
// inherits MenuUIBorderButtonWindow → ButtonWindow, so PressButton is
// the standard route and MenuNavController.HasStockFocusCue returns
// true for them (frame suppressed).
//
// winEmail (side panel) auto-updates via vanilla ListSelectionChanged.
//=============================================================================
class ComputerScreenEmailNav extends ComputerScreenNavSub;

const ROW_HEADERS    = 0;
const ROW_LIST       = 1;
const ROW_ACTIONBAR  = 2;
const NUM_ROWS       = 3;

const HEADER_FROM    = 0;
const HEADER_SUBJECT = 1;

// R-stick smooth scroll of the email body (matches LogsNavController).
const ScrollDeadzone  = 10.0;
const ScrollThreshold = 500.0;

var int rowIndex;
var int headerIndex;        // 0 = btnHeaderFrom, 1 = btnHeaderSubject
var int actionBarIndex;
var MenuUIActionButtonWindow barBtns[5];
var int barCount;
var float scrollAccum;

function OnEnter(ComputerUIWindow s)
{
    local ComputerScreenEmail eScr;
    local int firstRowId;

    Super.OnEnter(s);

    eScr = ComputerScreenEmail(s);
    if (eScr == None)
        return;
    if (eScr.btnHeaderFrom == None || eScr.lstEmail == None || eScr.winButtonBar == None)
        return;

    class'ComputerButtonBarNav'.static.CollectButtons(
        eScr.winButtonBar, barBtns, barCount);

    if (eScr.lstEmail.GetNumRows() > 0)
    {
        rowIndex = ROW_LIST;
        focusIndex = 0;
        focused = eScr.lstEmail;
        firstRowId = eScr.lstEmail.IndexToRowId(0);
        eScr.lstEmail.SetRow(firstRowId, True, True);
    }
    else
    {
        // Empty list — land on SortHeaderRow primary (sort headers
        // stay interactable even with nothing to sort).
        rowIndex = ROW_HEADERS;
        headerIndex = HEADER_FROM;
        SetFocus(eScr.btnHeaderFrom);
        focusIndex = ROW_HEADERS;
    }
}

// "Add to datavault", or None (Vanilla gameplay style, or a terminal hacked
// with a low Computer skill).
function MenuUIActionButtonWindow DatavaultButton()
{
    local ComputerScreenEmail eScr;

    eScr = ComputerScreenEmail(screen);
    if (eScr == None)
        return None;
    return OtherBarButton(eScr.winButtonBar, eScr.btnLogout, eScr.btnSpecial);
}

function MoveToHeaders()
{
    local ComputerScreenEmail eScr;
    eScr = ComputerScreenEmail(screen);
    if (eScr == None || eScr.btnHeaderFrom == None)
        return;
    rowIndex = ROW_HEADERS;
    focusIndex = ROW_HEADERS;
    headerIndex = HEADER_FROM;
    SetFocus(eScr.btnHeaderFrom);
}

function MoveToList()
{
    local ComputerScreenEmail eScr;
    local int firstRowId;
    eScr = ComputerScreenEmail(screen);
    if (eScr == None || eScr.lstEmail == None || eScr.lstEmail.GetNumRows() <= 0)
    {
        MoveToActionBar();
        return;
    }
    rowIndex = ROW_LIST;
    focusIndex = 0;
    focused = eScr.lstEmail;
    // Revision port: keep the email on display (returning from the button
    // bar used to jump back to the first email).
    if (eScr.lstEmail.GetFocusRow() == 0 || eScr.lstEmail.GetNumSelectedRows() == 0)
    {
        firstRowId = eScr.lstEmail.IndexToRowId(0);
        eScr.lstEmail.SetRow(firstRowId, True, True);
    }
}

function OnTick(float deltaSeconds)
{
    local ComputerScreenEmail eScr;
    local int rowId;

    eScr = ComputerScreenEmail(screen);
    if ((eScr == None) || (eScr.lstEmail == None) || (eScr.winEmail == None))
        return;
    rowId = eScr.lstEmail.GetFocusRow();
    if (rowId != checkedRow)
        SyncDatavault(DatavaultButton(), rowId, eScr.winEmail.GetText());
}

function MoveToActionBar()
{
    local ComputerScreenEmail eScr;
    eScr = ComputerScreenEmail(screen);
    if (eScr == None)
        return;

    class'ComputerButtonBarNav'.static.CollectButtons(
        eScr.winButtonBar, barBtns, barCount);
    actionBarIndex = class'ComputerButtonBarNav'.static.FindPrimaryIndex(
        eScr.winButtonBar, barBtns, barCount, eScr.ButtonLabelLogout);
    if (actionBarIndex < 0)
        actionBarIndex = 0;
    rowIndex = ROW_ACTIONBAR;
    focusIndex = ROW_ACTIONBAR;
    if (actionBarIndex < barCount)
    {
        SetFocus(barBtns[actionBarIndex]);
    }
}

function bool HandleDPad(int dx, int dy)
{
    local ComputerScreenEmail eScr;
    local int prevRowId, newRowId;

    eScr = ComputerScreenEmail(screen);
    if (eScr == None)
        return true;

    if (dy == 0)
    {
        if (rowIndex == ROW_HEADERS && dx != 0)
        {
            if (dx > 0 && headerIndex == HEADER_FROM)
            {
                headerIndex = HEADER_SUBJECT;
                SetFocus(eScr.btnHeaderSubject);
            }
            else if (dx < 0 && headerIndex == HEADER_SUBJECT)
            {
                headerIndex = HEADER_FROM;
                SetFocus(eScr.btnHeaderFrom);
            }
            return true;
        }
        if (rowIndex == ROW_ACTIONBAR && dx != 0)
        {
            if (dx < 0)
                actionBarIndex = class'ComputerButtonBarNav'.static.MoveLeft(
                    barBtns, barCount, actionBarIndex);
            else
                actionBarIndex = class'ComputerButtonBarNav'.static.MoveRight(
                    barBtns, barCount, actionBarIndex);
            if (actionBarIndex < barCount)
            {
                SetFocus(barBtns[actionBarIndex]);
            }
            return true;
        }
        return true;  // list L/R: no-op
    }

    // Vertical movement.
    if (rowIndex == ROW_HEADERS)
    {
        if (dy > 0)
            MoveToList();
        else
            MoveToActionBar();  // wrap up
        return true;
    }

    if (rowIndex == ROW_LIST && eScr.lstEmail != None)
    {
        prevRowId = eScr.lstEmail.GetFocusRow();
        if (dy > 0)
            eScr.lstEmail.MoveRow(MOVELIST_Down, True, True);
        else
            eScr.lstEmail.MoveRow(MOVELIST_Up, True, True);
        newRowId = eScr.lstEmail.GetFocusRow();
        if (newRowId == prevRowId)
        {
            if (dy > 0)
                MoveToActionBar();
            else
                MoveToHeaders();
        }
        return true;
    }

    if (rowIndex == ROW_ACTIONBAR)
    {
        if (dy < 0)
            MoveToList();
        else
            MoveToHeaders();  // wrap down
        return true;
    }
    return true;
}

function bool HandleActivate(byte button)
{
    if (button != 200)
        return true;

    // A on list row: Revision's "Add to datavault" for the email shown.
    if (rowIndex == ROW_LIST)
    {
        if (CanAddToDatavault(DatavaultButton()))
            DatavaultButton().PressButton();
        return true;
    }

    // Headers + action bar are both button rows: press whatever's focused.
    if (focused != None
        && MenuUIBorderButtonWindow(focused) != None
        && focused.bIsSensitive)
    {
        MenuUIBorderButtonWindow(focused).PressButton();
    }
    return true;
}

function bool GetFocusedRect(out float x, out float y, out float w, out float h)
{
    if (rowIndex == ROW_LIST && focused != None)
        return Super(ComputerScreenNavSub).GetFocusedRect(x, y, w, h);
    return false;  // headers + action bar: buttons — suppress frame
}

// R-stick Y scrolls winEmail's MenuUIScrollAreaWindow (parent's-parent of
// the text window — see CreateEmailViewWindow). Positive ry = stick up =
// content scrolls toward the top = StepUp.
function bool HandleScroll(float ry)
{
    local ComputerScreenEmail eScr;
    local MenuUIScrollAreaWindow winScroll;

    eScr = ComputerScreenEmail(screen);
    if (eScr == None || eScr.winEmail == None)
        return false;

    if (Abs(ry) < ScrollDeadzone)
    {
        scrollAccum = 0.0;
        return false;
    }

    scrollAccum += ry;
    if (Abs(scrollAccum) < ScrollThreshold)
        return true;

    winScroll = MenuUIScrollAreaWindow(eScr.winEmail.GetParent().GetParent());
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

function ClearAxisCache()
{
    scrollAccum = 0.0;
}

// RB: list -> button bar; LB: button bar -> list (selection kept).
// Otherwise pass on (terminal panes).
function bool HandleShoulder(int dir)
{
    if (dir > 0 && rowIndex == ROW_LIST)
    {
        MoveToActionBar();
        return true;
    }
    if (dir < 0 && rowIndex == ROW_ACTIONBAR)
    {
        MoveToList();
        return rowIndex == ROW_LIST;
    }
    return false;
}

function bool BuildHints(MenuNavController nav)
{
    if (rowIndex == ROW_LIST)
    {
        // Own the strip: A reads "Datavault", RB goes to the buttons.
        if (CanAddToDatavault(DatavaultButton()))
            nav.AddHint("a", "Datavault");
        nav.AddHint("rs", "Scroll text");
        AddTerminalTailHints(nav, "", "Buttons");
        return true;
    }
    if (rowIndex == ROW_ACTIONBAR)
    {
        nav.AddHint("a", "Select");
        nav.AddHint("rs", "Scroll text");
        AddTerminalTailHints(nav, "List", "");
        return true;
    }
    nav.AddHint("rs", "Scroll text");
    return false;   // fall through to dispatcher's default strip
}
