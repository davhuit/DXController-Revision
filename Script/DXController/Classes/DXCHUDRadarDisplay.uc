//=============================================================================
// DXCHUDRadarDisplay -- the radar, with GameplaySettings.RadarMode.
//
// The Human Revolution style has its own, made of augmentations: there, this one is always
// drawn instead, with what the player's augmentations give (range, colours, cameras and
// turrets, memory, sonar) and nothing more, but for the
// memory, three times longer. The option installs them all. In the other styles (DXCHUD), it
// is an option.
//
// Drawn after the radar of the game Human Revolution: those the player has seen, and
// those who search or attack him, on his floor, as arrows pointing where they look.
// Allies green; enemies grey, orange when they search, red when they attack. Security
// cameras and turrets have their own icons, turned where they look, with the same colours.
//
// Textures: assets/gen-radar.py. The sizes MUST match it.
//=============================================================================
class DXCHUDRadarDisplay extends RevHUDRadarDisplay;

const BOX_W         = 180.0;
const BOX_H         = 124.0;
const LABEL_H       = 13.0;     // above the box
const CELL          = 16;       // one arrow in the texture, 8 on each line
const PLAYER_CELL   = 20;       // the player's, under them
const EDGE          = 8.0;      // nobody closer to the frame
const UNITS_PER_DOT = 30.0;     // 46 m to each side, 30 m ahead (53 units = 1 m)
const RANGE_DOTS    = 54.0;     // Human Revolution style: the augmentation's range, ahead
const NEAR_DOTS     = 12.0;     // nobody closer to the player's arrow: they would hide each other
const ALERT_RANGE   = 3200.0;   // those who are after the player: shown on the edge up to 60 m
const FLOOR_HEIGHT  = 160.0;    // farther up or down: another floor
const ALERT_HEIGHT  = 400.0;    // the same, for those who are after the player
const DEVICE_HEIGHT = 260.0;    // cameras hang high on the walls
const SEEN_TIME     = 60.0;     // seconds since they were last on screen
const AUG_SEEN      = 3.0;      // Human Revolution style: 30 s, 60 with the memory augmentation, instead of 10 and 20

const ALERT_NONE    = 0;
const ALERT_SEARCH  = 1;
const ALERT_ATTACK  = 2;

// This radar rather than Revision's.
var bool bOurs;
var bool bAugInfo;              // see UpdateAugInfo
var localized string infoRange, infoColours, infoMemory;

// What it shows. Human Revolution style: from the augmentations.
var bool bAugs;                 // that style
var float unitsPerDot, maxRange, seenTime;
var bool bColours, bDevices, bSonar;

var color colPlayer, colAlly, colCalm, colSearch, colAttack;

// The other styles do not have that variable.
static function bool HasOwnRadar(DeusExPlayer p)
{
    return (p != None) && (p.GetPropertyText("radarRealRange") != "");
}

event InitWindow()
{
    Super.InitWindow();
    if (!HasOwnRadar(Player))
        SetSize(BOX_W, BOX_H + LABEL_H);
}

// What the augmentations' screen says of the radar: the icon of the memory one (0:20 in the
// game), and a few words the game does not have.
function UpdateAugInfo()
{
    local Augmentation aug;

    if (bAugInfo)
        return;
    foreach Player.AllActors(Class'Augmentation', aug)
    {
        if (aug.Player != Player)
            continue;
        if (aug.IsA('AugRadarRange1'))
        {
            AddInfo(aug, infoRange);
            bAugInfo = True;
        }
        else if (aug.IsA('AugRadarFriendFoe'))
            AddInfo(aug, infoColours);
        else if (aug.IsA('AugRadarMemoryTime'))
        {
            AddInfo(aug, infoMemory);
            aug.icon = Texture'DXController.RadarMinute';
            aug.smallIcon = Texture'DXController.RadarMinute';
        }
    }
}

// The description is kept in the saves: only once.
function AddInfo(Augmentation aug, string info)
{
    if (InStr(aug.Description, info) < 0)
        aug.Description = aug.Description $ "|n|n" $ info;
}

// Every frame. The window is hidden while radarRealRange is 0.
function GetProperties()
{
    local bool bWasOurs;

    bWasOurs = bOurs;
    bAugs = HasOwnRadar(Player);
    bOurs = (bAugs || Class'MenuChoice_Radar'.static.IsOn()) && (Player.Level.NetMode == NM_Standalone);
    if (bAugs)
    {
        Super.GetProperties();
        UpdateAugInfo();
        bOurs = bOurs && (radarRealRange > 0);      // no augmentation, no radar
        maxRange = radarRealRange * 16;
        unitsPerDot = FMax(1.0, maxRange / RANGE_DOTS);
        seenTime = memoryTime * AUG_SEEN;
        bColours = bFriendFoe;
        bDevices = bCameraTurrets;
        bSonar = bNoVision;
    }
    else
    {
        radarRealRange = int(bOurs);
        maxRange = ALERT_RANGE;
        unitsPerDot = UNITS_PER_DOT;
        seenTime = SEEN_TIME;
        bColours = True;
        bDevices = True;
        bSonar = False;
    }
    if (bOurs != bWasOurs)
    {
        if (bOurs || !bAugs)
            SetSize(BOX_W, BOX_H + LABEL_H);
        else
            SetSize(Default.radarBoxSize, Default.radarBoxSize);
        AskParentForReconfigure();
    }
}

event DrawWindow(GC gc)
{
    if (!bOurs)
    {
        if (HasOwnRadar(Player))
            Super.DrawWindow(gc);
    }
    else if (IsVisible())
        DrawRadar(gc);
}

function DrawRadar(GC gc)
{
    local ScriptedPawn P;
    local rotator view;
    local color col;
    local float x, y;
    local int alert, highest;

    gc.SetStyle(DSTY_Modulated);
    gc.DrawTexture(0, LABEL_H, BOX_W, BOX_H, 0, 0, Texture'DXController.RadarBack');

    gc.SetStyle(DSTY_Translucent);
    view.Yaw = Player.ViewRotation.Yaw;
    foreach Player.RadiusActors(Class'ScriptedPawn', P, maxRange)
    {
        alert = ALERT_NONE;
        if (bColours && IsHostile(P))
            alert = GetAlert(P);
        if (IsShown(P, alert))
        {
            if (alert == ALERT_ATTACK)
                col = colAttack;
            else if (alert == ALERT_SEARCH)
                col = colSearch;
            else if (!bColours || IsHostile(P))
                col = colCalm;
            else
                col = colAlly;
            if (bAugs && (Abs(P.Location.Z - Player.Location.Z) >= FLOOR_HEIGHT))
                col = Dim(col);
            if (Place(P, view, alert != ALERT_NONE, x, y))
            {
                highest = Max(highest, alert);
                DrawIcon(gc, Texture'DXController.RadarArrows', 0, x, y, P.Rotation.Yaw - view.Yaw, col);
            }
        }
    }
    highest = Max(highest, DrawDevices(gc, view));
    DrawObjectives(gc, view);
    gc.SetTileColor(colPlayer);
    gc.DrawTexture(int(BOX_W * 0.5) - PLAYER_CELL / 2, int(LABEL_H + BOX_H * 0.5) - PLAYER_CELL / 2,
        PLAYER_CELL, PLAYER_CELL, 0, 4 * CELL, Texture'DXController.RadarArrows');

    // The theme's colour, dimmed like the frames of the other displays.
    col.R = int(colBorder.R * 0.35);
    col.G = int(colBorder.G * 0.60);
    col.B = int(colBorder.B * 0.70);
    if (highest == ALERT_ATTACK)
        col = colAttack;
    gc.SetTileColor(col);
    gc.DrawTexture(0, LABEL_H, BOX_W, BOX_H, 0, 0, Texture'DXController.RadarFrame');

    if (highest == ALERT_ATTACK)
        DrawLabel(gc, class'DXCText'.static.Tr("HOSTILE"), colAttack);
    else if (highest == ALERT_SEARCH)
        DrawLabel(gc, class'DXCText'.static.Tr("ALARMED"), colSearch);
}

// Where it goes in the box. False if it is outside; bEdge: kept on the edge instead.
function bool Place(Actor A, rotator view, bool bEdge, out float x, out float y)
{
    return PlaceSpot(A.Location, view, bEdge, x, y);
}

function bool PlaceSpot(vector spot, rotator view, bool bEdge, out float x, out float y)
{
    local vector offset;
    local float dots;

    offset = (spot - Player.Location) << view;    // X ahead, Y to the right
    offset.Z = 0;
    dots = VSize(offset) / unitsPerDot;
    if ((dots > 0.0) && (dots < NEAR_DOTS))
        offset *= NEAR_DOTS / dots;
    x = BOX_W * 0.5 + offset.Y / unitsPerDot;
    y = LABEL_H + BOX_H * 0.5 - offset.X / unitsPerDot;
    if (bEdge)
    {
        x = FClamp(x, EDGE + 1.0, BOX_W - EDGE - 1.0);
        y = FClamp(y, LABEL_H + EDGE + 1.0, LABEL_H + BOX_H - EDGE - 1.0);
    }
    return (x > EDGE) && (x < BOX_W - EDGE) && (y > LABEL_H + EDGE) && (y < LABEL_H + BOX_H - EDGE);
}

// The objective markers, on the edge when they are too far.
function DrawObjectives(GC gc, rotator view)
{
    local DXCHUDObjectives obj;
    local float x, y;
    local int i;

    if (DXCHUD(GetParent()) != None)
        obj = DXCHUD(GetParent()).objectives;
    if (obj == None)
        return;
    obj.Refresh();
    for (i = 0; i < obj.markCount; i++)
    {
        PlaceSpot(obj.spots[i], view, True, x, y);
        obj.DrawRadarIcon(gc, i, x, y);
    }
}

// Cameras and turrets. Returns the highest alert. Those that are off are not shown.
function int DrawDevices(GC gc, rotator view)
{
    local SecurityCamera cam;
    local AutoTurret turret;
    local color col;
    local float x, y;
    local int alert, highest;

    if (!bDevices)
        return ALERT_NONE;

    foreach Player.RadiusActors(Class'SecurityCamera', cam, maxRange)
        if (cam.bActive && IsDeviceShown(cam) && Place(cam, view, False, x, y))
        {
            // Red once its alarm rings; orange while it has the player in sight.
            alert = ALERT_NONE;
            col = colCalm;
            if (bColours && cam.bEventTriggered)
            {
                alert = ALERT_SEARCH;
                col = colAttack;
            }
            else if (bColours && cam.bPlayerSeen)
            {
                alert = ALERT_SEARCH;
                col = colSearch;
            }
            highest = Max(highest, alert);
            if (Abs(cam.Location.Z - Player.Location.Z) >= DEVICE_HEIGHT)
                col = Dim(col);
            DrawIcon(gc, Texture'DXController.RadarDevices', 0, x, y, cam.Rotation.Yaw - view.Yaw, col);
        }

    foreach Player.RadiusActors(Class'AutoTurret', turret, maxRange)
        if (!turret.bDisabled && (turret.gun != None) && IsDeviceShown(turret.gun) && Place(turret, view, False, x, y))
        {
            alert = ALERT_NONE;
            col = colCalm;
            if (bColours && turret.bActive && (turret.curTarget == Player))
            {
                alert = ALERT_ATTACK;
                col = colAttack;
            }
            else if (bColours && turret.bTrackPawnsOnly && !turret.bTrackPlayersOnly)
                col = colAlly;      // turned against the others from a computer
            highest = Max(highest, alert);
            if (Abs(turret.Location.Z - Player.Location.Z) >= DEVICE_HEIGHT)
                col = Dim(col);
            DrawIcon(gc, Texture'DXController.RadarDevices', 4 * CELL, x, y, turret.gun.Rotation.Yaw - view.Yaw, col);
        }
    return highest;
}

function bool IsDeviceShown(Actor A)
{
    return !A.bHidden && !A.bDeleteMe && (bAugs || (Abs(A.Location.Z - Player.Location.Z) < DEVICE_HEIGHT))
        && (bSonar || (A.LastRendered() < seenTime));
}

// Another floor (Human Revolution style: the others do not show them).
function color Dim(color col)
{
    col.R = int(col.R * 0.45);
    col.G = int(col.G * 0.45);
    col.B = int(col.B * 0.45);
    return col;
}

function DrawLabel(GC gc, string text, color col)
{
    gc.SetStyle(DSTY_Masked);
    gc.SetFont(Font'DeusExUI.FontMenuSmall');
    gc.SetTextColor(col);
    gc.SetAlignments(HALIGN_Left, VALIGN_Top);
    gc.DrawText(8.0, 0, BOX_W - 8.0, LABEL_H, text);
}

// top: first line of that icon in the texture. angle: clockwise from the top, in rotator units.
function DrawIcon(GC gc, Texture icons, int top, float x, float y, int angle, color col)
{
    local int i;

    i = ((angle + 1024) & 65535) / 2048;    // 32 directions
    gc.SetTileColor(col);
    gc.DrawTexture(int(x) - CELL / 2, int(y) - CELL / 2, CELL, CELL,
        (i & 7) * CELL, top + (i / 8) * CELL, icons);
}

function bool IsShown(ScriptedPawn P, int alert)
{
    local float height;

    if ((P.Health <= 0) || P.bHidden || P.IsInState('Dying'))
        return False;
    if (!IsHostile(P) && P.IsA('Animal'))
        return False;       // no rats, no birds
    // Human Revolution style: every floor, but only what the augmentations give.
    if (bAugs)
        return bSonar || (P.LastRendered() < seenTime);
    height = Abs(P.Location.Z - Player.Location.Z);
    // Those who are after the player: always, he hears them.
    if (alert != ALERT_NONE)
        return (height < ALERT_HEIGHT);
    return (height < FLOOR_HEIGHT) && (P.LastRendered() < seenTime);
}

function bool IsHostile(ScriptedPawn P)
{
    local int alliance;

    alliance = P.GetPawnAllianceType(Player);   // 2 = hostile
    return (alliance == 2);
}

function int GetAlert(ScriptedPawn P)
{
    if (P.IsInState('Seeking'))
        return ALERT_SEARCH;
    if (P.Enemy == Player)
        return ALERT_ATTACK;
    return ALERT_NONE;
}

defaultproperties
{
    infoRange="Shows those you have already seen, on every floor: darker when they are not on yours. Everyone is grey without Radar Identify Friend Foe."
    infoColours="Grey: calm, orange: searching, red: attacking, green: ally."
    infoMemory="From 30 to 60 seconds."
    colPlayer=(R=235,G=215,B=45,A=255)
    colAlly=(R=0,G=200,B=70,A=255)
    colCalm=(R=170,G=170,B=170,A=255)
    colSearch=(R=240,G=130,B=20,A=255)
    colAttack=(R=230,G=45,B=25,A=255)
}
