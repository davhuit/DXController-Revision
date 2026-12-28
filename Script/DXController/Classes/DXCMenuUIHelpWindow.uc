//=============================================================================
// DXCMenuUIHelpWindow -- Deus Ex: Revision port.
//
// The help text at the bottom of the menus. The game gives it a fixed height (two lines on
// most screens): a longer text, frequent in the translations, was cut at the top and bottom.
// This one makes its window as tall as the text, evenly above and below, and goes back to
// the normal height for a short text. The frame around it is part of the screen's picture:
// it is drawn again, taller, from the same picture.
// Swapped in by ControllerRootWindow.MutateNewChild.
//=============================================================================
class DXCMenuUIHelpWindow extends MenuUIHelpWindow;

const TILE = 256;       // the screen's picture is made of tiles of this size
const MAX_EDGE = 8;     // rows copied from the top and from the bottom of the frame
const PAD  = 2;         // above and below the text, frame included

var bool   bStarted;
var bool   bAsked;      // the screen was asked to place its parts again
var int    baseHeight;  // as set by the screen
var int    basePosY;
var int    growTop;     // rows added above; 0: normal height
var string lastText;

event InitWindow()
{
    Super.InitWindow();
    bTickEnabled = True;
}

event Tick(float deltaSeconds)
{
    local MenuUIWindow menu;
    local string text;
    local int grow;

    menu = MenuUIWindow(GetParent());
    if ((menu == None) || (width <= 0.0))
        return;

    text = GetText();
    if (bStarted && (text == lastText))
    {
        // In case the screen did not place its parts again when asked.
        if (bAsked)
        {
            bAsked = False;
            if (int(height + 0.5) != menu.defaultHelpHeight)
                menu.ConfigurationChanged();
        }
        return;
    }
    if (!bStarted)
    {
        bStarted = True;
        baseHeight = menu.defaultHelpHeight;
        basePosY = menu.helpPosY;
    }
    lastText = text;

    grow = int(QueryPreferredHeight(width) + 0.5) - baseHeight;
    if ((text == "") || (grow <= 1))
        grow = 0;
    else
        grow += 2 * PAD;
    growTop = (grow + 1) / 2;

    if ((menu.defaultHelpHeight != baseHeight + grow) || (menu.helpPosY != basePosY - growTop))
    {
        menu.defaultHelpHeight = baseHeight + grow;
        menu.helpPosY = basePosY - growTop;
        bAsked = True;
        AskParentForReconfigure();
    }
}

event DrawWindow(GC gc)
{
    local MenuUIWindow menu;
    local MenuUIClientWindow client;
    local float cx, cy;
    local int sx, sy, y, h, edge;

    Super.DrawWindow(gc);
    menu = MenuUIWindow(GetParent());
    if ((growTop <= 0) || (menu == None) || (menu.winClient == None) || (height <= baseHeight))
        return;

    // Where the normal frame is in the picture. It starts one row above the window.
    client = menu.winClient;
    ConvertCoordinates(Self, 0.0, 0.0, client, cx, cy);
    sx = int(cx);
    sy = int(cy) + growTop;

    gc.SetStyle(DSTY_Normal);
    gc.SetTileColor(client.colBackground);
    h = int(height);
    edge = Clamp(baseHeight / 3, 1, MAX_EDGE);
    for (y = edge; y < h - edge; y += baseHeight - 2 * edge)
        DrawRows(gc, client, sx, sy - 1 + edge, y, Min(baseHeight - 2 * edge, h - edge - y));
    DrawRows(gc, client, sx, sy - 1, 0, edge);
    DrawRows(gc, client, sx, sy + baseHeight + 1 - edge, h - edge, edge);

    gc.SetFont(fontText);
    gc.SetTextColor(colText);
    gc.SetAlignments(HALIGN_Left, VALIGN_Center);
    gc.DrawText(xMargin, 0, width - 2 * xMargin, height, lastText);
}

// Copies rows of the screen's picture, from (sx, sy) to the row dy of this window.
function DrawRows(GC gc, MenuUIClientWindow client, int sx, int sy, int dy, int rows)
{
    local int x, y, ox, oy, pw, ph, tileX, tileY, i;

    if ((sx < 0) || (sy < 0))
        return;
    for (y = 0; y < rows; y += ph)
    {
        tileY = (sy + y) / TILE;
        oy = sy + y - tileY * TILE;
        ph = Min(rows - y, TILE - oy);
        for (x = 0; x < int(width); x += pw)
        {
            tileX = (sx + x) / TILE;
            ox = sx + x - tileX * TILE;
            pw = Min(int(width) - x, TILE - ox);
            i = tileY * client.textureCols + tileX;
            if ((tileX < client.textureCols) && (i < client.textureCount) && (i < 6) && (client.clientTextures[i] != None))
                gc.DrawTexture(x, dy + y, pw, ph, ox, oy, client.clientTextures[i]);
        }
    }
}

defaultproperties
{
}
