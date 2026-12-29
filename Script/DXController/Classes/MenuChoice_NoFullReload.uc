//=============================================================================
// MenuChoice_NoFullReload -- Off/On toggle for GameplaySettings.NoFullReload
// (see DXCPlayer.ReloadWeapon).
//=============================================================================
class MenuChoice_NoFullReload extends MenuUIChoiceEnum;

const OFF = 0;
const ON  = 1;

function LoadSetting()
{
    if (Class'GameplaySettings'.Default.NoFullReload)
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
    Class'GameplaySettings'.Default.NoFullReload = !Class'GameplaySettings'.Default.NoFullReload;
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
    actionText="No needless reload"
    helpText="With a weapon already full, the reload button does nothing, instead of playing the whole reload again. Keyboard and mouse too."
}
