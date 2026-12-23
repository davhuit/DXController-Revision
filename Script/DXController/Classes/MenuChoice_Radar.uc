//=============================================================================
// MenuChoice_Radar -- GameplaySettings.RadarMode (see DXCHUDRadarDisplay).
// The Human Revolution style has its own radar: On leaves it alone, No sonar hides
// what only its sonar augmentation shows. The other styles have none: Off or On.
//=============================================================================
class MenuChoice_Radar extends MenuUIChoiceEnum;

const VALUE_OFF = 2;            // RadarMode is 0, 1 or 2
const VALUE_ON  = 3;            // text only

function bool HasOwnRadar()
{
    return Class'DXCHUDRadarDisplay'.static.HasOwnRadar(Player);
}

function LoadSetting()
{
    local int mode;

    mode = Clamp(Class'GameplaySettings'.Default.RadarMode, 0, 2);
    if (HasOwnRadar())
    {
        if (mode == 0)
            mode = VALUE_ON;
    }
    else if (mode == 1)
        mode = VALUE_ON;
    else
        mode = VALUE_OFF;
    SetValue(mode);
}

// Live-apply: nothing to batch save.
function SaveSetting()
{
}

function Step(int dir)
{
    local int count, mode;

    count = 2;
    if (HasOwnRadar())
        count = 3;
    mode = Clamp(Class'GameplaySettings'.Default.RadarMode, 0, 2);
    if (mode >= count)
        mode = 0;
    Class'GameplaySettings'.Default.RadarMode = (mode + dir + count) % count;
    Class'GameplaySettings'.static.StaticSaveConfig();
    LoadSetting();
    PlaySound(Sound'Menu_Press', 0.25);
}

function CycleNextValue()
{
    Step(1);
}

function CyclePreviousValue()
{
    Step(-1);
}

defaultproperties
{
    enumText(1)="No sonar"
    enumText(2)="Off"
    enumText(3)="On"
    actionText="Radar"
    helpText="Those you have spotted, on your floor. Grey: calm, orange: searching, red: attacking, green: ally. Human Revolution style: its own radar."
}
