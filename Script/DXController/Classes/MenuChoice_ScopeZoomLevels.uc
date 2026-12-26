//=============================================================================
// MenuChoice_ScopeZoomLevels -- Off/On toggle for
// GameplaySettings.ScopeZoomLevels (see ControllerRootWindow.SyncScopeZoom).
//=============================================================================
class MenuChoice_ScopeZoomLevels extends MenuUIChoiceEnum;

const OFF = 0;
const ON  = 1;

function LoadSetting()
{
    if (Class'GameplaySettings'.Default.ScopeZoomLevels)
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
    Class'GameplaySettings'.Default.ScopeZoomLevels = !Class'GameplaySettings'.Default.ScopeZoomLevels;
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
    actionText="Sniper zoom levels"
    helpText="Sniper rifle, LAW and binoculars: three zoom levels instead of one. While scoped, use D-pad up / down or the mouse wheel."
}
