//=============================================================================
// MenuChoice_BigBag -- Off/On toggle for GameplaySettings.BigBag
// (see DXCPlayer.SetBagSize).
//=============================================================================
class MenuChoice_BigBag extends MenuUIChoiceEnum;

const OFF = 0;
const ON  = 1;

var localized string TooManyText;

// On as long as the inventory is the big one: a save made with the option, with too many items
// for 30 squares, stays big even with the option off (DXCPlayer.SyncBag).
function bool IsShownOn()
{
    return Class'GameplaySettings'.Default.BigBag
        || ((DXCPlayer(player) != None) && DXCPlayer(player).IsBigBag());
}

function LoadSetting()
{
    if (IsShownOn())
        SetValue(ON);
    else
        SetValue(OFF);
}

// Live-apply: nothing to batch save.
function SaveSetting()
{
}

// Turned off: only if every item still fits.
function CycleNextValue()
{
    local bool bWanted;
    local DeusExRootWindow r;

    bWanted = !IsShownOn();
    PlaySound(Sound'Menu_Press', 0.25);
    if ((DXCPlayer(player) != None) && !DXCPlayer(player).SetBagSize(bWanted) && !bWanted)
    {
        r = DeusExRootWindow(GetRootWindow());
        if ((r != None) && (MenuUIWindow(r.GetTopWindow()) != None))
            MenuUIWindow(r.GetTopWindow()).ShowHelp(TooManyText);
        return;
    }
    Class'GameplaySettings'.Default.BigBag = bWanted;
    Class'GameplaySettings'.static.StaticSaveConfig();
    LoadSetting();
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
    actionText="Bigger inventory"
    helpText="56 squares instead of 30, smaller, in the same screen. Not in the Trench Coat and One Item modes. Keyboard and mouse too."
    TooManyText="Too many items for 30 squares: drop some of them before turning it off."
}
