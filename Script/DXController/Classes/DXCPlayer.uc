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
var travel bool bBatonToBelt;  // starting baton: belt still to be checked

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

    DesiredRotation = ViewRotation; // save old rotation

    fDelta = 32.0 * DeltaTime * aLookUp + ViewPitchCarry;
    iDelta = int(fDelta);
    ViewPitchCarry = fDelta - iDelta;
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
    ViewRotation.Yaw += iDelta;

    ViewShake(DeltaTime);
    ViewFlash(DeltaTime);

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

// New game: the game hands out the starting equipment here. Add a baton if the
// player asked for one (GameplaySettings, off by default).
function ResetPlayer(optional bool bTraining, optional bool bChallengeRetry)
{
    Super.ResetPlayer(bTraining, bChallengeRetry);
    bBatonToBelt = False;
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
    baton.bInObjectBelt = True;
    bBatonToBelt = True;
}

// The baton reached the inventory but not the belt of the first level. Checked
// there once the player can move: first free belt slot, if it is not on the
// belt already. Called every frame by ControllerRootWindow.
function CheckBatonOnBelt()
{
    local DeusExRootWindow root;
    local Inventory baton;
    local int i;

    root = DeusExRootWindow(rootWindow);
    if (!bBatonToBelt || !IsInState('PlayerWalking') || (root == None)
        || (root.hud == None) || (root.hud.belt == None))
        return;

    bBatonToBelt = False;
    baton = FindInventoryType(Class'WeaponBaton');
    if (baton == None)
        return;
    for (i = 1; i < 10; i++)
        if ((root.hud.belt.objects[i] != None) && (root.hud.belt.objects[i].GetItem() == baton))
            return;
    root.hud.belt.AddObjectToBelt(baton, -1, False);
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
