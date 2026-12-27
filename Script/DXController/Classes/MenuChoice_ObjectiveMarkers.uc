//=============================================================================
// MenuChoice_ObjectiveMarkers -- GameplaySettings.ObjectiveMode (see DXCHUDObjectives): off, every
// goal, the primary ones or the secondary ones.
//=============================================================================
class MenuChoice_ObjectiveMarkers extends MenuUIChoiceEnum;

const LAST_MODE = 3;

function LoadSetting()
{
    SetValue(Clamp(Class'GameplaySettings'.Default.ObjectiveMode, 0, LAST_MODE));
}

// Live-apply: nothing to batch save.
function SaveSetting()
{
}

function ChangeMode(int step)
{
    Class'GameplaySettings'.Default.ObjectiveMode =
        (Clamp(Class'GameplaySettings'.Default.ObjectiveMode, 0, LAST_MODE) + step) % (LAST_MODE + 1);
    Class'GameplaySettings'.static.StaticSaveConfig();
    LoadSetting();
    PlaySound(Sound'Menu_Press', 0.25);
}

function CycleNextValue()
{
    ChangeMode(1);
}

function CyclePreviousValue()
{
    ChangeMode(LAST_MODE);
}

defaultproperties
{
    enumText(0)="Off"
    enumText(1)="All"
    enumText(2)="Primary"
    enumText(3)="Secondary"
    actionText="Objective markers"
    helpText="Shows where your goals are, with the distance. Gold: primary, blue: secondary. Up to Battery Park for now. Keyboard and mouse too."
}
