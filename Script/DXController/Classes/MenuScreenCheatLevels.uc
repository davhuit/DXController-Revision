//=============================================================================
// MenuScreenCheatLevels -- Cheats -> Go to a level: the maps of the story, in order.
// The same as the game's LoadMap command, whose window needs a mouse.
//=============================================================================
class MenuScreenCheatLevels extends MenuScreenCheatList;

var string maps[128];
var int mapCount;

function CreateChoices()
{
    local GameDirectory mapDir;
    local string file;
    local int i;

    mapCount = 0;
    mapDir = new(None) Class'GameDirectory';
    mapDir.SetDirType(mapDir.EGameDirectoryTypes.GD_Maps);
    mapDir.GetGameDirectory();
    for (i = 0; i < mapDir.GetDirCount(); i++)
    {
        file = mapDir.GetDirFilename(i);
        if (IsStoryMap(file))
            AddMap(Left(file, Len(file) - 3));
    }
    CriticalDelete(mapDir);
    Super.CreateChoices();
}

// 01_NYC_UNATCOIsland.dx ... 15_Area51_Page.dx
function bool IsStoryMap(string file)
{
    return (Mid(file, 2, 1) == "_") && (int(Left(file, 2)) >= 1) && (int(Left(file, 2)) <= 15)
        && (Caps(Right(file, 3)) == ".DX");
}

// Sorted. The same map can be in two folders.
function AddMap(string map)
{
    local int i, j;

    if (mapCount >= ArrayCount(maps))
        return;
    while ((i < mapCount) && (Caps(maps[i]) < Caps(map)))
        i++;
    if ((i < mapCount) && (Caps(maps[i]) == Caps(map)))
        return;
    for (j = mapCount; j > i; j--)
        maps[j] = maps[j - 1];
    maps[i] = map;
    mapCount++;
}

function int CountRows()
{
    return mapCount;
}

function SetupRow(MenuChoice_CheatWeapon row, int i)
{
    row.SetupLevel(maps[i]);
}

defaultproperties
{
    pageTitle="Levels"
    Title="Levels"
}
