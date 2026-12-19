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

// --- Snap to target (GameplaySettings.AimSnap, off by default) --------------
var ScriptedPawn SnapTarget;
var float        SnapTimeLeft;
var float        SnapHiddenTime; // how long the target has been out of sight
var rotator      SnapLastAim;    // direction of the target on the last frame
var rotator      SnapLastView;   // view at the end of the last frame
var float        SnapKickPitch, SnapKickYaw;    // recoil not recovered yet
var float        SnapKickAfter;  // still counting the recoil after the target is lost
var bool         bSnapHeld;      // LT held since a lock, even if that target is gone
var float        SnapKickMax;    // TEMPORARY (tests): highest recoil, for the log
var bool         bSnapFlicked;   // R-stick flicked sideways, not back to the centre yet
var bool         bSnapHoldStick; // that flick changed the target: it must not turn the view

const SnapTime        = 0.12;    // seconds to reach the target
const SnapMaxDist     = 2400.0;  // about 45 m
const SnapHostileCos  = 0.978;   // 12 degrees around the crosshair
const SnapCloseCos    = 0.94;    // 20 degrees for a hostile closer than SnapCloseDist
const SnapCloseDist   = 300.0;   // about 5 m
const SnapOtherCos    = 0.99;    // 8 degrees for allies and civilians
const SnapKeepCos     = 0.87;    // turned away by more than 30 degrees: stop following
const SnapLostTime    = 0.3;     // out of sight for longer: stop following
const SnapRecoilTime  = 0.15;    // how fast the view comes back after a shot
const SnapRecoilAuto  = 0.08;    // same, automatic weapons (constant recoil)
const SnapAfterTime   = 0.5;     // the shot that kills: its recoil comes after the death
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

const BackHitMaxRange   = 96;    // melee weapons only (they use 80)
const BackHitTorsoHalf  = 0.30;  // x CollisionRadius; the game's limit is 0.35
const BackHitHeadLimit  = 0.70;  // x CollisionHeight, same as the game
const BackHitTorsoLow   = 0.05;  // x CollisionHeight, just above the waist
const BackHitDepth      = 0.30;  // x CollisionRadius, behind the body's centre
const BackHitTorsoShare = 0.05;  // 5% of the target's base torso (or head) health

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

// Travel is scheduled: let the root window drop window-held actor refs before
// Browse hard-deletes the player's aug/skill actors.
function PreTravel()
{
    if (ControllerRootWindow(rootWindow) != None)
        ControllerRootWindow(rootWindow).PreTravelNotify();
    Super.PreTravel();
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
    if (bUnlimitedAmmo && bCheatsEnabled)
        RefillAmmo();

    AddSnapKick();
    if (bSnapHoldStick && (SnapTarget != None))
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
    bSnapHeld = False;
    if ((Level.NetMode != NM_Standalone) || !CanSnapWith(Weapon) || RestrictInput())
        return;

    eye = GetEyeLocation();
    viewDir = vector(ViewRotation);
    hostileAim = SnapCloseCos;
    otherAim = SnapOtherCos;

    foreach RadiusActors(Class'ScriptedPawn', P, SnapMaxDist)
    {
        aim = Normal(GetSnapPoint(P) - eye) dot viewDir;
        limit = SnapHostileCos;
        if (VSize(P.Location - eye) < SnapCloseDist)
            limit = SnapCloseCos;
        if ((aim > limit) && CanSnapTo(P))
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
    else
        SetSnapTarget(bestOther);
}

function SetSnapTarget(ScriptedPawn P)
{
    SnapTarget = P;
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

    foreach RadiusActors(Class'ScriptedPawn', P, SnapMaxDist)
    {
        if ((P != SnapTarget) && CanSnapTo(P))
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

    if (best == None)
        return False;
    SetSnapTarget(best);
    return True;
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
    SnapKickMax = FMax(SnapKickMax, SnapKickPitch);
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

    part = SnapRecoilTime;
    if ((DeusExWeapon(Weapon) != None) && DeusExWeapon(Weapon).bAutomatic)
        part = SnapRecoilAuto;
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

// Not with the sniper rifle: aiming through its scope is easy enough.
function bool CanSnapWith(Inventory W)
{
    return (W != None) && !W.IsA('WeaponRifle');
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
        return SnapLost("target or weapon gone");
    if (!IsSnapButtonHeld())
        return SnapLost("LT released");

    eye = GetEyeLocation();
    if (VSize(SnapTarget.Location - eye) > SnapMaxDist)
        return SnapLost("too far");

    // The player turned away from it (the recoil does not count).
    if (SnapTimeLeft <= 0)
    {
        aimed = ViewRotation;
        aimed.Pitch -= int(SnapKickPitch);
        aimed.Yaw -= int(SnapKickYaw);
        if ((Normal(GetSnapPoint(SnapTarget) - eye) dot vector(aimed)) < SnapKeepCos)
            return SnapLost("turned away");
    }

    if (IsStillInSight(SnapTarget, eye))
        SnapHiddenTime = 0;
    else
        SnapHiddenTime += DeltaTime;
    if (SnapHiddenTime >= SnapLostTime)
        return SnapLost("hidden");
    return True;
}

// TEMPORARY (tests): why the target was dropped, in Revision.log.
function bool SnapLost(string reason)
{
    Log("DXC-SNAP lost: " $ reason $ ", " $ string(Weapon) $ ", max recoil " $ string(SnapKickMax / 182.0) $ " degrees");
    SnapKickMax = 0;
    return False;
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

function RefillAmmo()
{
    if ((Weapon != None) && (Weapon.AmmoType != None)
        && (Weapon.AmmoType.AmmoAmount < Weapon.AmmoType.MaxAmmo))
        Weapon.AmmoType.AmmoAmount = Weapon.AmmoType.MaxAmmo;
}

// New game: the game hands out the starting equipment here. Add a baton if the
// player asked for one (GameplaySettings, off by default).
function ResetPlayer(optional bool bTraining, optional bool bChallengeRetry)
{
    Super.ResetPlayer(bTraining, bChallengeRetry);
    if (!bTraining && Class'GameplaySettings'.Default.StartWithBaton)
        GiveStartingBaton();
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

    Other = Super.TraceShot(HitLocation, HitNormal, EndTrace, StartTrace);
    if (bBackHitDebug || IsBackAssistOn())
        AdjustBackHit(ScriptedPawn(Other), HitLocation);
    return Other;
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
