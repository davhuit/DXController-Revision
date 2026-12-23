//=============================================================================
// MenuScreenCheatAugs -- Cheats -> Augs: every augmentation of the current style, by
// body part, each with its level.
//=============================================================================
class MenuScreenCheatAugs extends MenuScreenCheatList;

const LOC_COUNT = 10;           // body parts; the Human Revolution style has more

var Augmentation augs[160];
var int augCount;

// The Human Revolution style has its own augmentation manager, laid out differently:
// go through the actors.
function CreateChoices()
{
    local Augmentation aug;
    local int loc, wanted;

    augCount = 0;
    for (wanted = 0; wanted < LOC_COUNT; wanted++)
    {
        foreach player.AllActors(Class'Augmentation', aug)
        {
            loc = aug.AugmentationLocation;
            if ((loc == wanted) && (aug.Player == player) && (aug.AugmentationName != "")
                && !aug.IsA('AugLight') && !aug.IsA('AugIFF') && !aug.IsA('AugDatalink')   // always there
                && (augCount < ArrayCount(augs)))
            {
                augs[augCount] = aug;
                augCount++;
            }
        }
    }
    Super.CreateChoices();
}

function int CountRows()
{
    return augCount + 1;
}

function SetupRow(MenuChoice_CheatWeapon row, int i)
{
    if (i == 0)
        row.SetupAction("AllAugs");
    else
        row.SetupAug(augs[i - 1]);
}

defaultproperties
{
    pageTitle="Augmentations"
    Title="Augmentations"
}
