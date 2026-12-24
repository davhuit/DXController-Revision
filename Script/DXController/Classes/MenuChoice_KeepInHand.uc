//=============================================================================
// MenuChoice_KeepInHand -- Off/On toggle for GameplaySettings.KeepInHand
// (see ControllerConsole.KeyEvent).
//=============================================================================
class MenuChoice_KeepInHand extends MenuUIChoiceEnum;

const OFF = 0;
const ON  = 1;

function LoadSetting()
{
    if (Class'GameplaySettings'.Default.KeepInHand)
        SetValue(ON);
    else
        SetValue(OFF);
}

// Live-apply: nothing to batch save.
function SaveSetting()
{
}

function CycleNextValue()
{
    Class'GameplaySettings'.Default.KeepInHand = !Class'GameplaySettings'.Default.KeepInHand;
    Class'GameplaySettings'.static.StaticSaveConfig();
    LoadSetting();
    PlaySound(Sound'Menu_Press', 0.25);
}

// Two-state toggle: previous == next.
function CyclePreviousValue()
{
    CycleNextValue();
}

defaultproperties
{
    enumText(0)="Off"
    enumText(1)="On"
    actionText="Keep weapon in hand"
    helpText="Controller only. X no longer puts your weapon away when you miss an item to pick up. Right stick click: put it away or take it back."
}
