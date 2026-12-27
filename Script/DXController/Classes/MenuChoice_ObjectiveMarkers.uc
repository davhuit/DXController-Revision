//=============================================================================
// MenuChoice_ObjectiveMarkers -- Off/On toggle for GameplaySettings.ObjectiveMarkers
// (see DXCHUDObjectives).
//=============================================================================
class MenuChoice_ObjectiveMarkers extends MenuUIChoiceEnum;

const OFF = 0;
const ON  = 1;

function LoadSetting()
{
    if (Class'GameplaySettings'.Default.ObjectiveMarkers)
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
    Class'GameplaySettings'.Default.ObjectiveMarkers = !Class'GameplaySettings'.Default.ObjectiveMarkers;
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
    actionText="Objective markers"
    helpText="Shows where your goals are, with the distance. Gold: primary, theme colour: secondary. Mission 1 only for now. Keyboard and mouse too."
}
