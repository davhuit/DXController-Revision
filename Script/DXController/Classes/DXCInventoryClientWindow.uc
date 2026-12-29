//=============================================================================
// DXCInventoryClientWindow -- background of DXCPersonaScreenInventory.
//
// The squares are part of the game's background pictures. Everything else of these pictures is
// drawn as it was, and the new grid with pieces of the old one: the colours follow the theme.
//
// In the pictures, the old grid goes from (9, 19) to (274, 337). First square: (10, 20), 52 x 52.
//=============================================================================
class DXCInventoryClientWindow extends PersonaClientWindow;

const GridX   = 9;
const GridY   = 19;
const GridEnd = 276;    // right of the grid
const GridLow = 339;    // below it
const CellW   = 38;     // DXCPersonaScreenInventory.invButtonWidth, invButtonHeight
const CellH   = 39;
const Cols    = 7;
const Rows    = 8;

event DrawBackground(GC gc)
{
    local int i, x, y, low;

    gc.SetStyle(backgroundDrawStyle);
    gc.SetTileColor(colBackground);

    // Around the grid, which spreads over four of the pictures.
    for (i = 0; i < textureCount; i++)
        if ((i == 2) || (i > 4))
            gc.DrawIcon(texturePosX[i], texturePosY[i], clientTextures[i]);
    gc.DrawTexture(0, 0, 256, GridY, 0, 0, clientTextures[0]);
    gc.DrawTexture(0, GridY, GridX, 256 - GridY, 0, GridY, clientTextures[0]);
    gc.DrawTexture(256, 0, 256, GridY, 0, 0, clientTextures[1]);
    gc.DrawTexture(GridEnd, GridY, 512 - GridEnd, 256 - GridY, GridEnd - 256, GridY, clientTextures[1]);
    gc.DrawTexture(0, 256, GridX, GridLow - 256, 0, 0, clientTextures[3]);
    gc.DrawTexture(0, GridLow, 256, 512 - GridLow, 0, GridLow - 256, clientTextures[3]);
    gc.DrawTexture(GridEnd, 256, 512 - GridEnd, GridLow - 256, GridEnd - 256, 0, clientTextures[4]);
    gc.DrawTexture(256, GridLow, 256, 512 - GridLow, 0, GridLow - 256, clientTextures[4]);

    // The squares, each with its top and left lines.
    for (y = 0; y < Rows; y++)
        for (x = 0; x < Cols; x++)
        {
            gc.DrawTexture(GridX + x * CellW, GridY + y * CellH, CellW, 1, GridX, GridY, clientTextures[0]);
            gc.DrawTexture(GridX + x * CellW, GridY + y * CellH + 1, 1, CellH - 1, GridX, GridY + 1, clientTextures[0]);
            gc.DrawTexture(GridX + x * CellW + 1, GridY + y * CellH + 1, CellW - 1, CellH - 1, GridX + 1, GridY + 1,
                clientTextures[0]);
        }

    // The last lines, right and bottom.
    low = GridY + Rows * CellH;
    for (y = 0; y < Rows; y++)
        gc.DrawTexture(GridX + Cols * CellW, GridY + y * CellH, 1, CellH, GridX, GridY, clientTextures[0]);
    gc.DrawTexture(GridX, low, 247, 1, GridX, GridY, clientTextures[0]);
    gc.DrawTexture(256, low, GridEnd - 256, 1, GridX, GridY, clientTextures[0]);

    // What is left below: the plain frame, found under the row of buttons.
    for (y = low + 1; y < GridLow; y += 2)
    {
        gc.DrawTexture(GridX, y, 247, Min(2, GridLow - y), GridX, 100, clientTextures[3]);
        gc.DrawTexture(256, y, GridEnd - 256, Min(2, GridLow - y), GridX, 100, clientTextures[3]);
    }
}

defaultproperties
{
}
