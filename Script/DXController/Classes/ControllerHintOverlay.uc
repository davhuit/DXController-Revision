//=============================================================================
// ControllerHintOverlay — draws the on-screen controller-button legend
// for whichever menu screen is on top.
//
// Sibling of MenuFocusOverlay: a child of ControllerRootWindow that
// each frame pulls the active nav controller's hint set and renders it
// as a centred strip near the bottom of the active screen. Like
// MenuFocusOverlay it is purely a read/draw consumer — it triggers no
// reconfigure / select / press (forbidden during draw in UE1).
//
// Each frame: ResetHints() + BuildHints() on the active controller,
// then draw entries 0..hintCount-1. Draws nothing in mouse mode, while
// the on-screen keyboard is open (it draws its own footer), when there
// is no active controller, or when the controller declared no hints
// (the inherited no-op BuildHints default).
//=============================================================================
class ControllerHintOverlay extends HUDBaseWindow;

const HINT_GAP     = 20.0;   // gap between adjacent hints
const STRIP_PADX   = 12.0;   // horizontal padding inside the veil
const STRIP_PADY   = 6.0;    // vertical padding inside the veil
const STRIP_H      = 16.0;   // hint row height (== ControllerButtonHint.ICON_SIZE)
const STRIP_THIN   = 3.0;    // same as STRIP_PADY, inside a screen (AvoidScreen)
const STRIP_MARGIN = 8.0;    // gap below the active screen's bottom edge

event DrawWindow(GC gc)
{
    local ControllerRootWindow root;
    local MenuNavController nav;
    local int i, n;
    local float totalW, startX, y;
    local float sx, sy, sw, sh;
    local float fx;
    local float padY;
    local float gx, gy;
    local string gid;
    local Texture gtex;
    local Color white;

    Super.DrawWindow(gc);

    root = ControllerRootWindow(GetRootWindow());
    if (root == None)
        return;
    if (root.cursorMode != root.CM_Gamepad)
        return;
    if (root.keyboard != None && root.keyboard.bOpen)
        return;

    nav = root.activeNav;
    if (nav == None)
    {
        if (root.IsScopeZoomActive())
            DrawScopeHints(gc);
        return;
    }

    // Inline glyph next to a widget (independent of the legend strip).
    if (nav.GetInlineGlyph(gx, gy, gid))
    {
        gtex = class'ControllerButtonHint'.static.GetButtonTexture(gid);
        if (gtex != None)
        {
            white = MakeColor(255, 255, 255, 255);
            gc.SetStyle(DSTY_Masked);
            gc.SetTileColor(white);
            // 16 = ControllerButtonHint.ICON_SIZE, 64 = ICON_SRC.
            gc.DrawStretchedTexture(gx, gy, 16.0, 16.0,
                0, 0, 64.0, 64.0, gtex);
        }
    }

    nav.ResetHints();
    nav.BuildHints();
    n = nav.hintCount;
    if (n <= 0)
        return;

    // Total width of the hint row (hints + inter-hint gaps).
    totalW = 0.0;
    for (i = 0; i < n; i++)
    {
        totalW += class'ControllerButtonHint'.static.MeasureHint(
            gc, nav.hintIds[i], nav.hintLabels[i]);
        if (i < n - 1)
            totalW += HINT_GAP;
    }

    padY = STRIP_PADY;

    // Placement: BottomCenter (default) centres the strip at the active
    // screen's bottom edge; ScreenTopRight pins it to the viewport's
    // top-right corner, independent of the active screen's bounds.
    if (nav.hintPlacement == 'ScreenTopRight')
    {
        // Right edge of the veil (startX + totalW + STRIP_PADX) sits
        // STRIP_MARGIN in from the viewport's right edge.
        startX = width - totalW - STRIP_PADX - STRIP_MARGIN;
        if (startX < STRIP_PADX)
            startX = STRIP_PADX;
        // Top of the veil (y - STRIP_PADY) sits STRIP_MARGIN below the
        // viewport's top edge.
        y = STRIP_MARGIN + STRIP_PADY;
    }
    else
    {
        y = ResolveStripY(nav);

        // Centred; clamp the start so an over-wide strip left-aligns
        // rather than starting off-screen.
        startX = (width - totalW) * 0.5;
        if (startX < STRIP_PADX)
            startX = STRIP_PADX;
        AvoidScreen(nav, totalW, startX, y, padY);
    }

    // Two-pass dark veil so the legend stays readable over any
    // background — see OnScreenKeyboardWindow's panel and the CLAUDE.md
    // "no GC blend style gives a uniform translucent fill" quirk.
    // Modulate the scene toward black, then add a flat dark floor.
    sx = startX - STRIP_PADX;
    sy = y - padY;
    sw = totalW + 2.0 * STRIP_PADX;
    sh = STRIP_H + 2.0 * padY;
    // (Modulated draws ignore the GC tile colour — the texel value of
    // the Veil texture, flat 32 = x0.25, carries the strength.)
    gc.SetStyle(DSTY_Modulated);
    gc.DrawPattern(sx, sy, sw, sh, 0, 0, Texture'DXController.Veil');
    gc.SetStyle(DSTY_Translucent);
    gc.SetTileColor(MakeColor(26, 26, 26, 255));
    gc.DrawPattern(sx, sy, sw, sh, 0, 0, Texture'Solid');

    // Hints left-to-right. DrawHint returns the x just past the label.
    fx = startX;
    for (i = 0; i < n; i++)
    {
        fx = class'ControllerButtonHint'.static.DrawHint(
            gc, fx, y, nav.hintIds[i], nav.hintLabels[i]);
        if (i < n - 1)
            fx += HINT_GAP;
    }
}

// Revision port: zoom legend while aiming with the sniper rifle.
function DrawScopeHints(GC gc)
{
    local float w, x, y;

    w = class'ControllerButtonHint'.static.MeasureHint(gc, "dpad_up", class'DXCText'.static.Tr("Zoom in"))
        + HINT_GAP
        + class'ControllerButtonHint'.static.MeasureHint(gc, "dpad_down", class'DXCText'.static.Tr("Zoom out"));
    x = FMax((width - w) * 0.5, STRIP_PADX);
    y = height - STRIP_H - STRIP_MARGIN;

    x = class'ControllerButtonHint'.static.DrawHint(gc, x, y, "dpad_up", class'DXCText'.static.Tr("Zoom in"));
    class'ControllerButtonHint'.static.DrawHint(gc, x + HINT_GAP, y, "dpad_down", class'DXCText'.static.Tr("Zoom out"));
}

// Revision port: a screen as tall as the viewport (UI scaling on Dynamic or HiDPI in 1920x1080)
// leaves no room under it, and the strip lands on its buttons. It then goes to the first free
// place: just above the buttons, under the help text, between the buttons of the left and those of
// the right, to the right of the screen, or at the top, next to the title. If it fits nowhere, it
// stays centred.
function AvoidScreen(MenuNavController nav, float totalW, out float startX, out float y, out float padY)
{
    local MenuUIWindow scr;
    local MenuUIActionButtonBarWindow bar;
    local MenuUIActionButtonWindow btn;
    local Window rootWin, content;
    local float ox, oy, leftEnd, rightStart, stripW, stripH, screenRight, barY, thinH;
    local int i;
    local bool bInside;

    scr = MenuUIWindow(nav.screen);
    if (scr == None)
        return;
    rootWin = scr.GetRootWindow();
    if (rootWin == None)
        return;

    stripW = totalW + 2.0 * STRIP_PADX;
    stripH = STRIP_H + 2.0 * STRIP_PADY;
    bar = scr.winButtonBar;
    content = bar;
    if (content == None)
        content = scr.winClient;
    if (content == None)
        return;

    // Is there room just above the buttons?
    content.ConvertCoordinates(content, 0.0, 0.0, rootWin, ox, oy);
    barY = oy;
    thinH = STRIP_H + 2.0 * STRIP_THIN;
    if ((bar != None) && (scr.winHelp != None) && (bar.width >= stripW))
    {
        scr.winHelp.ConvertCoordinates(scr.winHelp, 0.0, 0.0, rootWin, leftEnd, rightStart);
        bInside = (barY - (rightStart + scr.winHelp.height) >= thinH + 1.0);
    }

    // Room under the screen: nothing to do. Except on the HDTP and Revision Settings pages: they
    // do not all have the same height, and the strip would jump from one page to the next.
    if ((y - STRIP_PADY >= oy + content.height - 2.0)
        && !(bInside && (height < 560.0) && (scr.IsA('MenuScreenHDTP') || scr.IsA('MenuScreenHDTPPage2')
            || scr.IsA('MenuScreenHDTPPage6') || scr.IsA('RevMenuScreenRevision'))))
        return;

    if (bInside)
    {
        padY = STRIP_THIN;
        startX = ox + (bar.width - totalW) * 0.5;
        y = barY - 1.0 - STRIP_THIN - STRIP_H;
        return;
    }

    // Between the buttons.
    if (bar != None)
    {
        leftEnd = ox;
        rightStart = ox + bar.width;
        for (i = 0; i < bar.buttonCount; i++)
        {
            btn = bar.actionButtons[i].btn;
            if (btn == None)
                continue;
            if (bar.actionButtons[i].Align == HALIGN_Right)
                rightStart = FMin(rightStart, ox + btn.x);
            else
                leftEnd = FMax(leftEnd, ox + btn.x + btn.width);
        }
        if ((startX - STRIP_PADX >= leftEnd) && (startX - STRIP_PADX + stripW <= rightStart))
            return;
        if (rightStart - leftEnd >= stripW)
        {
            startX = (leftEnd + rightStart - totalW) * 0.5;
            return;
        }
    }

    // To the right of the screen, at the bottom.
    scr.ConvertCoordinates(scr, 0.0, 0.0, rootWin, ox, oy);
    screenRight = ox + scr.width;
    if (width - screenRight >= stripW)
    {
        startX = (screenRight + width - totalW) * 0.5;
        return;
    }

    // At the top, next to the title.
    if (scr.winTitle == None)
        return;
    scr.winTitle.ConvertCoordinates(scr.winTitle, 0.0, 0.0, rootWin, ox, oy);
    leftEnd = ox + scr.winTitle.width;
    if (width - leftEnd < stripW)
        return;
    startX = FMax(leftEnd, screenRight - stripW) + STRIP_PADX;
    y = FMax(0.0, oy + scr.winTitle.titleHeight - stripH) + STRIP_PADY;
}

// Top y of the hint row: just below the active screen's bottom edge,
// clamped into the viewport. Falls back to the viewport bottom when
// the screen reference is missing (transient mid-transition).
function float ResolveStripY(MenuNavController nav)
{
    local Window rootWin;
    local float lx, ly, ox, oy;
    local float yPos, defaultY;

    defaultY = height - STRIP_H - STRIP_MARGIN;

    if (nav.screen == None)
        return defaultY;
    rootWin = nav.screen.GetRootWindow();
    if (rootWin == None)
        return defaultY;

    lx = 0.0;
    ly = 0.0;
    nav.screen.ConvertCoordinates(nav.screen, lx, ly, rootWin, ox, oy);
    yPos = oy + nav.screen.height + STRIP_MARGIN;

    if (yPos > defaultY)
        yPos = defaultY;
    if (yPos < STRIP_MARGIN)
        yPos = STRIP_MARGIN;
    return yPos;
}

function Color MakeColor(int r, int g, int b, int a)
{
    local Color c;
    c.R = r;
    c.G = g;
    c.B = b;
    c.A = a;
    return c;
}
