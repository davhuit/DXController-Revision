//=============================================================================
// MenuChoice_StartWithBaton -- Off/On toggle for
// GameplaySettings.StartWithBaton (see DXCPlayer.ResetPlayer).
//=============================================================================
class MenuChoice_StartWithBaton extends MenuUIChoiceEnum;

const OFF = 0;
const ON  = 1;

function LoadSetting()
{
    if (Class'GameplaySettings'.Default.StartWithBaton)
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
    Class'GameplaySettings'.Default.StartWithBaton = !Class'GameplaySettings'.Default.StartWithBaton;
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
    actionText="Start with a baton"
    helpText="New games only. Puts a baton in the starting inventory (not on the belt), to knock enemies out from the first mission."
}
