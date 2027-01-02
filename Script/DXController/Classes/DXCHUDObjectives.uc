//=============================================================================
// DXCHUDObjectives -- where the current goals are, with GameplaySettings.ObjectiveMode, after
// the markers of the game Human Revolution. Child of DXCHUD, as large as the screen; the radar
// (DXCHUDRadarDisplay) shows the same ones.
//
// An icon (cross: same floor, triangle: above or below), then M1, M2... for the primary goals, S1,
// S2... for the secondary ones, and the distance. Out of sight, the marker slides along an oval
// around the crosshair, with a small arrow where to turn.
//
// The goals of the game are only texts (DeusExGoal). FindSpot gives what each one is about: a
// character or an exit, found by its class, so that the same works for the maps of Revision
// and for the original ones. No marker for the goals it does not know.
//
// No actor is kept from one frame to the next: a window lives longer than the level.
// Textures: assets/gen-objectives.py. The sizes MUST match it.
//=============================================================================
class DXCHUDObjectives extends HUDBaseWindow;

const MAX_MARKS    = 12;
const ICON         = 32;
const SMALL_ICON   = 16;
const LABEL_W      = 112.0;
const LABEL_H      = 26.0;
const LABEL_GAP    = 20.0;      // from the centre of the icon
const ARROW_GAP    = 25.0;
const LARGE_WIDTH  = 1400.0;    // narrower: Revision's UI Scaling enlarges everything...
const COMPACT      = 0.6;       // ...so that the markers are drawn smaller
const OVAL_X       = 0.414;     // measured in Human Revolution, part of the screen's width...
const OVAL_Y       = 0.380;     // ...and height
const UNITS_PER_M  = 52.5;
// The feet farther up or down: another floor. In the UNATCO HQ, 105 between Manderley and the
// break room above, 39 between him, on his platform, and the rest of his own floor.
const FLOOR_HEIGHT = 75.0;

const MODE_ALL     = 1;         // see GameplaySettings
const MODE_PRIMARY = 2;

const LEVEL_SAME   = 0;
const LEVEL_ABOVE  = 1;
const LEVEL_BELOW  = 2;

// The markers, in the order of the Goals screen: the newest goal first.
var int markCount;
var vector spots[12];
var byte levels[12];
var byte bPrimary[12];
var byte numbers[12];

var float refreshTime;
var float spotFloor;        // height of the floor under what FindSpot found
// See Way.
var string wayRoutes[12];
var string wayMaps[12];
var float wayTimes[12];
var byte wayFound[12];
var vector waySpots[12];
var float wayFloors[12];
var int nextWay;

var bool bMarkSeen;          // the one being placed: see LabelOnLeft
var color colPrimary, colSecondary;

event InitWindow()
{
    Super.InitWindow();
    SetSensitivity(False);
}

event StyleChanged()
{
    local float k;

    Super.StyleChanged();
    // The colour of the radar's frame, as bright as the gold.
    k = 235.0 / FMax(1.0, FMax(colBorder.R * 0.35, FMax(colBorder.G * 0.60, colBorder.B * 0.70)));
    colSecondary.R = Min(255, int(colBorder.R * 0.35 * k));
    colSecondary.G = Min(255, int(colBorder.G * 0.60 * k));
    colSecondary.B = Min(255, int(colBorder.B * 0.70 * k));
}

// Once per frame, for the screen and the radar.
function Refresh()
{
    local DeusExGoal goal;
    local DeusExGoal goals[12];
    local vector spot;
    local float playerFloor;
    local int i, j, n, mode, primaries, secondaries;

    if ((Player != None) && (refreshTime == Player.Level.TimeSeconds))
        return;
    markCount = 0;
    mode = Class'GameplaySettings'.Default.ObjectiveMode;
    if ((Player == None) || (mode <= 0)
        || (Player.Level.NetMode != NM_Standalone))
        return;
    refreshTime = Player.Level.TimeSeconds;

    for (goal = Player.FirstGoal; (goal != None) && (n < MAX_MARKS); goal = goal.Next)
        if (!goal.bCompleted && ((mode == MODE_ALL) || (goal.bPrimaryGoal == (mode == MODE_PRIMARY))))
        {
            goals[n] = goal;
            n++;
        }

    playerFloor = Player.Location.Z - Player.CollisionHeight;
    for (i = 0; i < n; i++)
    {
        // Numbered as in the Goals screen, with those that have no marker.
        if (goals[i].bPrimaryGoal)
            primaries++;
        else
            secondaries++;
        if (!FindSpot(goals[i].goalName, spot))
            continue;
        // Two goals about the same one: the first is enough.
        for (j = 0; j < markCount; j++)
            if ((spots[j] == spot) && ((bPrimary[j] != 0) == goals[i].bPrimaryGoal))
                break;
        if (j < markCount)
            continue;
        spots[markCount] = spot;
        if (spotFloor > playerFloor + FLOOR_HEIGHT)
            levels[markCount] = LEVEL_ABOVE;
        else if (spotFloor < playerFloor - FLOOR_HEIGHT)
            levels[markCount] = LEVEL_BELOW;
        else
            levels[markCount] = LEVEL_SAME;
        if (goals[i].bPrimaryGoal)
        {
            bPrimary[markCount] = 1;
            numbers[markCount] = primaries;
        }
        else
        {
            bPrimary[markCount] = 0;
            numbers[markCount] = secondaries;
        }
        markCount++;
    }
}

// What a goal is about, or the way there from another map. The names are those of the
// conversations (ConEventAddGoal).
function bool FindSpot(name goalName, out vector spot)
{
    switch (goalName)
    {
        // Mission 1, Liberty Island.
        case 'MeetFilben':
            return AtPawn('HarleyFilben', spot);
        case 'RescueAgent':
            return AtPawn('GuntherHermann', spot);
        case 'DefeatNSFCommandCenter':
            return AtPawn('TerroristCommander', spot);
        // Mission 1, headquarters.
        case 'ReportToBase':
        case 'ReportToManderley':
        case 'SeeManderley':
        case 'Briefing':
            return AtExit("UNATCOHQ", spot) || AtPawn('JosephManderley', spot);
        case 'MedicalCheckup':
            return AtExit("UNATCOHQ", spot) || AtPawn('JaimeReyes', spot);
        case 'GetEquippedForNSFPursuit':
            return AtExit("UNATCOHQ", spot) || AtPawn('SamCarter', spot);
        case 'MeetPartner':
            return AtExit("UNATCOHQ", spot) || AtPawn('AnnaNavarre', spot);
        case 'GetToDock':
            return AtExit("UNATCOIsland", spot) || AtVehicle('NYPoliceBoat', spot);
        // Mission 2, Battery Park.
        case 'FindAmbrosia':
            return AtTag(Class'DeusExDecoration', 'Ambrosia', spot);
        case 'ReportToAnna':
            return AtPawn('AnnaNavarre', spot);
        case 'LiberateBatteryParkSubway':
            // The hostages; both dead, the goal goes on until the last terrorist.
            return AtTag(Class'ScriptedPawn', 'hostageMan', spot)
                || AtTag(Class'ScriptedPawn', 'hostageWoman', spot)
                || AtTag(Class'ScriptedPawn', 'SubTerrorist', spot);
        case 'ReportToPaul':
            return AtExit("02_NYC_Street", spot) || AtPawn('PaulDenton', spot);
        // Mission 2, Hell's Kitchen. From the other maps, by the street.
        case 'DestroyGenerator':
            // The generator is made of movers, whose location is a pivot. These crates, hidden
            // at its foot until it blows up, are at the same place in all the maps.
            return AtTag(Class'CrateExplosiveSmall', 'BlowGenerator', spot, True)
                || AtExit("02_NYC_Warehouse", spot) || AtStreet(spot);
        case 'GoToWarehouseRoof':       // added by the mod: DXCPlayer.GiveRoofGoal
            // The roof last: the original Battery Park has an exit to the island too.
            return AtExit("02_NYC_Warehouse", spot) || AtStreet(spot)
                || AtDoor("03_NYC_UNATCOIsland", spot);
        case 'InterviewLocals':
            return AtPawn('JordanShea', spot) || AtBindName("ClinicOlderBum", spot)
                || AtExit("02_NYC_Bar", spot, "02_NYC_FreeClinic") || AtStreet(spot);
        case 'RescueRenton':
            // Not the window of the bedroom, the other way in.
            return AtPawn('GilbertRenton', spot) || AtExit("02_NYC_Hotel#ToHotelFrontDoor", spot)
                || AtStreet(spot);
        case 'HelpJaneysFriend':
            return AtPawn('SandraRenton', spot) || AtStreet(spot);
        case 'RescueFordSchick':
            return AtPawn('FordSchick', spot) || AtExit("02_NYC_Underground", spot) || AtStreet(spot);
    }
    return FindLaterSpot(goalName, spot);
}

// From mission 3 on. Way first: the maps are listed from the one of the goal, and it says False
// once there. A few characters wait out of reach in other maps, hence this order.
function bool FindLaterSpot(name goalName, out vector spot)
{
    switch (goalName)
    {
        // Mission 3.
        case 'SeeCarter':
            return AtExit("UNATCOHQ", spot) || AtPawn('SamCarter', spot);
        case 'LocateAirfield':
            return Way("03_NYC_Airfield<03_NYC_AirfieldHeliBase<03_NYC_MolePeople<03_NYC_BrooklynBridgeStation<03_NYC_BatteryPark<03_NYC_UNATCOIsland", spot)
                // On the airfield, the goal stays open until this message.
                || AtDataLink('DL_LebedevKill', spot);
        case 'TalkToCharlie':
            return Way("03_NYC_BrooklynBridgeStation<03_NYC_BatteryPark<03_NYC_MolePeople", spot)
                || AtBindName("CharlieFann", spot);
        case 'OpenFreshWater':
            if (Way("03_NYC_BrooklynBridgeStation<03_NYC_BatteryPark<03_NYC_MolePeople", spot))
                return True;
            if (!HasFlag('FreshWaterOpened') && InMap("03_NYC_BrooklynBridgeStation"))
                return AtNearest(Class'Valve', 'Valve', '', spot);
            return AtBindName("CharlieFann", spot);
        case 'KillDealer':
            return AtBindName("DrugDealer", spot) || AtBindName("jughead", spot);
        case 'FindAmbrosiaBarrels':
            return AtBarrel(spot);
        case 'LastBarrel747':
            return Way("03_NYC_747<03_NYC_Hangar<03_NYC_Airfield<03_NYC_AirfieldHeliBase<03_NYC_MolePeople", spot)
                || AtNearest(Class'BarrelAmbrosia', '', '', spot);
        case 'AssassinateLebedev':
            return Way("03_NYC_747<03_NYC_Hangar<03_NYC_Airfield<03_NYC_AirfieldHeliBase<03_NYC_MolePeople", spot)
                || AtPawn('JuanLebedev', spot);
        case 'GoToHelicopter':
            return Way("03_NYC_Airfield<03_NYC_Hangar<03_NYC_AirfieldHeliBase<03_NYC_747<03_NYC_MolePeople", spot)
                || AtNearest(Class'GoalCompleteTrigger', 'HelicopterPickUp', '', spot);

        // Mission 4.
        case 'TellJaime':
            return AtExit("UNATCOHQ", spot) || AtPawn('JaimeReyes', spot);
        case 'CheckOnPaul':
        case 'ReturnToPaul':
            return Way("04_NYC_Hotel<04_NYC_Street<04_NYC_BatteryPark", spot) || AtPawn('PaulDenton', spot);
        case 'InvestigateNSF':
            return Way("04_NYC_NSFHQ<04_NYC_Street<04_NYC_BatteryPark", spot)
                || AtNearest(Class'ComputerPersonal', 'Computer3', '', spot);
        case 'SendSignal':
            return Way("04_NYC_NSFHQ<04_NYC_Street<04_NYC_BatteryPark", spot)
                || AtNearest(Class'ComputerPersonal', 'Computer4', '', spot);
        case 'EscapeToBatteryPark':
            return Way("04_NYC_BatteryPark<04_NYC_Street", spot) || AtJock(spot);

        // Mission 5. Escape is also a goal of mission 9.
        case 'FindEquipment':
            return AtDataLink('DL_equipment', spot);
        case 'FindPaul':
            return AtPawn('PaulDenton', spot) || AtNearest(Class'PaulDentonCarcass', '', '', spot);
        case 'Escape':
            // On the ship, by the air conditioning, as Jock says.
            if (InMap("09_NYC_Ship"))
                return AtDoor("09_NYC_ShipFan", spot);
            return Way("05_NYC_UNATCOHQ<05_NYC_UNATCOMJ12lab", spot)
                || Way("09_NYC_Dockyard<09_NYC_ShipFan<09_NYC_Ship<09_NYC_ShipBelow", spot)
                || AtNearest(Class'GoalCompleteTrigger', 'ToGraveyard', '', spot);
        case 'EliminateAnna':
            return Way("05_NYC_UNATCOHQ<05_NYC_UNATCOMJ12lab", spot) || AtPawn('AnnaNavarre', spot);
        case 'GetKeyFromAlex':
            return Way("05_NYC_UNATCOHQ<05_NYC_UNATCOMJ12lab", spot) || AtPawn('AlexJacobson', spot);
        case 'FindAnnasKillprhase':     // written this way in the game
            return Way("05_NYC_UNATCOHQ<05_NYC_UNATCOMJ12lab", spot) || AtKillphrase(spot);
        case 'GoToHelipad':
            // Also the way to Jock in mission 4, once Manderley has spoken.
            return Way("05_NYC_UNATCOIsland<05_NYC_UNATCOHQ<05_NYC_UNATCOMJ12lab", spot)
                || Way("04_NYC_UNATCOIsland<04_NYC_UNATCOHQ", spot) || AtJock(spot);
    }
    return FindHongKongSpot(goalName, spot) || FindLastSpot(goalName, spot);
}

// Missions 6 and 7. The compound is a map of its own only in Revision.
function bool FindHongKongSpot(name goalName, out vector spot)
{
    if (InStr(CurrentMap(), "06_HONGKONG") != 0)
        return False;
    switch (goalName)
    {
        case 'DeactivateWeaponLock':
            return AtNearest(Class'Button1', 'Weapons_lock', '', spot);
        case 'FindTracerTong':
        case 'ReportToTong':
        case 'ReportToTong2':
            return WayInHongKong("06_HongKong_TongBase<06_HongKong_WanChai_Compound", spot)
                || AtPawn('TracerTong', spot);
        case 'RestoreAugmentations':
            return WayInHongKong("06_HongKong_TongBase<06_HongKong_WanChai_Compound", spot)
                || AtDataLink('DL_TongFixesKillswitch1', spot);
        case 'CheckCompound':
        case 'DeliverChensResponse':
            return WayInHongKong("06_HongKong_WanChai_Compound", spot) || AtPawn('GordonQuick', spot);
        case 'ConvinceRedArrow':
            return WayInHongKong("06_HongKong_WanChai_Underworld", spot) || AtPawn('MaxChen', spot);
        case 'HaveDrinksWithDragonHeads':
            return WayInHongKong("06_HongKong_WanChai_Underworld", spot) || AtPawn('GordonQuick', spot);
        case 'VisitMaggieChow':
            return WayInHongKong("06_HongKong_WanChai_Street<06_HongKong_WanChai_Canal", spot)
                || AtPawn('MaggieChow', spot);
        case 'InvestigatePolice':
            if (HasFlag('BeenToCops'))
                return WayInHongKong("06_HongKong_WanChai_Street<06_HongKong_WanChai_Canal", spot)
                    || AtPawn('MaggieChow', spot);
            return WayInHongKong("", spot) || AtNearest(Class'DataCube', '', 'PoliceVault', spot);
        case 'InvestigateMaggieChow':
        case 'GetSword':
            return WayInHongKong("06_HongKong_WanChai_Street<06_HongKong_WanChai_Canal", spot)
                || AtNearest(Class'WeaponNanoSword', '', '', spot);
        case 'GetROM':
            return WayInHongKong("06_HongKong_MJ12lab<06_HongKong_VersaLife", spot)
                || AtNearest(Class'SkillAwardTrigger', 'TongHasRom', '', spot);
        case 'UniteTriads':
            return WayInHongKong("06_HongKong_WanChai_Compound", spot)
                || AtNearest(Class'PatrolPoint', 'QuickInTemple', '', spot);
        case 'GetVirusSchematic':
            return WayInHongKong("06_HongKong_Storage<06_HongKong_WanChai_Canal<06_HongKong_WanChai_Garage<06_HongKong_MJ12lab", spot)
                || AtNearest(Class'ComputerPersonal', '', '', spot);
        case 'DestroyUniversalConstructor':
            return WayInHongKong("06_HongKong_Storage<06_HongKong_WanChai_Canal<06_HongKong_WanChai_Garage<06_HongKong_MJ12lab", spot)
                || AtNearest(Class'CrateExplosiveSmall', 'Shocker', '', spot);
        case 'EscapeVersaLife':
            return AtDataLink('DL_Tong_05', spot);
        case 'LeaveHongKong':
            return WayInHongKong("06_HongKong_WanChai_Compound", spot) || AtJock(spot);
    }
    return False;
}

// The market is at the centre: from there, the maps given; from the others, by the market.
function bool WayInHongKong(string route, out vector spot)
{
    if (route != "")
        route = route $ "<";
    return Way(route $ "06_HongKong_WanChai_Market<06_HongKong_WanChai_Canal<06_HongKong_WanChai_Compound<06_HongKong_VersaLife", spot);
}

// From mission 8 to the end.
function bool FindLastSpot(name goalName, out vector spot)
{
    switch (goalName)
    {
        // Mission 8.
        case 'FindHarleyFilben':
            return Way("08_NYC_Bar<08_NYC_Street", spot) || AtPawn('HarleyFilben', spot);
        case 'KillGreene':
            return Way("08_NYC_FreeClinic<08_NYC_Street", spot) || AtPawn('JoeGreene', spot);
        case 'MeetStantonDowd':
            return Way("08_NYC_Street", spot) || AtPawn('StantonDowd', spot);
        case 'GetExplosives':
            return Way("08_NYC_Smug<08_NYC_Street", spot) || AtPawn('Smuggler', spot);
        case 'GetBackToRoof':
            return Way("08_NYC_Street", spot)
                || AtNearest(Class'GoalCompleteTrigger', 'ReturnedToRoof', '', spot);

        // Mission 9.
        case 'GetAmbrosia':
            return AtNearest(Class'VialAmbrosia', '', '', spot);
        case 'GetIntoSubPen':
        case 'GetAmmo':
            return AtGoalTrigger(goalName, spot) || Way("09_NYC_Ship<09_NYC_Dockyard<09_NYC_ShipFan", spot);
        case 'GetOntoShip':
            return Way("09_NYC_Ship<09_NYC_Dockyard<09_NYC_ShipFan", spot) || AtDataLink('DL_ShipEntry', spot);
        case 'GetBelowDecks':
            return Way("09_NYC_ShipBelow<09_NYC_Ship<09_NYC_Dockyard<09_NYC_ShipFan", spot);
        case 'CutPower':
            return Way("09_NYC_ShipBelow<09_NYC_Ship<09_NYC_Dockyard<09_NYC_ShipFan", spot)
                || AtNearest(Class'ControlPanel', '', 'PowerLogicTrigger', spot);
        case 'ScuttleShip':
            if (Way("09_NYC_ShipBelow<09_NYC_Ship<09_NYC_Dockyard<09_NYC_ShipFan", spot)
                || AtNearest(Class'DeusExMover', 'ShipBreech', '', spot))
                return True;
            return InMap("09_NYC_ShipBelow") && !HasFlag('Bilge') && AtDataLink('DL_Bilge', spot);
        case 'TalkToDowd':
            return AtPawn('StantonDowd', spot);
        case 'EliminateField':
            return AtNearest(Class'BreakableWall', '', 'EMOff', spot);

        // Mission 10. FindSilhouette begins in the graveyard, before the flight.
        case 'FindSilhouette':
            if (InMap("09_NYC_Graveyard"))
                return AtJock(spot);
            return Way("10_Paris_Catacombs_Tunnels<10_Paris_Catacombs<10_Paris_Catacombs_Metro<10_Paris_Entrance", spot)
                || AtPawn('Chad', spot);
        case 'ReportToChad':
            return Way("10_Paris_Catacombs_Tunnels<10_Paris_Catacombs<10_Paris_Catacombs_Metro<10_Paris_Entrance", spot)
                || AtPawn('Chad', spot);
        case 'ClearMall':
            return (!HasFlag('defoequestcomplete')
                    && (Way("10_Paris_Catacombs_Metro<10_Paris_Catacombs<10_Paris_Catacombs_Tunnels<10_Paris_Entrance", spot)
                        || AtNearest(Class'ScriptedPawn', 'mj12metroguards', '', spot)))
                || AtBindName("Defoe", spot);
        case 'KillGreasels':
            return AtNearest(Class'ScriptedPawn', 'SewerGreasel', '', spot) || AtBindName("aimee", spot);
        case 'FreeHostages':
            return AtNearest(Class'ScriptedPawn', 'hostage', '', spot)
                || AtNearest(Class'ScriptedPawn', 'hostage_female', '', spot);
        case 'EscortHostages':
            return AtNearest(Class'GoalCompleteTrigger', 'EscortHostagesGoal', '', spot);
        case 'FindNicolette':
            return Way("10_Paris_Club<10_Paris_Metro<10_Paris_Catacombs_Tunnels<10_Paris_Catacombs<10_Paris_Catacombs_Metro<10_Paris_Entrance", spot)
                || AtPawn('NicoletteDuClare', spot);
        case 'MeetNicolette':
            return Way("10_Paris_Metro<10_Paris_Club", spot) || AtPawn('NicoletteDuClare', spot);
        case 'MeetJaime':
            return Way("10_Paris_Metro<10_Paris_Club", spot) || AtPawn('JaimeReyes', spot);
        case 'GetCrack':
            if (Player.FindInventoryType(Class'VialCrack') != None)
                return AtBindName("Renault", spot);
            return AtNearest(Class'VialCrack', '', '', spot);
        case 'FindEverett':
        case 'FindDuClareComputer':
            return AtDataLink('DL_reached_computer', spot) || AtDataLink('DL_everettcontact', spot);
        case 'GetKeyToCrypt':
            return AtPawn('NicoletteDuClare', spot);
        case 'GoToCrypt':
            return AtDataLink('DL_entered_sewer', spot);

        // Mission 11.
        case 'AccessTemplarComputer':
            return AtNearest(Class'GoalCompleteTrigger', 'templar_upload', '', spot);
        case 'RecoverGold':
            return AtNearest(Class'GoalCompleteTrigger', 'GoldGoalComplete', '', spot);
        case 'GoToMetroStation':
        case 'MeetTobyAtanwe':
            return Way("11_Paris_Underground<11_Paris_Cathedral", spot) || AtPawn('TobyAtanwe', spot)
                || AtDataLink('DL_tobywaiting', spot);
        case 'ContactIlluminati':
        case 'TellEverett':
            return AtPawn('MorganEverett', spot);
        case 'TellLucius':
            return AtNearest(Class'DeusExDecoration', 'LuciusDeBeers', '', spot)
                || AtPawn('LuciusDeBeers', spot);
        case 'KillMechanic':
            return AtBindName("Ray", spot);
        case 'MeetJock':        // also in mission 14
            return AtDataLink('DL_morganhelipad', spot) || AtJock(spot);

        // Mission 12.
        case 'ActivatePower':
            return AtNearest(Class'Keypad3', '', 'overload1', spot) || AtNearest(Class'Keypad3', '', 'overload2', spot);
        case 'DestroyBots':
            return Way("12_Vandenberg_Cmd<12_Vandenberg_Tunnels", spot)
                || AtNearest(Class'ScriptedPawn', 'enemy_bot', '', spot);
        case 'GoToCommunicationsCenter':
            return Way("12_Vandenberg_Cmd<12_Vandenberg_Tunnels", spot) || AtBindName("TonyMares", spot);
        case 'FindGarySavage':
            return Way("12_Vandenberg_Computer<12_Vandenberg_Cmd<12_Vandenberg_Tunnels", spot)
                || AtPawn('GarySavage', spot);
        case 'UplinkDaedalus':
        case 'FixComputer':
            return Way("12_Vandenberg_Computer<12_Vandenberg_Cmd<12_Vandenberg_Tunnels", spot)
                || AtDataLink('DL_Heliosborn', spot);
        case 'ListenToPage':
            return Way("12_Vandenberg_Computer<12_Vandenberg_Cmd<12_Vandenberg_Tunnels", spot)
                || AtNearest(Class'FlagTrigger', 'bobtalk', '', spot);
        case 'FindJock':
            return Way("12_Vandenberg_Cmd<12_Vandenberg_Computer<12_Vandenberg_Tunnels", spot)
                || AtJock(spot) || AtDoor("12_Vandenberg_Gas", spot);
        case 'RescueTiffany':
            return Way("12_Vandenberg_Gas<12_Vandenberg_Cmd<12_Vandenberg_Computer<12_Vandenberg_Tunnels", spot)
                || AtPawn('TiffanySavage', spot);
        case 'ReturnToHelicopter':
            return AtJock(spot);

        // Mission 14.
        case 'StealSub':
            return Way("14_OceanLab_Lab<14_Vandenberg_Sub", spot);
        case 'GetSchematic':
            return Way("14_OceanLab_UC<14_OceanLab_Lab<14_Vandenberg_Sub", spot) || AtDataLink('DL_downloaded', spot);
        case 'MeetSavage':
            return Way("14_Vandenberg_Sub<14_OceanLab_Lab<14_OceanLab_UC", spot) || AtPawn('GarySavage', spot)
                || AtJock(spot);
        case 'AbortLaunch':
            return AtNearest(Class'Switch1', '', 'abort', spot);
        case 'ReprogramMissile':
            return AtNearest(Class'ComputerSecurity', '', '', spot);
        case 'PreventSabotage':
            return AtPawn('HowardStrong', spot);

        // Mission 15.
        case 'EnterBlastDoors':
            return AtDataLink('DL_Bunker_blastdoor', spot);
        case 'PowerElevator':
            return AtNearest(Class'Button1', '', 'power_dispatcher', spot);
        case 'PenetrateBunker':
            return AtDataLink('DL_tong_reached_bunker', spot);
        case 'TalkToMorgan':
            return AtNearest(Class'Switch2', '', 'morgan_talks', spot);
        case 'SeeHelios':
            return Way("15_Area51_Final<15_Area51_Entrance<15_Area51_Page", spot)
                || AtDataLink('DL_Final_Helios_Come', spot);
        case 'KillPage':
            return Way("15_Area51_Page<15_Area51_Final<15_Area51_Entrance", spot)
                || AtNearest(Class'BobPageAugmented', '', '', spot);
        case 'OverloadForceField':
            return Way("15_Area51_Page<15_Area51_Final<15_Area51_Entrance", spot) || AtFusionReactor(spot);
        case 'DestroyArea51':
            if (HasFlag('coolantcut'))
                return False;
            return Way("15_Area51_Page<15_Area51_Final<15_Area51_Entrance", spot)
                || AtNearest(Class'Switch1', '', 'coolant_switch', spot);
        case 'ReturnToReactorLab':
            return Way("15_Area51_Final<15_Area51_Page", spot) || AtDataLink('DL_Tong4', spot);
        case 'ActivateReactors':
            return Way("15_Area51_Final<15_Area51_Page", spot)
                || AtNearest(Class'Switch1', '', 'destroy_generator', spot);
        case 'DeactivateLocks':
            return Way("15_Area51_Page<15_Area51_Final<15_Area51_Entrance", spot)
                || AtDataLink('DL_Final_Helios06_5', spot);
        case 'MergeWithHelios':
            return Way("15_Area51_Final<15_Area51_Page", spot)
                || AtNearest(Class'DataLinkTrigger', 'Merge_helios', '', spot);
    }
    return False;
}

function bool HasFlag(name flagName)
{
    return (Player.FlagBase != None) && Player.FlagBase.GetBool(flagName);
}

function string CurrentMap()
{
    local DeusExLevelInfo info;

    info = Player.GetLevelInfo();
    if (info == None)
        return "";
    return Caps(info.MapName);
}

function bool InMap(string map)
{
    return CurrentMap() == Caps(map);
}

// The door towards the first map of the route, "goal<next to it<farther..." False in that map,
// and where none of them can be reached. Doors do not move: kept for half a second.
function bool Way(string route, out vector spot)
{
    local string here, map, rest;
    local float now;
    local int i, slot;

    here = CurrentMap();
    now = Player.Level.TimeSeconds;
    for (i = 0; i < 12; i++)
        if ((wayRoutes[i] == route) && (wayMaps[i] == here) && (now >= wayTimes[i]) && (now < wayTimes[i] + 0.5))
        {
            if (wayFound[i] == 0)
                return False;
            spot = waySpots[i];
            spotFloor = wayFloors[i];
            return True;
        }
    slot = nextWay;
    nextWay = (nextWay + 1) % 12;
    wayRoutes[slot] = route;
    wayMaps[slot] = here;
    wayTimes[slot] = now;
    wayFound[slot] = 0;

    rest = route;
    while (rest != "")
    {
        i = InStr(rest, "<");
        if (i < 0)
        {
            map = rest;
            rest = "";
        }
        else
        {
            map = Left(rest, i);
            rest = Mid(rest, i + 1);
        }
        if (Caps(map) == here)
            return False;
        if (AtDoor(map, spot))
        {
            wayFound[slot] = 1;
            waySpots[slot] = spot;
            wayFloors[slot] = spotFloor;
            return True;
        }
    }
    return False;
}

// The closest way to another map: also the lifts, boats and helicopters (MapExit). The whole name:
// some begin like others.
function bool AtDoor(string map, out vector spot)
{
    local NavigationPoint N;
    local Teleporter T;
    local MapExit E;
    local float dist, best;
    local bool bFound;

    foreach Player.AllActors(Class'NavigationPoint', N)
    {
        T = Teleporter(N);
        E = MapExit(N);
        if (((T != None) && LeadsTo(T.URL, map)) || ((E != None) && LeadsTo(E.DestMap, map)))
        {
            dist = VSize(N.Location - Player.Location);
            if (!bFound || (dist < best))
            {
                SetSpot(N, spot);
                best = dist;
                bFound = True;
            }
        }
    }
    return bFound;
}

function bool LeadsTo(string url, string map)
{
    local string next;

    if (Caps(Left(url, Len(map))) != Caps(map))
        return False;
    next = Mid(url, Len(map), 1);
    return (next == "") || (next == "#") || (next == "?") || (next == ".") || (next == " ");
}

// The closest one, even hidden (triggers), with this tag and this event ('' for any). Not those that
// are dead, destroyed, hacked, carried, or not there yet.
function bool AtNearest(class<Actor> kind, name tagName, name eventName, out vector spot)
{
    local Actor A;
    local float dist, best;
    local bool bFound;

    foreach Player.AllActors(kind, A)
        if (IsFor(A, tagName, eventName))
        {
            dist = VSize(A.Location - Player.Location);
            if (!bFound || (dist < best))
            {
                SetSpot(A, spot);
                best = dist;
                bFound = True;
            }
        }
    return bFound;
}

function bool IsFor(Actor A, name tagName, name eventName)
{
    if (A.bDeleteMe || ((tagName != '') && (A.Tag != tagName)) || ((eventName != '') && (A.Event != eventName)))
        return False;
    if ((Pawn(A) != None) && (A.bHidden || (Pawn(A).Health <= 0)))
        return False;
    if ((Inventory(A) != None) && (A.Owner != None))
        return False;
    if ((DeusExMover(A) != None) && DeusExMover(A).bDestroyed)
        return False;
    return (HackableDevices(A) == None) || (HackableDevices(A).hackStrength > 0.0);
}

// Where a message of the infolink is heard.
function bool AtDataLink(name linkName, out vector spot)
{
    local DataLinkTrigger D;
    local float dist, best;
    local bool bFound;

    foreach Player.AllActors(Class'DataLinkTrigger', D)
        if (D.datalinkTag == linkName)
        {
            dist = VSize(D.Location - Player.Location);
            if (!bFound || (dist < best))
            {
                SetSpot(D, spot);
                best = dist;
                bFound = True;
            }
        }
    return bFound;
}

function bool AtGoalTrigger(name goalName, out vector spot)
{
    local GoalCompleteTrigger G;
    local float dist, best;
    local bool bFound;

    foreach Player.AllActors(Class'GoalCompleteTrigger', G)
        if (G.goalName == goalName)
        {
            dist = VSize(G.Location - Player.Location);
            if (!bFound || (dist < best))
            {
                SetSpot(G, spot);
                best = dist;
                bFound = True;
            }
        }
    return bFound;
}

// The helicopter: a character in some maps, a vehicle in others.
function bool AtJock(out vector spot)
{
    local Vehicles V;
    local bool bFound;

    if (AtBindName("Jock", spot))
        return True;
    foreach Player.AllActors(Class'Vehicles', V)
        if ((V.BindName ~= "Jock") && !V.bHidden && !V.bDeleteMe)
        {
            SetSpot(V, spot);
            bFound = True;
            break;
        }
    return bFound;
}

// The barrels of mission 3: the one of this map, or the way to those that are left.
function bool AtBarrel(out vector spot)
{
    if ((InMap("03_NYC_Airfield") && !HasFlag('BoatDocksAmbrosia'))
        || (InMap("03_NYC_AirfieldHeliBase") && !HasFlag('HelicopterBaseAmbrosia'))
        || (InMap("03_NYC_747") && !HasFlag('747Ambrosia')))
        return AtNearest(Class'BarrelAmbrosia', '', '', spot);
    if (!HasFlag('HelicopterBaseAmbrosia')
        && Way("03_NYC_AirfieldHeliBase<03_NYC_Airfield<03_NYC_MolePeople<03_NYC_Hangar<03_NYC_747", spot))
        return True;
    if (!HasFlag('BoatDocksAmbrosia')
        && Way("03_NYC_Airfield<03_NYC_AirfieldHeliBase<03_NYC_Hangar<03_NYC_747<03_NYC_MolePeople", spot))
        return True;
    return !HasFlag('747Ambrosia')
        && Way("03_NYC_747<03_NYC_Hangar<03_NYC_Airfield<03_NYC_AirfieldHeliBase<03_NYC_MolePeople", spot);
}

// The two computers of the headquarters, elsewhere in Revision: by the account they share.
function bool AtKillphrase(out vector spot)
{
    local Computers C;
    local float dist, best;
    local bool bFound, bPart;
    local int i;

    if (HasFlag('KnowsAnnasKillphrase1') && HasFlag('KnowsAnnasKillphrase2'))
        return False;
    foreach Player.AllActors(Class'Computers', C)
    {
        bPart = False;
        for (i = 0; i < 8; i++)
            if (C.UserList[i].userName ~= "demiurge")
                bPart = True;
        if (bPart && !C.specialOptions[0].bAlreadyTriggered)
        {
            dist = VSize(C.Location - Player.Location);
            if (!bFound || (dist < best))
            {
                SetSpot(C, spot);
                best = dist;
                bFound = True;
            }
        }
    }
    return bFound;
}

// The four of the last map, then the control room.
function bool AtFusionReactor(out vector spot)
{
    if (!HasFlag('Node1_Frobbed'))
        return AtNearest(Class'Keypad3', '', 'node1', spot);
    if (!HasFlag('Node2_Frobbed'))
        return AtNearest(Class'Keypad3', '', 'node2', spot);
    if (!HasFlag('Node3_Frobbed'))
        return AtNearest(Class'Keypad3', '', 'node3', spot);
    if (!HasFlag('Node4_Frobbed'))
        return AtNearest(Class'Keypad3', '', 'node4', spot);
    return AtNearest(Class'Switch1', '', 'kill_page', spot);
}

// The feet, not the middle: someone sitting or crouching is still on the same floor. A boat is
// much taller than a person, hence the limit.
function SetSpot(Actor A, out vector spot)
{
    spot = A.Location;
    spotFloor = A.Location.Z - FMin(A.CollisionHeight, 50.0);
}

function bool AtPawn(name pawnClass, out vector spot)
{
    local ScriptedPawn P;
    local bool bFound;

    foreach Player.AllActors(Class'ScriptedPawn', P)
        if (P.IsA(pawnClass) && !P.bHidden && !P.bDeleteMe && (P.Health > 0))
        {
            SetSpot(P, spot);
            bFound = True;
            break;
        }
    return bFound;
}

// For a character without a class or a tag of its own: the name it has in the conversations.
function bool AtBindName(string pawnName, out vector spot)
{
    local ScriptedPawn P;
    local bool bFound;

    foreach Player.AllActors(Class'ScriptedPawn', P)
        if ((P.BindName ~= pawnName) && !P.bHidden && !P.bDeleteMe && (P.Health > 0))
        {
            SetSpot(P, spot);
            bFound = True;
            break;
        }
    return bFound;
}

// For what shares its class with others: the tag it has in the map.
function bool AtTag(class<Actor> kind, name tagName, out vector spot, optional bool bEvenHidden)
{
    local Actor A;
    local bool bFound;

    foreach Player.AllActors(kind, A, tagName)
        if ((bEvenHidden || !A.bHidden) && !A.bDeleteMe && ((Pawn(A) == None) || (Pawn(A).Health > 0)))
        {
            SetSpot(A, spot);
            bFound = True;
            break;
        }
    return bFound;
}

function bool AtVehicle(name vehicleClass, out vector spot)
{
    local Vehicles V;
    local bool bFound;

    foreach Player.AllActors(Class'Vehicles', V)
        if (V.IsA(vehicleClass) && !V.bHidden && !V.bDeleteMe)
        {
            SetSpot(V, spot);
            bFound = True;
            break;
        }
    return bFound;
}

// The way back to the street of mission 2. Not from the warehouse: nothing left to do outside.
function bool AtStreet(out vector spot)
{
    return !AtExit("#FromWarehouseAlley", spot) && AtExit("02_NYC_Street", spot);
}

// The door to another map: the closest one, the subway has three. Or to either of two maps.
function bool AtExit(string map, out vector spot, optional string otherMap)
{
    local Teleporter T;
    local float dist, best;
    local bool bFound;

    foreach Player.AllActors(Class'Teleporter', T)
        if ((InStr(Caps(T.URL), Caps(map)) >= 0)
            || ((otherMap != "") && (InStr(Caps(T.URL), Caps(otherMap)) >= 0)))
        {
            dist = VSize(T.Location - Player.Location);
            if (!bFound || (dist < best))
            {
                SetSpot(T, spot);
                best = dist;
                bFound = True;
            }
        }
    return bFound;
}

// Where a marker is on the screen (x, y), and its direction from the centre as a part of the oval
// (dx, dy). False when it is out of sight: then on the oval itself.
function bool Locate(int i, vector eye, out float x, out float y, out float dx, out float dy)
{
    local vector offset;
    local rotator turn;
    local float dist;
    local bool bSeen;

    offset = (spots[i] - eye) << Player.ViewRotation;       // X ahead, Y to the right, Z up
    bSeen = (offset.X > 0) && ConvertVectorToCoordinates(spots[i], x, y);
    if (bSeen)
    {
        dx = (x - width * 0.5) / (width * OVAL_X);
        dy = (y - height * 0.5) / (height * OVAL_Y);
    }
    else
    {
        // How much to turn and to look up. Not the view's axes: for what is behind, they
        // swap up and down with the slightest look at the floor.
        turn = rotator(spots[i] - eye);
        dx = SignedAngle(turn.Yaw - Player.ViewRotation.Yaw) * Cos(SignedAngle(turn.Pitch) * Pi / 32768.0)
            / (width * OVAL_X);
        dy = -SignedAngle(turn.Pitch - Player.ViewRotation.Pitch) / (height * OVAL_Y);
    }
    dist = Sqrt(dx * dx + dy * dy);
    if (!bSeen || (dist > 1.0))
    {
        bSeen = False;
        if (dist < 0.000001)
        {
            dx = 0;
            dy = 1;
        }
        else
        {
            dx /= dist;
            dy /= dist;
        }
        x = width * (0.5 + dx * OVAL_X);
        y = height * (0.5 + dy * OVAL_Y);
    }
    return bSeen;
}

event DrawWindow(GC gc)
{
    local vector offset, eye;
    local rotator turn;
    local float x, y, dx, dy, labelX, labelY;
    local float usedX[12], usedY[12];
    local float seenX[12], seenY[12];
    local byte bInSight[12];
    local float s, size, labelW, labelH;
    local bool bSeen;
    local int i, j, k, placed;
    local ControllerRootWindow root;

    Refresh();
    if (markCount == 0)
        return;
    // Not over the wheels. The radar still shows them.
    root = ControllerRootWindow(GetRootWindow());
    if ((root != None) && (root.radial != None) && root.radial.bOpen)
        return;

    s = 1.0;
    if (width < LARGE_WIDTH)
        s = COMPACT;
    labelW = int(LABEL_W * s);
    labelH = int(LABEL_H * s) + 1;

    eye = Player.Location;
    eye.Z += Player.BaseEyeHeight;
    for (i = 0; i < markCount; i++)
        if (Locate(i, eye, x, y, dx, dy))
        {
            bInSight[i] = 1;
            seenX[i] = x;
            seenY[i] = y;
        }

    // Those in sight first: they keep their place next to their icon, and the others, whose icon
    // moves with the label, go around them.
    for (k = 0; k < markCount * 2; k++)
    {
        i = k % markCount;
        bSeen = Locate(i, eye, x, y, dx, dy);
        if (bSeen != (k < markCount))
            continue;
        bMarkSeen = bSeen;
        AvoidDisplays(s, labelW, labelH, x, y);
        x = int(x);
        y = int(y);

        // The label goes where there is room, next to those already there. Out of sight, the
        // icon goes with it.
        if (LabelOnLeft(x, labelW))
            labelX = int(x - LABEL_GAP * s - labelW);
        else
            labelX = int(x + LABEL_GAP * s);
        // Side by side: not over the icon of the next one.
        if (bSeen && (labelX > x) && (x - LABEL_GAP * s - labelW > width * 0.2))
            for (j = 0; j < markCount; j++)
                if ((j != i) && (bInSight[j] != 0) && (seenX[j] > x) && (seenX[j] - ICON * s * 0.5 < labelX + labelW)
                    && (Abs(seenY[j] - y) < labelH))
                {
                    labelX = int(x - LABEL_GAP * s - labelW);
                    break;
                }
        labelY = int(y - labelH * 0.5);
        for (j = 0; j < placed; j++)
            if ((Abs(labelX - usedX[j]) < labelW + ICON * s) && (Abs(labelY - usedY[j]) < labelH + 2.0))
            {
                if (y > height * 0.6)
                    labelY = usedY[j] - labelH - 2.0;       // the belt is below
                else
                    labelY = usedY[j] + labelH + 2.0;
                j = -1;         // again from the first one
            }
        usedX[placed] = labelX;
        usedY[placed] = labelY;
        placed++;
        if (!bSeen)
        {
            y = int(labelY + labelH * 0.5);
            // Moved under the radar by the others.
            AvoidRadar(s, labelW, labelH, x, y);
            if (!LabelOnLeft(x, labelW))
                labelX = int(x + LABEL_GAP * s);
        }

        gc.SetStyle(DSTY_Translucent);
        SetMarkColor(gc, i, 1.0);
        size = int(ICON * s);
        gc.DrawStretchedTexture(int(x - size * 0.5), int(y - size * 0.5), size, size,
            levels[i] * ICON, 0, ICON, ICON, Texture'DXController.ObjectiveIcons');
        if (!bSeen)
        {
            offset = vect(0, 0, 0);
            offset.X = -dy * height * OVAL_Y;       // up...
            offset.Y = dx * width * OVAL_X;         // ...and right: clockwise from the top
            offset = Normal(offset);
            turn = rotator(offset);
            j = ((turn.Yaw + 2048) & 65535) / 4096;
            size = int(SMALL_ICON * s);
            gc.DrawStretchedTexture(int(x + offset.Y * ARROW_GAP * s - size * 0.5), int(y - offset.X * ARROW_GAP * s - size * 0.5),
                size, size, (j & 7) * SMALL_ICON, ICON + (j / 8) * SMALL_ICON, SMALL_ICON, SMALL_ICON,
                Texture'DXController.ObjectiveIcons');
        }
        DrawLabel(gc, i, labelX, labelY, labelW, labelH);
    }
}

// In sight, only when there is no room on the right: next to another marker, a label on the
// other side would have to move under that one, away from its icon. Out of sight, always on
// the right part of the screen, for the arrow is on the other side.
function bool LabelOnLeft(float x, float labelW)
{
    if (!bMarkSeen)
        return x > width * 0.7;
    return x + labelW * (1.0 + LABEL_GAP / LABEL_W) > width * 0.95;
}

// -32768 to 32767.
function float SignedAngle(int angle)
{
    angle = angle & 65535;
    if (angle > 32767)
        angle -= 65536;
    return angle;
}

// Not under the messages, the radar nor the belt: the closest place next to them.
function AvoidDisplays(float s, float labelW, float labelH, out float x, out float y)
{
    local DXCHUD hud;
    local float up, side;

    hud = DXCHUD(GetParent());
    if (hud == None)
        return;
    up = labelH * 0.5 + ARROW_GAP * s;
    side = (ARROW_GAP + SMALL_ICON * 0.5) * s;
    if (IsUnder(hud.msgLog, x, y, side, labelW, labelH))
        y = hud.msgLog.y + hud.msgLog.height + up;
    if (IsUnder(hud.infolink, x, y, side, labelW, labelH))
        y = hud.infolink.y + hud.infolink.height + up;
    if (IsUnder(hud.belt, x, y, side, labelW, labelH))
        y = hud.belt.y - up;
    if (IsUnder(hud.barkDisplay, x, y, side, labelW, labelH))
        y = hud.barkDisplay.y - up;
    if (IsUnder(hud.ConWindow, x, y, side, labelW, labelH))
        y = hud.ConWindow.y - up;
    AvoidRadar(s, labelW, labelH, x, y);
}

function AvoidRadar(float s, float labelW, float labelH, out float x, out float y)
{
    local Window radar;
    local float side;

    if (DXCHUD(GetParent()) == None)
        return;
    radar = DXCHUD(GetParent()).radarDisplay;
    side = (ARROW_GAP + SMALL_ICON * 0.5) * s;
    if (IsUnder(radar, x, y, side, labelW, labelH))
        x = radar.x + radar.width + side;
}

function bool IsUnder(Window display, float x, float y, float side, float labelW, float labelH)
{
    local float left, right;

    if ((display == None) || !display.IsVisible() || (display.width < 2.0))
        return False;
    if (LabelOnLeft(x, labelW))
    {
        left = x - side - labelW;
        right = x + side;
    }
    else
    {
        left = x - side;
        right = x + side + labelW;
    }
    return (right > display.x) && (left < display.x + display.width)
        && (y + labelH * 0.5 > display.y) && (y - labelH * 0.5 < display.y + display.height);
}

function DrawLabel(GC gc, int i, float x, float y, float w, float h)
{
    local string id;

    gc.SetStyle(DSTY_Modulated);
    gc.DrawStretchedTexture(x, y, w, h, 0, 0, LABEL_W, LABEL_H, Texture'DXController.ObjectiveBack');
    gc.SetStyle(DSTY_Translucent);
    SetMarkColor(gc, i, 0.6);
    gc.DrawStretchedTexture(x, y, w, h, 0, 0, LABEL_W, LABEL_H, Texture'DXController.ObjectiveFrame');

    if (bPrimary[i] != 0)
        id = "M" $ numbers[i];
    else
        id = "S" $ numbers[i];
    gc.SetStyle(DSTY_Masked);
    if (w < LABEL_W)
        gc.SetFont(Font'DeusExUI.FontMenuSmall');
    else
        gc.SetFont(Font'DeusExUI.FontMenuTitle');
    gc.SetTextColor(GetMarkColor(i));
    gc.SetAlignments(HALIGN_Left, VALIGN_Center);
    gc.DrawText(x + w * 0.08, y, w * 0.30, h, id);
    gc.SetAlignments(HALIGN_Right, VALIGN_Center);
    gc.DrawText(x + w * 0.35, y, w * 0.57, h, int(VSize(spots[i] - Player.Location) / UNITS_PER_M) @ "M");
}

// Called by the radar.
function DrawRadarIcon(GC gc, int i, float x, float y)
{
    local int srcX, srcY;

    srcX = 3 * ICON;
    if (levels[i] == LEVEL_ABOVE)
        srcX += SMALL_ICON;
    else if (levels[i] == LEVEL_BELOW)
        srcY = SMALL_ICON;
    SetMarkColor(gc, i, 1.0);
    gc.DrawTexture(int(x) - SMALL_ICON / 2, int(y) - SMALL_ICON / 2, SMALL_ICON, SMALL_ICON,
        srcX, srcY, Texture'DXController.ObjectiveIcons');
}

function color GetMarkColor(int i)
{
    if (bPrimary[i] != 0)
        return colPrimary;
    return colSecondary;
}

function SetMarkColor(GC gc, int i, float strength)
{
    local color col;

    col = GetMarkColor(i);
    col.R = int(col.R * strength);
    col.G = int(col.G * strength);
    col.B = int(col.B * strength);
    gc.SetTileColor(col);
}

defaultproperties
{
    refreshTime=-1.0
    colPrimary=(R=235,G=178,B=50,A=255)
    colSecondary=(R=140,G=195,B=235,A=255)
}
