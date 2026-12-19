//=============================================================================
// MenuChoice_AimSnap -- Off/On toggle for GameplaySettings.AimSnap
// (see DXCPlayer.StartAimSnap).
//=============================================================================
class MenuChoice_AimSnap extends MenuUIChoiceEnum;

const OFF = 0;
const ON  = 1;

function LoadSetting()
{
    if (Class'GameplaySettings'.Default.AimSnap)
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
    Class'GameplaySettings'.Default.AimSnap = !Class'GameplaySettings'.Default.AimSnap;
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
    actionText="Aim assist"
    helpText="Controller only. With a weapon in hand, hold LT to aim at the body of the closest target and follow it. Enemies come first."
}
