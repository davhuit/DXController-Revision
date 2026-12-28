//=============================================================================
// DXCMenuChoice_Weather -- Deus Ex: Revision port.
//
// Revision bug fix (not a gamepad feature): the row looked for the word "True", and the game
// writes its translation ("Vrai" in French). It always showed Off, and leaving the screen
// with OK then turned the rain off for good. bool() knows both.
// ControllerRootWindow.MutateNewChild swaps it in.
//=============================================================================
class DXCMenuChoice_Weather extends RevMenuChoice_Weather;

function LoadSettingBool()
{
    if (bool(Player.ConsoleCommand("get" @ configSetting)))
        SetValue(1);
    else
        SetValue(0);
}

defaultproperties
{
}
