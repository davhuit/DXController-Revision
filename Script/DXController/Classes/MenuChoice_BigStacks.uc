//=============================================================================
// MenuChoice_BigStacks -- GameplaySettings.StackMode (see DXCPlayer.SyncStacks): the game's
// limits, 99 for the food, or 99 for everything that stacks.
//=============================================================================
class MenuChoice_BigStacks extends MenuUIChoiceEnum;

const LAST_MODE = 2;

function LoadSetting()
{
    SetValue(Clamp(Class'GameplaySettings'.Default.StackMode, 0, LAST_MODE));
}

// Live-apply: nothing to batch save.
function SaveSetting()
{
}

function ChangeMode(int step)
{
    Class'GameplaySettings'.Default.StackMode =
        (Clamp(Class'GameplaySettings'.Default.StackMode, 0, LAST_MODE) + step) % (LAST_MODE + 1);
    Class'GameplaySettings'.static.StaticSaveConfig();
    if (DXCPlayer(player) != None)
        DXCPlayer(player).SyncStacks();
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
    enumText(1)="Food"
    enumText(2)="All"
    actionText="Stacks of 99"
    helpText="Up to 99 of the same item, instead of 10 to 50. Food: also the drinks and the cigarettes. Keyboard and mouse too."
}
