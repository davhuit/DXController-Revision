//=============================================================================
// MenuChoice_SwapWheels -- Off/On toggle for GameplaySettings.SwapWheels
// (see ControllerConsole.OpenWheel).
//=============================================================================
class MenuChoice_SwapWheels extends MenuUIChoiceEnum;

const OFF = 0;
const ON  = 1;

function LoadSetting()
{
    if (Class'GameplaySettings'.Default.SwapWheels)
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
    Class'GameplaySettings'.Default.SwapWheels = !Class'GameplaySettings'.Default.SwapWheels;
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
    actionText="Swap wheels"
    helpText="Controller only. LB opens the augmentation wheel and RB the weapon wheel, instead of the other way round."
}
