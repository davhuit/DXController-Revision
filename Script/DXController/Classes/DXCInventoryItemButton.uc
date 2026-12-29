//=============================================================================
// DXCInventoryItemButton -- an item of DXCPersonaScreenInventory.
//
// The game cuts an icon bigger than its square instead of making it smaller. Same drawing
// here, with the icon scaled and shorter texts: "x5" for a count, as the number at the top is
// the one of the belt.
//=============================================================================
class DXCInventoryItemButton extends PersonaInventoryItemButton;

var color colBeltNumber;     // white, as in the belt

const IconScale = 0.717;    // 38 / 53, the squares of DXCPersonaScreenInventory and the game's

event DrawWindow(GC gc)
{
    local Inventory anItem;
    local DeusExWeapon weapon;
    local string label;
    local int count;
    local float w, h;

    if (!bDragging || bValidSlot)
    {
        SetFillColor();
        gc.SetStyle(DSTY_Translucent);
        gc.SetTileColor(fillColor);
        gc.DrawPattern(1, 1, width - 2, height - 2, 0, 0, fillTexture);
    }

    anItem = Inventory(GetClientObject());
    if (!bDragging && (anItem != None))
    {
        if (icon != None)
        {
            w = iconPosWidth * IconScale;
            h = iconPosHeight * IconScale;
            gc.SetStyle(DSTY_Masked);
            gc.SetTileColor(colIcon);
            gc.DrawStretchedTexture((width - w) / 2, (height - h) / 2, w, h, 0, 0, iconPosWidth, iconPosHeight, icon);
        }

        gc.EnableWordWrap(False);
        if (anItem.bInObjectBelt)
        {
            gc.SetFont(Font'DeusExUI.FontMenuSmall_DS');
            gc.SetAlignments(HALIGN_Right, VALIGN_Center);
            gc.SetTextColor(colBeltNumber);
            gc.GetTextExtent(0, w, h, string(anItem.beltPos));
            gc.DrawText(width - w - 3, 2, w, h, string(anItem.beltPos));
        }

        // How many are left, or the ammo loaded.
        weapon = DeusExWeapon(anItem);
        if (DeusExAmmo(anItem) != None)
            count = DeusExAmmo(anItem).AmmoAmount;
        else if (weapon != None)
        {
            if (weapon.AmmoType != None)
            {
                if (!weapon.bHandToHand)
                    label = weapon.AmmoType.beltDescription;
                else if (weapon.AmmoName != Class'DeusEx.AmmoNone')
                    count = weapon.AmmoType.AmmoAmount;
            }
        }
        else if ((DeusExPickup(anItem) != None) && (NanoKeyRing(anItem) == None) && (DeusExPickup(anItem).NumCopies > 1))
            count = DeusExPickup(anItem).NumCopies;
        if (label != "")
            DrawLabel(gc, label);
        else if (count > 0)
            DrawCount(gc, "x" $ string(count));
    }

    if (bSelected)
    {
        gc.SetTileColor(colSelectionBorder);
        gc.SetStyle(DSTY_Masked);
        gc.DrawBorders(0, 0, width, height, 0, 0, 0, 0, texBorders);
    }
}

// In the corner, where it hides less of the icon, with a black outline: some icons are as bright
// as the number.
function DrawCount(GC gc, string label)
{
    local float w, h, x, y;
    local color black;

    gc.SetFont(Font'DeusExUI.FontMenuSmall_DS');
    gc.SetAlignments(HALIGN_Left, VALIGN_Top);
    gc.GetTextExtent(0, w, h, label);
    x = width - w - 3;
    y = height - h - 1;
    gc.SetTextColor(black);
    gc.DrawText(x - 1, y, w, h, label);
    gc.DrawText(x + 1, y, w, h, label);
    gc.DrawText(x, y - 1, w, h, label);
    gc.DrawText(x, y + 1, w, h, label);
    gc.SetTextColor(colHeaderText);
    gc.DrawText(x, y, w, h, label);
}

// At the bottom. Too wide: in the font of the belt, which has no shadow of its own, then only
// the last word ("10MM").
function DrawLabel(GC gc, string label)
{
    local float w, h;
    local color black;
    local int space;

    gc.SetAlignments(HALIGN_Center, VALIGN_Center);
    gc.SetFont(Font'DeusExUI.FontMenuSmall_DS');
    gc.GetTextExtent(0, w, h, label);
    if (w > width - 2)
    {
        gc.SetFont(Font'DeusExUI.FontTiny');
        gc.GetTextExtent(0, w, h, label);
        space = InStr(label, " ");
        while ((w > width - 2) && (space != -1))
        {
            label = Mid(label, space + 1);
            gc.GetTextExtent(0, w, h, label);
            space = InStr(label, " ");
        }
        gc.SetTextColor(black);
        gc.DrawText(1, height - h - 1, width, h, label);
        gc.SetTextColor(colHeaderText);
        gc.DrawText(0, height - h - 2, width, h, label);
        return;
    }
    gc.SetTextColor(colHeaderText);
    gc.DrawText(0, height - h, width, h, label);
}

defaultproperties
{
    colBeltNumber=(R=255,G=255,B=255)
}
