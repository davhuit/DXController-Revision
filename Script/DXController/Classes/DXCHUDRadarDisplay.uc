//=============================================================================
// DXCHUDRadarDisplay -- the radar, with GameplaySettings.RadarMode.
//
// The Human Revolution style has its own, made of augmentations: there, the option
// can only hide a part of it. In the other styles (DXCHUD) this one is drawn here,
// after the radar of the game Human Revolution: those the player has seen, and those
// who search or attack him, on his floor, as arrows pointing where they look. Allies green; enemies grey, orange
// when they search, red when they attack.
//
// Textures: assets/gen-radar.py. The sizes MUST match it.
//=============================================================================
class DXCHUDRadarDisplay extends RevHUDRadarDisplay;

const RADAR_SEEN    = 1;
const RADAR_HIDDEN  = 2;

const BOX_W         = 180.0;
const BOX_H         = 124.0;
const LABEL_H       = 13.0;     // above the box
const CELL          = 16;       // one arrow in the texture, 8 on each line
const PLAYER_CELL   = 20;       // the player's, under them
const EDGE          = 8.0;      // nobody closer to the frame
const UNITS_PER_DOT = 30.0;     // 46 m to each side, 30 m ahead (53 units = 1 m)
const NEAR_DOTS     = 12.0;     // nobody closer to the player's arrow: they would hide each other
const ALERT_RANGE   = 3200.0;   // those who are after the player: shown on the edge up to 60 m
const FLOOR_HEIGHT  = 160.0;    // farther up or down: another floor
const ALERT_HEIGHT  = 400.0;    // the same, for those who are after the player
const SEEN_TIME     = 60.0;     // seconds since they were last on screen

const ALERT_NONE    = 0;
const ALERT_SEARCH  = 1;
const ALERT_ATTACK  = 2;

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

// Every frame. The window is hidden while radarRealRange is 0.
function GetProperties()
{
    local int mode;

    mode = Class'GameplaySettings'.Default.RadarMode;
    if (HasOwnRadar(Player))
    {
        Super.GetProperties();
        if (mode == RADAR_HIDDEN)
            radarRealRange = 0;
        else if (mode == RADAR_SEEN)
            bNoVision = False;
    }
    else if ((mode == RADAR_SEEN) && (Player.Level.NetMode == NM_Standalone))
        radarRealRange = 1;
    else
        radarRealRange = 0;
}

event DrawWindow(GC gc)
{
    if (HasOwnRadar(Player))
        Super.DrawWindow(gc);
    else if (IsVisible())
        DrawRadar(gc);
}

function DrawRadar(GC gc)
{
    local ScriptedPawn P;
    local vector offset;
    local rotator view;
    local color col;
    local float x, y, dots;
    local int alert, highest;

    gc.SetStyle(DSTY_Modulated);
    gc.DrawTexture(0, LABEL_H, BOX_W, BOX_H, 0, 0, Texture'DXController.RadarBack');

    gc.SetStyle(DSTY_Translucent);
    view.Yaw = Player.ViewRotation.Yaw;
    foreach Player.RadiusActors(Class'ScriptedPawn', P, ALERT_RANGE)
    {
        alert = ALERT_NONE;
        if (IsHostile(P))
            alert = GetAlert(P);
        if (IsShown(P, alert))
        {
            offset = (P.Location - Player.Location) << view;    // X ahead, Y to the right
            offset.Z = 0;
            dots = VSize(offset) / UNITS_PER_DOT;
            if ((dots > 0.0) && (dots < NEAR_DOTS))
                offset *= NEAR_DOTS / dots;
            x = BOX_W * 0.5 + offset.Y / UNITS_PER_DOT;
            y = LABEL_H + BOX_H * 0.5 - offset.X / UNITS_PER_DOT;
            if (alert != ALERT_NONE)
            {
                x = FClamp(x, EDGE + 1.0, BOX_W - EDGE - 1.0);
                y = FClamp(y, LABEL_H + EDGE + 1.0, LABEL_H + BOX_H - EDGE - 1.0);
            }
            if ((x > EDGE) && (x < BOX_W - EDGE) && (y > LABEL_H + EDGE) && (y < LABEL_H + BOX_H - EDGE))
            {
                if (alert == ALERT_ATTACK)
                    col = colAttack;
                else if (alert == ALERT_SEARCH)
                    col = colSearch;
                else if (IsHostile(P))
                    col = colCalm;
                else
                    col = colAlly;
                highest = Max(highest, alert);
                DrawArrow(gc, x, y, P.Rotation.Yaw - view.Yaw, col);
            }
        }
    }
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
        DrawLabel(gc, "HOSTILE", colAttack);
    else if (highest == ALERT_SEARCH)
        DrawLabel(gc, "ALARMED", colSearch);
}

function DrawLabel(GC gc, string text, color col)
{
    gc.SetStyle(DSTY_Masked);
    gc.SetFont(Font'DeusExUI.FontMenuSmall');
    gc.SetTextColor(col);
    gc.SetAlignments(HALIGN_Left, VALIGN_Top);
    gc.DrawText(8.0, 0, BOX_W - 8.0, LABEL_H, text);
}

// angle: clockwise from the top, in rotator units.
function DrawArrow(GC gc, float x, float y, int angle, color col)
{
    local int i;

    i = ((angle + 1024) & 65535) / 2048;    // 32 directions
    gc.SetTileColor(col);
    gc.DrawTexture(int(x) - CELL / 2, int(y) - CELL / 2, CELL, CELL,
        (i & 7) * CELL, (i / 8) * CELL, Texture'DXController.RadarArrows');
}

function bool IsShown(ScriptedPawn P, int alert)
{
    local float height;

    if ((P.Health <= 0) || P.bHidden || P.IsInState('Dying'))
        return False;
    height = Abs(P.Location.Z - Player.Location.Z);
    // Those who are after the player: always, he hears them.
    if (alert != ALERT_NONE)
        return (height < ALERT_HEIGHT);
    if (height >= FLOOR_HEIGHT)
        return False;
    if (!IsHostile(P))
        return !P.IsA('Animal') && (P.LastRendered() < SEEN_TIME);  // no rats, no birds
    return (P.LastRendered() < SEEN_TIME);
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
    colPlayer=(R=235,G=215,B=45,A=255)
    colAlly=(R=0,G=200,B=70,A=255)
    colCalm=(R=170,G=170,B=170,A=255)
    colSearch=(R=240,G=130,B=20,A=255)
    colAttack=(R=230,G=45,B=25,A=255)
}
