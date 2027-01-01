//=============================================================================
// GameplaySettings -- optional gameplay helpers of the Revision port, set on
// the Settings -> Controller -> Gameplay page. Everything is off by default:
// the mod does not change the gameplay unless the player asks for it.
//
// Script only: DXCRev.dll does not read this section.
//=============================================================================
class GameplaySettings extends Object
    config
    abstract;

// See DXCPlayer.TraceShot.
var config bool MeleeBackAssist;

// New games only: see DXCPlayer.ResetPlayer.
var config bool StartWithBaton;

// Not an option: see ControllerRootWindow.KeepLogOnRestart.
var config int RestartLog;

// Sniper rifle: see ControllerRootWindow.SyncScopeZoom.
var config bool ScopeZoomLevels;

// Gamepad: LT turns the view to the nearest target, see DXCPlayer.StartAimSnap.
var config bool AimSnap;

// Gamepad: D-pad left / right held, camera behind the player round a corner. See
// DXCPlayer.UpdateLeanView.
var config bool ThirdPersonCover;

// Gamepad: on the weapon wheel, X uses a medkit and Y a bioelectric cell, see
// ControllerConsole.HandleWheelItem.
var config bool QuickItems;

// Gamepad: LB opens the augmentation wheel and RB the weapon wheel, see
// ControllerConsole.OpenWheel.
var config bool SwapWheels;

// Gamepad: X with nothing highlighted no longer puts the item in hand away, the R-stick
// click does, see ControllerConsole.KeyEvent.
var config bool KeepInHand;

// Walking over an item on the floor picks it up, see DXCPlayer.UpdateWalkPickUp. Keyboard
// and mouse too.
var config bool WalkPickUp;

// A locked door opens if the player has its key, key ring in hand or not, see
// DXCPlayer.ParseRightClick. Keyboard and mouse too.
var config bool AutoKeys;

// What is in a crate broken within reach goes to the inventory, see
// DXCPlayer.LootBrokenCrate. Keyboard and mouse too.
var config bool LootCrates;

// Items refused in Revision's Item Refusal screen are never taken, even at the second press,
// see DXCPlayer.ParseRightClick. Keyboard and mouse too.
var config bool StrictRefusal;

// The reload button does nothing when there is nothing to reload, see DXCPlayer.ReloadWeapon.
// Keyboard and mouse too.
var config bool NoFullReload;

// An item that does not fit: the inventory is tidied if that makes room for it, see
// DXCPlayer.FindInventorySlot. Keyboard and mouse too.
var config bool AutoTidy;

// 56 squares instead of 30, see DXCPlayer.SyncBag. Keyboard and mouse too.
var config bool BigBag;

// Stacks of 99, see DXCPlayer.SyncStacks. Keyboard and mouse too. 0: off, 1: food, drinks and
// cigarettes, 2: everything that stacks.
var config int StackMode;

// Enemies do not shoot at a player they cannot see, cloak on, see
// DXCPlayer.LoseEnemies. Keyboard and mouse too.
var config bool CloakEscape;

// Energy almost gone: a bioelectric cell is used, see DXCPlayer.MaintainEnergy. Keyboard and
// mouse too.
var config bool AutoCell;

// See DXCHUDRadarDisplay. 0: off, 3: on. In the Human Revolution style, on installs all
// its radar augmentations, see DXCPlayer.SyncRadarAugs. 1 and 2: on and off, from the first versions.
var config int RadarMode;

// Where the current goals are, on the screen and on the radar, see DXCHUDObjectives. Keyboard and
// mouse too. 0: off, 1: all, 2: primary, 3: secondary.
var config int ObjectiveMode;

// Not an option: see ControllerRootWindow.KeepFirstMaps.
var config bool MapsChecked;

// Cheats page, first row. The game turns cheats off when a save is loaded:
// DXCPlayer.UpdateRotation turns them on again.
var config bool CheatsEnabled;

// Restore Defaults, from either page: the twenty options. Not the cheats, which are not on
// these pages.
static function ResetAll()
{
    Default.MeleeBackAssist = False;
    Default.StartWithBaton = False;
    Default.ScopeZoomLevels = False;
    Default.AimSnap = False;
    Default.ThirdPersonCover = False;
    Default.QuickItems = False;
    Default.SwapWheels = False;
    Default.KeepInHand = False;
    Default.AutoKeys = False;
    Default.RadarMode = 0;
    Default.WalkPickUp = False;
    Default.LootCrates = False;
    Default.StrictRefusal = False;
    Default.NoFullReload = False;
    Default.AutoTidy = False;
    Default.BigBag = False;
    Default.StackMode = 0;
    Default.ObjectiveMode = 0;
    Default.CloakEscape = False;
    Default.AutoCell = False;
    StaticSaveConfig();
}

defaultproperties
{
    MeleeBackAssist=False
    StartWithBaton=False
    ScopeZoomLevels=False
    AimSnap=False
    ThirdPersonCover=False
    QuickItems=False
    SwapWheels=False
    KeepInHand=False
    WalkPickUp=False
    LootCrates=False
    AutoKeys=False
    StrictRefusal=False
    NoFullReload=False
    AutoTidy=False
    BigBag=False
    StackMode=0
    ObjectiveMode=0
    CloakEscape=False
    AutoCell=False
    RadarMode=0
    CheatsEnabled=False
    MapsChecked=False
}
