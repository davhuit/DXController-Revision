//=============================================================================
// MenuChoice_MeleeBackAssist -- Off/On toggle for
// GameplaySettings.MeleeBackAssist (see DXCPlayer.TraceShot). DXCPlayer reads
// the default value at each melee hit, so the change applies at once.
//=============================================================================
class MenuChoice_MeleeBackAssist extends MenuUIChoiceEnum;

const OFF = 0;
const ON  = 1;

function LoadSetting()
{
    if (Class'GameplaySettings'.Default.MeleeBackAssist)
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
    Class'GameplaySettings'.Default.MeleeBackAssist = !Class'GameplaySettings'.Default.MeleeBackAssist;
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
    actionText="Melee back assist"
    helpText="Melee hits from behind on someone who has not spotted you no longer need precise aim. Swords and bosses are not affected."
}
