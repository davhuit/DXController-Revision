//=============================================================================
// AugInstallNavController — MedBot aug installation screen navigation.
//
// The MedBot aug-install screen (HUDMedBotAddAugsScreen) shows a scrolling
// list of available aug cannisters, each row (HUDMedBotAugCanWindow) holding
// two HUDMedBotAugItemButton slots — col 0 = btnAug1 (left), col 1 = btnAug2
// (right) — for the two mutually-exclusive augs in that cannister.
// Navigation:
//
//   D-pad up/down : move row, preserve column. Each focus change calls
//                   SelectAugmentation, so the focused canister is always
//                   the one Install would commit. Wraps within rowCount.
//   D-pad left/right : switch column (left = col 0, right = col 1) within
//                   the current row. Further left: the Health tab. Further
//                   right: the Exit button (Revision port).
//   A             : press the Install button (if sensitive) to install the
//                   focused aug. Matches the heal screen, where A also
//                   commits the screen's single action.
//   B / Back      : close the screen (handled upstream by ControllerRootWindow).
//
// Button collection happens at Attach time and again after every
// in-place rebuild of the canister tree: stock InstallAugmentation
// destroys the installed row, then PopulateAugCanList destroys and
// recreates every remaining row — with NO top-window change, so no
// re-attach. All cached button pointers dangle after that, and UE1's
// freed-slot reuse can make a stale pointer alias one of the NEW
// buttons, so probing cached pointers (GetClientObject etc.) can
// neither detect the rebuild nor be done safely at all (it is itself
// a dangling dereference — the medbot crash class). The rebuild is
// instead detected by event: OnScreenDescendantAdded/Removed mark the
// list dirty when a HUDMedBotAugCanWindow enters or leaves the tree,
// and RefreshIfDirty re-collects from the live tree and re-homes
// focus at the next use (NavTick / HandleDPad / HandleActivate).
//
// Selection-cue migration: HUDMedBotAugItemButton extends PersonaItemButton,
// which paints a bright colSelectionBorder when bSelected is true (and the
// subclass adds a dim unselected outline of its own). HUDMedBotAddAugsScreen
// .SelectAugmentation drives that bSelected state via SelectButton(True/False)
// on the focused/previous button, so the per-button vanilla cue is reliable.
// Every focused = … site in this controller (InitFocus, RefreshIfDirty,
// HandleDPad) is paired with a SelectAugmentation call, so the cue tracks
// focus without drift. HUDMedBotAugItemButton is therefore registered in
// MenuNavController.HasStockFocusCue and the overlay frame stays off here.
//
// Edge case: HUDMedBotAddAugsScreen.SelectAugmentation bails without
// painting bSelected when the focused canister's aug is already
// installed (bHasIt) or its slot is full (bSlotFull). The
// GetFocusedRect override below catches that case and re-enables the
// overlay frame so the gamepad cursor is still visible — same shape as
// InvNavController's ModApply fix.
//=============================================================================
class AugInstallNavController extends MenuNavController;

// Per-row left/right slots. Each HUDMedBotAugCanWindow always populates
// both btnAug1 and btnAug2 (HUDMedBotAugCanWindow.SetCan fills them with
// augCan.GetAugmentation(0) and GetAugmentation(1)), so col 1 is reliably
// present whenever col 0 is. 16 rows covers a typical run (canister count
// caps well below).
var HUDMedBotAugItemButton augRow1[16];     // col 0 — left
var HUDMedBotAugItemButton augRow2[16];     // col 1 — right
var int                    rowCount;

// (row, col) of the currently-focused canister. col 0 = left (btnAug1),
// col 1 = right (btnAug2). focused mirrors ColButton(focusRow, focusCol).
var int focusRow;
var int focusCol;

// Set by the OnScreenDescendant hooks when a HUDMedBotAugCanWindow
// enters or leaves the tree (= PopulateAugCanList rebuilt the list).
// While set, augRow1/augRow2 and focused must not be dereferenced;
// RefreshIfDirty re-collects and clears it.
var bool bListDirty;

// Revision port: true while the focus is on the Exit button of the bar at
// the top of the window (Health - Augmentations - Exit).
var bool bOnExit;

// ---- Replacing an installed augmentation (Revision port) -------------------
// Installing over a full slot (Shifter and BioMod gameplay styles, or the
// matching modifier in the Normal style) only arms the screen's
// bInstallPending flag: the installed augmentation to give up must then be
// clicked on the body picture. While the flag is set, subDialogActive is
// 'Replace' and the D-pad walks those buttons: A replaces, B cancels.
//
// The flag is read and written by name: the HumanRev style's DeusEx.u has no
// such property, and a direct reference would keep this package from loading.
var int replaceIdx;     // index in the screen's augItems[]

function bool InstallPending()
{
    return screen != None
        && screen.GetPropertyText("bInstallPending") ~= "True";
}

// augItems[i] if it can be given up for the selected augmentation.
function PersonaAugmentationItemButton ReplaceButton(int i)
{
    local HUDMedBotAddAugsScreen s;
    local PersonaAugmentationItemButton btn;
    local Augmentation anAug;

    s = HUDMedBotAddAugsScreen(screen);
    if (s == None || s.selectedAug == None || i < 0 || i >= ArrayCount(s.augItems))
        return None;
    btn = s.augItems[i];
    // The screen does not clear the entries of the buttons it destroys.
    if (btn == None || !IsDescendantOf(screen, btn))
        return None;
    anAug = Augmentation(btn.GetClientObject());
    if (anAug == None || !anAug.bHasIt
        || anAug.AugmentationLocation != s.selectedAug.AugmentationLocation)
        return None;
    return btn;
}

// Next candidate from replaceIdx in the given direction, wrapping.
function StepReplace(int step)
{
    local HUDMedBotAddAugsScreen s;
    local int i, n, count;

    s = HUDMedBotAddAugsScreen(screen);
    if (s == None)
        return;
    count = ArrayCount(s.augItems);
    n = replaceIdx;
    for (i = 0; i < count; i++)
    {
        n = (n + step + count) % count;
        if (ReplaceButton(n) != None)
        {
            replaceIdx = n;
            // Not SelectAugmentation: it would drop the cannister's choice.
            focused = ReplaceButton(n);
            return;
        }
    }
}

function BeginReplace()
{
    replaceIdx = -1;
    StepReplace(+1);
    if (replaceIdx < 0)
        return;
    subDialogActive = 'Replace';
    class'DXControllerDebug'.static.NavLog(
        "DXC-NAV AugInstall replace begin idx=" $ string(replaceIdx));
}

function EndReplace()
{
    subDialogActive = '';
    // After a replacement the cannister list was rebuilt and RefreshIfDirty
    // has already focused it again; after a cancel, go back to it here.
    if (focused == None || HUDMedBotAugItemButton(focused) == None)
        focused = ColButton(focusRow, focusCol);
    class'DXControllerDebug'.static.NavLog("DXC-NAV AugInstall replace end");
}

function EnterExit()
{
    if (MedBotExitButton() == None)
        return;
    bOnExit = true;
    // With no cannister nothing was focused yet, and the root's Tick would
    // run InitFocus again and drop this focus.
    bFocusInitDone = true;
    SetFocus(MedBotExitButton());
}

// Back from Exit to the augmentation that was focused, if any.
function LeaveExit()
{
    bOnExit = false;
    ClearFocus();
    focused = ColButton(focusRow, focusCol);
}

// ---- Attach / InitFocus ----------------------------------------------------

function HUDMedBotAugItemButton ColButton(int row, int col)
{
    if (row < 0 || row >= rowCount)
        return None;
    if (col == 0)
        return augRow1[row];
    return augRow2[row];
}

function CollectAugButtons()
{
    local HUDMedBotAddAugsScreen s;
    local Window rowWin;
    local HUDMedBotAugCanWindow row;
    local int i;

    rowCount = 0;
    for (i = 0; i < ArrayCount(augRow1); i++)
    {
        augRow1[i] = None;
        augRow2[i] = None;
    }

    s = HUDMedBotAddAugsScreen(screen);
    if (s == None || s.winAugsTile == None)
        return;

    // Walk TileWindow children — each is a HUDMedBotAugCanWindow.
    // GetBottomChild returns the first-created (visually topmost) child;
    // GetHigherSibling walks toward later-created rows.  This matches the
    // visual top-to-bottom order of the cannister list.
    rowWin = s.winAugsTile.GetBottomChild();
    while (rowWin != None && rowCount < ArrayCount(augRow1))
    {
        row = HUDMedBotAugCanWindow(rowWin);
        if (row != None && row.btnAug1 != None
                && row.btnAug1.GetClientObject() != None)
        {
            augRow1[rowCount] = row.btnAug1;
            // btnAug2 is the paired slot — always present alongside btnAug1
            // for real canisters. Tolerate a missing client object defensively
            // (col 1 is then treated as empty for that row).
            if (row.btnAug2 != None && row.btnAug2.GetClientObject() != None)
                augRow2[rowCount] = row.btnAug2;
            rowCount++;
        }
        rowWin = rowWin.GetHigherSibling();
    }

    bListDirty = false;

    class'DXControllerDebug'.static.NavLog(
        "DXC-NAV AugInstall collected rows=" $ string(rowCount));
}

// ---- In-place rebuild detection --------------------------------------------
// PopulateAugCanList rebuilds the canister tree without any top-window
// change. Cached pointers dangle (and may alias the NEW windows via
// freed-slot reuse), so the rebuild can only be detected by event — see
// the header comment. The hooks just mark dirty: they fire mid-
// PopulateAugCanList, before SetCannister fills the new buttons' client
// objects, so collecting synchronously here would find nothing.

function MarkListDirty()
{
    bListDirty = true;
    // `focused` may already dangle — or alias a newly created window in
    // a reused slot. Drop it now so nothing (GetFocusedRect, the root
    // Tick liveness check) dereferences it before the deferred
    // re-collect runs.
    focused = None;
}

function OnScreenDescendantAdded(Window descendant)
{
    // HUDMedBotAugCanWindow only ever exists under our screen's
    // canister tile, so the class check alone identifies a rebuild.
    if (HUDMedBotAugCanWindow(descendant) != None)
        MarkListDirty();
}

function OnScreenDescendantRemoved(Window descendant)
{
    // Removal is the load-bearing edge: installing the LAST canister
    // destroys rows but adds none (PopulateAugCanList shows the
    // "no cans" text instead), so the Added hook alone would miss it.
    if (HUDMedBotAugCanWindow(descendant) != None)
        MarkListDirty();
}

// Re-collect from the live tree after a marked rebuild, then re-home
// focus to the same (row, col) clamped to the new list. Re-runs
// SelectAugmentation so the vanilla selection cue, the info window and
// the Install button's sensitivity all track the re-homed focus (stock
// InstallAugmentation cleared selectedAugButton).
function RefreshIfDirty()
{
    local HUDMedBotAugItemButton btn;

    if (!bListDirty)
        return;

    CollectAugButtons();    // clears bListDirty

    focused = None;
    if (rowCount == 0)
    {
        focusRow = -1;
        focusCol = 0;
        return;
    }

    if (focusRow < 0)
        focusRow = 0;
    else if (focusRow >= rowCount)
        focusRow = rowCount - 1;

    btn = ColButton(focusRow, focusCol);
    if (btn == None)
    {
        focusCol = 0;
        btn = ColButton(focusRow, 0);
    }
    if (btn != None)
    {
        focused = btn;
        HUDMedBotAddAugsScreen(screen).SelectAugmentation(btn);
        class'DXControllerDebug'.static.NavLog(
            "DXC-NAV AugInstall focus rehome row=" $ string(focusRow)
                $ " col=" $ string(focusCol));
    }
}

// Deferred re-collect runs here, every frame the controller is active.
// Root Tick pumps NavTick before MenuFocusOverlay draws, so the frame
// after a rebuild already renders against fresh pointers. HandleDPad /
// HandleActivate also refresh on entry in case a press is processed
// before the next Tick.
function NavTick(float deltaSeconds)
{
    RefreshIfDirty();
    if (subDialogActive == 'Replace')
    {
        if (!InstallPending())
            EndReplace();
    }
    else if (InstallPending())
        BeginReplace();
}

// Override the base policy when the vanilla cue isn't painted. The
// stock `HUDMedBotAddAugsScreen.SelectAugmentation` bails out without
// calling SelectButton(True) on canisters whose aug is already
// installed (bHasIt) or whose slot is full (bSlotFull). When that
// happens, `focused.bSelected` stays False — meaning the
// PersonaItemButton border isn't drawn, and the controller would have
// no visible cursor (only the dim unselected outline shared by every
// other canister). Force the overlay frame back on as the cursor
// indicator in that case. Outside this corner, fall through to the
// base policy (which suppresses the frame because
// HUDMedBotAugItemButton is in HasStockFocusCue from Task C4).
function bool GetFocusedRect(out float x, out float y, out float w, out float h)
{
    local Window root;
    local float lx, ly;
    local PersonaItemButton btn;

    if (!IsFocusedLive())
        return false;

    btn = PersonaItemButton(focused);
    if (btn != None && !btn.bSelected)
    {
        root = focused.GetRootWindow();
        lx = 0;
        ly = 0;
        focused.ConvertCoordinates(focused, lx, ly, root, x, y);
        w = focused.width;
        h = focused.height;
        return true;
    }

    return Super.GetFocusedRect(x, y, w, h);
}

function InitFocus()
{
    local HUDMedBotAugItemButton btn;

    // screen is set by the base Attach before InitFocus is called.
    CollectAugButtons();

    focusRow = -1;
    focusCol = 0;
    focused  = None;
    bOnExit  = false;

    if (rowCount == 0)
        return;

    focusRow = 0;
    focusCol = 0;
    btn      = ColButton(0, 0);
    if (btn != None)
    {
        focused = btn;
        // Pre-select the first button so the install screen shows info.
        HUDMedBotAddAugsScreen(screen).SelectAugmentation(btn);
        class'DXControllerDebug'.static.NavLog(
            "DXC-NAV AugInstall focus init row=0 col=0");
    }
}

// ---- D-pad navigation ------------------------------------------------------

function bool HandleDPad(int dx, int dy)
{
    local int newRow, newCol;
    local HUDMedBotAugItemButton btn;

    RefreshIfDirty();
    if (subDialogActive == 'Replace')
    {
        if (dx > 0 || dy > 0)
            StepReplace(+1);
        else if (dx < 0 || dy < 0)
            StepReplace(-1);
        return true;
    }
    if (bOnExit)
    {
        if (dx < 0)
            LeaveExit();
        return true;
    }
    if (rowCount == 0)
    {
        // Revision port: no cannister, only the bar at the top.
        if (dx < 0)
            SwitchMedBotTab();
        else if (dx > 0)
            EnterExit();
        return true;
    }

    if (dy != 0)
    {
        // Up/down: change row, preserve column. Wrap within rowCount.
        if (dy > 0)
            newRow = (focusRow + 1) % rowCount;
        else
            newRow = (focusRow - 1 + rowCount) % rowCount;
        newCol = focusCol;
        btn = ColButton(newRow, newCol);
        if (btn == None)
        {
            // Target column is empty in this row (defensive — pairs are
            // normally always present). Fall back to col 0.
            btn = ColButton(newRow, 0);
            if (btn != None)
                newCol = 0;
        }
    }
    else if (dx != 0)
    {
        // Left/right: pick the column directly. No wrap (only two slots).
        // Revision port: pushing further on the same side follows the bar at
        // the top: Health on the left, Exit on the right.
        if (dx > 0)
            newCol = 1;
        else
            newCol = 0;
        newRow = focusRow;
        if (newCol == focusCol)
        {
            // already on that side
            if (dx < 0)
                SwitchMedBotTab();
            else
                EnterExit();
            return true;
        }
        btn = ColButton(newRow, newCol);
        if (btn == None)
        {
            // target column empty (defensive)
            if (dx > 0)
                EnterExit();
            return true;
        }
    }
    else
    {
        return true;
    }

    if (btn == None)
        return true;

    focusRow = newRow;
    focusCol = newCol;
    focused  = btn;
    HUDMedBotAddAugsScreen(screen).SelectAugmentation(btn);
    class'DXControllerDebug'.static.NavLog(
        "DXC-NAV AugInstall focus row=" $ string(newRow)
            $ " col=" $ string(newCol));
    return true;
}

// ---- Button activations ----------------------------------------------------

function bool HandleActivate(byte button)
{
    local HUDMedBotAddAugsScreen s;

    RefreshIfDirty();
    s = HUDMedBotAddAugsScreen(screen);
    if (s == None)
        return true;

    // A (IK_Joy1 = 0xC8 = 200): install the focused aug. D-pad already
    // pre-selected it via SelectAugmentation, so btnInstall is sensitive
    // whenever the focused canister is installable.
    if (subDialogActive == 'Replace')
    {
        // A: give up the focused augmentation, like a click on it.
        // B (IK_Joy2 = 201): cancel. NavTick ends the mode in both cases.
        if (button == 200 && ReplaceButton(replaceIdx) != None)
            ReplaceButton(replaceIdx).PressButton();
        else if (button == 201)
            s.SetPropertyText("bInstallPending", "False");
        return true;
    }
    if (button == 200 && bOnExit)
    {
        // Revision port: closes the window.
        if (MedBotExitButton() != None)
            MedBotExitButton().PressButton();
        return true;
    }
    if (button == 200)
    {
        if (s.btnInstall != None && s.btnInstall.bIsSensitive)
        {
            s.btnInstall.PressButton();
            class'DXControllerDebug'.static.NavLog("DXC-NAV AugInstall install");
        }
        return true;
    }

    // X (IK_Joy3 = 0xCA = 202) / Y (IK_Joy4 = 0xCB = 203) /
    // R-stick click (IK_Joy10 = 0xD1 = 209): no-op.
    return true;
}

function BuildHints()
{
    if (subDialogActive == 'Replace')
    {
        AddHint("dpad", "Choose");
        AddHint("a", "Replace");
        AddHint("b", "Cancel");
        return;
    }
    if (bOnExit)
        AddHint("a", "Select");
    else
        AddHint("a", "Install");
    AddMedBotTabHints();
    AddHint("b", "Close");
}

defaultproperties
{
    bAllowRepeat=False
}
