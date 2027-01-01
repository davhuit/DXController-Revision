//=============================================================================
// MenuChoice_AutoCell -- Off/On toggle for GameplaySettings.AutoCell
// (see DXCPlayer.MaintainEnergy).
//=============================================================================
class MenuChoice_AutoCell extends MenuUIChoiceEnum;

const OFF = 0;
const ON  = 1;

function LoadSetting()
{
    if (Class'GameplaySettings'.Default.AutoCell)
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
    Class'GameplaySettings'.Default.AutoCell = !Class'GameplaySettings'.Default.AutoCell;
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
    actionText="Automatic cells"
    helpText="When your energy is almost gone and an augmentation is using it, one bioelectric cell is used, if you have any. Keyboard and mouse too."
}
