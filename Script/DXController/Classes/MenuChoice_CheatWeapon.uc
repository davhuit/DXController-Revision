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
const VALUE_OFF     = 5;        // TEMPORARY (tests): augmentations
const VALUE_ON      = 6;

var Class<Inventory> weaponClass;
var Class<Augmentation> augClass;   // TEMPORARY (tests)
var localized string modHelp;

function bool IsMod()
{
    return ClassIsChildOf(weaponClass, Class'WeaponMod');
}

function Setup(Class<Inventory> newWeapon)
{
    local string label;

    weaponClass = newWeapon;
    augClass = None;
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

// TEMPORARY (tests). None in the styles without that augmentation: empty row.
function SetupAug(string augName, string label)
{
    weaponClass = None;
    augClass = None;
    HelpText = "";
    if (augName != "")
        augClass = Class<Augmentation>(DynamicLoadObject("DeusEx." $ augName, Class'Class', True));
    if (augClass != None)
        HelpText = augClass.Default.Description;
    else
        label = "";
    btnAction.SetButtonText(label);
}

// The Human Revolution style has its own augmentation manager: go through the actors.
function Augmentation FindAug()
{
    local Augmentation aug, found;

    foreach Player.AllActors(Class'Augmentation', aug)
        if ((aug.Class == augClass) && (aug.Player == Player))
            found = aug;
    return found;
}

function ToggleAug()
{
    local Augmentation aug;

    aug = FindAug();
    if (aug == None)
        return;
    if (!aug.bHasIt)
    {
        Player.AugAdd(augClass);
        return;
    }
    aug.bHasIt = False;
    aug.bIsActive = False;
    aug.GotoState('Inactive');
    // The style never hides the radar again by itself.
    if (string(augClass.Name) ~= "AugRadarRange1")
        Player.SetPropertyText("radarRealRange", "0");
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
    local Augmentation aug;

    if (augClass != None)
    {
        aug = FindAug();
        if ((aug != None) && aug.bHasIt)
            SetValue(VALUE_ON);
        else
            SetValue(VALUE_OFF);
        btnAction.SetSensitivity(Player.bCheatsEnabled);
        SetSensitivity(Player.bCheatsEnabled);
        return;
    }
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
    if (Player.bCheatsEnabled && (augClass != None))
    {
        PlaySound(Sound'Menu_Press', 0.25);
        ToggleAug();
        LoadSetting();
        return;
    }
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
    enumText(5)="Off"
    enumText(6)="On"
    modHelp="Puts it in your inventory. If there is no room for it, it falls in front of you."
    HelpText="Puts it in your inventory, with some ammo. If there is no room for it, it falls in front of you."
}
