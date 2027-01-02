//=============================================================================
// DXCText -- Deus Ex: Revision port.
//
// Translation of the texts written in the mod's code: button legends, wheels, radar,
// on-screen keyboard, messages. English is what the code says. The other languages come
// from DXController.<lang>, section [DXCText]: translated[i] is the text for english[i].
// The rest of the mod uses the game's own localized variables, in the same file.
//
// translated[0] is filled when there is a translation: without one, nothing is searched.
//=============================================================================
class DXCText extends Object;

var string english[160];
var localized string translated[160];

static function string Tr(string label)
{
    local int i;

    if ((Default.translated[0] == "") || (label == ""))
        return label;
    for (i = 1; i < 160; i++)
    {
        if (Default.english[i] == "")
            break;
        if (Default.english[i] == label)
        {
            if (Default.translated[i] != "")
                return Default.translated[i];
            break;
        }
    }
    return label;
}

defaultproperties
{
    english(1)="HOSTILE"
    english(2)="ALARMED"
    english(3)="Zoom in"
    english(4)="Zoom out"
    english(5)="Medkit"
    english(6)="Bioelectric cell"
    english(7)="Close"
    english(8)="Select"
    english(9)="Prev tab"
    english(10)="Next tab"
    english(11)="Back"
    english(12)="Scroll text"
    english(13)="Cancel"
    english(14)="Scroll"
    english(15)="Browse"
    english(16)="Toggle"
    english(17)="Prev pane"
    english(18)="Next pane"
    english(19)="Page up"
    english(20)="Page down"
    english(21)="Upgrade"
    english(22)="Special"
    english(23)="Skip"
    english(24)="Scroll info"
    english(25)="New note"
    english(26)="Heal"
    english(27)="Heal All"
    english(28)="Hack"
    english(29)="Go to buttons"
    english(30)="Delete note"
    english(31)="Datavault"
    english(32)="Weapons"
    english(33)="Use Cell"
    english(34)="Upgrade / Select"
    english(35)="Downgrade"
    english(36)="Unrealistic"
    english(37)="Realistic"
    english(38)="Switch area"
    english(39)="Switch"
    english(40)="Start Game"
    english(41)="Sort by value"
    english(42)="Sort by name"
    english(43)="Show notes"
    english(44)="Edit note"
    english(45)="Show descriptions"
    english(46)="Hide descriptions"
    english(47)="Scroll / click: reverse"
    english(48)="Replace"
    english(49)="Recharge"
    english(50)="Prev page"
    english(51)="Next page"
    english(52)="Prev category"
    english(53)="Next category"
    english(54)="Press"
    english(55)="Place"
    english(56)="Pan"
    english(57)="Open"
    english(58)="Move"
    english(59)="Logout"
    english(60)="Known login"
    english(61)="Items"
    english(62)="Augs"
    english(63)="Install"
    english(64)="Gameplay Assists"
    english(65)="Cheats"
    english(66)="Drop/Scroll info"
    english(67)="Choose"
    english(68)="Change ammo"
    english(69)="Back to list"
    english(70)="Assign slot"
    english(71)="Assign"
    english(72)="Apply mod"
    english(73)="Use"
    english(74)="Equip"
    english(75)="Unequip"
    english(76)="Load"
    english(77)="Save"
    english(78)="Delete"
    english(79)="Apply theme"
    english(80)="Save theme"
    english(81)="Buttons"
    english(82)="List"
    english(83)="Backspace"
    english(84)="Confirm"
    english(85)="SPACE"
    english(86)="BACKSPACE"
    english(87)="ENTER ACCOUNT"
    english(88)="ENTER PIN"
    english(89)="WITHDRAW AMOUNT"
    english(90)="ENTER USERNAME"
    english(91)="ENTER PASSWORD"
    english(92)="EDIT NOTE"
    english(93)="ENTER NAME"
    english(94)="Use ("
    english(95)=" left)"
    english(96)="TURN OFF"
    english(97)="PUT AWAY"
    english(98)="(unassigned)"
    english(99)="/min  ACTIVE"
    english(100)="/min  OFF"
    english(101)="No medkit"
    english(102)="Already at full health"
    english(103)="No bioelectric cell"
    english(104)="Already at full energy"
    english(105)="Level"
    english(106)="Left stick: "
    english(107)="Right stick: "
    english(108)="Linear"
    english(109)="Power"
    english(110)="Sigmoid"
    english(111)="Sort by "
    english(112)="(empty)"
    english(113)=" -> slot "
    english(114)="currently: "
    english(115)="Restore Defaults"
    english(116)="Head shot! % point bonus"
    english(117)="Distance bonus! % points"
    english(118)="You earned "
    english(119)="XP - Next:"
    english(120)="Hide notes"
    english(121)="Choose a note"
    english(122)="Swap"
    english(123)="Reorganize"
    english(124)="Inventory reorganized"
    english(125)="Nothing to reorganize"
    english(126)="Edit name"
    english(127)="SAVE NAME"
}
