//=============================================================================
// MenuChoice_Radar -- GameplaySettings.RadarMode (see DXCHUDRadarDisplay).
// The Human Revolution style has its own radar: Revision leaves it alone, On draws the
// mod's instead, with the same augmentations, No sonar also hides what only the sonar one
// shows. The other styles have none: Off or On.
//=============================================================================
class MenuChoice_Radar extends MenuUIChoiceEnum;

const MODE_REVISION = 0;        // see DXCHUDRadarDisplay; 0 is Off in the other styles
const MODE_SEEN     = 1;
const MODE_HIDDEN   = 2;
const MODE_OURS     = 3;

var string helpTextAugs;        // Human Revolution style

function bool HasOwnRadar()
{
    return Class'DXCHUDRadarDisplay'.static.HasOwnRadar(Player);
}

function bool IsOn(int mode)
{
    return (mode == MODE_SEEN) || (mode == MODE_OURS);
}

function LoadSetting()
{
    local int mode;

    mode = Clamp(Class'GameplaySettings'.Default.RadarMode, 0, 3);
    if (!HasOwnRadar())
    {
        if (IsOn(mode))
            mode = MODE_OURS;
        else
            mode = MODE_HIDDEN;
    }
    else
        helpText = helpTextAugs;
    SetValue(mode);
}

// Live-apply: nothing to batch save.
function SaveSetting()
{
}

// Revision, On, No sonar, Off.
function int GetPlace(int mode)
{
    if (mode == MODE_OURS)
        return 1;
    if (mode == MODE_SEEN)
        return 2;
    if (mode == MODE_HIDDEN)
        return 3;
    return 0;
}

function Step(int dir)
{
    local int mode, place;

    mode = Clamp(Class'GameplaySettings'.Default.RadarMode, 0, 3);
    if (HasOwnRadar())
    {
        place = (GetPlace(mode) + dir) & 3;
        if (place == 1)
            mode = MODE_OURS;
        else if (place == 2)
            mode = MODE_SEEN;
        else if (place == 3)
            mode = MODE_HIDDEN;
        else
            mode = MODE_REVISION;
    }
    else if (IsOn(mode))
        mode = 0;
    else
        mode = MODE_SEEN;
    Class'GameplaySettings'.Default.RadarMode = mode;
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
    enumText(0)="Revision"
    enumText(1)="No sonar"
    enumText(2)="Off"
    enumText(3)="On"
    actionText="Radar"
    helpTextAugs="The radar of your augmentations. Revision: its own look. On: this mod's, with the same limits. No sonar: not through walls."
    helpText="Those you have spotted or who are after you, on your floor. Grey: calm, orange: searching, red: attacking, green: ally."
}
