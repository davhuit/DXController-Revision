//=============================================================================
// MenuScreenCheatWeapons -- the Cheats -> Weapons page (Revision port): one row
// per weapon, put straight into the inventory. Two pages of 12 rows, changed in
// place (LB/RB or the buttons).
//
// Same size, rows and background as MenuScreenCheats.
//=============================================================================
class MenuScreenCheatWeapons extends MenuUIScreenWindow;

const ROWS = 12;

var Class<DeusExWeapon> weaponList[24];
var int weaponPage;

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

    i = weaponPage * ROWS;
    for (c = winClient.GetBottomChild(False); c != None; c = c.GetHigherSibling(False))
    {
        if ((MenuChoice_CheatWeapon(c) != None) && (i < ArrayCount(weaponList)))
        {
            MenuChoice_CheatWeapon(c).Setup(weaponList[i]);
            i++;
        }
    }
    SetTitle("Weapons (" $ string(weaponPage + 1) $ "/2)");
}

function ProcessAction(string actionKey)
{
    if ((actionKey == "NEXTPAGE") || (actionKey == "BACKPAGE"))
    {
        weaponPage = 1 - weaponPage;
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
    clientTextures(0)=Texture'DXController.MenuCheatsBackground_1'
    clientTextures(1)=Texture'DXController.MenuCheatsBackground_2'
    clientTextures(2)=Texture'DXController.MenuCheatsBackground_3'
    clientTextures(3)=Texture'DXController.MenuCheatsBackground_4'
    textureRows=2
    textureCols=2
}
