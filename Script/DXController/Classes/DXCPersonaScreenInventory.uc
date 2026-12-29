//=============================================================================
// DXCPersonaScreenInventory -- the inventory screen with 56 squares (7 x 8) in the space
// of the game's 30 (GameplaySettings.BigBag, see DXCPlayer.SyncBag).
//
// ControllerRootWindow.MutateNewChild swaps it in, with DXCInventoryClientWindow for the grid
// and DXCInventoryItemButton for the items, only while the inventory is the big one.
//=============================================================================
class DXCPersonaScreenInventory extends RevPersonaScreenInventory;

function CreateItemsWindow()
{
    Super.CreateItemsWindow();
    winItems.SetSize(invButtonWidth * player.maxInvCols + 1, invButtonHeight * player.maxInvRows + 1);
}

// The first square under an item held by its middle. The game works it out from the size of
// the icon, which is made for its own squares.
function bool CalculateItemPosition(Inventory item, float pointX, float pointY, out int slotX, out int slotY)
{
    local float x, y;

    if (item == None)
        return False;
    x = pointX - (item.invSlotsX - 1) * invButtonWidth / 2;
    y = pointY - (item.invSlotsY - 1) * invButtonHeight / 2;
    slotX = Clamp(int(x) / invButtonWidth, 0, player.maxInvCols - 1);
    slotY = Min(int(y) / invButtonHeight, player.maxInvRows - 1);     // negative above the grid, as in the game
    return (x <= invButtonWidth * player.maxInvCols) && (y <= invButtonHeight * player.maxInvRows);
}

// Ctrl+Tab: the game goes by the name of the class, and does not know this one.
event bool VirtualKeyPressed(EInputKey key, bool bRepeat)
{
    local DeusExRootWindow r;

    if (IsKeyDown(IK_Ctrl) && IsKeyDown(IK_Tab))
    {
        r = DeusExRootWindow(GetRootWindow());
        if (IsKeyDown(IK_Shift))
            r.InvokeUIScreen(Class'DeusEx.PersonaScreenLogs');
        else
            r.InvokeUIScreen(Class'DeusEx.PersonaScreenHealth');
        return True;
    }
    return Super.VirtualKeyPressed(key, bRepeat);
}

defaultproperties
{
    invButtonWidth=38
    invButtonHeight=39
}
