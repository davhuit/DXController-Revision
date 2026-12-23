//=============================================================================
// MenuScreenCheatWeapons -- the Cheats -> Weapons page (Revision port): one row
// per weapon, put straight into the inventory. Three pages of 12 rows, changed in
// place (LB/RB or the buttons). The third one has the weapon mods.
//
// Same size, rows and background as MenuScreenCheats.
//=============================================================================
class MenuScreenCheatWeapons extends MenuUIScreenWindow;

const ROWS  = 12;
const PAGES = 4;

var Class<Inventory> weaponList[36];     // None: empty row
var int weaponPage;

// TEMPORARY (tests): the Human Revolution style's radar augmentations, by name: the
// other styles do not have them.
var string radarAug[7], radarLabel[7];

// Runs before LoadSettings.
function CreateChoices()
{
    Super.CreateChoices();
    SetupRows();
}

function SetupRows()
{
    local Window c;
    local int i;

    if (weaponPage == PAGES - 1)
    {
        SetupRadarRows();
        return;
    }
    i = weaponPage * ROWS;
    for (c = winClient.GetBottomChild(False); c != None; c = c.GetHigherSibling(False))
    {
        if ((MenuChoice_CheatWeapon(c) != None) && (i < ArrayCount(weaponList)))
        {
            MenuChoice_CheatWeapon(c).Setup(weaponList[i]);
            i++;
        }
    }
    if (weaponPage == PAGES - 2)
        SetTitle("Weapon mods (3/4)");
    else
        SetTitle("Weapons (" $ string(weaponPage + 1) $ "/4)");
}

// TEMPORARY (tests)
function SetupRadarRows()
{
    local Window c;
    local int i;

    for (c = winClient.GetBottomChild(False); c != None; c = c.GetHigherSibling(False))
    {
        if (MenuChoice_CheatWeapon(c) != None)
        {
            if (i < ArrayCount(radarAug))
                MenuChoice_CheatWeapon(c).SetupAug(radarAug[i], radarLabel[i]);
            else
                MenuChoice_CheatWeapon(c).SetupAug("", "");
            i++;
        }
    }
    SetTitle("HumanRev radar (4/4)");
}

function ProcessAction(string actionKey)
{
    if ((actionKey == "NEXTPAGE") || (actionKey == "BACKPAGE"))
    {
        if (actionKey == "NEXTPAGE")
            weaponPage = (weaponPage + 1) % PAGES;
        else
            weaponPage = (weaponPage + PAGES - 1) % PAGES;
        SetupRows();
        LoadSettings();
    }
    else
        Super.ProcessAction(actionKey);
}

defaultproperties
{
    Title="Weapons"
    ClientWidth=400
    ClientHeight=480
    choiceStartY=14
    helpPosY=440
    actionButtons(0)=(Action=AB_Other,Text="|&Back Page",Key="BACKPAGE")
    actionButtons(1)=(Align=HALIGN_Right,Action=AB_OK)
    actionButtons(2)=(Action=AB_Other,Text="|&Next Page",Key="NEXTPAGE")
    choices(0)=Class'DXController.MenuChoice_CheatWeapon'
    choices(1)=Class'DXController.MenuChoice_CheatWeapon'
    choices(2)=Class'DXController.MenuChoice_CheatWeapon'
    choices(3)=Class'DXController.MenuChoice_CheatWeapon'
    choices(4)=Class'DXController.MenuChoice_CheatWeapon'
    choices(5)=Class'DXController.MenuChoice_CheatWeapon'
    choices(6)=Class'DXController.MenuChoice_CheatWeapon'
    choices(7)=Class'DXController.MenuChoice_CheatWeapon'
    choices(8)=Class'DXController.MenuChoice_CheatWeapon'
    choices(9)=Class'DXController.MenuChoice_CheatWeapon'
    choices(10)=Class'DXController.MenuChoice_CheatWeapon'
    choices(11)=Class'DXController.MenuChoice_CheatWeapon'
    weaponList(0)=Class'DeusEx.WeaponPistol'
    weaponList(1)=Class'DeusEx.WeaponStealthPistol'
    weaponList(2)=Class'DeusEx.WeaponAssaultGun'
    weaponList(3)=Class'DeusEx.WeaponSawedOffShotgun'
    weaponList(4)=Class'DeusEx.WeaponAssaultShotgun'
    weaponList(5)=Class'DeusEx.WeaponRifle'
    weaponList(6)=Class'DeusEx.WeaponMiniCrossbow'
    weaponList(7)=Class'DeusEx.WeaponPlasmaRifle'
    weaponList(8)=Class'DeusEx.WeaponFlamethrower'
    weaponList(9)=Class'DeusEx.WeaponGEPGun'
    weaponList(10)=Class'DeusEx.WeaponLAW'
    weaponList(11)=Class'DeusEx.WeaponHideAGun'
    weaponList(12)=Class'DeusEx.WeaponBaton'
    weaponList(13)=Class'DeusEx.WeaponCombatKnife'
    weaponList(14)=Class'DeusEx.WeaponCrowbar'
    weaponList(15)=Class'DeusEx.WeaponSword'
    weaponList(16)=Class'DeusEx.WeaponNanoSword'
    weaponList(17)=Class'DeusEx.WeaponProd'
    weaponList(18)=Class'DeusEx.WeaponPepperGun'
    weaponList(19)=Class'DeusEx.WeaponShuriken'
    weaponList(20)=Class'DeusEx.WeaponLAM'
    weaponList(21)=Class'DeusEx.WeaponGasGrenade'
    weaponList(22)=Class'DeusEx.WeaponEMPGrenade'
    weaponList(23)=Class'DeusEx.WeaponNanoVirusGrenade'
    weaponList(24)=Class'DeusEx.WeaponModScope'
    weaponList(25)=Class'DeusEx.WeaponModLaser'
    weaponList(26)=Class'DeusEx.WeaponModSilencer'
    weaponList(27)=Class'DeusEx.WeaponModAccuracy'
    weaponList(28)=Class'DeusEx.WeaponModRecoil'
    weaponList(29)=Class'DeusEx.WeaponModRange'
    weaponList(30)=Class'DeusEx.WeaponModReload'
    weaponList(31)=Class'DeusEx.WeaponModClip'
    radarAug(0)="AugRadarRange1"
    radarAug(1)="AugRadarRange2"
    radarAug(2)="AugRadarRange3"
    radarAug(3)="AugRadarFriendFoe"
    radarAug(4)="AugRadarMemoryTime"
    radarAug(5)="AugRadarSight"
    radarAug(6)="AugRadarCameraTurret"
    radarLabel(0)="Radar, range 1"
    radarLabel(1)="Radar, range 2"
    radarLabel(2)="Radar, range 3"
    radarLabel(3)="Friend or foe"
    radarLabel(4)="Memory time"
    radarLabel(5)="Sonar (no line of sight)"
    radarLabel(6)="Cameras and turrets"
    clientTextures(0)=Texture'DXController.MenuCheatsBackground_1'
    clientTextures(1)=Texture'DXController.MenuCheatsBackground_2'
    clientTextures(2)=Texture'DXController.MenuCheatsBackground_3'
    clientTextures(3)=Texture'DXController.MenuCheatsBackground_4'
    textureRows=2
    textureCols=2
}
