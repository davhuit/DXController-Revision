//=============================================================================
// MenuChoice_AutoTidy -- Off/On toggle for GameplaySettings.AutoTidy
// (see DXCPlayer.FindInventorySlot).
//=============================================================================
class MenuChoice_AutoTidy extends MenuUIChoiceEnum;

const OFF = 0;
const ON  = 1;

function LoadSetting()
{
    if (Class'GameplaySettings'.Default.AutoTidy)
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
    Class'GameplaySettings'.Default.AutoTidy = !Class'GameplaySettings'.Default.AutoTidy;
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
    actionText="Automatic tidying"
    helpText="When an item does not fit, the inventory is reorganized to make room for it, if possible. Keyboard and mouse too."
}
