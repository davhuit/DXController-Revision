//=============================================================================
// DXCHUDObjectives -- where the current goals are, with GameplaySettings.ObjectiveMarkers, after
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
const OVAL_X       = 0.414;     // measured in Human Revolution, part of the screen's width...
const OVAL_Y       = 0.380;     // ...and height
const UNITS_PER_M  = 52.5;
const FLOOR_HEIGHT = 160.0;     // farther up or down: another floor

const LEVEL_SAME   = 0;
const LEVEL_ABOVE  = 1;
const LEVEL_BELOW  = 2;

// The markers, the oldest goal first.
var int markCount;
var vector spots[12];
var byte levels[12];
var byte bPrimary[12];
var byte numbers[12];

var float refreshTime;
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
    // The theme's colour, as bright as the gold.
    k = 235.0 / Max(1, Max(colBorder.R, Max(colBorder.G, colBorder.B)));
    colSecondary.R = Min(255, int(colBorder.R * k));
    colSecondary.G = Min(255, int(colBorder.G * k));
    colSecondary.B = Min(255, int(colBorder.B * k));
}

// Once per frame, for the screen and the radar.
function Refresh()
{
    local DeusExGoal goal;
    local DeusExGoal goals[12];
    local vector spot, playerSpot;
    local int i, n, primaries, secondaries;

    if ((Player != None) && (refreshTime == Player.Level.TimeSeconds))
        return;
    markCount = 0;
    if ((Player == None) || !Class'GameplaySettings'.Default.ObjectiveMarkers
        || (Player.Level.NetMode != NM_Standalone))
        return;
    refreshTime = Player.Level.TimeSeconds;

    // The game puts the new ones first.
    for (goal = Player.FirstGoal; (goal != None) && (n < MAX_MARKS); goal = goal.Next)
        if (!goal.bCompleted)
        {
            goals[n] = goal;
            n++;
        }

    playerSpot = Player.Location;
    for (i = n - 1; i >= 0; i--)
    {
        if (!FindSpot(goals[i].goalName, spot))
            continue;
        spots[markCount] = spot;
        if (spot.Z > playerSpot.Z + FLOOR_HEIGHT)
            levels[markCount] = LEVEL_ABOVE;
        else if (spot.Z < playerSpot.Z - FLOOR_HEIGHT)
            levels[markCount] = LEVEL_BELOW;
        else
            levels[markCount] = LEVEL_SAME;
        if (goals[i].bPrimaryGoal)
        {
            primaries++;
            bPrimary[markCount] = 1;
            numbers[markCount] = primaries;
        }
        else
        {
            secondaries++;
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
    }
    return False;
}

function bool AtPawn(name pawnClass, out vector spot)
{
    local ScriptedPawn P;
    local bool bFound;

    foreach Player.AllActors(Class'ScriptedPawn', P)
        if (P.IsA(pawnClass) && !P.bHidden && !P.bDeleteMe && (P.Health > 0))
        {
            spot = P.Location;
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
            spot = V.Location;
            bFound = True;
            break;
        }
    return bFound;
}

// The door to another map.
function bool AtExit(string map, out vector spot)
{
    local Teleporter T;
    local bool bFound;

    foreach Player.AllActors(Class'Teleporter', T)
        if (InStr(Caps(T.URL), Caps(map)) >= 0)
        {
            spot = T.Location;
            bFound = True;
            break;
        }
    return bFound;
}

event DrawWindow(GC gc)
{
    local vector offset, eye;
    local rotator turn;
    local float x, y, dx, dy, dist, labelX, labelY;
    local float usedX[12], usedY[12];
    local bool bSeen;
    local int i, j;

    Refresh();
    if (markCount == 0)
        return;

    eye = Player.Location;
    eye.Z += Player.BaseEyeHeight;
    for (i = 0; i < markCount; i++)
    {
        // Where it is, from the centre, as a part of the oval.
        offset = (spots[i] - eye) << Player.ViewRotation;       // X ahead, Y to the right, Z up
        bSeen = (offset.X > 0) && ConvertVectorToCoordinates(spots[i], x, y);
        if (bSeen)
        {
            dx = (x - width * 0.5) / (width * OVAL_X);
            dy = (y - height * 0.5) / (height * OVAL_Y);
        }
        else
        {
            dx = offset.Y / (width * OVAL_X);
            dy = -offset.Z / (height * OVAL_Y);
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
        x = int(x);
        y = int(y);

        gc.SetStyle(DSTY_Translucent);
        SetMarkColor(gc, i, 1.0);
        gc.DrawTexture(x - ICON / 2, y - ICON / 2, ICON, ICON, levels[i] * ICON, 0,
            Texture'DXController.ObjectiveIcons');
        if (!bSeen)
        {
            offset = vect(0, 0, 0);
            offset.X = -dy * height * OVAL_Y;       // up...
            offset.Y = dx * width * OVAL_X;         // ...and right: clockwise from the top
            offset = Normal(offset);
            turn = rotator(offset);
            j = ((turn.Yaw + 2048) & 65535) / 4096;
            gc.DrawTexture(int(x + offset.Y * ARROW_GAP) - SMALL_ICON / 2, int(y - offset.X * ARROW_GAP) - SMALL_ICON / 2,
                SMALL_ICON, SMALL_ICON, (j & 7) * SMALL_ICON, ICON + (j / 8) * SMALL_ICON,
                Texture'DXController.ObjectiveIcons');
        }

        // On the side where there is room, under the labels already there.
        if (x > width * 0.7)
            labelX = x - LABEL_GAP - LABEL_W;
        else
            labelX = x + LABEL_GAP;
        labelY = int(y - LABEL_H * 0.5);
        for (j = 0; j < i; j++)
            if ((Abs(labelX - usedX[j]) < LABEL_W) && (Abs(labelY - usedY[j]) < LABEL_H + 2.0))
            {
                labelY = usedY[j] + LABEL_H + 2.0;
                j = -1;         // again from the first one
            }
        usedX[i] = labelX;
        usedY[i] = labelY;
        DrawLabel(gc, i, labelX, labelY);
    }
}

function DrawLabel(GC gc, int i, float x, float y)
{
    local string id;

    gc.SetStyle(DSTY_Modulated);
    gc.DrawTexture(x, y, LABEL_W, LABEL_H, 0, 0, Texture'DXController.ObjectiveBack');
    gc.SetStyle(DSTY_Translucent);
    SetMarkColor(gc, i, 0.6);
    gc.DrawTexture(x, y, LABEL_W, LABEL_H, 0, 0, Texture'DXController.ObjectiveFrame');

    if (bPrimary[i] != 0)
        id = "M" $ numbers[i];
    else
        id = "S" $ numbers[i];
    gc.SetStyle(DSTY_Masked);
    gc.SetFont(Font'DeusExUI.FontMenuTitle');
    gc.SetTextColor(GetMarkColor(i));
    gc.SetAlignments(HALIGN_Left, VALIGN_Center);
    gc.DrawText(x + 9.0, y, 34.0, LABEL_H, id);
    gc.SetAlignments(HALIGN_Right, VALIGN_Center);
    gc.DrawText(x + 40.0, y, LABEL_W - 49.0, LABEL_H, int(VSize(spots[i] - Player.Location) / UNITS_PER_M) @ "M");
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
