//=============================================================================
// MenuChoice_ThirdPersonCover -- Off/On toggle for GameplaySettings.ThirdPersonCover
// (see DXCPlayer.UpdateLeanView).
//=============================================================================
class MenuChoice_ThirdPersonCover extends MenuUIChoiceEnum;

const OFF = 0;
const ON  = 1;

function LoadSetting()
{
    if (Class'GameplaySettings'.Default.ThirdPersonCover)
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
    Class'GameplaySettings'.Default.ThirdPersonCover = !Class'GameplaySettings'.Default.ThirdPersonCover;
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
    actionText="Third-person cover"
    helpText="Controller only. Stand still by a corner and hold D-pad left or right to look round it, hidden. LT leans out and aims."
}
