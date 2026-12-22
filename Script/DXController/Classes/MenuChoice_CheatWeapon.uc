//=============================================================================
// MenuChoice_CheatWeapon -- one row of the Cheats -> Weapons page
// (MenuScreenCheatWeapons): gives one weapon or weapon mod, the way the player
// picks it up.
//=============================================================================
class MenuChoice_CheatWeapon extends MenuUIChoiceEnum;

const VALUE_GET     = 0;
const VALUE_DONE    = 1;
const VALUE_DROPPED = 2;
const VALUE_OWNED   = 3;
const VALUE_EMPTY   = 4;        // row without an item

var Class<Inventory> weaponClass;
var localized string modHelp;

function bool IsMod()
{
    return ClassIsChildOf(weaponClass, Class'WeaponMod');
}

function Setup(Class<Inventory> newWeapon)
{
    local string label;

    weaponClass = newWeapon;
    if (weaponClass == None)
    {
        HelpText = "";
        btnAction.SetButtonText("");
        return;
    }
    HelpText = Default.HelpText;
    label = weaponClass.Default.ItemName;
    if (IsMod())
    {
        HelpText = modHelp;
        if (InStr(label, "(") >= 0)                 // "Weapon Modification (Scope)"
            label = "Mod" @ Mid(label, InStr(label, "("));
    }
    if (Len(label) > 28)                            // too long for the row
        label = weaponClass.Default.beltDescription;    // GEP GUN, LAM...
    btnAction.SetButtonText(label);
}

// Same steps as DeusExPlayer.ParseRightClick on an item. Returns the value to
// show.
function int GiveWeapon()
{
    local Inventory w;
    local rotator facing;
    local bool bOwned, bTaken;

    // Several of the same mod are fine.
    bOwned = !IsMod() && (Player.FindInventoryType(weaponClass) != None);
    facing.Yaw = Player.ViewRotation.Yaw;
    w = Player.Spawn(weaponClass,,, Player.Location + vector(facing) * (Player.CollisionRadius * 2));
    if (w == None)
        return VALUE_GET;       // no room
    DXCPlayer(Player).PreCheat();       // same mark as the other cheats

    Player.FrobTarget = w;
    bTaken = Player.HandleItemPickup(w, True);
    if (bTaken)
    {
        // Already carried: it only gave its ammo and is gone.
        if ((w != None) && !w.bDeleteMe && (w.Owner == Player))
            Player.FindInventorySlot(w);
    }
    else if (bOwned)
        w.Destroy();            // one is enough
    Player.FrobTarget = None;

    if (bTaken)
        return VALUE_DONE;
    if (bOwned)
        return VALUE_OWNED;
    return VALUE_DROPPED;       // inventory full: left in front of the player
}

function LoadSetting()
{
    if (weaponClass == None)
    {
        SetValue(VALUE_EMPTY);
        btnAction.SetSensitivity(False);
        SetSensitivity(False);
        return;
    }
    SetValue(VALUE_GET);
    btnAction.SetSensitivity(Player.bCheatsEnabled);
    SetSensitivity(Player.bCheatsEnabled);
}

// Nothing to save.
function SaveSetting()
{
}

function CycleNextValue()
{
    if (!Player.bCheatsEnabled || (weaponClass == None))
        return;
    PlaySound(Sound'Menu_Press', 0.25);
    SetValue(GiveWeapon());
}

// Left does not use it.
function CyclePreviousValue()
{
}

defaultproperties
{
    enumText(0)="Get"
    enumText(1)="Done"
    enumText(2)="Dropped"
    enumText(3)="Owned"
    enumText(4)=" "
    modHelp="Puts it in your inventory. If there is no room for it, it falls in front of you."
    HelpText="Puts it in your inventory, with some ammo. If there is no room for it, it falls in front of you."
}
