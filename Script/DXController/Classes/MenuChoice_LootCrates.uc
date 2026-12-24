//=============================================================================
// MenuChoice_LootCrates -- Off/On toggle for GameplaySettings.LootCrates
// (see DXCPlayer.LootBrokenCrate).
//=============================================================================
class MenuChoice_LootCrates extends MenuUIChoiceEnum;

const OFF = 0;
const ON  = 1;

function LoadSetting()
{
    if (Class'GameplaySettings'.Default.LootCrates)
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
    Class'GameplaySettings'.Default.LootCrates = !Class'GameplaySettings'.Default.LootCrates;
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
    actionText="Loot broken crates"
    helpText="Break a crate within reach, and what was inside goes straight to your inventory if there is room. Keyboard and mouse too."
}
