//=============================================================================
// AugsNavController — augmentation slot grid + Upgrade activation.
//
// Spatial nearest-neighbor for D-pad on the body silhouette, no wrap.
// A toggles the focused aug (via btnActivate). X upgrades (via btnUpgrade).
// Y consumes a biocell (via btnUseCell). R-stick Y scrolls the
// aug-description panel (winInfo).
//
// Slot buttons: PersonaScreenAugmentations.augItems[12] (fixed-size array,
// populated from index 0 upward, trailing entries are None).
// Buttons are direct winClient children; positions come from ConvertCoordinates.
//
// SelectAugmentation on each focus update drives the vanilla selected-
// state highlight on the focused aug slot (PersonaAugmentationItemButton,
// via PersonaItemButton.bSelected → DrawWindow's selection border). The
// MenuFocusOverlay frame is suppressed by the base GetFocusedRect because
// PersonaAugmentationItemButton is in HasStockFocusCue — one indicator,
// not two.
//=============================================================================
class AugsNavController extends MenuNavController;

// Accumulator for R-stick smooth scroll of the aug-description panel
// (winInfo). Same pattern as InvNavController / GoalsNavController.
const ScrollDeadzone  = 10.0;    // raw axis units; ignore small stick deflections
const ScrollThreshold = 500.0;   // accumulated units before one MoveThumb step

var float scrollAccum;

// ---- HumanRev (Revision port) -----------------------------------------------
// In the HumanRev gameplay style this screen shows eight category buttons
// (PersonaAugmentationButton) around the body, plus the light. Each category
// opens a page of its own (PersonaScreenAugmentationsGeneric subclasses) with
// up to 20 augmentations. None of these classes exist in the other styles, so
// they are only tested by name.

var Window targets[32];     // focusable buttons, refilled by CollectTargets
var int    targetCount;
var int    lastCategory;    // category to focus when coming back from its page

function bool IsCategory(Window w)
{
    return w != None && w.IsA('PersonaAugmentationButton');
}

function bool IsCategoryPage()
{
    return screen != None && screen.IsA('PersonaScreenAugmentationsGeneric');
}

function AddTarget(Window w)
{
    if (w == None || targetCount >= ArrayCount(targets))
        return;
    targets[targetCount] = w;
    targetCount++;
}

// Every focusable button of the screen: the augmentations, then the HumanRev
// categories.
function CollectTargets(PersonaScreenAugmentations s)
{
    local Window w;
    local int i, n;

    targetCount = 0;

    // ArrayCount is fixed when the mod is compiled (Normal style: 12), while
    // HumanRev has 20 entries. Its first page only uses one.
    n = ArrayCount(s.augItems);
    if (IsCategoryPage())
        n = 20;
    for (i = 0; i < n; i++)
        AddTarget(s.augItems[i]);

    if (s.winClient == None)
        return;
    w = s.winClient.GetBottomChild();
    while (w != None)
    {
        if (IsCategory(w))
            AddTarget(w);
        w = w.GetHigherSibling();
    }
}

// Focus a button. An augmentation also gets selected, as with a click; a
// category has nothing to select, so the previous selection is dropped.
function FocusTarget(PersonaScreenAugmentations s, Window w)
{
    focused = w;
    if (PersonaAugmentationItemButton(w) != None)
        s.SelectAugmentation(PersonaAugmentationItemButton(w));
    else if (s.selectedAugButton != None)
    {
        s.selectedAugButton.SelectButton(False);
        s.selectedAugButton = None;
        s.selectedAug = None;
        if (s.winInfo != None)
            s.winInfo.Clear();
        s.EnableButtons();
    }
}

// ---- InitFocus -------------------------------------------------------------

function InitFocus()
{
    local PersonaScreenAugmentations s;
    local int i, category, first;

    scrollAccum = 0.0;
    s = PersonaScreenAugmentations(screen);
    if (s == None)
        return;

    CollectTargets(s);
    if (targetCount == 0)
        return;

    // HumanRev's first page: the category last opened.
    first = -1;
    category = 0;
    for (i = 0; i < targetCount; i++)
    {
        if (IsCategory(targets[i]))
        {
            if (first < 0 || category == lastCategory)
                first = i;
            category++;
        }
    }
    if (first < 0)
        first = 0;
    FocusTarget(s, targets[first]);
}

// ---- D-pad navigation (spatial nearest-neighbor, no wrap) ------------------

function bool HandleDPad(int dx, int dy)
{
    local PersonaScreenAugmentations s;
    local Window root, btn, best;
    local float fx, fy, cx, cy, bx, by;
    local float distance, bestDist, weightX, weightY;
    local bool bSkip;
    local int i;

    s = PersonaScreenAugmentations(screen);
    if (s == None || focused == None)
        return true;

    root = focused.GetRootWindow();

    // Compute focused center in root coords.
    focused.ConvertCoordinates(focused, 0, 0, root, fx, fy);
    fx = fx + focused.width  * 0.5;
    fy = fy + focused.height * 0.5;

    // Revision port: HumanRev's pages are grids with gaps. Favour the buttons
    // in line with the D-pad there; with the plain distance, the last button of
    // the Legs page cannot be reached.
    weightX = 1.0;
    weightY = 1.0;
    if (IsCategoryPage() || ControllerRootWindow(root).IsHumanRev())
    {
        if (dx != 0)
            weightY = 4.0;
        else
            weightX = 4.0;
    }

    bestDist = 100000000.0;
    best = None;

    CollectTargets(s);
    for (i = 0; i < targetCount; i++)
    {
        btn = targets[i];
        bSkip = (btn == focused);
        if (!bSkip)
        {
            btn.ConvertCoordinates(btn, 0, 0, root, bx, by);
            cx = bx + btn.width  * 0.5;
            cy = by + btn.height * 0.5;

            // Filter to the requested half-plane.
            if (dx > 0 && cx <= fx) bSkip = true;
            if (!bSkip && dx < 0 && cx >= fx) bSkip = true;
            if (!bSkip && dy > 0 && cy <= fy) bSkip = true;
            if (!bSkip && dy < 0 && cy >= fy) bSkip = true;

            if (!bSkip)
            {
                distance = (cx - fx) * (cx - fx) * weightX
                    + (cy - fy) * (cy - fy) * weightY;
                if (distance < bestDist)
                {
                    bestDist = distance;
                    best = btn;
                }
            }
        }
    }

    if (best != None)
    {
        FocusTarget(s, best);
        class'DXControllerDebug'.static.NavLog("DXC-NAV FOCUS aug=" $ string(best));
    }
    return true;
}

// ---- HumanRev: open a category, go back ------------------------------------

// The screen is replaced by the category's page: return right after.
function OpenCategory(PersonaScreenAugmentations s)
{
    local int i, category;

    CollectTargets(s);
    for (i = 0; i < targetCount; i++)
    {
        if (IsCategory(targets[i]))
        {
            if (targets[i] == focused)
                lastCategory = category;
            category++;
        }
    }
    ButtonWindow(focused).PressButton();
}

// B on a category's page: back to the first page, like its Back button.
function bool HandleBack()
{
    local DeusExRootWindow root;

    if (!IsCategoryPage())
        return false;
    root = DeusExRootWindow(screen.GetRootWindow());
    if (root == None)
        return false;
    root.InvokeUIScreen(Class'DeusEx.PersonaScreenAugmentations');
    return true;
}

// ---- Button activations ----------------------------------------------------

function bool HandleActivate(byte button)
{
    local PersonaScreenAugmentations s;

    s = PersonaScreenAugmentations(screen);
    if (s == None)
        return true;

    if (button == 200)   // A: toggle focused aug via btnActivate.
    {
        if (IsCategory(focused))
        {
            OpenCategory(s);
            return true;
        }
        if (s.btnActivate != None && s.btnActivate.bIsSensitive)
            s.btnActivate.PressButton();
        return true;
    }

    if (button == 202)   // X: upgrade via btnUpgrade.
    {
        if (s.btnUpgrade != None && s.btnUpgrade.bIsSensitive)
            s.btnUpgrade.PressButton();
        return true;
    }

    if (button == 203)   // Y: consume a biocell via btnUseCell.
    {
        if (s.btnUseCell != None && s.btnUseCell.bIsSensitive)
            s.btnUseCell.PressButton();
        return true;
    }

    return true;
}

// ----------------------------------------------------------------------
// HandleScroll — R-stick Y scrolls the aug-description panel (winInfo).
//
// winInfo.winScroll is the PersonaScrollAreaWindow wrapping the
// description text (declared on PersonaInfoWindow). Positive ry = stick
// pushed up = scroll content up = StepUp. Scrolls regardless of which
// aug slot is focused — R-stick has no other role on this screen.
// ----------------------------------------------------------------------

function bool HandleScroll(float ry)
{
    local PersonaScreenAugmentations s;

    s = PersonaScreenAugmentations(screen);
    if (s == None || s.winInfo == None || s.winInfo.winScroll == None)
        return false;

    if (Abs(ry) < ScrollDeadzone)
    {
        scrollAccum = 0.0;
        return false;
    }

    scrollAccum += ry;

    if (Abs(scrollAccum) < ScrollThreshold)
        return true;

    if (s.winInfo.winScroll.vScale == None)
    {
        scrollAccum = 0.0;
        return false;
    }

    if (scrollAccum > 0.0)
        s.winInfo.winScroll.vScale.MoveThumb(MOVETHUMB_StepUp);
    else
        s.winInfo.winScroll.vScale.MoveThumb(MOVETHUMB_StepDown);

    scrollAccum = 0.0;
    return true;
}

function BuildHints()
{
    local PersonaScreenAugmentations s;

    s = PersonaScreenAugmentations(screen);
    if (IsCategory(focused))
        AddHint("a", "Open");
    else
        AddHint("a", "Toggle");
    if (s != None && s.btnUpgrade != None)
        AddHint("x", "Upgrade");
    AddHint("y", "Use Cell");
    if (!IsCategory(focused))
        AddHint("rs", "Scroll info");
    AddHint("lb", "Prev tab");
    AddHint("rb", "Next tab");
    if (IsCategoryPage())
        AddHint("b", "Back");
    else
        AddHint("b", "Close");
}

defaultproperties
{
    bAllowRepeat=False
}
