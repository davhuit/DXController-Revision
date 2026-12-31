//=============================================================================
// MenuChoice_CloakEscape -- Off/On toggle for GameplaySettings.CloakEscape
// (see DXCPlayer.LoseEnemies).
//=============================================================================
class MenuChoice_CloakEscape extends MenuUIChoiceEnum;

const OFF = 0;
const ON  = 1;

function LoadSetting()
{
    if (Class'GameplaySettings'.Default.CloakEscape)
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
    Class'GameplaySettings'.Default.CloakEscape = !Class'GameplaySettings'.Default.CloakEscape;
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
    actionText="Cloak loses enemies"
    helpText="While you are invisible, nobody shoots at you any more, unless you touch them: they only go looking for you. Keyboard and mouse too."
}
