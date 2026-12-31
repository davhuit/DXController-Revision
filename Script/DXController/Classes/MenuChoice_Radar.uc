//=============================================================================
// MenuChoice_Radar -- GameplaySettings.RadarMode (see DXCHUDRadarDisplay). Off or On.
// In the Human Revolution style, the radar comes from the augmentations: On installs them all,
// and gives back the points spent on them (DXCPlayer.SyncRadarAugs).
//=============================================================================
class MenuChoice_Radar extends MenuUIChoiceEnum;

const VALUE_OFF  = 0;
const VALUE_ON   = 1;
const VALUE_AUGS = 2;

const MODE_OFF = 0;             // see GameplaySettings
const MODE_ON  = 3;

var localized string augHelp;   // Human Revolution style

function bool HasOwnRadar()
{
    return Class'DXCHUDRadarDisplay'.static.HasOwnRadar(Player);
}

static function bool IsOn()
{
    return (Class'GameplaySettings'.Default.RadarMode == MODE_ON) || (Class'GameplaySettings'.Default.RadarMode == 1);
}

function LoadSetting()
{
    if (HasOwnRadar())
        helpText = augHelp;
    if (IsOn())
        SetValue(VALUE_ON);
    else if (HasOwnRadar())
        SetValue(VALUE_AUGS);
    else
        SetValue(VALUE_OFF);
}

// Live-apply: nothing to batch save.
function SaveSetting()
{
}

function CycleNextValue()
{
    if (IsOn())
        Class'GameplaySettings'.Default.RadarMode = MODE_OFF;
    else
        Class'GameplaySettings'.Default.RadarMode = MODE_ON;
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
    enumText(2)="With augs"
    actionText="Radar"
    augHelp="On: all the radar augmentations are installed, for free, and the points you spent on them are given back. Off: only those you buy."
    helpText="Those you have spotted or who are after you, on your floor. Grey: calm, orange: searching, red: attacking, green: ally."
}
