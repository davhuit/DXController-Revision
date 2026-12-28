//=============================================================================
// DXCMenuChoice_AdjustBrightness
//
// Revision reloads all the textures (FLUSH) at each step of the slider, to show the
// new brightness: the game freezes for a moment. The presses of the keyboard are kept
// meanwhile, but the gamepad is read once per frame, and a quick press was lost. Here
// the textures are reloaded once, when the slider stops. A press during the freeze is
// still lost: a large message says to wait.
// ControllerRootWindow.MutateNewChild swaps it in.
//=============================================================================
class DXCMenuChoice_AdjustBrightness extends RFMenuChoice_AdjustBrightness;

const FLUSH_DELAY = 1.0;        // seconds after the last step: in a level, the freeze is long
const WAIT_TIME   = 0.25;       // the message is there that long before the freeze

var float shownValue;
var float flushTimer;           // 0: nothing to reload
var int framesLeft;             // after the reload, before the message goes
var bool bWaiting;
var TextWindow winMessage;
var localized string waitText;
var color colMessage;

function LoadSetting()
{
    shownValue = float(Player.ConsoleCommand("get" @ configSetting));
    Super.LoadSetting();
}

event bool ScalePositionChanged(Window scale, int newTickPosition,
                                float newValue, bool bFinal)
{
    if (bInitializing || (Abs(GetValue() - shownValue) < 0.001))
        return False;

    shownValue = GetValue();
    Player.ConsoleCommand("set" @ configSetting @ shownValue);
    flushTimer = FLUSH_DELAY;
    framesLeft = 0;
    bTickEnabled = True;
    SetWaiting(False);
    return False;
}

// Like the game's PRECACHING, which is not shown here.
function SetWaiting(bool bNewWaiting)
{
    local Window root;

    if (bNewWaiting == bWaiting)
        return;
    bWaiting = bNewWaiting;
    if (bWaiting)
    {
        root = GetRootWindow();
        winMessage = TextWindow(root.NewChild(Class'TextWindow'));
        winMessage.SetFont(Font'DeusExUI.FontMenuExtraLarge');
        winMessage.SetTextColor(colMessage);
        winMessage.SetTextAlignments(HALIGN_Center, VALIGN_Center);
        winMessage.SetBackground(Texture'Solid');
        winMessage.SetBackgroundStyle(DSTY_Normal);
        winMessage.SetTileColorRGB(0, 0, 0);
        winMessage.SetText(waitText);
        winMessage.SetSize(300, 44);
        winMessage.SetPos(int((root.width - 300) * 0.5), int(root.height * 0.12));
    }
    else if (winMessage != None)
    {
        winMessage.Destroy();
        winMessage = None;
    }
}

event DestroyWindow()
{
    SetWaiting(False);
    Super.DestroyWindow();
}

event Tick(float deltaSeconds)
{
    if (flushTimer > 0.0)
    {
        // Not on the same frame as the reload: it has to be drawn first.
        if (bWaiting)
            flushTimer -= deltaSeconds;
        else
            flushTimer = FMax(flushTimer - deltaSeconds, 0.01);
        if (flushTimer <= WAIT_TIME)
            SetWaiting(True);
        if (flushTimer <= 0.0)
        {
            flushTimer = 0.0;
            framesLeft = 3;         // the textures come back when they are drawn
            Player.ConsoleCommand("FLUSH 1");
        }
    }
    else if (framesLeft > 0)
    {
        framesLeft--;
        if (framesLeft == 0)
        {
            bTickEnabled = False;
            SetWaiting(False);
        }
    }
}

defaultproperties
{
    waitText="PLEASE WAIT..."
    colMessage=(R=80,G=170,B=255,A=255)
}
