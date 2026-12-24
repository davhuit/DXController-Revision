//=============================================================================
// MenuChoice_AutoKeys -- Off/On toggle for GameplaySettings.AutoKeys
// (see DXCPlayer.ParseRightClick).
//=============================================================================
class MenuChoice_AutoKeys extends MenuUIChoiceEnum;

const OFF = 0;
const ON  = 1;

function LoadSetting()
{
    if (Class'GameplaySettings'.Default.AutoKeys)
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
    Class'GameplaySettings'.Default.AutoKeys = !Class'GameplaySettings'.Default.AutoKeys;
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
    actionText="Automatic keys"
    helpText="A locked door opens directly if you have its key, without taking the key ring in hand. Keyboard and mouse too."
}
