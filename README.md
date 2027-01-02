# DXController-Revision
Gamepad support for Deus Ex: Revision. Port of [DXController](https://github.com/dsgls/DXController)

[Version française](README-FRENCH.md) · [Changelog](CHANGELOG.md) · [All 255 achievements](ACHIEVEMENTS.md)

[![Watch the 2.0 trailer on YouTube](docs/screenshots/v2.0/trailer.jpg)](https://www.youtube.com/watch?v=H4j5eQ3DKWU)

▶ **[Watch the 2.0 trailer on YouTube](https://www.youtube.com/watch?v=H4j5eQ3DKWU)**

**Download:** [latest release](https://github.com/davhuit/DXController-Revision/releases/latest)
(`DXCRev.dll`, `SDL3.dll`, `DXController.u`), then follow [Installation](#installation)
or the [Steam guide](https://steamcommunity.com/sharedfiles/filedetails/?id=3855382507).

> [!NOTE]
> This page describes the **version in progress** (v2.1). Not in the 2.0 to download yet: the **objective markers**, the
> **mod in French** (`DXController.frt`), and what the [changelog](CHANGELOG.md) lists under v2.1.

**Supported version:** Deus Ex: Revision **1.7.5** (Steam, October 13, 2026), the latest version at the time
of release. Other versions are not supported.

**Revision 2.0 (Echelon, January 2027):** supported by the next version of the mod, in progress. It puts the Revision 1 maps back once, at the first start; to play on the new
maps, set **Map Type** to *Revision 2* (Settings > Game Options), before starting a new game.

**Gameplay styles:** all five are supported (Normal, BioMod, Shifter, HumanRev and Vanilla). The mod was
adapted to each where needed, then tested in game (see the [changelog](CHANGELOG.md)).

**Prefer the original Deus Ex?** You can play it through Revision, and still get everything this mod adds and DXController
does not have ([the list](#everything-the-mod-adds)). Before starting a new game, set:

- **Gameplay Style** to *Vanilla* (Settings > Game Options)
- **Map Type** to *Vanilla* (Settings > Game Options)
- **Soundtrack** to *Deus Ex* (Settings > Sound)

And for the original graphics:

- **New Vision**, the HD textures, to *Disabled* (Settings > Display)
- **HDTP**, the HD characters and objects: *Global* to *None* (Settings > HDTP Options)

**Single player only:** multiplayer is left out on purpose, menus included. Revision's servers check
each player's interface and disconnect anyone whose interface is modified, as this mod does. To play
online, put the original ini lines back first (see [Installation](#installation)).

**Translations:** quickly tested with the French translation patch for Revision, and
everything seems fine (the patch only adds localization files and does not touch the
game's code packages). The mod's own screens are in French too, with one more file,
[`DXController.frt`](Install/DXController.frt), to copy next to `DXController.u`: a game in English ignores it.
**Bug reports are only accepted for the English version of the game.**

## Credits

- [DXController](https://github.com/dsgls/DXController) by dsgls: the original mod, whose
  gamepad backend and script part this port reuses.
- This port was written entirely by Claude (Anthropic's AI assistant). Hiei- had the
  original idea, made suggestions, and did all the compiling and in-game testing.

## Why a port is needed

DXController ships its gamepad backend inside a custom `DeusEx.exe` launcher. Revision
runs on its own closed-source `Revision.exe`, which cannot be replaced.

This port moves the backend into a **native package DLL** (`DXCRev.dll`). Unreal Engine 1
loads a package DLL by itself as soon as an ini line names one of its classes, so no
launcher is needed: the DLL provides `DXCRev.PadInput`, a subclass of Revision's input
handler (`Extension.InputExt`), selected with one ini line.

## Installation

> [!NOTE]
> Revision must have been launched at least once (up to the main menu) before installing
> the mod: the first launch creates `Revision.ini` and `RevisionUser.ini`. With Steam Cloud,
> `RevisionUser.ini` may already be there from an earlier install.

1. Copy `DXCRev.dll`, `SDL3.dll` and `DXController.u` into `Deus Ex\Revision\System\`.
2. **The quick way:** with the game closed, double-click `DXController-On.bat`, in the
   same folder. It changes the lines below for you, and keeps a copy of the ini files.
   `DXController-Off.bat` puts the original lines back. Both are [here](Install), if you want to read
   them first.

   **By hand:** with the game closed, edit the ini files in `Deus Ex\Revision\System\`:
   - **Both** `Revision.ini` **and** `RevisionDefault.ini` (the game rebuilds `Revision.ini`
     from it after a settings reset), section `[Engine.Engine]`, replace
     ```
     Input=Extension.InputExt
     Console=Revision.RevConsole
     Root=Revision.RevRootWindow
     ```
     with
     ```
     Input=DXCRev.PadInput
     Console=DXController.ControllerConsole
     Root=DXController.ControllerRootWindow
     ```
   - `RevisionUser.ini`, section `[DefaultPlayer]`, replace
     `Class=Revision.RevJCDentonMale` with `Class=DXController.DXCPlayer`. This player
     subclass carries DXController's player-side behaviour: walk/run and speed follow the
     L-stick deflection, small right-stick moves are no longer lost while scoped, and the
     wheels are closed safely on level changes. Keyboard/mouse play is unchanged.
     **Saves made this way need the mod to load** (see [Saves](#saves)).
3. In Steam, disable Steam Input for Deus Ex (Properties → Controller), otherwise Steam
   translates the pad to keyboard/mouse on top of the mod.

**To check that it works:** the main menu shows `DXController-Revision v2.00` at the bottom, below the version of Revision.

![The mod's version at the bottom of the main menu](docs/screenshots/v2.0/menu-version.jpg)

To uninstall, put the original lines back (or use `DXController-Off.bat`).

**Updating from an earlier version:** with the game closed, replace the three files of step 1; the
ini lines do not change.

## Saves

> [!IMPORTANT]
> **Only saves from a new game started with the mod are supported.** Bug reports involving
> other saves will not be looked at.

Saves made with the mod record the mod's player class (`DXController.DXCPlayer`), so they
need `DXController.u` to load.

Anything else is experimental, not recommended and untested:

- Loading a save made without the mod: the gamepad support should work, minus the
  player-side features (speed and leg animation following the L-stick, small right-stick
  moves kept while scoped, wheels closed by the player on level changes), which only come
  with a new game.
- Stopping the mod while keeping its saves: leaving `DXController.u` in `Revision\System`
  and removing only the ini lines from step 2 should make the game play like plain
  Revision.

**Uninstalling:** put back the original ini lines (in `RevisionUser.ini`:
`Class=Revision.RevJCDentonMale`) before removing the mod's files. Steam Cloud may sync
`RevisionUser.ini` between PCs: on another PC without the mod, put that line back too.

## Revision bugs fixed by the mod

Not related to the gamepad; Revision's files are not modified.

Hiei- tested the mod so much that he also ran into bugs of the game itself: several in Revision, and
even one that was already in the original Deus Ex, back in 2000. They are fixed here.

- In Revision, "Reset to Defaults" on the settings screens sets the
  mouse sensitivity to 8 (a bug in Revision's sensitivity setting). With the mod, it is reset
  to 3, the value of a fresh Revision install.
- Gameplay Modifiers opened with the description of "Trenchcoat" instead of the highlighted
  row's. With the mod, the two match.
- Survival's Wave Select: Restore Defaults did nothing, Cancel kept the new wave, and the slider
  always showed 0 when opened again. All three work with the mod.
- New Game from a game in progress, with a weapon in hand, kept items of the old
  game (a bug of the original Deus Ex too). With the mod, the new game starts clean.
- Items picked up could land on the squares of the starting items in the
  inventory. With the mod, those squares are marked as taken.
- The subtitles of the intro were always at the smallest size, whatever the UI
  Scaling option. With the mod, they follow the resolution.
- Gameplay Style and Map Type changed at the same time: one of the two was lost.
  With the mod, both are saved, with a single Restart message.
- Restore Defaults did nothing, or not the right thing, on seven rows of the
  Options screen and eleven of other screens. With the mod, they get the values of a new installation.
- Opening Item Refusal in the middle of a game could crash it. Lay-D Denton Settings had the same
  mistake. With the mod, both open normally.
- Next Page and Back Page could crash the game on the HDTP and Revision Settings pages, with the mouse
  too. With the mod, the pages turn normally.
- Alt+Tab dropped the item in hand, since Revision binds Tab to that. With the mod, it stays in your
  hand; Tab alone still drops it.
- A bulletin could be added to the datavault again and again, one more note each time. With the mod, "Add to
  datavault" is greyed out when the text is already in your notes.
- With Password Manager on, the list of known accounts did not come back after logging out: you had to
  leave the computer and use it again. With the mod, it comes back.
- After a change of gameplay style or maps, the game restarted without writing any log. With the mod, that
  session has its own, `Revision-restart1.log`, `2` or `3`.
- In a translated game, Weather Effects always showed Off, and leaving the page with OK turned the rain off. With the
  mod, it shows and keeps the right setting.
- On Revision's airfield, the keypad of one door of the hangar had a random code, written nowhere, and could not be
  hacked. With the mod, it can be hacked, like the one of the other door.
- The game could crash if a character was blown up in the middle of a conversation. The mod avoids it.
- *(spoiler for mission 1)* With the aggressive answer to the commander of the statue, then leaving him alive, the game gave no goal until the
  talk with Paul. With the mod, the one of the headquarters is given, with its marker.
- *(spoiler for mission 2)* In Battery Park, Anna Navarre could stay stuck in a hedge on her way to Castle Clinton. With the mod, she goes through.
- *(spoiler for mission 2)* Once the generator is destroyed, the game gave no goal for the helicopter on the roof. With the mod, it is
  given, with its marker.
- *(spoiler for mission 3)* With Anna Navarre dead, the game could forget to give the goal of the helicopter at the end of the mission. With the
  mod, it is given.

**Fixed in the version in progress, still to be tested more: the mouse with several monitors.** With a mouse, a click could
send the game to the background, as Alt+Tab would, mostly after a real Alt+Tab. It is a bug of Revision, and
[players have reported it for years](https://steamcommunity.com/app/397550/discussions/0/135512291865052996/): the
Windows pointer slips onto the other monitor, and the click lands there. It never happens with the gamepad. With the mod,
the pointer stays on the screen of the game, in full screen, and is free again as soon as the game is no longer in front.
It has not been played much with a mouse yet: that will be done before the next release. In the 2.0 to download, it is not
fixed: turn the other monitor off while playing (Windows+P, *PC screen only*).

## Everything the mod adds

The whole list, even the smallest things, on top of what DXController already does. The bug fixes are [above](#revision-bugs-fixed-by-the-mod), and the details in the [changelog](CHANGELOG.md).

**In game**

- Leaning round corners: D-pad left / right held while standing still, crouched or not
- More forgiving frame, on small items only (keys, multitools, lockpicks...): aiming up to about 13 cm to the side is enough, and the frame shows what X will take
- RT held: the weapon goes on shooting after a reload
- RT held with grenades: only one is thrown for each press
- A weapon with a scope and a laser: tap LT for the laser, hold it for the scope
- Scope added to a weapon, with the aim assist: R-stick click while holding LT opens or closes it
- The R-stick click no longer drops the weapon in game
- Training: the instructors' text names the buttons of the gamepad (in English; in French, not tried in game yet)
- Training, room of the mines: the text also says that LT can aim at them, if the aim assist is on

**Gameplay Assists (optional, all off by default)**

- More reliable melee hits in the back
- A baton from the start of the game
- Three zoom levels for the sniper rifle, the LAW and the binoculars
- With these zoom levels on, the zoom stays while gas, poison or alcohol makes the view sway, in BioMod, Shifter and Vanilla too
- Aim assist with LT, set weapon by weapon; a flick of the right stick goes to the next target
- The aim assist also works on the targets of the shooting ranges and on the mines on the walls
- Third-person cover, with blind fire
- Medkits and bioelectric cells used from the wheel, weapon still in hand
- Weapon and augmentation wheels the other way round
- X no longer puts the weapon away; the R-stick click does, and takes it back
- Objective markers, on screen and on the radar, with the distance (*in progress: the whole story is covered, only missions 1 to 4 are tested*)
- Items on the floor picked up by walking over them, except those set to False in Revision's Item Refusal menu
- Contents of broken crates picked up at once, except the items refused in Item Refusal
- Items refused in Revision's Item Refusal menu never taken, not even with a second press
- Doors opened at once when the player has the key
- No reload when the weapon is already full, or when all the ammo left is already in it
- Enemies do not shoot at you while you are cloaked, they only go looking for you; robots too, with Radar Transparency
- A bioelectric cell is used by itself when your energy is almost gone
- Radar in every gameplay style, with the cameras and the turrets
- HumanRev style: the Radar option installs all the radar augmentations, and gives back the points spent on them
- HumanRev style: the mod's radar instead of Revision's, once you have the augmentations, with a longer memory: 30 seconds instead of 10, and 60 instead of 20 with the memory augmentation, the same as the radar of the other styles

**Wheels**

- Choosing the weapon or item already in hand puts it away
- Choosing an item that is on (Tech Goggles, HazMat suit, armours...) turns it off, except in Vanilla
- The centre of the wheel says so: PUT AWAY or TURN OFF
- The augmentation wheel also works in HumanRev
- A slot only brushed while letting go of the stick is not chosen: the one before it is

**Inventory and character menu**

- Key ring and ammo box reached with the D-pad, at the end of the grid
- Ammo: A hides or shows the descriptions, the right stick scrolls
- LT reorganizes the grid: big items first, small ones in the holes. The belt does not change
- Moving an item onto others swaps them, and the D-pad goes on while held
- R-stick click held: drops the whole stack
- Installing a weapon mod: the D-pad only goes to the weapons that can take it
- Notes: add, edit and delete with the gamepad, with lowercase on the virtual keyboard
- Images: notes added on the pictures, edited, deleted, shown or hidden with the gamepad
- Notes: filters (Datacubes, Literature, Emails, Other) with the D-pad
- HumanRev: the whole augmentation screen with the gamepad, Skills tab skipped

**Computers, ATMs and medical bot**

- Y starts the hack, with its icon next to the Hack button
- X fills in a login or an account number already in your notes, then A logs in. Password Manager must be on, in the Revision page of the options
- A adds an email or a bulletin to the datavault (HumanRev style: with the Email Downloads augmentation, as the game requires)
- Start confirms a field and goes to the next one, and closes the virtual keyboard
- Medical bot: LB / RB or the D-pad to change tabs, Exit included
- Medical bot: choice of the augmentation to replace

**Menus**

- Every Revision screen with the gamepad, except key bindings and multiplayer: Game Options, HDTP, Revision, Biomod / Shifter, Custom Difficulty, Stats, Achievements, Challenges, Survival...
- Start presses OK: saves, and goes back one screen
- LB / RB change pages in the options, even backwards in Custom Difficulty
- Long lists: the right stick scrolls, LT / RT move by page, Y goes to the buttons at the bottom (All True, All False...), X sorts, R-stick click reverses the order
- Save Game: Y edits the name of the save with the virtual keyboard
- Virtual keyboard: X can be held to erase
- Load Game and Save Game: the right stick moves from save to save, faster when pushed further, and LT / RT move by page
- HDTP Options: with Global on None or All, the other lines show what really applies, greyed out
- The legend moves to a free place when the menu takes the whole height of the screen
- Reset to Defaults on the Controller, Autosave, Gameplay Modifiers and Lay-D Denton pages
- Unrealistic difficulty reached with X, on Realistic (Biomod and Shifter)
- Brightness: smoother setting, with a message when to wait
- Y goes from the Controller page to Gameplay Assists, then to Cheats
- Legend of the buttons on all these screens
- The mod's version at the bottom of the main menu
- Help texts of more than two lines no longer cut: the frame grows with them
- The keyboard letters in brackets after some buttons, as in "Equip (U)", are no longer shown
- The mod's own screens in French, with the French translation patch
- Mistakes and missing sentences of the French dialogues corrected, mostly in the intro and the first mission
- The loading screens of the 13 chapters in French (file not available yet). There is no chapter VII or XIII: the original game
  skips these numbers
- "Head shot!", "Distance bonus!", "You earned" and "XP - Next:", always in English in the game, translated into French

**Cheats, without the console**

- The cheats stay on when the map changes (the game forgets God Mode, Ghost, Invisible and Behind View)
- God mode, Ghost, Invisible, Amphibious, third-person view, unlimited ammo, skills, skill points and credits
- Go to any level of the story
- Choice of the wave in Survival
- Weapons, mods, items and augmentations one by one, or all at once

**Installation**

- DXController-On.bat changes the settings by itself, DXController-Off.bat puts them back

## Achievements

Revision has 255 Steam achievements, and they still work with the mod. Many are hidden or described by a joke:
**[the full list, and how to unlock each one](ACHIEVEMENTS.md)** (spoilers).

## Coming next?

In progress, for the v2.1 (details in the [changelog](CHANGELOG.md)):

- **Objective markers**, as in Human Revolution, on screen and on the radar: the whole story is covered, missions 1 to 4
  are tested in game, on the maps of Revision 1, Revision 2 and the original game. The next ones are being tested.
- The mod in French.
- Revision 2.0 (Echelon) supported.
- The mouse kept on the screen of the game, with several monitors: done, still to be tested more
  ([see above](#revision-bugs-fixed-by-the-mod)).

An idea for later, nothing promised:

- The Nameless Mod 2.0?

## Bug reports

Please report bugs in the [GitHub issues](https://github.com/davhuit/DXController-Revision/issues)
of this repository (not on the original DXController project), with:

- what you did, what happened, and a screenshot if useful;
- the **version of the mod**, at the bottom of the main menu;
- the **gameplay style** (Normal, HumanRev, BioMod, Shifter or Vanilla) and the **map type** (Vanilla,
  Revision or Revision 2);
- the most recent log in `Revision\System`: `Revision.log`, or `Revision-restart1.log`, `2` or `3` if the game
  restarted by itself after a change of style or maps.

> [!IMPORTANT]
> **To get a complete log:**
> 1. Make the bug happen again.
> 2. **Quit the game**, then copy the log before starting it again: a new start can replace it.
>
> The first lines of the log show the names of your computer and of your Windows user. You can remove them.

Only saves from a new game started with the mod, on the **English version** of the game, are supported (see
[Saves](#saves)).

## Gameplay Assists

Options on their own page: Settings > Controller > **Gameplay Assists** (**Y** on the Controller page). They are
all **off by default**: without them, the game plays as before (only the HumanRev style's radar is replaced in any case).

![Adam Jensen in Human Revolution and JC Denton in Revision with the mod, both in cover](docs/screenshots/v2.0/adam-and-jc.jpg)

Two pages, LB / RB go from one to the other. Restore Defaults turns all the options off at once, from either page:

| Page 1 | Page 2 |
|---|---|
| ![The first Gameplay Assists page, here with almost everything on](docs/screenshots/v2.0/gameplay-assists.jpg) | ![The second page: what goes to the inventory](docs/screenshots/v2.0/gameplay-assists-2.jpg) |

| Option | What it does |
|---|---|
| Melee back assist | Hits from behind on someone who has not noticed you no longer need precise aim. Small melee weapons only, not on bosses. Keyboard and mouse too |
| Start with a baton | New games start with a baton |
| Sniper zoom levels | Three zoom levels for the sniper rifle, the LAW and the binoculars, with D-pad up / down or the mouse wheel |
| Aim assist | Hold LT to aim at the closest target and follow it. Each weapon has its own settings: see the [aim assist page](AIM-ASSIST.md) |
| Third-person cover | Standing still by a corner, hold D-pad left / right to look around it while hidden, seen from the outside as in Human Revolution. LT leans out and aims, RT alone fires blind. Crouched, JC's head may stick out above a low wall on screen: guards do not go by the drawing, only by the space he really takes up, which is lower |
| Quick medkit and cell | With the weapon wheel open (LB held), X uses a medkit and Y a bioelectric cell |
| Swap wheels | LB opens the augmentation wheel and RB the weapon wheel, instead of the other way round. Quick medkit and cell follows the weapon wheel. Nothing changes in the menus |
| Keep weapon in hand | X no longer puts your weapon away when nothing is in reach, so you can mash it to pick things up. A click of the right stick puts the weapon away, another takes it back |
| Automatic keys | A locked door opens directly if you have its key, without taking the key ring in hand. The key ring can still lock it again. Keyboard and mouse too |
| Radar | People already seen, and those who are after you, on your floor. Grey: calm, orange: searching, red: attacking, green: ally. Cameras and turrets too. In the HumanRev style, the radar comes from the augmentations: this one replaces Revision's as soon as you have them. With the option, they are all installed for free, and the points you spent on them are given back. It also shows the other floors, in darker colours, and without Radar Identify Friend Foe everyone is grey, allies included. Calm people stay on it for 30 seconds instead of 10, and for 60 instead of 20 with Radar Memory Time Upgrade: once upgraded, it remembers as long as the radar of the other styles |
| Walk over to pick up | Walk over an item on the floor, or right up to it, to pick it up. Not what is on a table, what you have just dropped, what belongs to someone, nor what Revision's own Item Refusal settings exclude: X still takes those (see Strict Item Refusal). Bodies still have to be searched. Keyboard and mouse too |
| Loot broken crates | Break a crate, a box or a trash can within reach, with any weapon, and what was inside goes straight to your inventory. It stays on the floor if there is no room, if you broke it from farther away, or if Revision's own Item Refusal settings exclude it. Keyboard and mouse too |
| Strict Item Refusal | For Revision's own Item Refusal settings (Settings > Revision). The game still takes a refused item at the second press, or at once if you already have one. With this option, never: X leaves it there, and so does searching a body. A refused weapon you already have still gives its ammo. Keyboard and mouse too |
| Objective markers | Shows where your goals are, and how far: gold for the primary ones, blue for the secondary ones, on screen and on the radar. All, Primary or Secondary. In progress: the whole story is covered, only missions 1 to 4 are tested. Keyboard and mouse too |
| No needless reload | The game plays the whole reload again even with a full weapon. With this option, the button does nothing then, nor when all the ammo left is already in the weapon. Changing ammo works as before. Keyboard and mouse too |
| Automatic tidying | The game refuses an item when no free space has its shape, even with enough free squares here and there. With this option, the inventory is reorganized to make room for it, if possible. Keyboard and mouse too |
| Bigger inventory | 56 smaller squares (7 x 8) instead of 30 (5 x 6), in the same screen. Can be changed during a game: to turn it off, the items must fit in 30 squares again, or the option says no. Nothing is ever lost. No effect in Revision's Trench Coat and One Item modes. Turn it off before going back to an older version of the mod. Keyboard and mouse too |
| Stacks of 99 | The game stops at 10 sodas, 15 medkits or 20 lockpicks, even with free squares. *Food*: up to 99 for the food and the drinks, 50 for the cigarettes. *All*: also the medkits, lockpicks, multitools, bioelectric cells, flares, weapon mods... Turned off, you keep what you have. The achievements that need a full stack (*Infiltrator*, *Ready for Action*) are unlocked at the game's original numbers: 20 lockpicks and 20 multitools, 15 medkits and 30 cells. Keyboard and mouse too |
| Cloak loses enemies | In the game, those attacking you go on aiming and shooting at you for about five seconds after you vanish, and someone you knock out while cloaked tells the others exactly where you are. With this option, nobody shoots at you while the cloak or the thermoptic camo is on: they go looking where you were. The same for the robots with Radar Transparency. If you bump into them, they turn round and search, but only shoot if you stay right against them. Keyboard and mouse too |
| Automatic cells | In the game, your augmentations all stop when the energy runs out, even with a bag full of bioelectric cells. With this option, one cell is used just before that, if an augmentation is using energy, and again the next time, as long as you have some. Keyboard and mouse too |

![Third-person cover and the radar: a guard, a camera and a turret](docs/screenshots/v2.0/cover-and-radar.jpg)

The **Cheats** button of these pages (Y) opens the game's cheats in menus: god mode, ghost, weapons, items,
augmentations one by one, levels... Using one blocks the achievements for the current game, as with the console.
**Enable cheats** alone blocks nothing, but while it is On your new saves are marked "CHEATS ENABLED", even if no cheat
was used: turn it back Off when you are done.

**Cheats can break the story.** The game often starts its conversations and events when the player walks through a place, or when a character sees him. **Ghost** goes through these places without setting
anything off, and with **Invisible**, a character who waits to see you may never come. What follows can then be blocked, much later and with no message. *(spoiler for mission 3)* Example: cross the helicopter base with
Ghost, and a radio message is missed; in the plane, Anna Navarre then stays silent. Turn these two off as soon as you no longer need them, and keep a save from before.

On the title screen, the cheats are **blocked on Off**, on purpose: they act on the player of the current map, and a new one is
made when a game starts, so anything turned on there would be lost. Start or load a game first, then open the page. *Enable
cheats* is remembered from one game to the next; the others, God mode for example, are to be turned on in the game.

## Playing from a couch

Is the text too small from where you sit? Set **Settings > Display > UI Scaling** to **Dynamic**. This option of Revision
enlarges the menus, the HUD and the dialogues, twice as large in 1920x1080. On the
longest pages, the legend then moves, so as not to cover the buttons.

![The inventory with UI Scaling on Dynamic, in 1920x1080](docs/screenshots/v2.0/ui-scaling-inventory.jpg)

## Default controls

**Aiming too fast?** The right stick sensitivity is 0.40 by default (Settings > Controller > Right stick sensitivity).
Hiei- plays at **0.25** with an Xbox One pad, and recommends it: small movements are more precise.

DXController's controls, plus the additions of this port (marked *port*).

**In game**

| Pad | Action |
|---|---|
| Left stick | Move (speed follows the deflection: walk, then run) |
| Right stick | Look |
| A / B / X / Y | Jump / Reload / Use / Switch ammo |
| RT / LT | Fire / Scope (hold) or laser (toggle; a tap if the weapon also has a scope, or with the aim assist on) |
| LB (hold) | Weapon / item wheel; choosing what is already in hand puts it away, or turns it off if it is on (*port*); with the Quick medkit and cell option, X uses a medkit and Y a bioelectric cell (*port*). With the Swap wheels option: augmentation wheel (*port*) |
| RB (hold) | Augmentation wheel. With the Swap wheels option: weapon / item wheel (*port*) |
| L-stick click | Crouch (hold, or toggle if the game's own crouch option is set that way) |
| R-stick click | In the inventory, drop the selected item, or the whole stack if held (*port*); in game, with LT held and the aim assist on, open / close a scope added to the weapon; with the Keep weapon in hand option, put the item in hand away or take it back (*port*) |
| D-pad | Belt slots 1-4; standing still, hold left / right to lean, in first person or, with the Third-person cover option, seen from the outside (*port*) |
| Back / Start | Player menu (toggle, reopens the last tab) / Main menu |

**In menus and screens** (a legend at the bottom shows the buttons available)

| Pad | Action |
|---|---|
| D-pad | Move the selection |
| A / B | Select / Back |
| LB / RB | Previous / next tab (player menu), pane (terminals) |
| Right stick | Scroll text |
| Options screens with several pages | LB / RB previous / next page (*port*) |
| New Game, on Realistic | X for Unrealistic and back (*port*, BioMod and Shifter only) |
| Load Game, Save Game | Right stick another save, LT / RT page up / down, A load / save, X delete, Y edit the name of the save (*port*: stick, triggers and Y) |
| Stats screens, Challenges | LB / RB category or difficulty, X sort by the next column, right stick click reverse the order, right stick scroll, LT / RT page up / down, Y bottom buttons and back (*port*) |
| Modifiers, Item Refusal, Lay-D Denton | A switch, X sort by value / name, right stick scroll, LT / RT page up / down, Y bottom buttons (Switch, All True, All False) and back (*port*) |
| Medical bot | LB / RB other tab; D-pad left / right Health, Augmentations, Exit; when the slot is taken, D-pad, then A, to pick the augmentation to replace (*port*) |
| Augmentations (HumanRev) | D-pad and A to open a category; on its page, A toggle, X upgrade, B back (*port*) |
| Y on a terminal | Hack (*port*; LB/RB to the Hack pane + A also works) |
| A on terminal Emails / Bulletins | Add to datavault (*port*, Revision-only button, not in Vanilla) |
| Goals screen | D-pad to the note filters (not in Vanilla) and Add / Delete Note; on a note: A edit, X new, Y delete (*port*) |
| On-screen keyboard | A type, X backspace, Y lower case (notes), Start confirm / close, B close (*port*: Start, lower case) |

## Building

`Native/build.sh` cross-compiles the DLL from Linux with clang + lld-link (no Visual
Studio needed). It needs `clang`, `lld`, `llvm-dlltool` and the mingw-w64 import
libraries (`mingw-w64-i686-dev` on Debian/Ubuntu); SDL3 is downloaded by
`Native/fetch-sdl3.sh`. `Native/compat/` holds the minimal C/C++ runtime headers used by
that cross build.

`Native/check-imports.py build/DXCRev.dll <Revision\System>` checks that every function
the DLL imports exists in the game's DLLs.

Script part (`DXController.u`), compiled with UCC on Windows. From a fresh Revision install:

1. Copy `Script\UCC\UCC.exe`, `Editor.dll` and `Editor.int` into `Revision\System`
   (Revision does not ship them; same files as the original Deus Ex SDK).
2. Copy the repository's `Script\DXController` folder (with `Classes` and `Textures`) into
   `Revision\`, giving `Revision\DXController\Classes`.
3. Copy `Script\DXCRev-make.bat` into `Revision\System` and run it. On first run it creates
   `DXCRevBuild.ini` (= `Revision.ini` + `EditPackages=DXController`, Revision's own console)
   and produces `Revision\System\DXController.u`; errors go to `UCC.log`.

The DLL (`DXCRev.dll`) and `SDL3.dll` come from the native build above (or a release), then
the ini lines from [Installation](#installation).

## Licence

GPLv3, like DXController. `Script/UCC/` holds Deus Ex's own `UCC.exe` / `Editor.dll` /
`Editor.int` (Ion Storm / Epic), included for convenience and not covered by this licence. The Unreal Engine 1 / Deus Ex SDK headers under `Native/sdk/`
come from the DXController repository (with small fixes so that clang accepts them).
