//=============================================================================
// MenuChoice_WalkPickUp -- Off/On toggle for GameplaySettings.WalkPickUp
// (see DXCPlayer.UpdateWalkPickUp).
//=============================================================================
class MenuChoice_WalkPickUp extends MenuUIChoiceEnum;

const OFF = 0;
const ON  = 1;

function LoadSetting()
{
    if (Class'GameplaySettings'.Default.WalkPickUp)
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
    Class'GameplaySettings'.Default.WalkPickUp = !Class'GameplaySettings'.Default.WalkPickUp;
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
    actionText="Walk over to pick up"
    helpText="Walk over items on the floor to pick them up. Bodies still have to be searched, and Item Refusal applies. Keyboard and mouse too."
}
