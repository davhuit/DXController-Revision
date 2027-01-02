//=============================================================================
// DXCPlayer -- Deus Ex: Revision port of DXController's DeusExPlayer edits.
//
// DXController edits DeusEx.DeusExPlayer directly; Revision's DeusEx.u has no
// source and cannot be rebuilt, so the player-side behaviour lives in this
// subclass of Revision's player, selected in RevisionUser.ini:
//
//   [DefaultPlayer]
//   Class=DXController.DXCPlayer
//
// (RevGameInfo.Login accepts any subclass of RevJCDentonMale.)
//
// Nothing here replaces one of Revision's functions: every hook runs Revision's
// code first (Super) and adjusts afterwards, except UpdateRotation, which is
// DXController's own override of Engine.PlayerPawn.UpdateRotation (nothing in
// Revision's chain overrides it).
//
// All adjustments only apply while the gamepad L-stick is deflected
// (GamepadStickMag > 0): keyboard/mouse play is unchanged.
//
// Saves record the player class, so games saved with DXCPlayer need
// DXController.u to load (same as any mod that adds a player class).
//=============================================================================
class DXCPlayer extends RevJCDentonMale;

const GamepadWalkRunThreshold     = 0.60;
const GamepadWalkRunThresholdHyst = 0.05;
const GamepadMinScaledSpeed       = 30;
const GamepadWalkAnimSpeedFraction = 0.50;

var float ViewPitchCarry, ViewYawCarry;
var float BaseWaterSpeed;
var travel bool bUnlimitedAmmo;     // Cheats page
var travel bool bAmphibious;        // the same
var DeusExWeapon ReloadingWeapon;   // see ResumeFire

// --- Snap to target (GameplaySettings.AimSnap, off by default) --------------
var ScriptedPawn SnapTarget;
var Actor        SnapThing;      // or a target of a shooting range, or a mine on a wall
var float        SnapTimeLeft;
var float        SnapHiddenTime; // how long the target has been out of sight
var rotator      SnapLastAim;    // direction of the target on the last frame
var rotator      SnapLastView;   // view at the end of the last frame
var float        SnapKickPitch, SnapKickYaw;    // recoil not recovered yet
var float        SnapKickAfter;  // still counting the recoil after the target is lost
var bool         bSnapHeld;      // LT held since a lock, even if that target is gone
var int          SnapClip;       // shots fired from the clip, to notice a new one
var float        SnapJoltLeft;   // the recoil is left alone for that long
var bool         bSnapFlicked;   // R-stick flicked sideways, not back to the centre yet
var bool         bSnapHoldStick; // that flick changed the target: it must not turn the view

const SnapTime        = 0.12;    // seconds to reach the target
const SnapMaxDist     = 2400.0;  // about 45 m
const SnapFlameDist   = 429.0;   // flamethrower: 8 m, its flames rarely hit at 8.2 (measured)
const SnapFlameKeep   = 500.0;   // about 9.4 m: stop following
const SnapFlameCos    = 0.94;    // flamethrower: 20 degrees, its targets are close and move a lot
const SnapFlameNear   = 0.906;   // and 25 degrees closer than SnapCloseDist
const SnapBowDist     = 1484.0;  // mini-crossbow: 28 m; farther, only by hand
const SnapBowKeep     = 1650.0;  // 31 m
const SnapPistolDist  = 1590.0;  // pistol: 30 m, hit without aiming carefully (measured)
const SnapPistolKeep  = 1750.0;  // 33 m
const SnapStealthDist = 1330.0;  // stealth pistol: 25 m, never missed there (measured)
const SnapStealthKeep = 1484.0;  // 28 m
const SnapSawedDist   = 1065.0;  // sawed-off shotgun: 20 m, most shots miss at 21 (measured)
const SnapSawedKeep   = 1220.0;  // 23 m
const SnapRifleDist   = 1330.0;  // assault rifle: 25 m, about half of the bursts miss farther (measured)
const SnapRifleKeep   = 1484.0;  // 28 m
const SnapShotgunDist = 1590.0;  // assault shotgun: 30 m, a few pellets in the legs, often missed farther (measured)
const SnapShotgunKeep = 1750.0;  // 33 m
const SnapPlasmaDist  = 1330.0;  // plasma rifle: 25 m, always hit up to 26, most shots miss at 27.5 (measured)
const SnapPlasmaKeep  = 1484.0;  // 28 m
const SnapGEPDist     = 1855.0;  // GEP gun: 35 m, 9 rockets out of 10 hit from 31 to 36 m (measured)
const SnapGEPKeep     = 2014.0;  // 38 m
const SnapPS20Dist    = 1855.0;  // PS20: 35 m, 4 shots out of 4 hit from 36.5 to 38.4, 2 out of 5 from 41 to 44 (measured)
const SnapPS20Keep    = 2014.0;  // 38 m
const SnapKnifeDist   = 954.0;   // throwing knives: 18 m, 13 out of 13 up to 19, none from 20 (measured)
const SnapKnifeKeep   = 1113.0;  // 21 m
const SnapPepperDist  = 429.0;   // pepper gun: 8 m, a long burst hits at 8.5, never at 12 (measured)
const SnapPepperKeep  = 500.0;   // about 9.4 m, same as the flamethrower
const SnapMeleeDist   = 1065.0;  // melee: 20 m, well beyond its reach (about 2 m), to run at the target
const SnapMeleeKeep   = 1220.0;  // 23 m
const SnapMeleeCos    = 0.866;   // 30 degrees at any distance: catches the next enemy, or one running away
const SnapHostileCos  = 0.978;   // 12 degrees around the crosshair
const SnapCloseCos    = 0.94;    // 20 degrees for a hostile closer than SnapCloseDist
const SnapCloseDist   = 300.0;   // about 5 m
const SnapOtherCos    = 0.99;    // 8 degrees for allies and civilians
const SnapKeepCos     = 0.87;    // turned away by more than 30 degrees: stop following
const SnapLostTime    = 0.3;     // out of sight for longer: stop following
const SnapRecoilTime  = 0.15;    // how fast the view comes back after a shot
const SnapRecoilAuto  = 0.08;    // same, automatic weapons (constant recoil)
const SnapJoltTime    = 0.20;    // assault shotgun: free recoil after each shell (about 7 degrees)
const SnapJoltBack    = 0.07;    // then back before the next one (a shell every 0.4 s)
const SnapPlasmaTime  = 0.10;    // plasma rifle: the same, about 12 degrees
const SnapPlasmaBack  = 0.20;
const SnapAfterTime   = 0.5;     // the shot that kills: its recoil comes after the death
const SnapMineDist    = 640.0;   // mines on the walls: 12 m, they beep at 2.4 (see PickMine)
const SnapMineKeep    = 800.0;   // 15 m
const SnapFlickOn     = 0.70;    // R-stick flick: share of the full deflection
const SnapFlickOff    = 0.25;    // back to the centre, ready for another flick
const SnapSwitchMax   = 10923;   // 60 degrees on each side of the current target

// --- Back hits (fork) -------------------------------------------------------
// The game only counts the middle third of the back, above the waist, as
// "torso"; the rest is an arm or a leg, so a baton hit from behind often fails.
// With the melee back assist (GameplaySettings, off by default),
// any such melee hit except the head is moved to the torso.
var bool  bBackHitDebug;      // BackHitDebug: shows each melee hit on screen
var float LastBackHitTime;    // one bonus per swing (the nano sword traces twice)

const WalkPickUpMargin  = 10;    // around the player
const WalkPickUpAhead   = 40;    // in front
const WalkPickUpHeight  = 30;    // above the feet: the floor, not the tables
const WalkForgetDist    = 200;   // items left there can be taken again from this far
const LootReach         = 112;   // crates: as far as an item can be picked up
const BackHitMaxRange   = 96;    // melee weapons only (they use 80)
const BackHitTorsoHalf  = 0.30;  // x CollisionRadius; the game's limit is 0.35
const BackHitHeadLimit  = 0.70;  // x CollisionHeight, same as the game
const BackHitTorsoLow   = 0.05;  // x CollisionHeight, just above the waist
const BackHitDepth      = 0.30;  // x CollisionRadius, behind the body's centre
const BackHitTorsoShare = 0.05;  // 5% of the target's base torso (or head) health

// --- Third-person cover (GameplaySettings, off by default) -------------------
// D-pad left / right held: only the view goes round the corner, the player stays
// hidden. Everything then starts from that point beside the player: the camera, the
// shots and the aim assist, so the crosshair is always right. RT alone fires blind,
// less accurate; with LT the player really leans out, and aims.
const LeanViewBack  = 72.0;     // behind the eye
const LeanViewSide  = 45.0;     // to the open side: the player at the edge of the screen
const LeanViewDown  = 8.0;
const LeanViewRise  = 22.0;     // crouched: the body is drawn taller than the eyes are
const LeanViewOut   = 20.0;     // with LT, how far the player comes out (the game: 40)
const LeanTurnYaw   = 24576.0;  // hidden: the player's body turned by 135 degrees, back to the wall
const LeanTurnTime  = 0.25;
const LeanBlindAim  = 0.05;     // blind fire: up to about 3 degrees off
const LeanViewFirst = 0.4;      // closer than that the camera would be inside the head
var bool  bLeanBehind;
var float LeanView;             // 0..1, how far the camera is
var float LeanRise;             // 0..LeanViewRise
var float LeanViewDir;          // -1 left, +1 right
var float LeanTurn;             // added to the yaw while the player is drawn
var bool  bLeanTurned;
var rotator LeanRealRotation;

// Put away with the R-stick click, for the next click to take it back: see
// ControllerConsole.TogglePutAway.
var transient Inventory PutAwayItem;

// Small item next to the crosshair: see HighlightCenterObject.
var transient Inventory NearItem;
var transient float NearItemTime;

const SmallItemRadius = 12.0;   // lockpicks and smaller
const SmallItemMargin = 7.0;    // about 13 cm more on every side

// Crate within reach, aimed at or hit: see NoteCrate and LootBrokenCrate.
var transient Containers LootCrate;
var transient bool bLootCrate;
var transient vector LootSpot;
var transient float LootRadius;

// GameplaySettings.StrictRefusal: the game's own message says to try again.
var localized string StrictRefusedString;
var localized string nameOf[16];     // see GetDisplayName
var localized string nameShown[16];

// Tidying the inventory: see TidyInventory. Only used within one call.
var transient byte PackGrid[64];
var transient Inventory PackItems[60];
var transient int PackCount;
var transient int PackX[60];
var transient int PackY[60];
var transient int PackBestX[60];
var transient int PackBestY[60];

// --- Bigger inventory (GameplaySettings.BigBag, off by default) --------------
// The game's own grid of taken squares, invSlots, stops at 30: this one replaces it.
const BagCols    = 5;           // the game's
const BagRows    = 6;
const BigBagCols = 7;
const BigBagRows = 8;
// The cheats that were on, see KeepCheats.
var travel bool bKeptGod, bKeptGhost, bKeptInvisible, bKeptBehind;
var transient int KeptChecks;
var travel int RadarGiven;              // see SyncRadarAugs
var localized string RadarRefundText;
var localized string RoofGoalText;      // see GiveRoofGoal
var localized string BaseGoalText;      // see GiveBaseGoal
var travel byte BagSlots[64];

// --- Stacks of 99 (GameplaySettings.StackMode, off by default) ---------------
const BigStack   = 99;
const SmokeStack = 50;          // cigarettes: the game remembers the picture of each pack, up to 50
var transient float NextStackCheck;
var transient float LastCellTime;              // see MaintainEnergy
var transient bool bHangarKeypadDone;          // see FixHangarKeypad
var transient bool bAnnaBushesDone;            // see FixAnnaInBatteryPark
var transient int HelicopterChecks;            // see GiveHelicopterGoal
var transient int AnnaStuckChecks;             // see FixAnnaInBatteryPark
var transient bool bToolsFull, bHealFull;       // see CheckFullStacks

// Items on the floor (GameplaySettings.WalkPickUp): see UpdateWalkPickUp.
var transient float WalkPickUpTime;
var transient Inventory WalkLeft[16];   // refused by the game or dropped by the player
var transient int WalkLeftNext;

function bool WantsLeanView()
{
    if (!Class'GameplaySettings'.Default.ThirdPersonCover || (Level.NetMode != NM_Standalone) || !IsInState('PlayerWalking')
        || ((GetGamepadLean() == 0) && (Abs(curLeanDist) < 8.0)) || bSpyDroneActive || InConversation())
        return False;
    // Walking away with the D-pad still held: out of cover, like the game's own lean.
    if (VSize(Velocity) >= 10.0)
        return False;
    // The binoculars and the scopes need the first-person view.
    if ((inHand != None) && inHand.IsA('Binoculars') && inHand.bActive)
        return False;
    return (DeusExWeapon(Weapon) == None) || !DeusExWeapon(Weapon).bZoomed;
}

// Hidden and still: back to the wall, looking to the open side. Turns round again to
// lean, to shoot or to walk. Only while the world is drawn (PlayerCalcView, then
// PostRenderFlash): movement, the compass and the rest keep the real direction.
function UpdateLeanTurn(float DeltaTime)
{
    local float wanted, step;

    if (!bLeanBehind)
    {
        LeanTurn = 0;
        return;
    }
    if ((Abs(curLeanDist) < 1.0) && !IsSnapButtonHeld() && (bFire == 0)
        && (GetGamepadStickMag() <= 0) && (VSize(Velocity) < 10.0))
        wanted = LeanTurnYaw * LeanViewDir;
    step = LeanTurnYaw * DeltaTime / LeanTurnTime;
    if (wanted == 0)
        step *= 2.5;
    if (LeanTurn < wanted)
        LeanTurn = FMin(wanted, LeanTurn + step);
    else
        LeanTurn = FMax(wanted, LeanTurn - step);
}

function UpdateLeanView(float DeltaTime)
{
    EndLeanTurn();
    MoveLeanProjectiles();
    UpdateLeanTurn(DeltaTime);
    if (bIsCrouching || bForceDuck)
        LeanRise = FMin(LeanViewRise, LeanRise + DeltaTime * 90.0);
    else
        LeanRise = FMax(0, LeanRise - DeltaTime * 90.0);

    if (WantsLeanView())
    {
        if (!bLeanBehind)
        {
            if (bBehindView)
                return;
            bLeanBehind = True;
            bBehindView = True;     // or the engine does not draw the player
            LeanView = LeanViewFirst;
        }
        if (GetGamepadLean() != 0)
            LeanViewDir = GetGamepadLean();
        else if (curLeanDist < 0)
            LeanViewDir = -1.0;
        else
            LeanViewDir = 1.0;
        LeanView = FMin(1.0, LeanView + DeltaTime * 3.0);
    }
    else if (bLeanBehind)
    {
        LeanView -= DeltaTime * 6.0;
        if ((LeanView < LeanViewFirst) || (Abs(curLeanDist) >= 8.0))
        {
            bLeanBehind = False;
            bBehindView = False;
        }
    }
}

// From the eye to the point beside the player, short of any wall in between.
function vector GetLeanShift()
{
    local vector eye, X, Y, Z, wanted, hitLoc, hitNormal;

    if (!bLeanBehind)
        return vect(0,0,0);
    eye = Location;
    eye.Z += EyeHeight;
    GetAxes(ViewRotation, X, Y, Z);
    wanted = eye + Y * LeanViewSide * LeanViewDir * LeanView;
    wanted.Z += (LeanRise - LeanViewDown) * LeanView;
    if (Trace(hitLoc, hitNormal, wanted, eye, False, vect(6,6,6)) != None)
        wanted = hitLoc;
    return wanted - eye;
}

function bool IsBlindFire()
{
    return bLeanBehind && !IsSnapButtonHeld();
}

// Projectiles (darts, plasma, rockets, knives, grenades) are created at the weapon,
// behind the wall. Move the new ones before they fly (this pawn ticks first). Their
// Tag marks those already done.
function MoveLeanProjectiles()
{
    local DeusExProjectile proj;

    foreach ChildActors(Class'DeusExProjectile', proj)
    {
        if (proj.Tag != 'DXCLean')
        {
            proj.Tag = 'DXCLean';
            if (bLeanBehind)
                MoveLeanProjectile(proj);
        }
    }
}

function MoveLeanProjectile(DeusExProjectile proj)
{
    local vector shift, way;
    local bool bMoved;

    shift = GetLeanShift();
    if (!proj.bDeleteMe && !proj.bStuck)
        bMoved = proj.SetLocation(proj.Location + shift);
    if (bMoved && IsBlindFire() && (VSize(proj.Velocity) > 1.0))
    {
        way = Normal(Normal(proj.Velocity) + VRand() * LeanBlindAim);
        proj.Velocity = way * VSize(proj.Velocity);
        proj.SetRotation(rotator(way));
    }
}

// The camera of the conversations keeps the characters it shows, and nothing tells it when one of them
// disappears, blown up during the scene for example: the game crashed a moment later. Show the player
// instead, as soon as a character is gone.
function CheckConversationCamera()
{
    local ConCamera cam;

    if (conPlay == None)
        return;
    cam = conPlay.cameraInfo;
    if (cam == None)
        return;
    if ((cam.firstActor != None) && cam.firstActor.bDeleteMe)
        cam.firstActor = Self;
    if ((cam.secondActor != None) && cam.secondActor.bDeleteMe)
        cam.secondActor = Self;
    if ((cam.cameraActor != None) && cam.cameraActor.bDeleteMe)
        cam.cameraActor = Self;
    if ((cam.lastFirstActor != None) && cam.lastFirstActor.bDeleteMe)
        cam.lastFirstActor = Self;
    if ((cam.lastSecondActor != None) && cam.lastSecondActor.bDeleteMe)
        cam.lastSecondActor = Self;
}

event PlayerCalcView(out Actor ViewActor, out vector CameraLocation, out rotator CameraRotation)
{
    local vector eye, X, Y, Z, wanted, hitLoc, hitNormal;
    local rotator turned;

    CheckConversationCamera();
    if (!bLeanBehind || !bBehindView || InConversation())
    {
        Super.PlayerCalcView(ViewActor, CameraLocation, CameraRotation);
        return;
    }

    // Straight behind the point the shots start from. Not through the walls.
    ViewActor = Self;
    eye = GetEyeLocation();
    GetAxes(ViewRotation, X, Y, Z);
    wanted = eye - X * LeanViewBack * LeanView;
    if (Trace(hitLoc, hitNormal, wanted, eye, False, vect(8,8,8)) != None)
        wanted = hitLoc;
    CameraLocation = wanted;
    CameraRotation = ViewRotation;
    CameraRotation.Roll = 0;

    if ((LeanTurn != 0) && !bLeanTurned)
    {
        LeanRealRotation = Rotation;
        turned = Rotation;
        turned.Yaw += int(LeanTurn);
        SetRotation(turned);
        bLeanTurned = True;
    }
}

// The world is drawn, the HUD (compass) comes next.
simulated event PostRenderFlash(Canvas C)
{
    EndLeanTurn();
    Super.PostRenderFlash(C);
}

function EndLeanTurn()
{
    if (bLeanTurned)
    {
        bLeanTurned = False;
        SetRotation(LeanRealRotation);
    }
}

// D-pad left / right held (ControllerConsole): -1, +1, or 0.
function int GetGamepadLean()
{
    if ((Level.NetMode != NM_Standalone) || (Player == None) || (ControllerConsole(Player.Console) == None))
        return 0;
    return ControllerConsole(Player.Console).GetLean(Self);
}

// L-stick deflection (0..1), tracked by ControllerConsole.
function float GetGamepadStickMag()
{
    local ControllerConsole c;

    if (Player != None)
        c = ControllerConsole(Player.Console);
    if (c != None)
        return c.GamepadStickMag;
    return 0.0;
}

// Multiplies the speed cap computed by the game by the L-stick deflection, so
// full deflection reaches the keyboard's max speed. Unchanged when the stick is
// centered (keyboard play, or pad at rest).
final function float ApplyGamepadSpeedScale(float speedCap)
{
    local float mag;

    mag = GetGamepadStickMag();
    if (mag <= 0.0)
        return speedCap;
    return FMax(speedCap * mag, GamepadMinScaledSpeed);
}

// Walk/run from L-stick deflection (with hysteresis) instead of the
// keyboard-derived bIsWalking, while the stick is deflected.
function HandleWalking()
{
    local float mag;

    Super.HandleWalking();

    mag = GetGamepadStickMag();
    if (mag > 0.0)
    {
        if (bIsWalking)
            bIsWalking = mag < GamepadWalkRunThreshold;
        else
            bIsWalking = mag < (GamepadWalkRunThreshold - GamepadWalkRunThresholdHyst);
    }
}

// Leg animation rate follows the L-stick deflection (DXController's Human.uc
// edit): walk anim assumed authored at ~half run pace, so walk rate = 2 x mag,
// run rate = mag. DXController derived this from GroundSpeed / default; here
// GroundSpeed is scaled after Revision's ProcessMove and is back to full speed
// whenever the animation restarts, which made small steps play at double
// rate. The stick deflection is what the speed is scaled by, so use it
// directly. Back to the default rate when the stick is centered (keyboard
// play; standalone never changes it otherwise).
function PlayWalking()
{
    local float mag;

    if (Level.NetMode == NM_Standalone)
    {
        mag = GetGamepadStickMag();
        if (mag > 0.0)
            humanAnimRate = FClamp(Default.humanAnimRate
                * (mag / GamepadWalkAnimSpeedFraction), 0.25, 2.0);
        else
            humanAnimRate = Default.humanAnimRate;
    }
    Super.PlayWalking();
}

function PlayRunning()
{
    local float mag;

    if (Level.NetMode == NM_Standalone)
    {
        mag = GetGamepadStickMag();
        if (mag > 0.0)
            humanAnimRate = FClamp(Default.humanAnimRate * mag, 0.50, 2.0);
        else
            humanAnimRate = Default.humanAnimRate;
    }
    Super.PlayRunning();
}

// Gamepad: aiming at a key or a multitool on a table is hard with a stick. They can be
// highlighted from a little farther than their real size. The game chooses first: a person,
// a door, a button, a computer, a book or another item under the crosshair keeps the
// priority. Of several small items side by side, the nearest to the crosshair is taken.
function HighlightCenterObject()
{
    local Inventory item;
    local vector eye, dir;
    local float gap, best;

    Super.HighlightCenterObject();

    if (bSpyDroneActive || (CarriedDecoration != None) || RestrictInput() || !CanPreferSmallItem(FrobTarget)
        || (ControllerRootWindow(rootWindow) == None) || !ControllerRootWindow(rootWindow).IsGamepadCursorMode())
    {
        NearItem = None;
        return;
    }

    eye = Location;
    eye.Z += BaseEyeHeight;
    dir = vector(ViewRotation);

    // This runs on every frame: look around ten times a second only.
    if (Abs(Level.TimeSeconds - NearItemTime) >= 0.1)
    {
        NearItemTime = Level.TimeSeconds;
        NearItem = None;
        best = 9999.0;
        foreach RadiusActors(Class'Inventory', item, MaxFrobDistance + SmallItemRadius, eye)
        {
            gap = SmallItemGap(item, eye, dir);
            if ((gap >= 0.0) && (gap < best) && FastTrace(item.Location, eye))
            {
                best = gap;
                NearItem = item;
            }
        }
    }
    if (SmallItemGap(NearItem, eye, dir) >= 0.0)
        FrobTarget = NearItem;
}

// Nothing under the crosshair, or only a large object: a lamp, a crate, a piece of furniture.
function bool CanPreferSmallItem(Actor target)
{
    if (target == None)
        return True;
    return target.IsA('DeusExDecoration') && (target.CollisionRadius > SmallItemRadius)
        && !target.IsA('ElectronicDevices') && !target.IsA('InformationDevices');
}

// Distance between the line of sight and the centre of the item, -1 if it is too far.
function float SmallItemGap(Inventory item, vector eye, vector dir)
{
    local vector offset, flat;
    local float along;

    if ((item == None) || (item.Owner != None) || !IsFrobbable(item) || (item.CollisionRadius > SmallItemRadius))
        return -1.0;
    offset = item.Location - eye;
    along = offset dot dir;
    if ((along <= 0.0) || (along > MaxFrobDistance))
        return -1.0;
    offset -= along * dir;
    flat = offset;
    flat.Z = 0;
    if ((VSize(flat) > item.CollisionRadius + SmallItemMargin)
        || (Abs(offset.Z) > item.CollisionHeight + SmallItemMargin))
        return -1.0;
    return VSize(offset);
}

// Travel is scheduled: let the root window drop window-held actor refs before
// Browse hard-deletes the player's aug/skill actors.
// Revision bug: New Game from a game in progress destroys the inventory, but these still
// point to the last item held. They travel to the next map, and that item takes along all
// those that came after it in the inventory: the new game started with the old items.
function ForgetHeldItems()
{
    LastInHand = None;
    ClientInHandPending = None;
    SelectedItem = None;
    PendingWeapon = None;
    PutAwayItem = None;
}

function ResetPlayerToDefaults()
{
    Super.ResetPlayerToDefaults();
    RadarGiven = 0;
    bKeptGod = False;
    bKeptGhost = False;
    bKeptInvisible = False;
    bKeptBehind = False;
    ForgetHeldItems();
    // The inventory is empty. The new game chooses its rows (Trench Coat...) but not always its
    // columns: SyncBag makes it bigger again if it can.
    if (maxInvCols == BigBagCols)
        maxInvCols = BagCols;
    if (maxInvRows == BigBagRows)
        maxInvRows = BagRows;
    ClearInventorySlots();
}

function PreTravel()
{
    if (ControllerRootWindow(rootWindow) != None)
        ControllerRootWindow(rootWindow).PreTravelNotify();
    Super.PreTravel();
}

// Names badly translated, corrected when shown (in DXController.<lang>): nameOf is the
// character's BindName, the same in every language. Empty in English.
function string GetDisplayName(Actor actor, optional bool bUseFamiliar)
{
    local int i;

    if ((actor != None) && (actor.BindName != ""))
        for (i = 0; (i < ArrayCount(nameOf)) && (nameOf[i] != ""); i++)
            if (actor.BindName ~= nameOf[i])
                return nameShown[i];
    return Super.GetDisplayName(actor, bUseFamiliar);
}

// End of mission 1. Give the commander of the statue the aggressive answer, then spare him: the mission
// is done and an achievement waits for that choice, but only the two other endings (calm answer,
// commander dead) have a radio message, which gives the goal of the headquarters. Add that goal, same
// name: Paul, Manderley and the briefing close it, and the radio adds no second one if the commander
// dies later.
function GiveBaseGoal()
{
    local DeusExLevelInfo info;
    local DeusExGoal goal;

    if ((flagBase == None) || !flagBase.GetBool('StatueMissionComplete')
        || !flagBase.GetBool('PlayerAttackedStatueTerrorist') || flagBase.GetBool('TerroristCommander_Dead')
        || flagBase.GetBool('PaulCongratulations_Played') || flagBase.GetBool('MeetManderley_Played'))
        return;
    info = GetLevelInfo();
    if ((info == None) || (info.missionNumber != 1) || (FindGoal('ReportToBase') != None))
        return;
    if (IsInState('Conversation') || IsInState('Interpolating') || IsInState('Paralyzed'))
        return;
    goal = AddGoal('ReportToBase', True);
    if (goal != None)
        goal.SetText(BaseGoalText);
}

// End of mission 2. Once the generator is destroyed, Alex says on the radio that a helicopter is
// waiting on the roof, and closes the goal, but the game gives no other. Add it. A name of its own:
// GoToHelicopter is the one of mission 3. Nothing in the game closes this one, and a primary goal left
// open goes on to the next missions: remove it once out of this one.
function GiveRoofGoal()
{
    local DeusExLevelInfo info;
    local DeusExGoal goal;

    info = GetLevelInfo();
    if (info == None)
        return;
    goal = FindGoal('GoToWarehouseRoof');
    if (goal != None)
    {
        if (info.missionNumber != 2)
            DeleteGoal(goal);
        return;
    }
    if (info.missionNumber != 2)
        return;
    goal = FindGoal('DestroyGenerator');
    if (((goal == None) || !goal.IsCompleted())
        && ((flagBase == None) || !flagBase.GetBool('DL_Pickup_Played')))
        return;
    if (IsInState('Conversation') || IsInState('Interpolating') || IsInState('Paralyzed'))
        return;
    goal = AddGoal('GoToWarehouseRoof', True);
    if (goal != None)
        goal.SetText(RoofGoalText);
}

// End of mission 3. With Anna Navarre dead, the game can forget to say that the helicopter is
// waiting: the goal about Lebedev stays open if he lives, or closes without a new one if the player
// kills him. Play the game's own message, made for that: it closes that goal and adds the
// helicopter's. At once out of the plane. Still in it, first the message of Alex about Anna, which the
// game only starts near the exit (it is never played twice), then this one.
function GiveHelicopterGoal()
{
    local DeusExLevelInfo info;

    if ((flagBase == None) || !flagBase.GetBool('AnnaNavarre_Dead')
        || !(flagBase.GetBool('MeetLebedev_Played') || flagBase.GetBool('JuanLebedev_Dead')))
        return;
    info = GetLevelInfo();
    if ((info == None) || (FindGoal('GoToHelicopter') != None))
        return;
    if (info.mapName ~= "03_NYC_747")
    {
        HelicopterChecks++;     // twice a second
        if ((dataLinkPlay != None) || (conPlay != None) || IsInState('Conversation'))
            HelicopterChecks = 0;
        if (!flagBase.GetBool('DL_AlexShocked_Played') && (HelicopterChecks < 20))
        {
            if ((HelicopterChecks >= 5) && StartDataLinkTransmission("DL_AlexShocked"))
                HelicopterChecks = 0;
            return;
        }
        if (HelicopterChecks < 4)
            return;
        HelicopterChecks = 0;
    }
    else if (!((info.mapName ~= "03_NYC_Hangar") || (info.mapName ~= "03_NYC_Airfield")))
        return;
    if (!IsInState('Conversation') && !IsInState('Interpolating') && !IsInState('Paralyzed'))
        StartDataLinkTransmission("dl_gochopper");
}

// The game forgets God Mode, Ghost, Invisible and Behind View when the map changes: they are
// noted twice a second and turned on again on the next map, for three seconds, as some missions
// reset them when they start. Not in the conversations and the cutscenes, which use the same
// variables. Unlimited Ammo and Amphibious travel by themselves.
function KeepCheats()
{
    if ((Level.NetMode != NM_Standalone) || !bCheatsEnabled
        || !(IsInState('PlayerWalking') || IsInState('PlayerSwimming') || IsInState('PlayerFlying') || IsInState('CheatFlying')))
        return;
    if (KeptChecks >= 6)
    {
        NoteCheats();
        return;
    }
    KeptChecks++;
    if (bKeptGod && (ReducedDamageType != 'All'))
        God();
    if (bKeptInvisible && bDetectable)
        Invisible(True);
    if (bKeptBehind && !bBehindView)
        BehindView(True);
    if (bKeptGhost && !IsInState('CheatFlying'))
        Ghost();
}

// Also called by the Cheats page: the player's choice counts at once.
function NoteCheats()
{
    KeptChecks = 6;
    bKeptGod = (ReducedDamageType == 'All');
    bKeptInvisible = !bDetectable;
    bKeptGhost = IsInState('CheatFlying');
    if (!bLeanBehind)           // the view of the third-person cover
        bKeptBehind = bBehindView;
}

// The Invisible cheat also hides the player from the game's triggers: automatic doors stayed shut, and
// events of the story did not start. Call those it stopped again, as if he could be detected, for
// the time of that call only: nobody sees him. Not the ones that do not look at it: they have already worked.
event Touch(Actor Other)
{
    Super.Touch(Other);
    if (IsIgnoredBy(Trigger(Other)))
    {
        bDetectable = True;
        if (Trigger(Other).IsRelevant(Self))
            Other.Touch(Self);
        bDetectable = False;
    }
}

event UnTouch(Actor Other)
{
    Super.UnTouch(Other);
    if (IsIgnoredBy(Trigger(Other)))
    {
        bDetectable = True;
        if (Trigger(Other).IsRelevant(Self))
            Other.UnTouch(Self);
        bDetectable = False;
    }
}

function bool IsIgnoredBy(Trigger T)
{
    return (T != None) && !bDetectable && bCheatsEnabled && (Level.NetMode == NM_Standalone)
        && (IsInState('PlayerWalking') || IsInState('PlayerSwimming') || IsInState('PlayerFlying'))
        && !T.IsA('DataLinkTrigger') && !T.IsA('ConversationTrigger')
        && !T.IsA('LaserTrigger') && !T.IsA('BeamTrigger');
}

// The seven radar augmentations of the Human Revolution style, one bit each. That style's classes
// do not exist in the others: only their names here. 0: not one of them.
function int RadarBit(Augmentation aug)
{
    if (aug.IsA('AugRadarRange1'))
        return 1;
    if (aug.IsA('AugRadarRange2'))
        return 2;
    if (aug.IsA('AugRadarRange3'))
        return 4;
    if (aug.IsA('AugRadarFriendFoe'))
        return 8;
    if (aug.IsA('AugRadarMemoryTime'))
        return 16;
    if (aug.IsA('AugRadarCameraTurret'))
        return 32;
    if (aug.IsA('AugRadarSight'))
        return 64;
    return 0;
}

// GameplaySettings.AutoCell: at zero, the game turns all the augmentations off, whatever the number
// of cells in the inventory. Just before, one is used, as by hand. Only while something is using
// the energy: nothing happens with the augmentations off. LastCellTime: never two at once.
function MaintainEnergy(float deltaTime)
{
    local float before;

    before = Energy;
    Super.MaintainEnergy(deltaTime);
    if (!Class'GameplaySettings'.Default.AutoCell || (Level.NetMode != NM_Standalone)
        || (Energy <= 0.0) || (Energy >= before) || (Energy >= EnergyMax * 0.03)
        || (Health <= 0) || RestrictInput()
        || ((Level.TimeSeconds >= LastCellTime) && (Level.TimeSeconds < LastCellTime + 1.0)))
        return;
    if (FindInventoryType(Class'BioelectricCell') == None)
        return;
    LastCellTime = Level.TimeSeconds;
    ActivateBioCell();
}

// GameplaySettings.CloakEscape: in the game, whoever is attacking goes on aiming and shooting at a
// player who has vanished, until the time without seeing him is over (about five seconds), and one
// who is knocked out tells the others exactly where the player is. Here that time is over at once,
// for as long as the player cannot be seen: they still go looking where he was, but do not shoot
// at what they do not see. Except those he touches. People: the cloak and the thermoptic camo;
// robots: radar transparency. The game does the rest, see Tick in ScriptedPawn's state Attacking.
function LoseEnemies()
{
    local Pawn P;
    local ScriptedPawn SP;
    local vector gap;

    if (!Class'GameplaySettings'.Default.CloakEscape || (Level.NetMode != NM_Standalone))
        return;
    for (P = Level.PawnList; P != None; P = P.NextPawn)
    {
        if (P.Enemy != Self)
            continue;
        SP = ScriptedPawn(P);
        if ((SP == None) || (SP.EnemyTimeout <= 0) || (SP.EnemyLastSeen > SP.EnemyTimeout)
            || !SP.IsInState('Attacking') || (CalculatePlayerVisibility(SP) > 0.0))
            continue;
        gap = SP.Location - Location;
        if ((Abs(gap.Z) < SP.CollisionHeight + CollisionHeight + 8.0)
            && (VSize(gap * vect(1,1,0)) < SP.CollisionRadius + CollisionRadius + 8.0))
            continue;
        SP.EnemyLastSeen = SP.EnemyTimeout + 1.0;
    }
}

// The Radar option in the Human Revolution style: all the radar augmentations are installed, as
// the other styles have the radar without paying for it. Those the player had bought are paid
// back, once. That style keeps its augmentations in a class of its own, laid out differently:
// FirstAug must not be read there, only FindAugmentation called. The maps also hold leftovers of
// former players, with the same names. RadarGiven is what comes from the option: taken away when it is turned off. Paid
// back ones are among them, so turning it off and on again never gives points.
function SyncRadarAugs()
{
    local Augmentation other, aug;
    local int bit, seen, points;
    local bool bOn, bRemoved;

    if ((AugmentationSystem == None) || (Level.NetMode != NM_Standalone)
        || !Class'DXCHUDRadarDisplay'.static.HasOwnRadar(Self))
        return;
    bOn = Class'MenuChoice_Radar'.static.IsOn();
    if ((!bOn && (RadarGiven == 0)) || (bOn && (RadarGiven == 127)))
        return;
    foreach AllActors(Class'Augmentation', other)
    {
        bit = RadarBit(other);
        if ((bit == 0) || ((seen & bit) != 0))
            continue;
        aug = AugmentationSystem.FindAugmentation(other.Class);
        if (aug == None)
            continue;
        seen = seen | bit;
        if (bOn)
        {
            if (!aug.bHasIt)
            {
                aug.bHasIt = True;
                aug.bIsActive = True;
                aug.GotoState('Active');
            }
            else if ((RadarGiven & bit) == 0)
                points += Max(1, int(aug.GetPropertyText("installCost")));
            RadarGiven = RadarGiven | bit;
        }
        else if ((RadarGiven & bit) != 0)
        {
            aug.bHasIt = False;
            aug.bIsActive = False;
            aug.GotoState('Inactive');
            RadarGiven = RadarGiven & (127 - bit);
            bRemoved = True;
        }
    }
    // The game leaves its last value when there is no radar left.
    if (bRemoved)
        SetPropertyText("radarRealRange", "0");
    if (points > 0)
        GiveAugPoints(points);
}

// Augmentation upgrade canisters: the points of the Human Revolution style.
function GiveAugPoints(int points)
{
    local AugmentationUpgradeCannister can;

    can = AugmentationUpgradeCannister(FindInventoryType(Class'AugmentationUpgradeCannister'));
    if (can != None)
    {
        can.NumCopies += points;
        can.UpdateBeltText();
    }
    else
    {
        can = Spawn(Class'AugmentationUpgradeCannister',,, Location);
        if (can == None)
            return;
        can.NumCopies = points;
        // No room: it stays on the floor, at the player's feet.
        FrobTarget = can;
        if (HandleItemPickup(can, True) && (can != None) && !can.bDeleteMe && (can.Owner == Self))
            FindInventorySlot(can);
        FrobTarget = None;
    }
    ClientMessage(RadarRefundText $ string(points));
    Log("DXC-RADAR points given back: " $ string(points));
}

// The second door of the hangar, on Revision's airfield: its code is "????", four random digits
// written nowhere, and its keypad could not be hacked. Now it can be, like the one of the first
// door (60%). Once per map: a keypad already changed, in a save, keeps what is left to hack.
function FixHangarKeypad()
{
    local DeusExLevelInfo info;
    local Keypad K;

    info = GetLevelInfo();
    if (info == None)
        return;
    bHangarKeypadDone = True;
    if (!(info.mapName ~= "03_NYC_Airfield"))
        return;
    foreach AllActors(Class'Keypad', K)
        if ((K.Event == 'HangarDoorOpen2') && !K.bHackable)
        {
            K.bHackable = True;
            K.hackStrength = 0.6;
        }
}

// TEMPORARY, for a mistake in a map of Revision (seen in 1.7.5 and 2.0): 02_NYC_BatteryPark.
// Anna Navarre must run to Castle Clinton, but the path between PathNode101 and PathNode13 goes right
// through a bush that Revision added (Bushes17), next to a lamp post: she often stays there.
// 1) the two bushes around that post no longer stop the characters, only the player;
// 2) if she still stays there six seconds, she is put on the other side of the hedge, one step away.
// Does nothing if the bushes are not at the same place (original map, or map corrected by Revision).
// TO REMOVE IT: delete this function, its call in UpdateRotation, and the two variables
// bAnnaBushesDone and AnnaStuckChecks. Nothing else uses them, and the saves do not need them.
function FixAnnaInBatteryPark()
{
    local DeusExLevelInfo info;
    local Bushes1 bush;
    local AnnaNavarre anna;
    local vector spot;

    if (bAnnaBushesDone && (AnnaStuckChecks < 0))
        return;
    info = GetLevelInfo();
    if (info == None)
        return;
    if (!bAnnaBushesDone)
    {
        bAnnaBushesDone = True;
        AnnaStuckChecks = -1;
        if (!(info.mapName ~= "02_NYC_BatteryPark"))
            return;
        foreach AllActors(Class'Bushes1', bush)
            if ((VSize(bush.Location - vect(-1661, -1148, 362)) < 8.0)
                || (VSize(bush.Location - vect(-1788, -1149, 362)) < 8.0))
            {
                bush.SetCollision(True, False, True);
                AnnaStuckChecks = 0;
            }
        if (AnnaStuckChecks < 0)
            return;
    }

    foreach AllActors(Class'AnnaNavarre', anna)
        break;
    if ((anna == None) || (anna.Health <= 0) || !(anna.IsInState('RunningTo') || anna.IsInState('BackingOff'))
        || (anna.Location.X < -2100) || (anna.Location.X > -1300)
        || (anna.Location.Y < -1350) || (anna.Location.Y > -1000))
    {
        AnnaStuckChecks = 0;
        return;
    }
    AnnaStuckChecks++;      // twice a second; running through takes about three seconds
    if (AnnaStuckChecks < 12)
        return;
    AnnaStuckChecks = 0;
    spot = anna.Location;
    spot.X = -1655;
    if (anna.Location.Y < -1146)
        spot.Y = -1070;
    else
        spot.Y = -1240;
    Log("DXC-ANNA stuck at " $ string(anna.Location) $ ", moved: " $ string(anna.SetLocation(spot)));
}

// DXController's override of PlayerPawn.UpdateRotation: the stock code adds
// 32*DeltaTime*aTurn straight into the int rotation, truncating the fraction
// every frame, so small (scoped) stick deflections produce no motion at all.
// Same body, with the fractional remainder carried to the next frame.
function UpdateRotation(float DeltaTime, float maxPitch)
{
    local rotator newRotation;
    local float fDelta;
    local int iDelta;

    RepairFOV();

    // The game turns them off when a save is loaded.
    if (!bCheatsEnabled && Class'GameplaySettings'.Default.CheatsEnabled && (Level.NetMode == NM_Standalone))
        bCheatsEnabled = True;
    SyncBag();
    LoseEnemies();
    if ((Level.TimeSeconds >= NextStackCheck) || (NextStackCheck > Level.TimeSeconds + 1.0))
    {
        SyncStacks();
        SyncRadarAugs();
        KeepCheats();
        // A save keeps the list of the events its player listens to: in one made before the mod
        // had Touch and UnTouch, they were never called.
        if (!bDetectable)
        {
            Enable('Touch');
            Enable('UnTouch');
        }
        FixAnnaInBatteryPark();
        GiveBaseGoal();
        GiveRoofGoal();
        GiveHelicopterGoal();
    }
    if (!bHangarKeypadDone)
        FixHangarKeypad();
    UpdateLeanView(DeltaTime);
    AddSnapKick();
    if (bUnlimitedAmmo && bCheatsEnabled)
        RefillAmmo();
    ResumeFire();
    if (bLootCrate)
        LootBrokenCrate();
    if (Class'GameplaySettings'.Default.LootCrates)
        NoteCrate(Containers(FrobTarget));
    if (Class'GameplaySettings'.Default.WalkPickUp)
        UpdateWalkPickUp(DeltaTime);
    if (bAmphibious && bCheatsEnabled)
        swimTimer = swimDuration;
    if (bSnapHoldStick && ((SnapTarget != None) || (SnapThing != None)))
    {
        aTurn = 0;
        aLookUp = 0;
    }

    DesiredRotation = ViewRotation; // save old rotation

    fDelta = 32.0 * DeltaTime * aLookUp + ViewPitchCarry;
    iDelta = int(fDelta);
    ViewPitchCarry = fDelta - iDelta;
    SnapKickPitch = ReduceSnapKick(SnapKickPitch, iDelta);
    ViewRotation.Pitch += iDelta;
    ViewRotation.Pitch = ViewRotation.Pitch & 65535;
    if ((ViewRotation.Pitch > 18000) && (ViewRotation.Pitch < 49152))
    {
        // Pinned at the pitch stop: drop the remainder.
        ViewPitchCarry = 0;
        if (aLookUp > 0)
            ViewRotation.Pitch = 18000;
        else
            ViewRotation.Pitch = 49152;
    }

    fDelta = 32.0 * DeltaTime * aTurn + ViewYawCarry;
    iDelta = int(fDelta);
    ViewYawCarry = fDelta - iDelta;
    SnapKickYaw = ReduceSnapKick(SnapKickYaw, iDelta);
    ViewRotation.Yaw += iDelta;

    RecoverSnapKick(DeltaTime);
    ApplyAimSnap(DeltaTime);
    if (SnapThing != None)
        ApplyThingSnap(DeltaTime);

    ViewShake(DeltaTime);
    ViewFlash(DeltaTime);
    SnapLastView = ViewRotation;

    newRotation = Rotation;
    newRotation.Yaw = ViewRotation.Yaw;
    newRotation.Pitch = ViewRotation.Pitch;
    if ((newRotation.Pitch > maxPitch * RotationRate.Pitch) && (newRotation.Pitch < 65536 - maxPitch * RotationRate.Pitch))
    {
        if (ViewRotation.Pitch < 32768)
            newRotation.Pitch = maxPitch * RotationRate.Pitch;
        else
            newRotation.Pitch = 65536 - maxPitch * RotationRate.Pitch;
    }
    // keep the player's model from pitching or rolling
    newRotation.Pitch = 0;
    newRotation.Roll = 0;

    SetRotation(newRotation);
}

state PlayerWalking
{
    // The game recomputes GroundSpeed from scratch in ProcessMove; physics
    // uses it later in the same tick, so scaling it right after is enough.
    function ProcessMove(float DeltaTime, vector newAccel, eDodgeDir DodgeMove, rotator DeltaRot)
    {
        local int lean;

        // D-pad held: same axis as the keyboard's lean keys.
        // With the third-person view, only the camera moves until LT is held.
        lean = GetGamepadLean();
        if ((lean != 0) && !Class'GameplaySettings'.Default.ThirdPersonCover)
            aExtra0 = lean;
        else if ((lean != 0) && IsSnapButtonHeld())
        {
            // The shots start beside the corner: half the game's lean is enough. Close
            // to 0 holds the position (0 would straighten up).
            if (Abs(curLeanDist) < LeanViewOut)
                aExtra0 = lean;
            else
                aExtra0 = lean * 0.001;
        }
        Super.ProcessMove(DeltaTime, newAccel, DodgeMove, DeltaRot);
        GroundSpeed = ApplyGamepadSpeedScale(GroundSpeed);
    }
}

state PlayerSwimming
{
    // WaterSpeed is computed once at water entry: keep that value and scale
    // it every tick, so the swim speed follows the current deflection.
    function BeginState()
    {
        Super.BeginState();
        BaseWaterSpeed = WaterSpeed;
    }

    event PlayerTick(float DeltaTime)
    {
        if (BaseWaterSpeed > 0)
            WaterSpeed = ApplyGamepadSpeedScale(BaseWaterSpeed);
        Super.PlayerTick(DeltaTime);
    }
}

function vector GetSnapPoint(ScriptedPawn P)
{
    local vector spot;

    spot = P.Location;
    spot.Z += P.CollisionHeight * 0.3;      // torso
    return spot;
}

function vector GetEyeLocation()
{
    local vector eye;

    eye = Location;
    eye.Z += EyeHeight;
    if (bLeanBehind)
        eye += GetLeanShift();
    return eye;
}

// LT pressed (ControllerConsole): pick the visible pawn closest to the
// crosshair. Any hostile one comes before allies and civilians. The view turns
// to it, then follows it while LT is held (ApplyAimSnap).
function StartAimSnap()
{
    local ScriptedPawn P, bestHostile, bestOther;
    local vector eye, viewDir;
    local float aim, limit, hostileAim, otherAim;
    local int alliance;

    SnapTarget = None;
    SnapThing = None;
    bSnapHeld = False;
    if ((Level.NetMode != NM_Standalone) || RestrictInput())
        return;
    if (Weapon == None)
        SetSnapThing(PickMine());       // to disarm it, no weapon is needed
    if (!CanSnapWith(Weapon))
        return;

    eye = GetEyeLocation();
    viewDir = vector(ViewRotation);
    hostileAim = SnapMeleeCos;      // the widest one: limit does the sorting below
    otherAim = SnapOtherCos;

    foreach RadiusActors(Class'ScriptedPawn', P, GetSnapRange(False))
    {
        aim = Normal(GetSnapPoint(P) - eye) dot viewDir;
        limit = SnapHostileCos;
        if (VSize(P.Location - eye) < SnapCloseDist)
            limit = SnapCloseCos;
        if (Weapon.IsA('WeaponFlamethrower') || Weapon.IsA('WeaponPepperGun'))
        {
            limit = SnapFlameCos;
            if (VSize(P.Location - eye) < SnapCloseDist)
                limit = SnapFlameNear;
        }
        else if (IsMelee(DeusExWeapon(Weapon)))
            limit = SnapMeleeCos;
        // Round a corner the crosshair is often still on the wall.
        if (bLeanBehind)
            limit = SnapMeleeCos;
        if ((aim > limit) && IsInSnapRange(P) && CanSnapTo(P))
        {
            alliance = P.GetPawnAllianceType(Self);     // 2 = hostile
            if (alliance == 2)
            {
                if ((aim > hostileAim) && IsInSight(P, eye))
                {
                    hostileAim = aim;
                    bestHostile = P;
                }
            }
            else if ((aim > otherAim) && !P.IsA('Animal') && IsInSight(P, eye))
            {
                otherAim = aim;
                bestOther = P;
            }
        }
    }

    if (bestHostile != None)
        SetSnapTarget(bestHostile);
    else if (!SetSnapThing(PickMine()))
    {
        SetSnapTarget(bestOther);
        if (SnapTarget == None)
            SetSnapThing(PickBoard(0));
    }
}

function SetSnapTarget(ScriptedPawn P)
{
    SnapTarget = P;
    SnapThing = None;
    bSnapHeld = (P != None);
    SnapTimeLeft = SnapTime;
    SnapHiddenTime = 0;
    SnapKickAfter = 0;
    SnapKickPitch = 0;
    SnapKickYaw = 0;
}

// R-stick X (ControllerConsole), -1..1. While following a target, a quick full
// push to one side goes to the next one on that side. A gentle push still aims.
function OnSnapStick(float x)
{
    if (Abs(x) < SnapFlickOff)
    {
        bSnapFlicked = False;
        bSnapHoldStick = False;
    }
    else if ((Abs(x) >= SnapFlickOn) && !bSnapFlicked)
    {
        bSnapFlicked = True;
        if ((SnapTarget != None) || bSnapHeld)
            bSnapHoldStick = SwitchAimSnap(x > 0);
    }
}

function bool IsSnapHostile(ScriptedPawn P)
{
    local int alliance;

    alliance = P.GetPawnAllianceType(Self);     // 2 = hostile
    return (alliance == 2);
}

// Next visible target to the right or left of the current one (or of the
// crosshair, if that one just died): enemy, ally or civilian, whoever is closest
// on that side.
function bool SwitchAimSnap(bool bRight)
{
    local ScriptedPawn P, best;
    local vector eye;
    local rotator dir;
    local int side, bestSide, fromYaw;

    eye = GetEyeLocation();
    dir = ViewRotation;
    if (SnapTarget != None)
        dir = rotator(GetSnapPoint(SnapTarget) - eye);
    fromYaw = dir.Yaw;
    bestSide = SnapSwitchMax;

    foreach RadiusActors(Class'ScriptedPawn', P, GetSnapRange(False))
    {
        if ((P != SnapTarget) && IsInSnapRange(P) && CanSnapTo(P))
        {
            dir = rotator(GetSnapPoint(P) - eye);
            side = SnapDelta(fromYaw, dir.Yaw);
            if (!bRight)
                side = -side;
            if ((side > 0) && (side < bestSide)
                && (IsSnapHostile(P) || !P.IsA('Animal'))
                && IsInSight(P, eye))
            {
                bestSide = side;
                best = P;
            }
        }
    }

    if ((best == None) && (SnapTarget == None))
    {
        if (bRight)
            return SetSnapThing(PickBoard(1));
        return SetSnapThing(PickBoard(-1));
    }
    if (best == None)
        return False;
    SetSnapTarget(best);
    return True;
}

// --- Shooting ranges: the training and the UNATCO headquarters ---------------
// Their targets are panes of glass attached to a rail, not characters. Nothing else in
// the game has these names: doors and windows are never locked.
function bool IsShootingTarget(BreakableGlass B)
{
    local string rail;

    if (B.bDestroyed || B.bDeleteMe)
        return False;
    rail = Caps(string(B.AttachTag));
    return (InStr(rail, "GUNTARGET") == 0) || (InStr(rail, "RIFLETARGET") == 0);
}

function vector GetBoardPoint(BreakableGlass B)
{
    return B.Location - (B.PrePivot >> B.Rotation);
}

// way 0: the target closest to the crosshair. -1, +1: the next one to the left, right.
function BreakableGlass PickBoard(int way)
{
    local BreakableGlass B, best;
    local vector eye, spot, dir;
    local rotator turn;
    local float aim, bestAim;
    local int side, bestSide;

    if (IsMelee(DeusExWeapon(Weapon)))
        return None;
    eye = GetEyeLocation();
    bestAim = SnapHostileCos;
    bestSide = SnapSwitchMax;
    foreach AllActors(Class'BreakableGlass', B)
    {
        if ((B != SnapThing) && IsShootingTarget(B))
        {
            spot = GetBoardPoint(B);
            dir = Normal(spot - eye);
            aim = dir dot vector(ViewRotation);
            turn = rotator(dir);
            side = SnapDelta(ViewRotation.Yaw, turn.Yaw) * way;
            if ((VSize(spot - eye) <= GetSnapRange(False)) && IsThingInSight(spot, eye, 40.0)
                && (((way == 0) && (aim > bestAim)) || ((way != 0) && (side > 0) && (side < bestSide))))
            {
                bestAim = aim;
                bestSide = side;
                best = B;
            }
        }
    }
    return best;
}

// --- Mines on the walls ------------------------------------------------------
// LAM, gas and EMP grenades set by someone else, armed or just disarmed (X again takes
// them). They are tiny and leave a few seconds: LT turns to one and stays on it, X is up
// to the player. An enemy always comes first.
function bool IsWallMine(ThrownProjectile M)
{
    return M.bProximityTriggered && M.bStuck && !M.bHidden && !M.bDeleteMe && (M.Owner != Self);
}

// The point the game looks from to find what X would use.
function vector GetHandEye()
{
    local vector eye;

    eye = Location;
    eye.Z += BaseEyeHeight;
    return eye;
}

function ThrownProjectile PickMine()
{
    local ThrownProjectile M, best;
    local vector eye;
    local float aim, bestAim, limit;

    eye = GetHandEye();
    bestAim = 0;
    foreach RadiusActors(Class'ThrownProjectile', M, SnapMineDist)
    {
        if (IsWallMine(M))
        {
            aim = Normal(M.Location - eye) dot vector(ViewRotation);
            limit = SnapHostileCos;
            if (VSize(M.Location - eye) < SnapCloseDist)
                limit = SnapCloseCos;
            if ((aim > limit) && (aim > bestAim) && IsThingInSight(M.Location, eye, 10.0))
            {
                bestAim = aim;
                best = M;
            }
        }
    }
    return best;
}

// --- Both ----------------------------------------------------------------------
// No wall or door in between, up to a little before the thing itself.
function bool IsThingInSight(vector spot, vector eye, float before)
{
    local vector hitLoc, hitNormal;

    before = FMin(before, VSize(spot - eye) * 0.5);
    return (Trace(hitLoc, hitNormal, spot - Normal(spot - eye) * before, eye, False) == None);
}

function bool SetSnapThing(Actor A)
{
    if (A == None)
        return False;
    SetSnapTarget(None);
    SnapThing = A;
    bSnapHeld = True;
    return True;
}

// The same as ApplyAimSnap, for these things.
function ApplyThingSnap(float DeltaTime)
{
    local vector eye, spot;
    local rotator wanted, aimed;
    local float part, keepDist;
    local bool bKeep, bMine;

    bMine = (ThrownProjectile(SnapThing) != None);
    if (bMine)
    {
        bKeep = IsWallMine(ThrownProjectile(SnapThing));
        eye = GetHandEye();
        spot = SnapThing.Location;
        keepDist = SnapMineKeep;
    }
    else
    {
        bKeep = (BreakableGlass(SnapThing) != None) && IsShootingTarget(BreakableGlass(SnapThing))
            && CanSnapWith(Weapon);
        eye = GetEyeLocation();
        if (bKeep)
            spot = GetBoardPoint(BreakableGlass(SnapThing));
        keepDist = GetSnapRange(True);
    }

    aimed = ViewRotation;
    aimed.Pitch -= int(SnapKickPitch);
    aimed.Yaw -= int(SnapKickYaw);
    if (!bKeep || !IsSnapButtonHeld() || (VSize(spot - eye) > keepDist)
        || ((SnapTimeLeft <= 0) && ((Normal(spot - eye) dot vector(aimed)) < SnapKeepCos)))
    {
        SnapThing = None;
        SnapKickAfter = SnapAfterTime;
        return;
    }

    wanted = rotator(spot - eye);
    aimed = ViewRotation;
    part = 0;
    if (SnapTimeLeft > 0)
    {
        part = 1.0;
        if (DeltaTime < SnapTimeLeft)
            part = DeltaTime / SnapTimeLeft;
        SnapTimeLeft -= DeltaTime;
    }
    else
    {
        aimed.Yaw += SnapDelta(SnapLastAim.Yaw, wanted.Yaw);
        aimed.Pitch += SnapDelta(SnapLastAim.Pitch, wanted.Pitch);
        // So small that the view goes back to it as soon as the stick is let go.
        if (bMine && (aTurn == 0) && (aLookUp == 0))
            part = FMin(1.0, DeltaTime / SnapTime);
    }
    aimed.Yaw += int(SnapDelta(aimed.Yaw, wanted.Yaw) * part);
    aimed.Pitch += int(SnapDelta(aimed.Pitch, wanted.Pitch) * part);
    SnapLastAim = wanted;
    ViewRotation.Yaw = aimed.Yaw;
    ViewRotation.Pitch = aimed.Pitch & 65535;
}

// The game's recoil turns the view up between two frames and never brings it
// back: after a few shots the crosshair is far above the target. While
// following, remember that movement; RecoverSnapKick gives it back smoothly.
function AddSnapKick()
{
    if (SnapTarget == None)
    {
        if (SnapKickAfter <= 0)
            return;
    }
    else if (SnapTimeLeft > 0)
        return;
    SnapKickPitch += SnapDelta(SnapLastView.Pitch, ViewRotation.Pitch);
    SnapKickYaw += SnapDelta(SnapLastView.Yaw, ViewRotation.Yaw);
}

function bool IsSnapButtonHeld()
{
    local ControllerConsole con;

    if (Player != None)
        con = ControllerConsole(Player.Console);
    return (con != None) && con.bGamepadLeftTriggerHeld;
}

// Not tied to the target: when the last shot kills it, the view still comes down,
// and it does not climb either while LT stays held.
function RecoverSnapKick(float DeltaTime)
{
    local float part;
    local int backPitch, backYaw;

    if (bSnapHeld && (!IsSnapButtonHeld() || !CanSnapWith(Weapon)))
        bSnapHeld = False;
    if (bSnapHeld)
        SnapKickAfter = SnapAfterTime;
    else if (SnapKickAfter > 0)
        SnapKickAfter -= DeltaTime;

    // The assault shotgun is automatic: the game pushes the view up all the time,
    // without a jolt. Let it climb after each shell, then bring it back. The
    // plasma rifle does the same, only to kick higher.
    if ((DeusExWeapon(Weapon) != None) && (Weapon.IsA('WeaponAssaultShotgun') || Weapon.IsA('WeaponPlasmaRifle')))
    {
        if (DeusExWeapon(Weapon).ClipCount > SnapClip)
        {
            SnapJoltLeft = SnapJoltTime;
            if (Weapon.IsA('WeaponPlasmaRifle'))
                SnapJoltLeft = SnapPlasmaTime;
        }
        SnapClip = DeusExWeapon(Weapon).ClipCount;
        if (SnapJoltLeft > 0)
        {
            SnapJoltLeft -= DeltaTime;
            return;
        }
    }

    part = SnapRecoilTime;
    if ((DeusExWeapon(Weapon) != None) && DeusExWeapon(Weapon).bAutomatic)
        part = SnapRecoilAuto;
    if ((Weapon != None) && Weapon.IsA('WeaponAssaultShotgun'))
        part = SnapJoltBack;
    if ((Weapon != None) && Weapon.IsA('WeaponPlasmaRifle'))
        part = SnapPlasmaBack;
    part = FMin(1.0, DeltaTime / part);
    backPitch = int(SnapKickPitch * part);
    backYaw = int(SnapKickYaw * part);
    SnapKickPitch -= backPitch;
    SnapKickYaw -= backYaw;
    ViewRotation.Pitch = (ViewRotation.Pitch - backPitch) & 65535;
    ViewRotation.Yaw -= backYaw;
}

// The player already pulls the stick against the recoil: do not do it twice.
function float ReduceSnapKick(float kick, int stick)
{
    if (kick * stick >= 0)
        return kick;
    if (Abs(stick) >= Abs(kick))
        return 0;
    return kick + stick;
}

// Baton, knife, crowbar, swords, prod: a reach of 80 or 96.
function bool IsMelee(DeusExWeapon W)
{
    return (W != None) && W.bInstantHit && (W.maxRange <= BackHitMaxRange);
}

// How far a target can be locked, or followed once it is locked.
function float GetSnapRange(bool bLocked)
{
    if (Weapon == None)
        return SnapMaxDist;
    if (IsMelee(DeusExWeapon(Weapon)))
    {
        if (bLocked)
            return SnapMeleeKeep;
        return SnapMeleeDist;
    }
    if (Weapon.IsA('WeaponPepperGun'))
    {
        if (bLocked)
            return SnapPepperKeep;
        return SnapPepperDist;
    }
    if (Weapon.IsA('WeaponShuriken'))
    {
        if (bLocked)
            return SnapKnifeKeep;
        return SnapKnifeDist;
    }
    if (Weapon.IsA('WeaponFlamethrower'))
    {
        if (bLocked)
            return SnapFlameKeep;
        return SnapFlameDist;
    }
    if (Weapon.IsA('WeaponMiniCrossbow'))
    {
        if (bLocked)
            return SnapBowKeep;
        return SnapBowDist;
    }
    if (Weapon.IsA('WeaponPistol'))
    {
        if (bLocked)
            return SnapPistolKeep;
        return SnapPistolDist;
    }
    if (Weapon.IsA('WeaponStealthPistol'))
    {
        if (bLocked)
            return SnapStealthKeep;
        return SnapStealthDist;
    }
    if (Weapon.IsA('WeaponSawedOffShotgun'))
    {
        if (bLocked)
            return SnapSawedKeep;
        return SnapSawedDist;
    }
    if (Weapon.IsA('WeaponHideAGun'))
    {
        if (bLocked)
            return SnapPS20Keep;
        return SnapPS20Dist;
    }
    if (Weapon.IsA('WeaponGEPGun'))
    {
        if (bLocked)
            return SnapGEPKeep;
        return SnapGEPDist;
    }
    if (Weapon.IsA('WeaponPlasmaRifle'))
    {
        if (bLocked)
            return SnapPlasmaKeep;
        return SnapPlasmaDist;
    }
    if (Weapon.IsA('WeaponAssaultShotgun'))
    {
        if (bLocked)
            return SnapShotgunKeep;
        return SnapShotgunDist;
    }
    if (Weapon.IsA('WeaponAssaultGun'))
    {
        if (bLocked)
            return SnapRifleKeep;
        return SnapRifleDist;
    }
    return SnapMaxDist;
}

// RadiusActors counts up to the edge of the character: measure to its centre.
function bool IsInSnapRange(ScriptedPawn P)
{
    return (VSize(P.Location - Location) <= GetSnapRange(False));
}

// Not with the sniper rifle or the LAW: aiming through their scope is easy enough.
// Not with the grenades: they are lobbed at a spot, not at a torso.
function bool CanSnapWith(Inventory W)
{
    return (W != None) && !W.IsA('WeaponRifle') && !W.IsA('WeaponLAW') && !IsGrenade(W);
}

function bool IsGrenade(Inventory W)
{
    return W.IsA('WeaponLAM') || W.IsA('WeaponGasGrenade')
        || W.IsA('WeaponEMPGrenade') || W.IsA('WeaponNanoVirusGrenade');
}

function bool CanSnapTo(ScriptedPawn P)
{
    return (P.Health > 0) && !P.bHidden && !P.bCloakOn
        && !P.IsInState('Dying') && !P.IsInState('Disabled');
}

// The first thing on the way from the eye must be the target itself.
function bool IsInSight(ScriptedPawn P, vector eye)
{
    local vector hitLoc, hitNormal;

    return (Trace(hitLoc, hitNormal, GetSnapPoint(P), eye, True) == P);
}

// Once locked, only walls and doors hide the target, and it is enough to see
// its torso or its head: shots, debris or a low wall must not drop it.
function bool IsStillInSight(ScriptedPawn P, vector eye)
{
    local vector head;

    head = P.Location;
    head.Z += P.CollisionHeight * 0.85;
    return FastTrace(GetSnapPoint(P), eye) || FastTrace(head, eye);
}

// Shortest way from one rotator component to another.
function int SnapDelta(int oldAngle, int newAngle)
{
    local int d;

    d = (newAngle - oldAngle) & 65535;
    if (d > 32768)
        d -= 65536;
    return d;
}

// LT still held, and the target still worth following.
function bool KeepAimSnap(float DeltaTime)
{
    local vector eye;
    local rotator aimed;

    if ((SnapTarget == None) || SnapTarget.bDeleteMe || !CanSnapWith(Weapon) || !CanSnapTo(SnapTarget))
        return False;
    if (!IsSnapButtonHeld())
        return False;

    eye = GetEyeLocation();
    if (VSize(SnapTarget.Location - eye) > GetSnapRange(True))
        return False;

    // The player turned away from it (the recoil does not count).
    if (SnapTimeLeft <= 0)
    {
        aimed = ViewRotation;
        aimed.Pitch -= int(SnapKickPitch);
        aimed.Yaw -= int(SnapKickYaw);
        if ((Normal(GetSnapPoint(SnapTarget) - eye) dot vector(aimed)) < SnapKeepCos)
            return False;
    }

    if (IsStillInSight(SnapTarget, eye))
        SnapHiddenTime = 0;
    else
        SnapHiddenTime += DeltaTime;
    if (SnapHiddenTime >= SnapLostTime)
        return False;
    return True;
}

// Called by UpdateRotation, after the stick. First turns to the target, then
// adds the target's own movement to the view: the stick still aims freely
// around it (head, legs...).
function ApplyAimSnap(float DeltaTime)
{
    local rotator wanted;
    local float part;
    local int turnYaw, turnPitch;

    if (SnapTarget == None)
        return;
    if (!KeepAimSnap(DeltaTime))
    {
        SnapTarget = None;
        SnapKickAfter = SnapAfterTime;
        return;
    }

    wanted = rotator(GetSnapPoint(SnapTarget) - GetEyeLocation());
    if (SnapTimeLeft > 0)
    {
        part = 1.0;
        if (DeltaTime < SnapTimeLeft)
            part = DeltaTime / SnapTimeLeft;
        turnYaw = int(SnapDelta(ViewRotation.Yaw, wanted.Yaw) * part);
        turnPitch = int(SnapDelta(ViewRotation.Pitch, wanted.Pitch) * part);
        SnapTimeLeft -= DeltaTime;
    }
    else
    {
        turnYaw = SnapDelta(SnapLastAim.Yaw, wanted.Yaw);
        turnPitch = SnapDelta(SnapLastAim.Pitch, wanted.Pitch);
    }
    SnapLastAim = wanted;

    ViewRotation.Yaw += turnYaw;
    ViewRotation.Pitch = (ViewRotation.Pitch + turnPitch) & 65535;
}

// Revision bug: gas, poison and alcohol shrink the view for a while. If the
// game saves the player's settings meanwhile (closing some option pages, quick
// load, level change), it saves that value too. DesiredFOV then never matches
// DefaultFOV again, and the engine stops drawing the weapon in hand, even after a
// restart. DefaultFOV is never saved wrong: go back to it.
function RepairFOV()
{
    local DeusExRootWindow r;

    if (Level.NetMode != NM_Standalone)
        return;
    if (Default.DesiredFOV != Default.DefaultFOV)
        Class'DXCPlayer'.Default.DesiredFOV = Default.DefaultFOV;

    // Leave the effect itself and the scopes alone.
    if ((DesiredFOV == DefaultFOV) || (drugEffectTimer > 0))
        return;
    r = DeusExRootWindow(rootWindow);
    if ((r != None) && (r.scopeView != None) && r.scopeView.bViewVisible)
        return;
    if ((DeusExWeapon(Weapon) != None) && DeusExWeapon(Weapon).bZoomed)
        return;
    DesiredFOV = DefaultFOV;
}

// Same effect: in BioMod, Shifter and Vanilla it also overwrites the zoom of the scope
// and of the binoculars, every frame and once more when it ends. Revision keeps the zoom
// in its Normal style: do the same everywhere, with Sniper zoom levels on only.
simulated function DrugEffects(float deltaTime)
{
    local DeusExRootWindow r;

    Super.DrugEffects(deltaTime);

    if ((Level.NetMode != NM_Standalone) || !Class'GameplaySettings'.Default.ScopeZoomLevels)
        return;
    r = DeusExRootWindow(rootWindow);
    if ((r == None) || (r.scopeView == None) || !r.scopeView.bViewVisible)
        return;
    if (r.scopeView.bBinocs || ((DeusExWeapon(Weapon) != None) && DeusExWeapon(Weapon).bZoomed))
        DesiredFOV = r.scopeView.desiredFOV;
}

// Same cause: the weapon in hand also vanishes during the effect. Make both values
// match just while it is drawn. Not while a scope is up.
simulated event RenderOverlays(Canvas C)
{
    local float oldFOV;

    oldFOV = DefaultFOV;
    if ((Level.NetMode == NM_Standalone) && (drugEffectTimer > 0)
        && ((DeusExWeapon(Weapon) == None) || !DeusExWeapon(Weapon).bZoomed))
        DefaultFOV = DesiredFOV;
    Super.RenderOverlays(C);
    DefaultFOV = oldFOV;
}

// Cheats page: the weapon in hand never runs out.
function SetUnlimitedAmmo(bool bOn)
{
    if (bOn)
        PreCheat();     // same mark as the game's own cheats
    bUnlimitedAmmo = bOn;
}

// RT still held at the end of a reload: go on shooting. The game waits for another press.
// Not for the weapons with a single shot (GEP gun).
function ResumeFire()
{
    local DeusExWeapon w;
    local bool bReloaded;

    w = DeusExWeapon(Weapon);
    if ((w != None) && w.IsInState('Reload'))
    {
        ReloadingWeapon = w;
        return;
    }
    bReloaded = (w != None) && (w == ReloadingWeapon);
    ReloadingWeapon = None;
    if (!bReloaded || (bFire == 0) || (w.Default.ReloadCount <= 1) || !w.IsInState('Idle')
        || (w.AmmoType == None) || (w.AmmoType.AmmoAmount <= 0)
        || (Level.NetMode != NM_Standalone) || RestrictInput())
        return;
    if ((Player != None) && (ControllerConsole(Player.Console) != None)
        && ControllerConsole(Player.Console).bGamepadRightTriggerHeld)
        Fire(0.0);
}

// Cheats page: never out of air. Not the game's Amphibious command: it only works from
// the next dive, and is forgotten on level changes.
function SetAmphibious(bool bOn)
{
    if (bOn)
        PreCheat();
    bAmphibious = bOn;
}

function RefillAmmo()
{
    if ((Weapon != None) && (Weapon.AmmoType != None)
        && (Weapon.AmmoType.AmmoAmount < Weapon.AmmoType.MaxAmmo))
        Weapon.AmmoType.AmmoAmount = Weapon.AmmoType.MaxAmmo;
}

// LB + X / Y (ControllerConsole), or chosen on the weapon wheel (RadialMenuWindow).
// The game's own commands use the item, but they waste it at full health or energy.
function UseWheelItem(bool bMedkit)
{
    if (bMedkit)
    {
        if (FindInventoryType(Class'MedKit') == None)
            ClientMessage(class'DXCText'.static.Tr("No medkit"));
        else if ((HealthHead >= 100) && (HealthTorso >= 100) && (HealthArmLeft >= 100)
            && (HealthArmRight >= 100) && (HealthLegLeft >= 100) && (HealthLegRight >= 100))
            ClientMessage(class'DXCText'.static.Tr("Already at full health"));
        else
            ActivateMedkit();
    }
    else
    {
        if (FindInventoryType(Class'BioelectricCell') == None)
            ClientMessage(class'DXCText'.static.Tr("No bioelectric cell"));
        else if (int(Energy) >= int(EnergyMax))
            ClientMessage(class'DXCText'.static.Tr("Already at full energy"));
        else
            ActivateBioCell();
    }
}

// New game: the game hands out the starting equipment here. Add a baton if the
// player asked for one (GameplaySettings, off by default).
function ResetPlayer(optional bool bTraining, optional bool bChallengeRetry)
{
    Super.ResetPlayer(bTraining, bChallengeRetry);
    MarkStartingItems();
    if (!bTraining && Class'GameplaySettings'.Default.StartWithBaton)
        GiveStartingBaton();
}

// The game gives the starting items their place without marking it as taken in the grid:
// the baton, then anything picked up, could land on top of them.
function MarkStartingItems()
{
    local Inventory item;

    ClearInventorySlots();
    for (item = Inventory; item != None; item = item.Inventory)
        SetInvSlots(item, 1);
}

function GiveStartingBaton()
{
    local Inventory baton;

    // No prod: training or a mode that limits the inventory (no items, one
    // item, Ninja...). Leave it alone.
    if ((FindInventoryType(Class'WeaponProd') == None) || (FindInventoryType(Class'WeaponBaton') != None))
        return;

    baton = Spawn(Class'WeaponBaton');
    if (baton == None)
        return;
    // Picks a free slot; False if full or refused by a modifier.
    if (!FindInventorySlot(baton))
    {
        baton.Destroy();
        return;
    }
    baton.Frob(Self, None);
}

// DeusExWeapon.DoTraceFire asks its owner what the weapon hits: adjust the hit
// point here, before the game works out the body part and the damage.
function Actor TraceShot(out vector HitLocation, out vector HitNormal, vector EndTrace, vector StartTrace)
{
    local Actor Other;
    local vector shift, eye;
    local bool bFromWeapon;

    // Looking round a corner: from the point beside the player, not through the wall.
    // Only the shot itself: the weapon also traces on from where it hit (glass,
    // ricochets).
    eye = Location;
    eye.Z += BaseEyeHeight;
    bFromWeapon = (VSize(StartTrace - eye) < 2.0) && !IsMelee(DeusExWeapon(Weapon));
    if (bLeanBehind && bFromWeapon)
    {
        shift = GetLeanShift();
        StartTrace += shift;
        EndTrace += shift;
        if (IsBlindFire())
            EndTrace += VRand() * (VSize(EndTrace - StartTrace) * LeanBlindAim);
    }
    Other = Super.TraceShot(HitLocation, HitNormal, EndTrace, StartTrace);
    if (bBackHitDebug || IsBackAssistOn())
        AdjustBackHit(ScriptedPawn(Other), HitLocation);
    if (Class'GameplaySettings'.Default.LootCrates)
    {
        eye = Location;
        eye.Z += BaseEyeHeight;
        if (VSize(HitLocation - eye) <= LootReach)
            NoteCrate(Containers(Other));
    }
    return Other;
}

// Any weapon, but only a crate within reach: the highlighted one (darts and other
// projectiles too), or the one just hit. LootBrokenCrate checks on the next tick if it
// broke.
function NoteCrate(Containers C)
{
    if ((C == None) || C.bDeleteMe || (Level.NetMode != NM_Standalone))
        return;
    // Shotgun: the first pellets broke a crate, the next ones hit the one behind.
    if (bLootCrate && ((LootCrate == None) || LootCrate.bDeleteMe))
        return;
    LootCrate = C;
    LootSpot = C.Location;
    LootRadius = C.CollisionRadius + 40;
    bLootCrate = True;
}

// The game has just thrown the content of the crate around it. Only what is still falling:
// what was already lying there stays.
function LootBrokenCrate()
{
    local Inventory item;
    local Inventory found[8];
    local int count, i;

    bLootCrate = False;
    if ((LootCrate != None) && !LootCrate.bDeleteMe)
    {
        LootCrate = None;       // still in one piece
        return;
    }
    LootCrate = None;
    if (RestrictInput())
        return;

    foreach RadiusActors(Class'Inventory', item, LootRadius, LootSpot)
        if ((count < 8) && (item.Owner == None) && !item.bDeleteMe && (item.Physics == PHYS_Falling)
            && !GetItemRefusalSetting(item))
        {
            found[count] = item;
            count++;
        }
    for (i = 0; i < count; i++)
        PickUpItem(found[i]);
    if (count > 0)
        FrobTarget = None;
}

// NoFullReload: the game plays the whole reload again even when the weapon is full, or when
// all the ammo left is already in it. Changing ammo does not go through here.
exec function ReloadWeapon()
{
    local DeusExWeapon w;
    local int loaded;

    w = DeusExWeapon(Weapon);
    if (Class'GameplaySettings'.Default.NoFullReload && (Level.NetMode == NM_Standalone)
        && (w != None) && !RestrictInput() && !w.bHandToHand && (int(w.ReloadCount) > 0)
        && (w.AmmoType != None) && (w.AmmoType.AmmoAmount > 0) && !w.IsInState('Reload'))
    {
        // No message: the button is often pressed again and again in a fight.
        loaded = w.AmmoLeftInClip();
        if ((loaded >= int(w.ReloadCount)) || (loaded >= w.AmmoType.AmmoAmount))
            return;
    }
    Super.ReloadWeapon();
}

// X or right click. AutoKeys: a locked door is first unlocked if its key is on the key
// ring, then opens as usual. The key ring in hand still works, also to lock it again.
exec function ParseRightClick()
{
    local DeusExMover door;

    if (Class'GameplaySettings'.Default.StrictRefusal && (Level.NetMode == NM_Standalone)
        && !RestrictInput() && !bSpyDroneActive)
    {
        if (IsStrictlyRefused(Inventory(FrobTarget)))
        {
            ClientMessage(Sprintf(StrictRefusedString, Inventory(FrobTarget).itemName));
            return;
        }
        DropRefusedItems(DeusExCarcass(FrobTarget));
    }

    door = DeusExMover(FrobTarget);
    if (Class'GameplaySettings'.Default.AutoKeys && (door != None) && !RestrictInput()
        && (Level.NetMode == NM_Standalone) && HasKeyFor(door))
    {
        UnlockDoor(door);
        if (door.bSlave && (DeusExMover(door.Leader) != None) && HasKeyFor(DeusExMover(door.Leader)))
            UnlockDoor(DeusExMover(door.Leader));
        PlaySound(KeyRing.useSound, SLOT_None);
        ClientMessage(door.msgKeyUnlocked);
    }
    Super.ParseRightClick();
}

// GameplaySettings.StrictRefusal. A weapon the player already has still gives its ammo.
function bool IsStrictlyRefused(Inventory item)
{
    if ((item == None) || item.bDeleteMe || !GetItemRefusalSetting(item))
        return False;
    return (DeusExPickup(item) != None)
        || ((DeusExWeapon(item) != None) && (FindInventoryType(item.Class) == None));
}

// The game leaves the refused items of a body on the floor, except those the player already
// has some of: do the same with these, before it searches the body.
function DropRefusedItems(DeusExCarcass body)
{
    local Inventory item, nextItem;
    local vector spot;

    if (body == None)
        return;
    for (item = body.Inventory; item != None; item = nextItem)
    {
        nextItem = item.Inventory;
        if ((DeusExPickup(item) != None) && (FindInventoryType(item.Class) != None) && IsStrictlyRefused(item))
        {
            ClientMessage(Sprintf(StrictRefusedString, item.itemName));
            body.DeleteInventory(item);
            spot = body.Location;
            spot.X += FRand() * body.CollisionRadius;
            spot.Y += FRand() * body.CollisionRadius;
            item.DropFrom(spot);
        }
    }
}

// Same conditions as DeusExMover.Frob with the key ring.
function bool HasKeyFor(DeusExMover door)
{
    local vector X, Y, Z;

    if (!door.bLocked || !door.bFrobbable || door.bDestroyed || door.bPicking || (door.KeyIDNeeded == '')
        || (door.lockStrength <= 0) || (KeyRing == None) || !KeyRing.HasKey(door.KeyIDNeeded))
        return False;
    if ((door.KeyNum != 0) || (door.PrevKeyNum != 0))
        return False;       // not closed
    if (door.bOneWay)
    {
        GetAxes(door.Rotation, X, Y, Z);
        if (((door.Location - Location) dot X) > 0)
            return False;   // wrong side
    }
    return True;
}

function UnlockDoor(DeusExMover door)
{
    local DeusExMover other;

    door.bLocked = False;
    door.TimeSinceReset = 0;
    // Double doors and such.
    if ((door.Tag != '') && (door.Tag != 'DeusExMover'))
        foreach AllActors(Class'DeusExMover', other, door.Tag)
        {
            other.bLocked = False;
            other.TimeSinceReset = 0;
        }
}

// Items on the floor under the player's feet or just in front, ten times a second. Not those the player
// just dropped, nor those that belong to someone, nor those of the game's Item Refusal
// settings: X still takes them.
function UpdateWalkPickUp(float DeltaTime)
{
    local Inventory item;
    local Inventory found[8];
    local vector offset, ahead;
    local float reach, feet;
    local int count, i;

    WalkPickUpTime += DeltaTime;
    if (WalkPickUpTime < 0.1)
        return;
    WalkPickUpTime = 0;
    if ((Level.NetMode != NM_Standalone) || RestrictInput() || (CarriedDecoration != None)
        || ((inHand != None) && inHand.IsA('POVCorpse')))
        return;

    for (i = 0; i < ArrayCount(WalkLeft); i++)
        if ((WalkLeft[i] != None) && (VSize(WalkLeft[i].Location - Location) > WalkForgetDist))
            WalkLeft[i] = None;

    feet = Location.Z - CollisionHeight;
    ahead = vector(ViewRotation);
    ahead.Z = 0;
    ahead = Normal(ahead);
    foreach RadiusActors(Class'Inventory', item, CollisionHeight + 100)
    {
        offset = item.Location - Location;
        offset.Z = 0;
        reach = CollisionRadius + item.CollisionRadius + WalkPickUpMargin;
        if ((Normal(offset) dot ahead) > 0.7)
            reach += WalkPickUpAhead;
        if ((count < ArrayCount(found)) && (item.Owner == None) && !item.bDeleteMe && !item.bOwned
            && IsFrobbable(item) && (VSize(offset) < reach) && (Abs(item.Location.Z - feet) < WalkPickUpHeight)
            && !WasWalkLeft(item) && !GetItemRefusalSetting(item) && FastTrace(item.Location, Location))
        {
            found[count] = item;
            count++;
        }
    }
    for (i = 0; i < count; i++)
    {
        PickUpItem(found[i]);
        // No room, too much ammo: one message, until the player has walked away.
        if ((found[i] != None) && !found[i].bDeleteMe && (found[i].Owner == None))
            NoteWalkLeft(found[i]);
    }
    if (count > 0)
        FrobTarget = None;
}

// ---- Bigger inventory ----
// 7 x 8 smaller squares in the same window (DXCPersonaScreenInventory). maxInvCols and
// maxInvRows are saved, and kept from one level to the next, like the places of the items.

function bool IsBigBag()
{
    return (maxInvCols == BigBagCols) && (maxInvRows == BigBagRows);
}

// Too many squares for the game's own array.
function bool UsesBagSlots()
{
    return (maxInvCols * maxInvRows > ArrayCount(invSlots));
}

// False, and nothing changed, if it cannot be done: the Trench Coat and One Item modes keep
// their size, and to go back to 30 squares, every item must fit in them.
function bool SetBagSize(bool bBig)
{
    local Inventory item;
    local int n;
    local bool bInside;

    if ((Level.NetMode != NM_Standalone) || (bBig == IsBigBag()))
        return (bBig == IsBigBag());
    if (bBig)
    {
        if ((maxInvCols != BagCols) || (maxInvRows != BagRows))
            return False;
        maxInvCols = BigBagCols;
        maxInvRows = BigBagRows;
        MarkStartingItems();
        return True;
    }

    bInside = True;
    for (item = Inventory; item != None; item = item.Inventory)
        if (item.bDisplayableInv && (item.invPosX >= 0) && (item.invPosY >= 0)
            && ((item.invPosX + item.invSlotsX > BagCols) || (item.invPosY + item.invSlotsY > BagRows)))
            bInside = False;
    // The list first: it refuses items outside the grid.
    if (!bInside && !PackList(None))
        return False;
    maxInvCols = BagCols;
    maxInvRows = BagRows;
    if (bInside)
    {
        MarkStartingItems();
        return True;
    }
    for (n = 0; n < 6; n++)
    {
        PackSort(n / 2);
        if (PackPlace((n & 1) == 1))
        {
            PackApply(None);
            return True;
        }
    }
    maxInvCols = BigBagCols;
    maxInvRows = BigBagRows;
    return False;
}

// The option and the inventory can differ: a save made with the other setting, a new game. The big
// one always wins: a small inventory grows, and a save made with the big one turns the option on.
// Only the player makes it small again, in the menu. Not while a menu or the inventory is open.
function SyncBag()
{
    local DeusExRootWindow r;

    if (Class'GameplaySettings'.Default.BigBag == IsBigBag())
        return;
    r = DeusExRootWindow(rootWindow);
    if ((Level.NetMode != NM_Standalone) || (r == None) || (r.GetTopWindow() != None))
        return;
    if (IsBigBag())
    {
        Class'GameplaySettings'.Default.BigBag = True;
        Class'GameplaySettings'.static.StaticSaveConfig();
    }
    else if ((maxInvCols == BagCols) && (maxInvRows == BagRows))
        SetBagSize(True);
}

function ClearInventorySlots()
{
    local int i;

    Super.ClearInventorySlots();
    for (i = 0; i < ArrayCount(BagSlots); i++)
        BagSlots[i] = 0;
}

function SetInvSlots(Inventory anItem, int newValue)
{
    local int x, y;

    if (!UsesBagSlots())
    {
        Super.SetInvSlots(anItem, newValue);
        return;
    }
    if ((anItem == None) || (anItem.invPosX < 0) || (anItem.invPosY < 0)
        || (anItem.invPosX + anItem.invSlotsX > maxInvCols) || (anItem.invPosY + anItem.invSlotsY > maxInvRows))
        return;
    for (y = 0; y < anItem.invSlotsY; y++)
        for (x = 0; x < anItem.invSlotsX; x++)
            BagSlots[(anItem.invPosY + y) * maxInvCols + anItem.invPosX + x] = newValue;
}

function bool IsEmptyItemSlot(Inventory anItem, int col, int row)
{
    local DeusExRootWindow r;
    local PersonaScreenInventory winInv;
    local Inventory item;

    if (!UsesBagSlots())
        return Super.IsEmptyItemSlot(anItem, col, row);
    if (anItem == None)
        return False;
    // As the game does: everything carried is marked first, except while an item is being moved.
    r = DeusExRootWindow(rootWindow);
    if (r != None)
        winInv = PersonaScreenInventory(r.GetTopWindow());
    if ((winInv == None) || !winInv.bDragging)
        for (item = Inventory; item != None; item = item.Inventory)
            SetInvSlots(item, 1);
    return IsEmptyItemSlotXY(anItem.invSlotsX, anItem.invSlotsY, col, row);
}

function bool IsEmptyItemSlotXY(int invSlotsX, int invSlotsY, int col, int row)
{
    local int x, y;

    if (!UsesBagSlots())
        return Super.IsEmptyItemSlotXY(invSlotsX, invSlotsY, col, row);
    if ((col < 0) || (row < 0) || (col + invSlotsX > maxInvCols) || (row + invSlotsY > maxInvRows))
        return False;
    for (y = 0; y < invSlotsY; y++)
        for (x = 0; x < invSlotsX; x++)
            if (BagSlots[(row + y) * maxInvCols + col + x] == 1)
                return False;
    return True;
}

// Squares marked as taken with nothing in them.
function RepairInventory()
{
    if (UsesBagSlots())
        MarkStartingItems();
    else
        Super.RepairInventory();
}

exec function DumpInventoryGrid()
{
    local int x, y;
    local string line;

    if (!UsesBagSlots())
    {
        Super.DumpInventoryGrid();
        return;
    }
    for (y = 0; y < maxInvRows; y++)
    {
        line = "DXC-BAG row " $ string(y) $ ": ";
        for (x = 0; x < maxInvCols; x++)
            line = line $ string(BagSlots[y * maxInvCols + x]) $ " ";
        Log(line);
    }
}

// ---- Stacks of 99 ----
// The game goes by the limit of the item carried, not of the one on the floor.

function bool IsFood(Inventory item)
{
    return (Sodacan(item) != None) || (SoyFood(item) != None) || (Candybar(item) != None)
        || (Liquor40oz(item) != None) || (LiquorBottle(item) != None) || (WineBottle(item) != None)
        || (Cigarettes(item) != None);
}

// Never less than what is carried: turned off with 40 sodas, they stay, and the game takes no
// more of them.
function int GetStackLimit(DeusExPickup item)
{
    local int limit, mode;

    limit = item.Default.MaxCopies;
    mode = Class'GameplaySettings'.Default.StackMode;
    if ((mode == 2) || ((mode == 1) && IsFood(item)))
    {
        if (Cigarettes(item) != None)
            limit = Max(limit, SmokeStack);
        else
            limit = Max(limit, BigStack);
    }
    return Max(limit, item.NumCopies);
}

function SyncStacks()
{
    local Inventory item;
    local DeusExPickup stack;

    NextStackCheck = Level.TimeSeconds + 0.5;
    if (Level.NetMode != NM_Standalone)
        return;
    for (item = Inventory; item != None; item = item.Inventory)
    {
        stack = DeusExPickup(item);
        // 1: a mode of Revision without stacks. 0: no limit.
        if ((stack != None) && stack.bCanHaveMultipleCopies && (stack.MaxCopies > 1)
            && (stack.Default.MaxCopies > 1))
            stack.MaxCopies = GetStackLimit(stack);
    }
    if (Class'GameplaySettings'.Default.StackMode == 2)
        CheckFullStacks();
}

// Two achievements ask for full stacks. With stacks of 99, still the game's own numbers.
function CheckFullStacks()
{
    local bool bTools, bHeal;

    bTools = IsFullStack(Class'DeusEx.Lockpick') && IsFullStack(Class'DeusEx.Multitool');
    bHeal = IsFullStack(Class'DeusEx.MedKit') && IsFullStack(Class'DeusEx.BioelectricCell');
    if (bTools && !bToolsFull)
        GiveStackAchievement("Infiltrator", "ACH_Misc_MaxMultitoolsLockpicks");
    if (bHeal && !bHealFull)
        GiveStackAchievement("Ready for Action", "ACH_Misc_MaxMedkitsBiocells");
    bToolsFull = bTools;
    bHealFull = bHeal;
}

function bool IsFullStack(Class<Inventory> kind)
{
    local DeusExPickup stack;

    stack = DeusExPickup(FindInventoryType(kind));
    return (stack != None) && (stack.NumCopies >= stack.Default.MaxCopies);
}

// SetAchievement refuses by itself after cheats, but with a message: no need for it here.
function GiveStackAchievement(string title, string id)
{
    if (flagBase.GetBool('PlayerHasCheated'))
        Log("DXC-STACK " $ title $ ": full, but cheats were used");
    else
    {
        Log("DXC-STACK " $ title $ ": full");
        SetAchievement(id);
    }
}

// ---- Tidying the inventory ----
// The size of the grid is read each time (maxInvCols, maxInvRows). Nothing is moved before a whole
// new layout has been found, with every item in it.

function PackClear()
{
    local int i;

    for (i = 0; i < ArrayCount(PackGrid); i++)
        PackGrid[i] = 0;
}

function PackMark(Inventory item, int col, int row)
{
    local int x, y;

    for (y = 0; y < item.invSlotsY; y++)
        for (x = 0; x < item.invSlotsX; x++)
            PackGrid[(row + y) * maxInvCols + col + x] = 1;
}

function bool PackFree(Inventory item, int col, int row)
{
    local int x, y;

    if ((col < 0) || (row < 0) || (col + item.invSlotsX > maxInvCols) || (row + item.invSlotsY > maxInvRows))
        return False;
    for (y = 0; y < item.invSlotsY; y++)
        for (x = 0; x < item.invSlotsX; x++)
            if (PackGrid[(row + y) * maxInvCols + col + x] != 0)
                return False;
    return True;
}

// The items with a place in the grid, then the one to make room for, if any. False if the grid
// or the list is not one we can deal with.
function bool PackList(Inventory extra)
{
    local Inventory item;

    PackCount = 0;
    if ((Level.NetMode != NM_Standalone) || (maxInvCols * maxInvRows > ArrayCount(PackGrid)))
        return False;
    for (item = Inventory; item != None; item = item.Inventory)
    {
        if (!item.bDisplayableInv || (item.invPosX < 0) || (item.invPosY < 0) || (item == extra))
            continue;
        if ((PackCount >= ArrayCount(PackItems) - 1) || (item.invPosX + item.invSlotsX > maxInvCols)
            || (item.invPosY + item.invSlotsY > maxInvRows))
            return False;
        PackItems[PackCount] = item;
        PackCount++;
    }
    if (extra != None)
    {
        PackItems[PackCount] = extra;
        PackCount++;
    }
    return (PackCount > 0);
}

// Which one to place first. order 0: the biggest, 1: the widest, 2: the highest. Same size: as
// they were, from the top left, with the new item last.
function bool PackBefore(Inventory a, Inventory b, int order)
{
    local int sizeA, sizeB;

    if (order == 1)
    {
        sizeA = a.invSlotsX * 10 + a.invSlotsY;
        sizeB = b.invSlotsX * 10 + b.invSlotsY;
    }
    else if (order == 2)
    {
        sizeA = a.invSlotsY * 10 + a.invSlotsX;
        sizeB = b.invSlotsY * 10 + b.invSlotsX;
    }
    else
    {
        sizeA = a.invSlotsX * a.invSlotsY * 10 + a.invSlotsX;
        sizeB = b.invSlotsX * b.invSlotsY * 10 + b.invSlotsX;
    }
    if (sizeA != sizeB)
        return (sizeA > sizeB);
    if (a.Owner != b.Owner)
        return (a.Owner == Self);
    return (a.invPosY * maxInvCols + a.invPosX < b.invPosY * maxInvCols + b.invPosX);
}

function PackSort(int order)
{
    local int i, j;
    local Inventory item;

    for (i = 1; i < PackCount; i++)
    {
        item = PackItems[i];
        for (j = i; (j > 0) && PackBefore(item, PackItems[j - 1], order); j--)
            PackItems[j] = PackItems[j - 1];
        PackItems[j] = item;
    }
}

// Each item at the first free place, row by row or column by column. In PackX, PackY.
function bool PackPlace(bool bColumns)
{
    local int i, n, col, row;
    local bool bPlaced;

    PackClear();
    for (i = 0; i < PackCount; i++)
    {
        bPlaced = False;
        for (n = 0; (n < maxInvCols * maxInvRows) && !bPlaced; n++)
        {
            if (bColumns)
            {
                col = n / maxInvRows;
                row = n - col * maxInvRows;
            }
            else
            {
                row = n / maxInvCols;
                col = n - row * maxInvCols;
            }
            bPlaced = PackFree(PackItems[i], col, row);
        }
        if (!bPlaced)
            return False;
        PackX[i] = col;
        PackY[i] = row;
        PackMark(PackItems[i], col, row);
    }
    return True;
}

// The biggest free rectangle of PackGrid, in squares. One column wide is of no use to a weapon.
function int PackRoom()
{
    local int col, row, x, y, wide, best;

    for (row = 0; row < maxInvRows; row++)
        for (col = 0; col < maxInvCols; col++)
        {
            wide = maxInvCols - col;
            for (y = row; (y < maxInvRows) && (wide > 0); y++)
            {
                for (x = 0; x < wide; x++)
                    if (PackGrid[y * maxInvCols + col + x] != 0)
                        wide = x;
                if (wide > 1)
                    best = Max(best, wide * (y - row + 1));
                else if (wide == 1)
                    best = Max(best, 1);
            }
        }
    return best;
}

// Moves everything to PackX, PackY. The new item, if any, is left to the game.
function PackApply(Inventory extra)
{
    local int i;

    for (i = 0; i < PackCount; i++)
        if (PackItems[i] != extra)
        {
            PackItems[i].invPosX = PackX[i];
            PackItems[i].invPosY = PackY[i];
        }
    ClearInventorySlots();
    for (i = 0; i < PackCount; i++)
    {
        if (PackItems[i] != extra)
            SetInvSlots(PackItems[i], 1);
        PackItems[i] = None;
    }
    PackCount = 0;
}

// Big items first, small ones in the holes. False, and nothing moved, if the free space
// cannot be made bigger that way.
function bool TidyInventory()
{
    local Inventory best[60];
    local int i, n, room, bestRoom;
    local bool bFound;

    if (!PackList(None))
        return False;
    PackClear();
    for (i = 0; i < PackCount; i++)
        PackMark(PackItems[i], PackItems[i].invPosX, PackItems[i].invPosY);
    bestRoom = PackRoom();
    for (n = 0; n < 6; n++)
    {
        PackSort(n / 2);
        if (!PackPlace((n & 1) == 1))
            continue;
        room = PackRoom();
        if (room > bestRoom)
        {
            bestRoom = room;
            bFound = True;
            for (i = 0; i < PackCount; i++)
            {
                best[i] = PackItems[i];
                PackBestX[i] = PackX[i];
                PackBestY[i] = PackY[i];
            }
        }
    }
    if (!bFound)
        return False;
    for (i = 0; i < PackCount; i++)
    {
        PackItems[i] = best[i];
        PackX[i] = PackBestX[i];
        PackY[i] = PackBestY[i];
    }
    PackApply(None);
    return True;
}

// The same, only to make room for an item. False, and nothing moved, if there is no way.
function bool MakeRoomFor(Inventory item)
{
    local int n;

    if (!PackList(item))
        return False;
    for (n = 0; n < 6; n++)
    {
        PackSort(n / 2);
        if (PackPlace((n & 1) == 1))
        {
            PackApply(item);
            return True;
        }
    }
    return False;
}

// An item put down on others, in the inventory screen: they go where it was if they can, or to the
// closest free place. In PackX, PackY, for PackApply. False if one of them has nowhere to go.
function bool PlanSwap(Inventory moved, int col, int row)
{
    local int i, n, pick, x, y, away, bestAway;
    local Inventory item;
    local byte bWaiting[60];

    if ((moved == None) || !PackList(None))
        return False;
    PackClear();
    if (!PackFree(moved, col, row))
        return False;       // out of the grid
    PackMark(moved, col, row);
    for (i = 0; i < PackCount; i++)
    {
        item = PackItems[i];
        PackX[i] = item.invPosX;
        PackY[i] = item.invPosY;
        if (item == moved)
        {
            PackX[i] = col;
            PackY[i] = row;
        }
        else if ((item.invPosX < col + moved.invSlotsX) && (col < item.invPosX + item.invSlotsX)
            && (item.invPosY < row + moved.invSlotsY) && (row < item.invPosY + item.invSlotsY))
        {
            bWaiting[i] = 1;
            n++;
        }
        else
            PackMark(item, item.invPosX, item.invPosY);
    }
    while (n > 0)
    {
        n--;
        pick = -1;
        for (i = 0; i < PackCount; i++)
            if ((bWaiting[i] != 0) && ((pick < 0) || (PackItems[i].invSlotsX * PackItems[i].invSlotsY
                > PackItems[pick].invSlotsX * PackItems[pick].invSlotsY)))
                pick = i;
        bWaiting[pick] = 0;
        item = PackItems[pick];
        bestAway = 1000;
        for (y = 0; y < maxInvRows; y++)
            for (x = 0; x < maxInvCols; x++)
            {
                if (!PackFree(item, x, y))
                    continue;
                away = Abs(x - item.invPosX) + Abs(y - item.invPosY);
                if ((x >= moved.invPosX) && (x < moved.invPosX + moved.invSlotsX)
                    && (y >= moved.invPosY) && (y < moved.invPosY + moved.invSlotsY))
                    away -= 100;
                if (away < bestAway)
                {
                    bestAway = away;
                    PackX[pick] = x;
                    PackY[pick] = y;
                }
            }
        if (bestAway == 1000)
            return False;
        PackMark(item, PackX[pick], PackY[pick]);
    }
    return True;
}

// GameplaySettings.AutoTidy: an item refused for lack of room, when there would be some with a
// better layout. The game calls this one before taking anything.
function bool FindInventorySlot(Inventory anItem, optional bool bSearchOnly)
{
    local int x, y;

    if (Super.FindInventorySlot(anItem, bSearchOnly))
        return True;
    if (!Class'GameplaySettings'.Default.AutoTidy || (anItem == None) || (anItem.Owner == Self)
        || (Level.NetMode != NM_Standalone) || GetItemRefusalSetting(anItem))
        return False;
    // There is a place: refused for another reason.
    if (FindInventorySlotXY(anItem.invSlotsX, anItem.invSlotsY, x, y) || !MakeRoomFor(anItem))
        return False;
    ClientMessage(class'DXCText'.static.Tr("Inventory reorganized"));
    return Super.FindInventorySlot(anItem, bSearchOnly);
}

function NoteWalkLeft(Inventory item)
{
    WalkLeft[WalkLeftNext] = item;
    WalkLeftNext++;
    if (WalkLeftNext >= ArrayCount(WalkLeft))
        WalkLeftNext = 0;
}

function bool WasWalkLeft(Inventory item)
{
    local int i;

    for (i = 0; i < ArrayCount(WalkLeft); i++)
        if (WalkLeft[i] == item)
            return True;
    return False;
}

// What the player drops must not come straight back. A stack drops a new item, so mark all
// those of that class around.
exec function bool DropItem(optional Inventory inv, optional bool bDrop)
{
    local Class<Inventory> dropped;
    local Inventory item;
    local bool bResult;

    if (inv != None)
        dropped = inv.Class;
    else if (inHand != None)
        dropped = inHand.Class;
    bResult = Super.DropItem(inv, bDrop);
    if (Class'GameplaySettings'.Default.WalkPickUp && (dropped != None))
        foreach RadiusActors(Class'Inventory', item, WalkForgetDist)
            if ((item.Class == dropped) && (item.Owner == None) && !WasWalkLeft(item))
                NoteWalkLeft(item);
    return bResult;
}

// Same steps as ParseRightClick on an item, with the game's own messages. Left on the
// floor if it cannot be taken.
function PickUpItem(Inventory item)
{
    if (item.IsA('NanoKey'))
    {
        PickupNanoKey(NanoKey(item));
        item.Destroy();
        return;
    }
    FrobTarget = item;
    if (HandleItemPickup(item, True) && (item != None) && !item.bDeleteMe && (item.Owner == Self))
        FindInventorySlot(item);
}

// Not tied to the gamepad: it must not vanish if the pad fails mid-game.
function bool IsBackAssistOn()
{
    return Class'GameplaySettings'.Default.MeleeBackAssist;
}

function AdjustBackHit(ScriptedPawn P, out vector HitLocation)
{
    local DeusExWeapon W;
    local vector Offset, Rel, NewLocation;
    local float torsoHalf, depth;
    local string part;
    local bool bSpotted;

    W = DeusExWeapon(Weapon);
    if ((P == None) || (W == None) || !W.bInstantHit || (W.maxRange > BackHitMaxRange))
        return;
    if ((Level.NetMode != NM_Standalone) || P.bInvincible || P.IsA('Robot') || P.IsA('Animal'))
        return;
    if (VSize(HitLocation - Location) > W.AccurateRange)
        return;     // out of reach: the swing misses

    // Same body split as ScriptedPawn.HandleDamage.
    Offset = (HitLocation - P.Location) << P.Rotation;
    if (Offset.Z > P.CollisionHeight * BackHitHeadLimit)
        part = "head";
    else if (Offset.Z < 0)
        part = "leg";
    else if (Abs(Offset.Y) > P.CollisionRadius * 0.35)
        part = "arm";
    else
        part = "torso";

    // Still "not spotted" while the target searches (Seeking): it does not see
    // the player then.
    bSpotted = (P.Enemy == Self) && !P.IsInState('Seeking');
    if (bSpotted)
        part = part $ ", spotted";
    else
        part = part $ ", not spotted";

    // Is the player behind the target (about 60 degrees on each side)?
    Rel = (Location - P.Location) << P.Rotation;
    if (Rel.X >= -0.5 * Abs(Rel.Y))
    {
        if (bBackHitDebug)
            ClientMessage("Melee: " $ part $ " (not from behind)");
        return;
    }

    // Not on a target that has spotted the player, never on the bosses, and not
    // with the swords: they already forgive a rough aim, and the small weapons
    // would lose their point.
    if (!IsBackAssistOn() || bSpotted
        || W.IsA('WeaponSword') || W.IsA('WeaponNanoSword')
        || P.IsA('AnnaNavarre') || P.IsA('GuntherHermann') || P.IsA('WaltonSimons'))
    {
        if (bBackHitDebug)
            ClientMessage("Back hit: " $ part $ " (unchanged)");
        return;
    }

    // The head already takes more damage than the torso: keep it, bonus only.
    if (Offset.Z > P.CollisionHeight * BackHitHeadLimit)
    {
        // Side of the head: keep the game's back damage (hit behind the centre).
        Offset.X = FMin(Offset.X, -P.CollisionRadius * BackHitDepth);
        NewLocation = P.Location + (Offset >> P.Rotation);
        if (VSize(NewLocation - Location) <= W.AccurateRange)
            HitLocation = NewLocation;
        if (Level.TimeSeconds != LastBackHitTime)
        {
            LastBackHitTime = Level.TimeSeconds;
            P.HealthHead = Max(1, P.HealthHead - Max(1, int(P.Default.HealthHead * BackHitTorsoShare)));
        }
        if (bBackHitDebug)
            ClientMessage("Back hit: " $ part $ " (bonus)");
        return;
    }

    torsoHalf = P.CollisionRadius * BackHitTorsoHalf;
    depth = P.CollisionRadius * BackHitDepth;
    Offset.Y = FClamp(Offset.Y, -torsoHalf, torsoHalf);
    Offset.X = FMin(Offset.X, -depth);
    Offset.Z = FMax(Offset.Z, P.CollisionHeight * BackHitTorsoLow);   // legs count too

    NewLocation = P.Location + (Offset >> P.Rotation);
    if (VSize(NewLocation - Location) > W.AccurateRange)
        return;
    HitLocation = NewLocation;

    // A perfect baton hit does 98 to a 100 health torso: 5% covers the gap.
    if (Level.TimeSeconds != LastBackHitTime)
    {
        LastBackHitTime = Level.TimeSeconds;
        P.HealthTorso = Max(1, P.HealthTorso - Max(1, int(P.Default.HealthTorso * BackHitTorsoShare)));
    }

    if (bBackHitDebug)
        ClientMessage("Back hit: " $ part $ " -> torso");
}

// Console command (talk key): show each melee hit on screen.
exec function BackHitDebug()
{
    bBackHitDebug = !bBackHitDebug;
    if (bBackHitDebug)
        ClientMessage("Back hit messages: ON");
    else
        ClientMessage("Back hit messages: OFF");
}

defaultproperties
{
    RadarRefundText="Points spent on the radar, given back: "
    BaseGoalText="Report to headquarters on the west side of the island for a debriefing."
    RoofGoalText="Take the helicopter on the roof of the NSF warehouse, back to UNATCO headquarters."
    StrictRefusedString="You refuse the %s. To change this, go to Settings > Revision > Item Refusal."
}
