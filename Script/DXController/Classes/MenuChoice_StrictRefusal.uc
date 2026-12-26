//=============================================================================
// MenuChoice_StrictRefusal -- Off/On toggle for GameplaySettings.StrictRefusal
// (see DXCPlayer.ParseRightClick).
//=============================================================================
class MenuChoice_StrictRefusal extends MenuUIChoiceEnum;

const OFF = 0;
const ON  = 1;

function LoadSetting()
{
    if (Class'GameplaySettings'.Default.StrictRefusal)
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
    Class'GameplaySettings'.Default.StrictRefusal = !Class'GameplaySettings'.Default.StrictRefusal;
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
    actionText="Strict Item Refusal"
    helpText="Items set to False in Revision's Item Refusal are never taken, even if you insist or already have one. Keyboard and mouse too."
}
