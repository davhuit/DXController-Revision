//=============================================================================
// MenuChoice_CheatWeapon -- one row of the pages under Cheats (MenuScreenCheatList):
// an item to put into the inventory, an augmentation with its level, a level to go to,
// or one of the game's own cheats.
//=============================================================================
class MenuChoice_CheatWeapon extends MenuUIChoiceEnum;

const VALUE_GET     = 0;
const VALUE_DONE    = 1;
const VALUE_DROPPED = 2;
const VALUE_OWNED   = 3;
const VALUE_EMPTY   = 4;        // row without anything
const VALUE_USE     = 5;
const VALUE_GO      = 6;
const VALUE_OFF     = 7;
const VALUE_MAX     = 8;
const VALUE_NOSLOT  = 9;

const LOC_DEFAULT_AUGS = 6;     // Augmentation.LOC_Default: light, IFF, infolink

var MenuScreenCheatList page;

// One of these.
var string           action;
var Class<Inventory> itemClass;
var Augmentation     aug;
var string           map;

var localized string itemHelp, augHelp, levelHelp;
var localized string actionName[6], actionLabel[6], actionHelp[6];

function SetupEmpty()
{
    action = "";
    itemClass = None;
    aug = None;
    map = "";
    HelpText = "";
    btnAction.SetButtonText("");
}

function SetupAction(string newAction)
{
    local int i;

    SetupEmpty();
    action = newAction;
    for (i = 0; i < ArrayCount(actionName); i++)
    {
        if (actionName[i] == newAction)
        {
            HelpText = actionHelp[i];
            btnAction.SetButtonText(actionLabel[i]);
        }
    }
}

function SetupItem(Class<Inventory> newItem, string shortName)
{
    local string label;

    SetupEmpty();
    itemClass = newItem;
    label = itemClass.Default.ItemName;
    if (ClassIsChildOf(itemClass, Class'Weapon'))
        HelpText = Default.HelpText;
    else
        HelpText = itemHelp;
    if (IsMod() && (InStr(label, "(") >= 0))        // "Weapon Modification (Scope)"
        label = "Mod" @ Mid(label, InStr(label, "("));
    if (Len(label) > 28)                            // too long for the row
    {
        label = shortName;
        if (label == "")
            label = itemClass.Default.beltDescription;
    }
    btnAction.SetButtonText(label);
}

function SetupAug(Augmentation newAug)
{
    SetupEmpty();
    aug = newAug;
    HelpText = augHelp;
    btnAction.SetButtonText(Left(aug.AugmentationName, 28));
}

function SetupLevel(string newMap)
{
    local string label;
    local int i;

    SetupEmpty();
    map = newMap;
    HelpText = levelHelp;
    label = map;                                    // 06_HongKong_WanChai_Market
    i = InStr(label, "HongKong_");
    if (i >= 0)
        label = Left(label, i) $ "HK_" $ Mid(label, i + 9);
    while (InStr(label, "_") >= 0)
        label = Left(label, InStr(label, "_")) @ Mid(label, InStr(label, "_") + 1);
    btnAction.SetButtonText(Left(label, 28));
}

function bool IsMod()
{
    return ClassIsChildOf(itemClass, Class'WeaponMod');
}

// Same steps as DeusExPlayer.ParseRightClick on an item. Returns the value to
// show.
function int GiveItem()
{
    local Inventory w;
    local rotator facing;
    local bool bOwned, bTaken;

    // Several of the same mod are fine.
    bOwned = !IsMod() && (Player.FindInventoryType(itemClass) != None);
    facing.Yaw = Player.ViewRotation.Yaw;
    w = Player.Spawn(itemClass,,, Player.Location + vector(facing) * (Player.CollisionRadius * 2));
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

function UseAction()
{
    local Augmentation a;

    if (action == "AllWeapons")
        Player.AllWeapons();
    else if (action == "AllAmmo")
        Player.AllAmmo();
    else if (action == "AllItems")
        Player.AllItems();
    else if (action == "AllImages")
        Player.AllImages();
    else if (action == "AllKeys")
        DXCPlayer(Player).AllKeys();
    else if (action == "AllAugs")
    {
        Player.AllAugs();
        // At the maximum, nothing is lent any more (see GetAugLevel).
        foreach Player.AllActors(Class'Augmentation', a)
            if ((a.Player == Player) && a.bBoosted && (a.CurrentLevel >= a.MaxLevel))
                a.bBoosted = False;
        page.LoadSettings();
    }
}

// Without the level that Synthetic Heart lends.
function int GetAugLevel()
{
    if (aug.bBoosted)
        return aug.CurrentLevel - 1;
    return aug.CurrentLevel;
}

function SetAugLevel(int level)
{
    local bool bWasActive, bWasBoosted;

    bWasActive = aug.bIsActive;
    bWasBoosted = aug.bBoosted;
    if (bWasActive)
        aug.Deactivate();
    aug.bBoosted = False;
    aug.CurrentLevel = level;
    if (bWasActive)
        aug.Activate();
    // Those that are always active do not go through the two calls above.
    if (bWasBoosted && !aug.bBoosted && (aug.CurrentLevel < aug.MaxLevel))
    {
        aug.CurrentLevel++;
        aug.bBoosted = True;
    }
}

// Not the game's AugRemove command: it leaves the keys of the others wrong, and does
// not know the body parts of the Human Revolution style.
function RemoveAug()
{
    local Augmentation other;
    local int loc, key;

    loc = aug.AugmentationLocation;
    if (loc == LOC_DEFAULT_AUGS)
        return;
    aug.Deactivate();
    aug.bIsActive = False;
    aug.GotoState('Inactive');
    Player.RemoveAugmentationDisplay(aug);
    key = aug.HotKeyNum;
    aug.CurrentLevel = 0;
    aug.bBoosted = False;
    aug.bHasIt = False;
    aug.HotKeyNum = -1;

    // It lent a level to the others, even to some that the player does not have.
    if (aug.IsA('AugHeartLung'))
    {
        foreach Player.AllActors(Class'Augmentation', other)
        {
            if ((other.Player == Player) && other.bBoosted)
            {
                other.CurrentLevel--;
                other.bBoosted = False;
            }
        }
    }

    if (Player.AugmentationSystem.IsA('HRAugmentationManager'))
    {
        // That style never hides its radar again by itself.
        if (aug.IsA('AugRadarRange1'))
            Player.SetPropertyText("radarRealRange", "0");
        return;
    }
    Player.AugmentationSystem.AugLocs[aug.AugmentationLocation].augCount--;
    foreach Player.AllActors(Class'Augmentation', other)
        if ((other.Player == Player) && other.bHasIt && (other.AugmentationLocation == aug.AugmentationLocation)
            && (other.HotKeyNum > key))
            other.HotKeyNum--;
}

function ChangeAug(int dir)
{
    DXCPlayer(Player).PreCheat();
    if (!aug.bHasIt)
    {
        if (dir < 0)
            return;
        aug.CurrentLevel = 0;       // see RemoveAug
        aug.bBoosted = False;
        Player.AugAdd(aug.Class);
        LoadSetting();
        if (!aug.bHasIt)
            SetValue(VALUE_NOSLOT);     // as many as this body part can hold
        return;
    }
    if (dir > 0)
    {
        if (GetAugLevel() < aug.MaxLevel)
            SetAugLevel(GetAugLevel() + 1);
    }
    else if (GetAugLevel() > 0)
        SetAugLevel(GetAugLevel() - 1);
    else
        RemoveAug();
    LoadSetting();
}

// As LoadMapWindow does.
function GoToLevel()
{
    local DeusExPlayer p;
    local string url;

    p = Player;
    DXCPlayer(p).PreCheat();
    url = map $ ".dx" $ p.BuildOptionString();
    DeusExRootWindow(GetRootWindow()).ClearWindowStack();
    p.ClientTravel(url, TRAVEL_Relative, True);
}

function bool CanUse()
{
    if (!Player.bCheatsEnabled)
        return False;
    return (action != "") || (itemClass != None) || (aug != None) || (map != "");
}

function LoadSetting()
{
    if (action != "")
        SetValue(VALUE_USE);
    else if (itemClass != None)
        SetValue(VALUE_GET);
    else if (map != "")
        SetValue(VALUE_GO);
    else if (aug == None)
        SetValue(VALUE_EMPTY);
    else if (!aug.bHasIt)
        SetValue(VALUE_OFF);
    else if (GetAugLevel() >= aug.MaxLevel)
        SetValue(VALUE_MAX);
    else
        btnInfo.SetButtonText(class'DXCText'.static.Tr("Level") @ string(GetAugLevel() + 1));
    btnAction.SetSensitivity(CanUse());
    SetSensitivity(CanUse());
    btnAction.Show((action != "") || (itemClass != None) || (aug != None) || (map != ""));
}

// Nothing to save.
function SaveSetting()
{
}

function CycleNextValue()
{
    if (!CanUse())
        return;
    PlaySound(Sound'Menu_Press', 0.25);
    if (aug != None)
        ChangeAug(1);
    else if (itemClass != None)
        SetValue(GiveItem());
    else if (map != "")
        GoToLevel();
    else
    {
        UseAction();
        SetValue(VALUE_DONE);
    }
}

// Left only takes a level away from an augmentation.
function CyclePreviousValue()
{
    if (CanUse() && (aug != None))
    {
        PlaySound(Sound'Menu_Press', 0.25);
        ChangeAug(-1);
    }
}

defaultproperties
{
    enumText(0)="Get"
    enumText(1)="Done"
    enumText(2)="Dropped"
    enumText(3)="Owned"
    enumText(4)=" "
    enumText(5)="Use"
    enumText(6)="Go"
    enumText(7)="Off"
    enumText(8)="Max"
    enumText(9)="No slot"
    HelpText="Puts it in your inventory, with some ammo. If there is no room for it, it falls in front of you."
    itemHelp="Puts it in your inventory. If there is no room for it, it falls in front of you."
    augHelp="Right adds it, then raises its level. Left lowers its level, then removes it. Each body part can only hold so many."
    levelHelp="Takes you there at once with everything you carry. The story does not follow: save first, in a separate slot."
    actionName(0)="AllWeapons"
    actionLabel(0)="All weapons"
    actionHelp(0)="Drops every weapon in front of you."
    actionName(1)="AllAmmo"
    actionLabel(1)="Full ammo"
    actionHelp(1)="Fills every ammo type used by the weapons you carry."
    actionName(2)="AllItems"
    actionLabel(2)="All items"
    actionHelp(2)="Drops one of each item in front of you: medkit, lockpick, multitool, weapon mods..."
    actionName(3)="AllKeys"
    actionLabel(3)="All keys (this level)"
    actionHelp(3)="Every key of this level, on your key ring."
    actionName(4)="AllImages"
    actionLabel(4)="All images (whole game)"
    actionHelp(4)="Every image of the game, in the Images tab."
    actionName(5)="AllAugs"
    actionLabel(5)="All augmentations"
    actionHelp(5)="Every augmentation at its maximum level."
}
