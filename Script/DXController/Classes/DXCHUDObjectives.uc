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
    }
    return False;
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

// For what shares its class with others: the tag it has in the map.
function bool AtTag(class<Actor> kind, name tagName, out vector spot)
{
    local Actor A;
    local bool bFound;

    foreach Player.AllActors(kind, A, tagName)
        if (!A.bHidden && !A.bDeleteMe && ((Pawn(A) == None) || (Pawn(A).Health > 0)))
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

// The door to another map: the closest one, the subway has three.
function bool AtExit(string map, out vector spot)
{
    local Teleporter T;
    local float dist, best;
    local bool bFound;

    foreach Player.AllActors(Class'Teleporter', T)
        if (InStr(Caps(T.URL), Caps(map)) >= 0)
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
