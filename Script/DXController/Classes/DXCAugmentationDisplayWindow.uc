//=============================================================================
// DXCAugmentationDisplayWindow -- the crosshair's colour with Third-person cover.
//
// The game looks for what is under the crosshair from the player's eye. Round a
// corner, with Third-person cover, that is the wall: the crosshair stays white on
// an enemy. Look from where the camera and the shots start instead
// (DXCPlayer.GetEyeLocation). Everything else is Revision's.
//
// The Vanilla style finds the target of the crosshair with TraceLOS. The others use
// TraceLOSAlternate, which Vanilla does not have: overriding it would stop the game
// from loading there. So the crosshair is coloured here, after the game's own code.
//=============================================================================
class DXCAugmentationDisplayWindow extends RevAugmentationDisplayWindow;

var bool bVanillaStyle;     // it looks 8000 units ahead, the others 50000

// Single player only (DXCPlayer.WantsLeanView).
function bool IsLeaning()
{
    return (DXCPlayer(Player) != None) && DXCPlayer(Player).bLeanBehind;
}

function Actor TraceLOS(float checkdist, out vector HitLocation)
{
    if (checkdist > 1000.0)
        bVanillaStyle = (checkdist < 10000.0);
    if (IsLeaning())
        return TraceFromCorner(checkdist, HitLocation, bVanillaStyle);
    return Super.TraceLOS(checkdist, HitLocation);
}

function DrawTargetAugmentation(GC gc)
{
    Super.DrawTargetAugmentation(gc);
    if (IsLeaning() && !bVanillaStyle)
        DrawCornerReticle(gc);
}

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

// The same choice of targets as the game's own functions.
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
        return !bVanillaStyle && Inventory(target).bProjTarget;
    if (DeusExCarcass(target) != None)
        return !bVanillaStyle;
    return (Pawn(target) != None) || (ThrownProjectile(target) != None);
}

// Same drawing as Revision's DrawTargetAugmentation.
function DrawCornerReticle(GC gc)
{
    local Actor target;
    local vector hitLoc;
    local color crossColor;
    local DeusExWeapon W;
    local float x, y, scale, spread, half;
    local int i;

    target = TraceFromCorner(50000.0, hitLoc, True);
    if (target == None)
        return;
    crossColor.R = 255;
    crossColor.G = 255;
    crossColor.B = 255;
    GetTargetReticleColor(target, crossColor);
    DeusExRootWindow(Player.rootWindow).hud.cross.SetCrosshairColor(crossColor);

    W = DeusExWeapon(Player.Weapon);
    if ((W == None) || W.bHandToHand || (DeusExCarcass(target) != None)
        || (VSize(target.Location - Player.Location) > W.maxRange))
        return;
    // BioMod's own option. The other styles have no such variable.
    if (W.bHasScope && !W.bZoomed
        && (Player.Level.Game.GetPropertyText("bBioModNoReticleForScopedWeapons") ~= "True"))
        return;

    x = int(width * 0.5) - 1;
    y = int(height * 0.5) - 1;
    scale = 80.0;
    if (width / height == 1.6)
        scale = 66.0;
    else if (width / height == 1.25)
        scale = 85.0;
    else if (width >= 1920.0)
        scale = 60.0;
    spread = corner;
    if (W.currentAccuracy != 0.0)
        spread = FMax(FClamp(W.currentAccuracy * scale * (width / 640.0), corner, scale), corner + 4.0);
    half = (corner - 1.0) / 2.0;

    // The shadow first.
    gc.SetTileColorRGB(0, 0, 0);
    for (i = 1; i >= 0; i--)
    {
        gc.DrawBox(x + i, y - spread + i, 1, corner, 0, 0, 1, Texture'Solid');
        gc.DrawBox(x + i, y + spread - corner + i, 1, corner, 0, 0, 1, Texture'Solid');
        gc.DrawBox(x - half + i, y - spread + i, corner, 1, 0, 0, 1, Texture'Solid');
        gc.DrawBox(x - half + i, y + spread + i, corner, 1, 0, 0, 1, Texture'Solid');

        gc.DrawBox(x - spread + i, y + i, corner, 1, 0, 0, 1, Texture'Solid');
        gc.DrawBox(x + spread - corner + i, y + i, corner, 1, 0, 0, 1, Texture'Solid');
        gc.DrawBox(x - spread + i, y - half + i, 1, corner, 0, 0, 1, Texture'Solid');
        gc.DrawBox(x + spread + i, y - half + i, 1, corner, 0, 0, 1, Texture'Solid');

        gc.SetTileColor(crossColor);
    }
}
