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
