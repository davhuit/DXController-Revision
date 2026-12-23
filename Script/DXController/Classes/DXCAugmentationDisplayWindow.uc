//=============================================================================
// DXCAugmentationDisplayWindow -- the crosshair's colour with Third-person cover.
//
// The game looks for what is under the crosshair from the player's eye. Round a
// corner, with Third-person cover, that is the wall: the crosshair stays white on
// an enemy. Look from where the camera and the shots start instead
// (DXCPlayer.GetEyeLocation). Everything else is Revision's.
//=============================================================================
class DXCAugmentationDisplayWindow extends RevAugmentationDisplayWindow;

function Actor TraceLOS(float checkdist, out vector HitLocation)
{
    if (IsLeaning())
        return TraceFromCorner(checkdist, HitLocation, False);
    return Super.TraceLOS(checkdist, HitLocation);
}

function Actor TraceLOSAlternate(float checkdist, out vector HitLocation)
{
    if (IsLeaning())
        return TraceFromCorner(checkdist, HitLocation, True);
    return Super.TraceLOSAlternate(checkdist, HitLocation);
}

// Single player only (DXCPlayer.WantsLeanView).
function bool IsLeaning()
{
    return (DXCPlayer(Player) != None) && DXCPlayer(Player).bLeanBehind;
}

// The same choice of targets as the game's two functions.
function Actor TraceFromCorner(float checkdist, out vector HitLocation, bool bAnyDecoration)
{
    local Actor target, found;
    local vector hitLoc, hitNormal, eye;

    eye = DXCPlayer(Player).GetEyeLocation();
    foreach Player.TraceActors(Class'Actor', target, hitLoc, hitNormal,
        eye + vector(Player.ViewRotation) * checkdist, eye)
    {
        if (IsShownTarget(target, bAnyDecoration))
        {
            found = target;
            break;
        }
    }
    HitLocation = hitLoc;
    return found;
}

function bool IsShownTarget(Actor target, bool bAnyDecoration)
{
    if ((target == None) || (target == Player) || target.bHidden || (target == Player.carriedDecoration))
        return False;
    if (DeusExDecoration(target) != None)
        return !target.IsA('Trash')
            && (bAnyDecoration || !DeusExDecoration(target).bInvincible || DeusExDecoration(target).bHighlight);
    if (DeusExMover(target) != None)
        return DeusExMover(target).bBreakable;
    if (Inventory(target) != None)
        return Inventory(target).bProjTarget;
    return (Pawn(target) != None) || (DeusExCarcass(target) != None) || (ThrownProjectile(target) != None);
}
