//=============================================================================
// DXCMenuChoice_SurvivalStart
//
// Fixes Revision bugs (not a gamepad feature) on the Wave Select screen of the
// Survival mode. Revision's slider writes the player's SurvivalStartWave while
// it moves, but has no configSetting, so the stock load / reset code did
// nothing: Restore Defaults had no effect, the slider always showed 0 when the
// screen was opened again, and Cancel kept the new wave.
//
// The slider also raises the combat difficulty from wave 150 up, and never
// lowers it again: Restore Defaults and Cancel put back the value the screen
// was opened with.
// ControllerRootWindow.MutateNewChild swaps it in.
//=============================================================================
class DXCMenuChoice_SurvivalStart extends RevMenuChoice_SurvivalStart;

var int   openWave;         // values when the screen was opened
var float openDifficulty;

event InitWindow()
{
    Super.InitWindow();
    if (Human(Player) != None)
    {
        openWave = Human(Player).SurvivalStartWave;
        openDifficulty = Player.CombatDifficulty;
    }
}

// Put the slider on the player's wave (one position = 10 waves), without
// writing anything back.
function LoadSetting()
{
    if (Human(Player) == None || btnSlider == None)
        return;
    bInitializing = True;
    btnSlider.winSlider.SetTickPosition(
        Clamp(Human(Player).SurvivalStartWave / 10, 0, numTicks - 1));
    // The text follows the slider only when it moves.
    if (btnSlider.winScaleText != None)
        btnSlider.winScaleText.SetButtonText(btnSlider.winSlider.GetValueString());
    bInitializing = False;
}

function SetWave(int wave)
{
    if (Human(Player) == None)
        return;
    Human(Player).SurvivalStartWave = wave;
    Player.CombatDifficulty = openDifficulty;
    LoadSetting();
}

function ResetToDefault()
{
    SetWave(0);
}

function CancelSetting()
{
    SetWave(openWave);
}

defaultproperties
{
}
