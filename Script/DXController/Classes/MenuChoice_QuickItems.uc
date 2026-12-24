//=============================================================================
// MenuChoice_QuickItems -- Off/On toggle for GameplaySettings.QuickItems
// (see ControllerConsole.HandleWheelItem).
//=============================================================================
class MenuChoice_QuickItems extends MenuUIChoiceEnum;

const OFF = 0;
const ON  = 1;

function LoadSetting()
{
    if (Class'GameplaySettings'.Default.QuickItems)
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
    Class'GameplaySettings'.Default.QuickItems = !Class'GameplaySettings'.Default.QuickItems;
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
    actionText="Quick medkit and cell"
    helpText="Controller only. With the weapon wheel open, X uses a medkit and Y a bioelectric cell, and your weapon stays in your hands."
}
