# Changelog

![Anna Navarre in front of Castle Clinton, where she could fail to arrive](docs/screenshots/v2.1/anna-castle-clinton.jpg)

*The latest: missions 1 to 4 checked on the maps of Revision 1, Revision 2 and the original game, and the bugs found on the way corrected, like Anna Navarre stuck in a hedge of Battery Park. Saves can also be named with the gamepad.*

[Version française](CHANGELOG-FRENCH.md) · [README](README.md)

History of the DXController port to Deus Ex: Revision, including the dead ends.
Newest version first. In the version in progress, the latest changes come first too; in the
older ones, things are told in the order they were done.

All code, analysis and fixes in this port were done by Claude (Anthropic's AI assistant).
Hiei- had the original idea, made suggestions, compiled the script part (UCC on Windows)
and did all the in-game testing (Xbox One pad, French AZERTY keyboard); "crash", "works"
etc. below are his reports.

## v2.1 (in progress): objective markers, and the mod in French

Started on December 27, right after the release of v2.0, on the `objective-markers` branch, merged into the main one on December
28. Nothing here is in a release yet. This part is written along the way, tests included, with what went wrong.

### The training, in French, on the new maps

Revision 2.0 also brings new maps for the training. Hiei- played it from start to end with the gamepad and the game in French, in the Normal style: the instructors name the buttons of the gamepad, in French,
and nothing is cut. Their sentences have not changed with 2.0. This was the last text of the mod never seen in French in the game.

![Gunther explaining how to disarm a LAM with the gamepad, in French](docs/screenshots/v2.1/training-french.jpg)

### Blown up in the middle of a conversation

*(spoiler for mission 3)* Hiei- blew himself up with Anna Navarre, just as a conversation was starting: "General protection fault". The camera of the conversations remembers the characters it shows, and nothing tells it
when one of them disappears. It was still looking for Anna. A weakness of the game, which can happen in any conversation, without cheats.

In build 2.0.68, the mod checks them before each picture, and shows the player instead as soon as one is gone. Hiei- tried again with the previous build, and it did not crash: this cause is the likely one, not a proven one. With build 2.0.68, the conversations are unchanged, and it has not come back.

### Gunther no longer waits outside

*(spoiler for mission 3)* With Anna Navarre dead, the mod already gives the goal of the helicopter (build 2.0.45, below), but only once out of the plane. Checking the three endings again on foot, Hiei- killed her, waited, and thought the correction was broken.
In build 2.0.66, Gunther's message comes in the plane itself: five seconds after the last radio message or conversation, so that Alex can first say what he thinks of it. Out of the plane, it still comes at once. **Checked by Hiei-** on the Revision 2 maps.

He also noticed that Alex now spoke last: the game only starts his message near the exit of the plane. In build 2.0.67, the mod starts both, in the right order: Alex about three seconds after Anna's death, then Gunther. **Checked by Hiei-**, up to the end of the mission, on the Revision 1, Revision 2 and original maps.

### When the cheats break the story

*(spoiler for mission 3)* During the checks of mission 3 with the cheats, Anna Navarre came to Hiei- in the plane and said nothing. Not a bug: she only speaks to a player who heard a radio message at the entrance of the helicopter base,
and the Ghost cheat goes through that place without setting it off. Jock, at the end of the mission, needs the same message. Claude first took it for a hole in the game and wrote a correction (build 2.0.65), removed before it was even compiled:
without cheats, nobody can miss that message. Done again on foot, it is there. The README now warns about it.

![The message that Ghost missed, at the entrance of the helicopter base](docs/screenshots/v2.1/helibase-message-french.jpg)

### Anna Navarre, stuck in a bush

*(spoiler for mission 2)* In Battery Park, Anna runs to Castle Clinton, and sometimes never gets there: she stays in a hedge, against a lamp post. Seen by Hiei- and by another player on Steam after the update to Revision 2.0,
then filmed by Hiei- on the Revision 1 maps too.

![Anna against the hedge and the lamp post, in Battery Park](docs/screenshots/v2.1/anna-bush.jpg)

The path she must follow goes right through a bush that Revision added at the entrance; the original map has no hedge there. The map and its bushes are the same as before Revision 2.0, but Hiei- had
played this part many times without ever seeing it: the trap was there, and something in the code of 2.0 probably sends her into it, though not every time. What exactly was not found. In build 2.0.64, the two bushes around that lamp post only stop the player, no longer the characters. If she still stays there six seconds, the mod puts her on the other side of the hedge.
This is a correction apart, easy to remove, and it turns itself off if Revision moves these bushes. **Checked by Hiei-**, who followed her to the end, on the Revision 1 maps (Human Revolution style) and on the Revision 2 ones (Normal): she gets there by herself both times.

![Anna in front of Castle Clinton, with build 2.0.64](docs/screenshots/v2.1/anna-castle-clinton.jpg)

### Naming a save with the gamepad

Looking for the virtual keyboard to test the correction below, Hiei- opened the save screen: there was none. The name of a save could only be typed on a real keyboard, a gap left since the first version of the mod.

In build 2.0.63, **Y** opens the virtual keyboard on the name, with capitals and lowercase, and the legend says so. A then saves with that name. As the game's own names are long, X can now be held to erase, here and everywhere else this keyboard opens. **Checked by Hiei-**.

### A crash while loading a save

Going from one save to another, tapping A a lot, Hiei- got a "General protection fault". The error window names one of the mod's functions. When a level is loaded, the windows of the game are destroyed one by one,
and for each of them, the mod looked at its on-screen keyboard, even when the keyboard was already gone. Most of the time nothing shows; this time, it crashed.

In build 2.0.62, the mod forgets each of its windows as soon as it is destroyed. The crash was not reproduced, so this cause is the likely one, not a proven one. It has not come back so far in Hiei-'s games.

### The commander spared, and nothing to do next

*(spoiler for mission 1)* Back at the Statue for another check, Hiei- gave the commander the aggressive answer, then left him alive: no radio message, and no goal any more. The game gives the one of the headquarters
after the calm answer, or once the commander is dead, and forgets this third way, though an achievement waits for it (All Bark, No Bite). The original game does the same.

In build 2.0.61, the mod gives that goal, with the game's own words, and its marker leads to the headquarters. Paul closes it, as usual. **Checked by Hiei-** on the Revision 1, Revision 2 and original maps.

### On the airfield, a goal without a marker

*(spoiler for mission 3)* Seen by Hiei- on the airfield, during his check of the Revision 2 maps: a goal in the list, but no marker. "Locate the airfield" led as far as that map, then had nothing left to show,
while the game only closes it when a radio message gives the next goal, by the docks or at the exit of the elevator. His saves show the same gap in his main run, on the Revision 1 maps. The Ghost cheat makes it last, as it goes through that place without setting the message off.

In build 2.0.60, the marker shows the nearest of the two places where the message starts, then moves on to the next goal. They are the same on the Revision maps and on the original ones. **Checked by Hiei-** with the Revision 2 maps in the Normal style, then with those of Revision 1 in the Human Revolution one: the message waits at the end of the pipe. Right on the original map too.

### The markers on the original maps

Until now, the markers on the maps of the original game had only been checked in the files. Hiei- started a game on them, in the Biomod style, with the cheats: **missions 1 to 4 are right**.
The next ones will follow his main run, one mission at a time.

### A helicopter without a goal, again

*(spoiler for mission 2)* Once the generator is destroyed, Alex says on the radio that a helicopter is waiting on the roof, and closes the goal. No other replaces it: seen by Hiei-, back in mission 2
for the Echelon maps. Not new: the message is the same in the original game. In build 2.0.58, the mod adds the missing goal, and its marker shows the roof, or the way back to the warehouse.
Checked in the files for the Revision maps and for the original ones, like the goal of mission 3 below. **Checked in the game by Hiei-** on the Revision maps, in the Normal style and, with an older save, in the Human Revolution one.

But it stayed in the list in mission 3, seen by Hiei- back on Liberty Island: between two missions, the game only clears the secondary goals and those that are done, and nothing closed this one.
In build 2.0.59, the mod removes it once out of mission 2. **Checked by Hiei-**, who flew back from the roof again in his three games.

### A door that did not open for an invisible man

Trying the new headquarters with the cheats on, Hiei- was stuck in front of a glass door at the bottom of the stairs. Not a bug of Revision's: it is automatic, and the Invisible cheat hides
the player from everything, the game's triggers included. Events of the story could be missed the same way. With the mod, they now notice him again, and the guards still do not.

In build 2.0.56, the door stayed shut all the same. The reason: a save keeps the list of the events its player listens to, and his was made before this correction. Build 2.0.57 updates that list: with the same save, the door opens. **Checked by Hiei-**.

### Revision 2.0, "Echelon"

Revision was updated to 2.0 on January 1st, in the middle of Hiei-'s run, with new maps for the training, Liberty Island and the UNATCO headquarters. Compared
before compiling: everything the mod uses is still there in the five styles, and on the nine new maps of the story, no goal has lost its marker; they follow the new places. The
Revision 1 maps have not moved, and can be chosen in the game's options (Map Type): Hiei- finishes his run on them. Build 2.0.53 was compiled for
the new version.

Revision 2.0 turns its new maps on by itself, even in the middle of a game, while its own menu says to change maps only before starting a new one. Hiei- wanted the Revision 1
maps as the default with the mod: it puts them back **once**, the first time the game is started with Revision 2.0, and restarts it. After that, Map Type is left as the player sets it. Build 2.0.54; the markers
are being checked on the Echelon maps, mission by mission.

![The mod's message in French, over the main menu of Revision 2.0](docs/screenshots/v2.1/maps-message-french.jpg)

**One of the mod's own corrections broke Map Type with Revision 2.0.** It took both folders of maps out of the list, and counted on Revision to put back the ones it needed; Revision 2.0
no longer does. Choosing Revision 2 left only its own maps and those of the original game: mission 2 would have been played on the original ones. Found in Hiei-'s settings
before he got there, and corrected in build 2.0.55.

**Missions 1 to 4 on the Echelon maps: all the markers are right, checked by Hiei-.** Only mission 5 is left. In mission 1, one of them goes against the text of its goal, and it is the text that is wrong: Anna still waits
"on Level 1", in English too, while the new break room is on the same floor as Manderley's office.

### Mission 4, the end

Hiei- finished mission 4 with build 2.0.52: the assault on the hotel, the street, the subway, Battery Park. The markers were right all the way, and nothing from the mod in the log.
One more mistake in the French dialogues, in a line of Gunther's.

### Cells that use themselves

In the game, when the energy runs out, all the augmentations stop, and a cell has to be used by hand, even with ten of them in the bag: in the middle of a fight, under
a cloak, that is the worst moment. Hiei-'s idea: as long as there are cells, it should recharge by itself. New option, **Automatic cells** (*Gameplay Assists*, second page,
off by default): one cell at a time, when the energy is almost at zero, and only if something is using it. Build 2.0.51. **Checked by Hiei-** in the subway, cloaked: one cell used, 25 points back, the cloak still on (picture at the top of this page). With the augmentations off, no cell is used.

![The second page of Gameplay Assists in French, full now, with the new option at the bottom](docs/screenshots/v2.1/gameplay-assists-2-cells-french.jpg)

The two pages have ten options each now, but not the same height: Hiei- saw everything jump when going from one to the other with LB and RB. Same size for both in build 2.0.52, **checked by Hiei-** (picture above).

![A bioelectric cell used by itself, both cloaks still on](docs/screenshots/v2.1/auto-cell.jpg)

### A repair bot that says too much

![The repair bot's window in French: the text is cut at the top and at the bottom](docs/screenshots/v2.1/repair-bot-before-french.jpg)

While a repair bot recharges, its French message takes one line more than the window has: as the text is centred, everything moves up, and it is cut on both sides.
Hiei- saw it go off centre "sometimes": only while recharging. The mod now puts a shorter message there, for the medical bot too. And the help at the bottom said
"A: Recharge" even with the button greyed out: no more.

Five more mistakes in the French dialogues, one of them made 14 times ("grand'chose", spelt "grand-chose" for a long time now). Build 2.0.50.

![The same window now, just after a recharge: only "Close" in the help](docs/screenshots/v2.1/repair-bot-after-french.jpg)

Tried several times, the text stays in place: **checked by Hiei-**.

### The cloak, and the wheel that slipped

In the warehouse of mission 4, Hiei- saw soldiers on the stairs, stepped aside, turned his cloak on, and they shot him all the same. The recording
showed two different things.

**The wheel chose the wrong augmentation.** The cloak was highlighted, but as he let go, the stick slid to the next slot for one picture, a thirtieth
of a second, just before the wheel closed: Radar Transparency was turned on instead. His weapon, which goes see-through with the cloak, had not
changed. A slot only brushed while letting go no longer counts: the one held before it is chosen, on the weapon wheel too.

**Even with the right cloak, they would have gone on shooting.** The game makes a cloaked player invisible, but whoever is already attacking keeps
aiming at his real position until about five seconds have passed without seeing him. New option, **Cloak loses enemies** (*Gameplay Assists*, second page,
off by default): when a cloak starts to work, the people attacking go looking for him at once, where he was. The same with Radar Transparency for the robots;
the turrets and the cameras already lost him at once. Anyone he bumps into still reacts. Build 2.0.48.

**The first try was not enough.** Still cloaked, Hiei- knocked out a soldier with the baton, and the two next to him shot at him. In the game, the victim
warns the others, and the warning gives them the exact position of the player: they were attacking again, for another five seconds. The first try only
acted at the moment the cloak was turned on; it now acts for as long as he is invisible. They are alarmed and search, as they should, but do not shoot at what they
cannot see, unless he touches them. Build 2.0.49.

![The same soldier, before and after the cloak](docs/screenshots/v2.1/cloak-before-after.jpg)

**Seen on Hiei-'s next recording:** under fire, he turns the cloak on, and the soldier stops at once ("he got away", he says). Later, still cloaked, he knocks out two
soldiers close to each other, one after the other, and nobody shoots at him. Bumped into, they turn round and move, but do not shoot:
kept that way, **checked by Hiei-**. A robot, with Radar Transparency: it stops
shooting when he vanishes, and kills him when he comes back in front of it. **Checked by Hiei-** too.

### Mission 4, the first part

**The first part of mission 4,** 54 minutes in two recordings, one picture every twenty seconds: the markers are right but for one, from the UNATCO HQ to the two
computers of the warehouse. Three more mistakes in the French dialogues, one of them made 22 times ("Et bien" for "Eh bien"), corrected in the build 2.0.46.

Hiei- saw what the pictures had not shown: after the talk with Manderley, no marker inside the UNATCO HQ, only once outside. That goal, going to the helipad, is
used by two missions, and the way out of the HQ was only known for the other one. Build 2.0.47, **checked by Hiei-**.

### The way back, at the end of mission 3

*(spoiler for mission 3)* With Anna Navarre dead, Hiei- had nothing telling him to go back to the helicopter: the goal about
Lebedev stayed open, and its marker showed the plane; and if he kills him, it closes, but nothing replaces it. The game has a radio message that closes that goal and gives the helicopter's, but it
did not play for him. The mod now plays it once out of the plane, and the marker follows. Build 2.0.45, **checked by Hiei-** in both cases, and with Anna alive, where
the game gives the goal itself and the mod stays out of it.

### The radar of the Human Revolution style, for free

In the other styles, the Radar option gives the whole radar at once. In the Human Revolution style, it did nothing: the radar is made of
seven augmentations, one point each. Hiei-, in the middle of his run, noticed that the first points all go there, so this style was
harder than the others for no good reason.

The option now works there too: it installs the seven augmentations, sonar included, and **gives back the points** already spent on them, in a game
in progress too. Turned off, it takes away what it gave, so the points cannot be won twice.

**The first try did nothing.** Hiei- had bought all seven, and his stock stayed at 3 points instead of 10. This style keeps its augmentations
in a class of its own, laid out differently: the mod read the list of the other styles, empty there. The name of an
augmentation left without its space had the same cause. Corrected in the build 2.0.43, **checked by Hiei-**, in his game in progress and in a new one.

### Cheats lost in a lift

| Before the lift | Upstairs |
|---|---|
| ![God Mode and Invisible are on](docs/screenshots/v2.1/cheats-lift-before.jpg) | ![Both are off](docs/screenshots/v2.1/cheats-lift-after.jpg) |

Hiei- takes a lift while testing, and his cheats are off upstairs. That lift leads to another map, and the game forgets God Mode, Ghost, Invisible
and Behind View each time the map changes. They now stay on until they are turned off, as Unlimited Ammo and Amphibious already
did. Build 2.0.42, **checked by Hiei-** with the same lift.

### A keypad with no code

Hiei- lost time on the airfield, in front of a door of the hangar (on Revision's maps only).

![The door of the hangar and its keypad](docs/screenshots/v2.1/hangar-keypad.jpg)

The makers of the map wrote `????` as its code. For the game, that means four random digits: they are written nowhere, and the
keypad could not be hacked either. He saw three ways out: give it a code that exists, switch it off, or make it hackable. The last one
was chosen: it takes as many multitools as the other door of the hangar, whose code can be found. Build 2.0.39, **checked by Hiei-** in game.

### Mission 3, played on Revision's maps

**Mission 3, nearly all of it,** in five recordings, close to two and a half hours, with the build 2.0.38. This time, one picture
every twenty seconds was watched: on all of those in game with a goal to reach, the marker was there, from one map to the next, the floor
and the distance following his moves. Three more mistakes in the French subtitles (plurals, and a misspelt word), fixed in the build 2.0.39.

### 509 sodas

With the bag full, Hiei- wondered how many sodas fit in one square: 10, and the game refuses the 11th even with free squares. No
technical reason, only a number in each item. His first idea was 99, then a doubt: are there even 99 medkits in the game? The maps
were counted, on the floor and in the crates, without what people carry:

| | The game's limit | Revision's maps | Original maps |
|---|---|---|---|
| Medkits | 15 | 111 | 66 |
| Multitools | 20 | 150 | 128 |
| Lockpicks | 20 | 74 | 55 |
| Bioelectric cells | 30 | 186 | 125 |
| Sodas | 10 | **509** | 198 |
| Forties | 10 | 341 | 177 |

So *Stacks of 99*, a new option, **off by default**: *Food* (with the drinks, and the cigarettes up to 50) or *All*. Turned off with 40
sodas, they stay, and the game takes no more until there are fewer than 10. Build 2.0.35, first test
in game: 99 soy foods in one square, and the 100th refused.

Two achievements ask to carry the maximum: *Infiltrator* (lockpicks and multitools) and *Ready for Action* (medkits and bioelectric
cells). The game compares with the limit, so *All* asked for 99 of each, when the maps only have 74 lockpicks. The mod now gives them
at the usual numbers, 20 and 20, 15 and 30, through the game's own function: still not after cheats (idea of Hiei-, build 2.0.38, *not
tested yet*).

![The bigger inventory in French, with 99 soy foods in one square](docs/screenshots/v2.1/stack-99-french.jpg)

### 56 squares instead of 30

The next idea of Hiei-'s, still for the same bag: *Bigger inventory*, a new option of Gameplay Assists, **off by default**. The game
has a mode where every weapon takes a single square, but a rifle as big as a soda did not appeal to him. So the items keep their
shape, and the squares get smaller: 7 x 8 of them in the same frame. Builds 2.0.30 to 2.0.35, all checked
in game: LT, picking up beyond 30 squares, swapping with the gamepad and the mouse, loading a save, going to another level.

| Without the option | With it |
|---|---|
| ![The usual inventory, 30 squares](docs/screenshots/v2.1/bag-30-french.jpg) | ![The same items in 56 squares](docs/screenshots/v2.1/bag-56-french.jpg) |

![The same inventory after LT](docs/screenshots/v2.1/bag-56-tidied-french.jpg)

*One press on LT, and half of the bag is free.*

- **The grid** is part of the game's background picture. The mod draws the picture around it, and the new grid with pieces of the old
  one: no new picture, and the colours still follow the theme.
- **The icons.** The game cuts an icon that is too big instead of making it smaller, so the mod draws the items itself. A count is now
  only a number, as "Count: 5" is wider than a square. With
  the bag full, these numbers were hard to read on bright icons, such as the boxes of weapon mods: they are now in the corner, with
  a black outline (build 2.0.31, checked in game). Some items then showed two bare numbers, the one at the top being their place in
  the belt: a count is now written "x7", and the number of the belt is white and in the opposite corner, at the top left
  (build 2.0.34, checked in game).

![The 56 squares full](docs/screenshots/v2.1/bag-56-full-french.jpg)

- **Thirty, everywhere.** The game remembers the taken squares in a list of 30, not one more. The mod keeps its own list of 64.
- **Turning it off** with more than 30 squares of items: the option first looks for a way to put everything in the small grid, and
  says no if there is none. Nothing is dropped.

![The option refuses to be turned off with a full bag](docs/screenshots/v2.1/bag-56-refused-french.jpg)

*"Too many items for 30 squares: drop some of them before turning it off."* With 28 squares left, it accepts, and puts everything
back in the small grid:

![Back to 30 squares, every item in place](docs/screenshots/v2.1/bag-back-to-30-french.jpg)

And a save made with the big inventory, loaded with the option off? Hiei- asked, then tried: the inventory stayed big, as
there were too many items, but the menu said *Off* with 56 squares in front of him, and it would have shrunk by itself later. The save
now decides: made with the big inventory, it turns the option back on, and only the player turns it off (build 2.0.37, checked
in game).

### An inventory that is less of a puzzle

Hiei- fought with his inventory during the whole second mission, and had to refuse sodas that would have helped him later. *Deus Ex*
looks for a free space of the right shape, and refuses the item if there is none, even with enough free squares here and there.
With the mouse, an item can be put down on another one to swap them. With the gamepad, the square only turned red: in a full
bag, almost nothing could be moved. In the build 2.0.29, checked in game:

- **Swap:** an item can be put down on others. They go where it was, or to the closest free place.
- **LT reorganizes** the grid: big items first, small ones in the holes. Nothing moves if it does not free a bigger space, and the
  belt stays as it is.
- The D-pad goes on while held when moving an item, and the R-stick click held drops the whole stack.
- **Automatic tidying**, a new option of Gameplay Assists, off by default: an item that does not fit is taken if reorganizing makes
  room for it. Tried first on 2,415 made-up bags where the item was refused with enough free squares: 2,412 could take it.

Hiei- then scattered everything on purpose, to test the option: 15 free squares, and an assault rifle that needs a place of 2 x 2.

| Without the option | With it |
|---|---|
| ![The scattered inventory](docs/screenshots/v2.1/inventory-before-french.jpg) | ![The inventory after picking everything up](docs/screenshots/v2.1/inventory-after-french.jpg) |
| ![The assault rifle is refused](docs/screenshots/v2.1/inventory-refused-french.jpg) | Not only the assault rifle: the sniper rifle, the sawed-off shotgun, the crossbow and a beer fit too |

![The second page of Gameplay Assists in French, now with six options](docs/screenshots/v2.1/gameplay-assists-2-tidying-french.jpg)

### Mission 2, played on Revision's maps

**The rest of mission 2, Hell's Kitchen and the warehouse district,** an hour and forty minutes with the build 2.0.26. The markers
are right again: main and secondary goals together, the way through other maps, the floor above or below. The dialogues seen in
the video were read, and 13 small French mistakes are corrected. Build 2.0.28, *to be checked*.

**The start of mission 2, Battery Park,** one hour recorded with the build 2.0.25. The markers are right from end to end: the
barrel, then the person to report to, then the way to the next map, with the triangle up or down when the goal is on another
floor. The dialogues of this video were all read too. One line corrected by the mod in the conversation was still the wrong one
in the Conversations page, which keeps the text of the game: the page is now corrected as well, conversations already recorded
included, checked in game with the build 2.0.29. A missing accent is also corrected.

![The Conversations page in French, with Billy's whole line](docs/screenshots/v2.1/conversations-billy-french.jpg)

### Reloading a full weapon

While starting the second mission, Hiei- wonders why the game lets you reload again and again without firing. It is the game
itself: it never looks at what is left in the weapon. It costs no ammo, only the time of the reload, and it is no help to know
whether the weapon is full. A new option of Gameplay Assists, off by default like the others, stops it: the button does nothing,
and a message says that the weapon is full. Build 2.0.25, checked in game with the gamepad, the keyboard and the mouse.

In a real fight, Hiei- presses B all the time, and the message keeps coming back. It is gone in the build 2.0.26, *to be
checked*: the button simply does nothing, as in other games. The message, for the record:

![The pistol in hand, and the message that it is already fully loaded, in French](docs/screenshots/v2.1/reload-full-french.jpg)

![The second page of Gameplay Assists in French, with the new option](docs/screenshots/v2.1/gameplay-assists-2-french.jpg)

### The boy of Battery Park

Hiei- asks if his dialogues, at the start of the second mission, had been checked. Not really: Claude had only seen a few of his
lines in a video, and had mixed him up with another boy of the same mission. All his texts have now been compared with the English
ones: nothing is missing, and only two small mistakes are corrected. One of them is in an answer of JC to choose, and the mod did
not correct the answers yet: it does now. Build 2.0.24, *to be checked*.

### The chapter screens in French

| Before | After |
|---|---|
| ![The loading screen of chapter I, in English](docs/screenshots/v2.1/chapter-english.jpg) | ![The same one in French](docs/screenshots/v2.1/chapter-french.jpg) |

An idea of Hiei-'s: each chapter starts with a loading screen, still in English in a French game. The title is not a text but
part of the picture, one for each of the 13 chapters. The English was erased and the French drawn in its place, in the colours of each
title. A first try used a similar font: Hiei- found its letters odd and harder to read. So they are now the real ones, cut out
of the 13 English titles, with only the accents added, and the same size in every chapter. "Chapitre" is made of the letters of
"Chapter", moved around. Several titles are quotes from the dialogues, so they stay close to the French ones.

They are in a file of their own, `DXCChapitresFR.utx`: Revision's is not changed, and a game in English, or without this file,
keeps the original screens. Build 2.0.23, the first two chapters seen in game. The file itself is not on GitHub yet.

There is no chapter VII or XIII: the original game skips these numbers, nothing is missing.

### Notes on the images

![The Images page, with a note written on the picture of the terrorist commander](docs/screenshots/v2.1/image-note-french.jpg)

The Images page of the datavault lets you write notes on the pictures, but it waits for a click of the mouse: with the gamepad,
Hiei- could only go from one image to the next. Now X shows a small frame, moved with the D-pad or the right stick, and A writes
the note there, with the virtual keyboard. D-pad left and right goes through the notes already there: A edits, Y deletes. A
note left empty goes away.

Build 2.0.18, where Hiei- wrote the one above, and found two mistakes. With no note selected, A shows or hides them all: the
legend always said "Show notes", even to hide them, and once hidden, A was gone, with no way to bring them back. Fixed in the
build 2.0.19.

Then he looked for a way to delete a note: it had to be selected first, and nothing said so, when the mouse can delete the last
one right away. Now the legend says how to choose a note, and Y is always there: it deletes the only note of the image, or, with
several, selects one first to show which one is going away. Build 2.0.20.

Then a false alarm: for a second note, the frame no longer moved. Hiei- was using the left stick, when only the D-pad and the right
stick worked. The build 2.0.21 had gone after another cause, the keys kept by the note just written, and only leaves a larger
frame and a precaution. But the left stick is the natural one to move something, so it works too since the build 2.0.22,
with which he wrote three notes in a row.

### Cheats, only once a game is started

To check the markers quickly, Hiei- turns on *Enable cheats* and *God mode* from the title screen, starts a game: no God mode.
Normal, but misleading: a cheat acts on the player of the current map, and the title screen has its own, replaced by a new
one when a game starts. His idea: block them there. On the title screen, the whole page now stays *Off* and greyed out, Weapons,
Items and Augs included. The first row can still be selected, only to read why. *Enable cheats* is remembered, and comes back in
the game. Build 2.0.17, **checked by Hiei-**.

### The whole story at once

Mission 2 was next, one level at a time as planned. Then Hiei- asked: why not all of them at once? Indeed: what draws and
follows the markers is the same code everywhere, and each goal has its own line in a list. Waiting for a test between
two levels only made him wait.

- All **126 goals** of the game now have a target, with the maps of Revision and with the original ones.
- When a goal is in another map, the marker shows the closest door on the way there, even with several maps to cross.
  Lifts, boats and helicopters count as doors.
- When a goal can be done at several places, the closest one is shown: the marker can move as you walk.
- A script now reads all the maps of the game and says where each marker goes, and what changed since the last time: a
  correction for one level cannot break another one unnoticed.

No list here of what is marked, not to spoil the story: Hiei- is in the middle of his run. Builds 2.0.15 and 2.0.16. **Only
mission 1 has been played with the markers.** The others come from the game's files: a marker may still point behind a wall
or at a closed door. They will be corrected level by level, along his run.

**Mission 1 again, to be sure.** As the code grew a lot, Hiei- played it once more with the build 2.0.17, in twelve minutes with
the cheats, and recorded it: same markers at the same places as in the night's video, and no slowdown. One looked wrong to him:
out of the statue, the headquarters are shown on the right, when the way goes round by the left. It is right: a marker shows
**where** the goal is, not the way to it, as in *Human Revolution*.

### One hour of video

Hiei- finishes mission 1 in one go, on the maps of Revision, on Medium, and records it: one hour, a single death, and **every
marker right** up to the boat. He only notices that Manderley's secretary talks strangely in French: her "Welcome to UNATCO
HQ" had moved into her next line.

| Before | After |
|---|---|
| ![Janice Reed, first line cut](docs/screenshots/v2.1/janice-before.jpg) | ![The same line, whole](docs/screenshots/v2.1/janice-after.jpg) |

The video was then watched, one picture every ten seconds, and showed other small things:

- Three more mistakes in the French dialogues: Paul, the terrorist commander, and JC in front of Anna Navarre.
- Messages in English whatever the language, written in the game's own code: "Head shot!", "Distance bonus!" and "You
  earned" are now translated.
- "XP - Next:", on the augmentations screen of the Human Revolution style, becomes "XP - Suiv.:". The whole word did not
  fit in the tab.
- A missing space in the French name of an augmentation. On December 31, with the build 2.0.39, Hiei- saw that it was still
  missing: the title on screen is now corrected itself, in the build 2.0.40, **checked by Hiei-**.

A few shortened French lines, later in the game, were completed too. Build 2.0.14, **checked by Hiei-** for the secretary,
the augmentations screen and the head shot; the others will be seen during the rest of his run.

### Missing dialogues, on Liberty Island

During his run, Hiei- notices that two people of the first level do not say everything in French. All the dialogues of the
game, nearly 2,000 conversations, were then compared with the English ones.

- **The arms dealer**, next to Filben: her 30.06 ammo for 300 credits and her advice, going in from the back, were missing.
  At the end of her conversation, the texts were two lines late on the voice with the original maps: "Attendez une minute" was
  shown while she said "I'd give you a break". Two lines, "Thanks" and the one about her dead brother, were nowhere.
- **Filben** did not say why he needs the commander alive. The author of the patch had already added it for the maps of
  Revision, but not for the original ones: his sentence is used. The key also was a "code".
- **Billy**, the boy of Battery Park, did not ask for food any more. Same thing: the sentence was in the maps of Revision only.

She is the only one of the whole game whose texts are shifted. As the same sentence can be right at one place and wrong at
another, the mod recognizes these lines by the number of the recorded voice. Build 2.0.12, **checked by Hiei-** on Liberty Island.

Her name, too: the French translation calls all the homeless people of the game "SDF", when the English version makes a
difference. She is now "Vagabonde" (Drifter Woman), the two Hobos are "Vagabond", and the four Homeless ones "Sans-abri". The
others, simply called Bum, stay "SDF". Build 2.0.13, checked for her.

![The arms dealer of Liberty Island, with her whole line in French](docs/screenshots/v2.1/dialogue-corrected.jpg)

### A limping camera

*Player Bob*, the camera going up and down while walking, was called "Claudication" in French, which means limping. Hiei-
wondered what it was. With the mod, it is "Balancement caméra". Build 2.0.11, checked.

![The Options page in French](docs/screenshots/v2.1/options-french.jpg)

### No more rain in French, a bug of Revision

Before pressing record, Hiei- turns *Weather Effects* on, comes back to the page: off. In French, the game writes "Vrai" and
"Faux" for true and false, and this row looks for the word "True". It always showed Off, and leaving the page with OK then
turned the rain off for real.

All the other options of Revision were checked, down to the engine: they understand both words. But the mod itself made the
same mistake twice: for the choice of the augmentation to replace at the medical bot, with the gamepad, and for a BioMod option
which hides the crosshair of scoped weapons. All fixed in the build 2.0.10. **Weather and medical
bot checked by Hiei-** (pictures below, in the BioMod style), the crosshair not yet.

| The medical bot asks which augmentation to replace | Replaced |
|---|---|
| ![Run Silent selected on the body, with A to replace and B to cancel](docs/screenshots/v2.1/medbot-replace.jpg) | ![Speed Enhancement installed in its place](docs/screenshots/v2.1/medbot-replaced.jpg) |

### Mistakes in the French dialogues

Hiei- starts his run of the game, in French, and sees mistakes in the intro: "un nouvelle ère", "la ville mythique sur la
Montage" (the City on the Hill had become an editing room)... Seven of them, already in the French files of the original
game. "Primary unit" had also become "première équipe", a team, when Page means one person. The mod corrects these lines when
they are shown, without touching the files of the translation. Mistakes found during the run can be added to the list. At first,
only the conversations were covered; since the build 2.0.14, so are the radio messages and the lines said in passing. Build 2.0.9, seen during the run.

### Invisible, without the cheat

On the title screen, Hiei- turned *Enable cheats* off, then on again: *Invisible* was already on (first picture). It was not the cheat. On the title screen and in the cutscenes, the game itself hides the player from
everyone, and the row of the Cheats page shows the player's real state. It is now off and greyed out there. Build 2.0.8,
checked by Hiei- on the title screen, with the cheats on and off.

| Before: *Invisible* already on, on the title screen | After |
|---|---|
| ![The Cheats page, Invisible on](docs/screenshots/v2.1/cheats-french.jpg) | ![The same page, Invisible off and greyed out](docs/screenshots/v2.1/cheats-french-2.0.8.jpg) |

### The mod in French

For his own run of the game, in French, Hiei- installed the French translation patch of Revision (by DXM). It only adds
language files, but the mod's own screens stayed in English in the middle. They are now translated: menus, descriptions,
messages, legends, wheels, radar and virtual keyboard, with the words of the official French version of *Deus Ex*, as
the patch does. It takes one more file, `DXController.frt`, which a game in English ignores.

| Before | After, with the French translation patch | The main menu, without the letters in brackets |
|---|---|---|
| ![The Gameplay Assists page in English](docs/screenshots/v2.0/gameplay-assists.jpg) | ![The same page in French](docs/screenshots/v2.1/gameplay-assists-french.jpg) | ![The main menu in French](docs/screenshots/v2.1/main-menu-french.jpg) |

- **The training.** The mod replaces the keyboard keys named by the instructors with the buttons of the gamepad, but it
  was looking for the English sentences. It now knows the French ones too. *Checked on the text files, not in game yet.*
- **Help texts cut.** The frame at the bottom of the menus holds two lines, and French needs more for some options, such
  as Gameplay Style. The frame now grows with the text.
- **A button over another one.** Seen by Hiei- on his screenshots: on both Gameplay Assists pages, Next Page or Back Page covered the
  "O" of OK. The patch calls Restore Defaults "Annuler changements" (cancel the changes): too long, and not what
  it does. With the mod, it becomes "Par défaut" in every menu, those of Revision included.
- **Letters in brackets.** "Difficile (H)", "Retour au jeu (B)": the underlined letter is the keyboard shortcut, and the
  patch adds it behind when the French word does not have it. "Charger (L)" even had two, and Hiei- noticed that
  Alt+C is the one that works: the L was a leftover. English has a few too, "Equip (U)". Hiei-: this is a gamepad
  mod, they can go, and without the mod the patch still shows them. The mod hides them in every menu,
  without touching the files of the patch; the shortcuts themselves should still work (*not checked*).

The first two are in the build 2.0.6, the last two in the 2.0.7. **Checked by Hiei-** in the menus, in French, with a clean log;
the training was played in French later (see above).

**Smaller things, along the way.** Two goals in sight side by side: the label of one goes to the left instead of covering
the icon of the other (*to be checked*). And the game now writes its log after a change of maps alone, or of New Vision,
not only after a change of style: checked.

### The mouse with two monitors

A bug of Revision, known for years, and left alone in v2.0: with two monitors, the Windows pointer slips onto the other
one, and the next click sends the game to the background. Revision reads the mouse directly, without bringing the pointer
back to the middle, and only locks it to the screen now and then. Windows removes that lock at each Alt+Tab. The mod now
puts it back when it is missing, in full screen only, and frees the mouse as soon as the game is no longer in front.

First test: half an hour with the gamepad and several Alt+Tab, no crash, and the log shows the lock put back eight
times. **Still to be tested with a mouse.**

### Mission 1, played again and again

Hiei- plays the level and records it, then the video is checked picture by picture. He knows mission 1 by heart by
now, so everything that will serve for the other levels is settled there.

| What went wrong | Now |
|---|---|
| With *UI Scaling*, the markers were huge | drawn smaller |
| Two markers close together covered each other | the labels are stacked |
| Markers under the radar, the messages or the belt | they stop next to them |
| Someone behind, while looking at the floor: the arrow pointed the wrong way | computed from the angles, checked against the radar |
| Two goals about Manderley: twice the same marker | only one |

A second run, on the whole mission, found more. Fixed in the build 2.0.1:

- **The wrong floor.** In the UNATCO HQ, Anna Navarre had a cross from Level 2, though she is on Level 1, and so did
  Manderley from the floor above him. It can be seen in the picture of the part below: S1 is Anna, and her cross should
  be a triangle. The floors of the HQ are close together, about 2 metres between Manderley and the break room, and the mod
  wanted 3. It also compared the middle of the bodies, and Manderley is sitting, on a platform. Now it compares
  the floor under each one, with heights read in Hiei-'s saves. **Checked** on a new visit of the HQ: no more
  wrong floor.
- **A label away from its icon.** Near the right edge, or next to a marker out of sight, a label could end up under
  another one. Those in sight are now placed first.
- **Over the weapon wheel.** The markers are now hidden while a wheel is open.
- The main menu shows the number of the test build, to be sure of which one is installed.

**With the original maps too.** Hiei- then played the mission on the maps of 2000: every marker and floor right, with the
same list. Anna's break room is one floor lower there, next to the meeting room, and her marker follows by itself.

### Where to go, as in Human Revolution

| Before | After |
|---|---|
| ![The UNATCO HQ, without markers](docs/screenshots/v2.1/markers-off.jpg) | ![The same place, with the goals on screen and on the radar](docs/screenshots/v2.1/markers-on.jpg) |

An idea of Hiei-'s, who does not know the game by heart: the goals of *Deus Ex* are only texts, and nothing shows
where they are. In *Human Revolution*, a marker does. *Objective markers*, on the second Gameplay Assists page, is
**off by default**, and works with the keyboard and mouse too.

- **Gold** for the primary goals (M1, M2...), **blue** for the secondary ones (S1, S2...), with the distance in
  metres. The numbers follow the list of the Goals screen, the newest goal first, so they **can change** along the way:
  Manderley goes from M1 to M3 when two new goals arrive, and back up when they are done.
- Two goals about the same person **become one marker**, with the number of the newest: Manderley again, to report to
  him and for the briefing. A primary and a secondary goal stay apart, as their colours differ.
- A **cross** on the same floor, a **triangle** when it is above or below.
- Out of sight, the marker slides along an oval around the crosshair, with a small arrow telling where to turn. The
  oval was measured on screenshots of Human Revolution.
- The radar shows the same icons.
- *All*, *Primary* only or *Secondary* only.

**How it finds the place.** The game's files say when each goal starts and ends, but not where it is. The mod
points at a character, an object or a door to another map, not at a fixed spot. So a marker follows someone who
walks away, and the same list works with the maps of Revision and with the original ones. At first the
goals were added one level at a time; since the build 2.0.16, the mod knows them all ([see above](#the-whole-story-at-once)).

## v2.0: third-person cover, radar, and everything since v1.5 finished

![Adam Jensen in Human Revolution and JC Denton in Revision with the mod, both in cover](docs/screenshots/v2.0/adam-and-jc.jpg)

Third public release, [revision-v2.0.0](https://github.com/davhuit/DXController-Revision/releases/tag/revision-v2.0.0).

Everything from v1.6 to v1.9 is finished here, along with a few new things. The `gameplay-assists` branch
has been merged into the main one. The options of the Gameplay Assists page are still all **off by
default**, and there are now thirteen of them, on two pages.

| Page 1 | Page 2 |
|---|---|
| ![The first Gameplay Assists page](docs/screenshots/v2.0/gameplay-assists.jpg) | ![The second page: what goes to the inventory](docs/screenshots/v2.0/gameplay-assists-2.jpg) |

**What changes since v1.5**

| | Before | In v2.0 |
|---|---|---|
| Aiming with the pad | by hand only | *Aim assist*, set weapon by weapon |
| Corners | no way to lean with the pad | D-pad left / right; *Third-person cover* to do it hidden, seen from the outside |
| Radar | Human Revolution style only | *Radar* in every style |
| Medkit, bioelectric cell | take it in hand, then use it | *Quick medkit and cell*: LB held, then X or Y |
| Items on the floor | one press each | *Walk over to pick up*: picked up by walking |
| Content of a broken crate | to pick up from the floor | *Loot broken crates*: straight to the inventory |
| Locked door, with its key | take the key ring in hand, unlock, then open | *Automatic keys*: opens directly |
| Weapon and augmentation wheels | LB and RB, fixed | *Swap wheels*: the other way round |
| Melee from behind | a narrow area of the back | *Melee back assist* |
| Start of the game | no stealth weapon to knock out with | *Start with a baton* |
| Sniper rifle and LAW | one zoom level | *Sniper zoom levels*: three |
| Scope and laser on the same weapon | the laser could not be reached with the pad | a tap on LT for the laser, hold for the scope |
| Right stick click in game | dropped the weapon | drops nothing; *Keep weapon in hand*: puts it away, or takes it back |
| Cheats | typed in the console | five pages of menus |

### Leaning around corners, from the mirror to Adam Jensen's cover

The idea, and the model to follow, are Hiei-'s. Here is how it went, step by step.

**1. Leaning.** The game can lean, but the pad had no button for it. Standing still, holding the D-pad left
or right for 0.2 s now leans; a short press still picks belt slot 2 or 3, and so does any press while
walking. It works crouched too, and does not depend on any option.

| Hidden | Leaning | With LT, the aim assist locks |
|---|---|---|
| ![First person, hidden behind the corner](docs/screenshots/v2.0/lean-hidden.jpg) | ![First person, leaning around the corner](docs/screenshots/v2.0/lean-out.jpg) | ![First person, leaning with the aim assist](docs/screenshots/v2.0/lean-lt.jpg) |

While testing it, Hiei- came across a mirror, and saw what JC looks like when he leans:

![JC leaning, seen in a mirror](docs/screenshots/v2.0/lean-mirror.jpg)

Hence his idea: switch to third person when leaning, as in Human Revolution.

**2. The camera goes behind him.** First version: only the camera goes past the corner and JC stays
hidden, but he faces the wall. It looked right, and missed: the shots still started from JC, so the darts
ended up in the wall.

| JC faces the wall | The darts of the crossbow, in the wall |
|---|---|
| ![Third person, JC faces the wall](docs/screenshots/v2.0/cover-facing-wall.jpg) | ![Three darts stuck in the wall in front of the player](docs/screenshots/v2.0/cover-darts-in-wall.jpg) |

Now the camera, the shots and the aim assist all start from the same point, next to JC.

**3. His back to the wall.** Hiei-'s idea again, after looking at Adam: JC turns his back to the wall, on
both sides. The compass turned with him; fixed.

| Right corner | Left corner |
|---|---|
| ![JC, back to the wall, right corner](docs/screenshots/v2.0/cover-right.jpg) | ![JC, back to the wall, left corner](docs/screenshots/v2.0/cover-left.jpg) |

**4. LT leans out for real.** Hidden, RT fires blind: the shot goes up to about 3° off the crosshair. With
LT, JC leans out and the aim assist locks, up to 30° from the crosshair. He can be seen then. The first
version stepped out 40 units, too far; it is now 20. The crosshair did not turn red on enemies there: the
game looked from JC's eyes, so into the wall. Fixed too.

![With LT, JC leans out and aims](docs/screenshots/v2.0/cover-right-lt.jpg)

**5. Crouched.** Forgotten until the last evening. The camera was so low that JC filled the screen; it
is now higher. His head may stick out above a low wall on screen: that is only the drawing, taller than the space
he really takes up, and guards only look at that space.

| Before | After, hidden | After, with LT |
|---|---|---|
| ![JC hides most of the screen](docs/screenshots/v2.0/cover-crouched-before.jpg) | ![Crouched, back to the wall](docs/screenshots/v2.0/cover-crouched.jpg) | ![Crouched, leaning out](docs/screenshots/v2.0/cover-crouched-lt.jpg) |

**6. From one side to the other.** Rolling the thumb quickly from left to right could be ignored: the D-pad may report the
new side before the old one is released. The view now changes sides at once.

**7. Walking away.** With the D-pad still held, JC left cover and the view stayed outside: you watched him walk. It now goes
back to first person as soon as he moves, and returns to cover if he stops with the D-pad still held. The view could also
stay outside after letting go of the D-pad in a menu; fixed too.

**Side by side with Human Revolution**

| Human Revolution | Deus Ex: Revision, with the mod |
|---|---|
| ![Adam in cover](docs/screenshots/v2.0/hr-cover.jpg) | ![JC in cover](docs/screenshots/v2.0/cover-right.jpg) |
| ![Adam shooting from cover](docs/screenshots/v2.0/hr-cover-shooting.jpg) | ![JC leaning out](docs/screenshots/v2.0/cover-right-lt.jpg) |
| ![Adam in cover, crouched](docs/screenshots/v2.0/hr-cover-crouched.jpg) | ![JC in cover, crouched, on Liberty Island](docs/screenshots/v2.0/cover-crouched-liberty-island.jpg) |

It became the **Third-person cover** option. With it off, leaning stays in first person. Moving from one
cover to the next, as Adam does, was left out on purpose.

### Radar

Revision has a radar, for the Human Revolution style only. The first try was to show it in the other
styles: hard to read, and Hiei- did not like its sonar mode, which shows everyone through walls. So it was
drawn again, after pictures he took in the real Human Revolution: allies, calm, searching, attacking.

![The radar of Human Revolution: allies, calm, searching, attacking](docs/screenshots/v2.0/radar-hr.jpg)

![The mod's radar: one enemy searching, then four attacking](docs/screenshots/v2.0/radar-revision.jpg)

- The player is yellow, allies green, enemies grey, orange when they search (ALARMED) and red when they
  attack (HOSTILE). The arrows point where people look.
- It shows people on the same floor that the player has already seen, for a minute. Those who are after the
  player are always there, even from the next room. Range: about 45 m to the sides, 30 m ahead.
- In the big room under the Statue, a guard in plain sight seemed to be missing: he was stuck to the edge of a
  frame that was too small. The range and the frame were made larger, and an enemy close by no longer hides
  under the player's arrow.
- The red arrows that show where shots come from are now under the radar.
- **Cameras and turrets** (Hiei-'s idea, who found their icons in a video of Human Revolution): a ring with the
  lens sticking out for a camera, a body with two barrels for a turret, turned where they look. Grey when calm.
  A camera is orange while it sees the player, and red once the alarm rings. A turret is red when it aims at him,
  and green when it was turned against the others. Those that are off are not shown.
- In the Human Revolution style, this radar replaces Revision's (Hiei-'s idea too), and nothing is free: range, colours,
  cameras and turrets, memory and sonar still have to be bought as augmentations. At first, the option had four choices
  there, Revision's own look among them. At the last tests, Hiei- found that too much: only ours is left, without anything to
  turn on, and the option is greyed out in that style. The calm ones stay for 30 seconds
  instead of 10, and 60 instead of 20 with the memory augmentation: with the game's own values, this style was harder
  than the others. Fully upgraded, the memory is now the same as in the other styles, and the icon of that augmentation
  says 1:00 instead of 0:20. The descriptions of three radar augmentations also say what the game does not: the other
  floors are darker, what the colours mean, and how long the memory lasts.

| Before | After |
|---|---|
| ![The radar augmentations of the Human Revolution style: the memory one says 0:20](docs/screenshots/v2.0/radar-memory-before.jpg) | ![The same screen: it now says 1:00](docs/screenshots/v2.0/radar-memory-after.jpg) |

![The descriptions of the three augmentations, with the lines added by the mod](docs/screenshots/v2.0/radar-descriptions.jpg)

| First size | Final size |
|---|---|
| ![In cover, with the first, smaller radar](docs/screenshots/v2.0/radar-first-frame.jpg) | ![The final radar, with one enemy searching](docs/screenshots/v2.0/radar-alarmed.jpg) |

Four enemies around, four arrows (one of them is on the stairs, on the left):

![Four enemies and four red arrows on the radar](docs/screenshots/v2.0/radar-hostile.jpg)

A camera sees the player (orange), then the alarm rings and the turret aims at him (red). Last, from a security
computer, the camera is off and the turret on his side (green):

![On the radar: a camera in orange, then the camera and the turret in red, then the turret in green](docs/screenshots/v2.0/radar-camera-turret.jpg)

### Quick medkit and cell

With the weapon wheel open (LB held), **X** uses a medkit and **Y** a bioelectric cell, and the weapon stays in
hand. The legend under the wheel shows how many are left. Picking one of them on the wheel uses it too.

### Swap wheels

Asked for by a player of the original mod, and passed on by Hiei-. With this option, **LB** opens the
augmentation wheel and **RB** the weapon wheel. *Quick medkit and cell* follows the weapon wheel: RB held, then X or
Y. Only the wheels change: in the menus, LB and RB still switch tabs. Tested by Hiei- in the Vanilla style,
switching it in the middle of a game too.

### Keep weapon in hand

In the original game, the use button (right click, X on the pad) puts the item in hand away when nothing is
highlighted. Hiei- kept mashing X to pick things up, missed them, and ended up with empty hands. With this option,
X only picks up and uses, and still puts down a body or a crate. A click of the **right stick** puts the weapon away,
and a second click takes it back. With LT held, that click still opens the added scope. Pad only: the
mouse has not changed.

### Walk over to pick up

Hiei- was still missing items, and his first idea was to hold X to pick up everything. The first try asked to aim at each
item: impossible, as X and the right stick are under the same thumb. The second one took everything in front of the player,
and worked, once this was found: when the game gets a button press, it reports the button as released on the next frame,
even if it is still held.

Then he had a better idea, with no button at all: walk over an item on the floor, or right up to it, and it is picked up,
as in other shooters. It replaces the first one.

- Not what is on a table: X, as before. Bodies still have to be searched.
- What the player has just dropped does not come straight back.
- What belongs to someone is left alone, so as not to steal by accident.
- Revision's own Item Refusal menu applies: tick the sodas there, and they stay on the floor.
- With no room left, the game's message shows once, not again and again.

It also works with keyboard and mouse.

### Loot broken crates

Hiei-'s idea: break a crate, and what was inside goes straight to the inventory. The first plan was melee weapons only.
Not everyone carries one, so any weapon now works, as long as the crate is within reach, at the distance where items
can be picked up (about 2 m). Broken from farther away, it leaves its content on the floor. The game's own rules and
messages apply: inventory full, too much ammo... and the item then stays on the floor too. What was already lying next
to the crate is not touched. It also works with keyboard and mouse.

Items set to False in Revision's Item Refusal menu stay on the floor, even if you already have one: the game would have
added it to the others. Hiei- checked it by refusing everything at once.

### Strict Item Refusal, and a second page

Hiei- had told Revision to refuse the sodas. The first press on X says that the Soda is refused, the second one takes it:
"that's silly". With the *Strict Item Refusal* option, X never takes it, however many times it is pressed, and a refused item
stays on the floor when a body is searched, even if you already carry one. The message changes too: the game's own says to
try again, and names the wrong menu.

![Five presses on the Soda, five on the Candy Bar: both still on the desk](docs/screenshots/v2.0/strict-refusal.jpg)

The Gameplay Assists page was full, with twelve lines. A second page was needed, and it also leaves room for later: *Walk
over to pick up*, *Loot broken crates* and this one are there, since all three are about what goes to the inventory. LB / RB
change pages. Restore Defaults first acted on its own page only; "in my head, it restores everything", said Hiei-. It now
turns the thirteen options off at once, from either page.

### Automatic keys

Hiei- had the key, pressed X on the door, and it stayed locked: the game wants the key ring in hand first. With this
option, the door is unlocked and opened with one press if its key is on the ring, weapon in hand. The rules are the
game's own: doors that only open from the other side, or have no key, do not change. The key ring still has its use, to
lock a door again and to see the list of keys. It also works with keyboard and mouse.

### Aim assist: every weapon has its own settings

In v1.7 the distance was nearly the same for all weapons. Each one has now been tested in the game: how far it can
hit by hand gives how far LT locks. The table and the measures are on the [aim assist page](AIM-ASSIST.md).

- **Melee weapons** lock farther than they reach, on purpose: to run at an enemy, circle around him, or catch
  one who runs away.
- **No aim assist** with the sniper rifle, the LAW and the grenades. One was tried for grenades, with the
  arc computed for the distance: they bounced off the enemy and came back about 3 m. The way they fly was not
  touched.
- **Still no leading** of moving targets: with slow projectiles (darts, knives, rockets), aiming ahead is up to
  the player. Hiei- found that anything else would be too easy.
- All the temporary test messages and measures are gone.

### Scope, laser, right stick

- A weapon with both a scope and a laser: the laser could not be turned on with the pad (in v1.5 too). A tap on
  LT now does it.
- Scope added to a weapon, with the aim assist on: LT locks without zooming, a click of the right stick opens or
  closes the scope while LT is held.
- **The right stick click no longer drops the weapon in game**, to avoid losing it by mistake. This was an
  addition of this port. It still drops the selected item in the inventory. The *Keep weapon in hand* option, above, gives it another use.
- The LAW has the same three zoom levels as the sniper rifle.

### Inventory

When applying a weapon mod, the selection could go to hidden ammo buttons, and the frame ended up outside the
grid (in v1.5 too). Fixed, and the D-pad now only moves between the weapons that can take the mod, in green.

| On a pistol that cannot take the scope | Then outside the grid |
|---|---|
| ![The frame is on a weapon that is not green](docs/screenshots/v2.0/inventory-before-1.jpg) | ![The frame is outside the inventory grid](docs/screenshots/v2.0/inventory-before-2.jpg) |

The **key ring** and the **ammo box**, at the bottom right, could only be clicked with the mouse. They are now at
the end of the grid: right goes to the key ring, then to the ammo box, then back to the grid. The right stick
scrolls the list, and **A** hides or shows the descriptions of the ammo.

### A more forgiving frame on small items

At the very start of the training, a tiny key lies on a table next to a lamp, and Hiei- asked for a slightly larger area
around things that small, as long as it breaks nothing. With the gamepad, keys, multitools, lockpicks, ammo and the like
are now selected when aiming up to about 13 cm beside them. The frame keeps the size of the item, and still shows what X
will take. The game chooses first: a person, a door, a button, a computer or an item right under the crosshair keeps the
priority. Of several items side by side, the nearest to the crosshair wins. Nothing changes with the mouse.

It was 6 cm at first. At the UNATCO HQ, the key on the desk of Manderley's secretary was still missed by a hair, so
Hiei- had it widened.

| 6 cm | 13 cm |
|---|---|
| ![The crosshair beside the key: nothing is selected](docs/screenshots/v2.0/small-items-before.jpg) | ![The crosshair just as far from the key: it is selected](docs/screenshots/v2.0/small-items-after.jpg) |

### Three zoom levels for the binoculars

Hiei- opened the binoculars at the UNATCO HQ and found a single zoom, as in the original game. *Sniper zoom levels* now covers
them too, with the same D-pad up / down (or mouse wheel) and the same legend. The sniper rifle starts from weaker levels, up to the
game's own zoom. The binoculars do the opposite: they open with the game's zoom, then go about two and three times closer.

| Level 1, the game's own | Level 2 | Level 3 |
|---|---|---|
| ![A corridor seen through the binoculars, the door at the end is small](docs/screenshots/v2.0/binoculars-zoom-1.jpg) | ![The same door, twice as large](docs/screenshots/v2.0/binoculars-zoom-2.jpg) | ![The same door, almost three times as large](docs/screenshots/v2.0/binoculars-zoom-3.jpg) |

Seen in the code on the way: with *Third-person cover*, opening the binoculars at the corner of a wall could have switched
to the outside view. They now keep the first-person view, like the scopes.

### The sniper zoom, while the view sways

In BioMod, Hiei- found the sniper zoom gone after taking damage, while the view was swaying; it came back afterwards.
Gas, poison and alcohol narrow the field of view, and there the game writes it again at every frame, over the zoom of the
scope. Revision fixed that in Normal and HumanRev, but not in BioMod, Shifter and Vanilla. With Sniper zoom levels on, the
mod now keeps the zoom in every style; off, those three behave as before. Tested by Hiei- in BioMod and Vanilla.

Found on the way: in Shifter, and in BioMod with its Tracking augmentation turned off in the options, the Targeting augmentation
has a zoom of its own, and the scope opened with that one: straight to the strongest at the last level, sometimes without
its black frame. The three levels now come first there too. Tested in Shifter.

### The wheel also puts away, and turns off

In Biomod, the Tech Goggles, the Thermoptic Camo and the armours leave the hand as soon as they are on, and the game does
not take them back until they are off: only the inventory could turn them off. Choosing one in the wheel while it is on
now turns it off, in hand or not, in every style but Vanilla, where the original game does not allow it.

Then Hiei- tried to put his HazMat suit away with the wheel, and nothing happened: the game ignores an item that is
already in hand. His idea: the same as the augmentations, where choosing an active one turns it off. Choosing the weapon
or the item in hand now puts it away, and the centre of the wheel says what will happen: *PUT AWAY* or *TURN OFF*.

### Known logins on the computers

With its Password Manager option, Revision lists on the left of the login screen the accounts found in your notes. It does not
type them: you had to click on the line with the mouse, and the gamepad could not reach that list. X now fills in both fields
and goes to Login, so X then A is enough; X again takes the next account. The ATMs work the same way. Found in front of a
camera on Liberty Island, with 4 seconds before the alarm: not the time to type "smashthestate" letter by letter.

| Before | After X |
|---|---|
| ![Empty fields, the list on the left out of reach](docs/screenshots/v2.0/known-login-before.jpg) | ![Both fields filled in, Login selected](docs/screenshots/v2.0/known-login-after.jpg) |

Later, on Alex Jacobson's computer at the UNATCO HQ, with three known accounts, Hiei- went in with the first one, came back
with B, and the list was gone: he had to leave the computer and use it again. A slip in Revision, which closes the list when you
log in and, on the way back, only brings back the hack window. The list now comes back too, and X goes on with the next
account, so that you can visit them all in a row.

### On a new installation

Hiei- installed the mod on another PC, connected to a TV, to check that the text can be read from a distance. He found
a bug that could not be seen on his own PC, where the settings have existed since the first days of the project: on the
very first launch, the Controller page showed zeros everywhere. The sticks worked, but changing a single row saved all
the zeros, and only Restore Defaults repaired them. In v1.5 too. The right values are now there from the start, and
settings damaged that way are repaired by themselves.

The installation is also easier (his idea): `DXController-On.bat` changes the ini files for the player, and
`DXController-Off.bat` puts them back. The manual way still works.

### The mod's version in the main menu

An idea of Hiei-'s: `DXController-Revision v2.00`, at the bottom of the main menu, below the version of Revision. It shows at
once that the mod is installed, and which version, for a bug report for example.

![The mod's version at the bottom of the main menu](docs/screenshots/v2.0/menu-version.jpg)

### Start in the menus

In every screen with an OK button (options, controller, Biomod and Shifter, HDTP, Revision, keyboard...), **Start** now
presses it: it saves, and goes back one screen (Hiei-'s idea). In game, Start used to close all the menus at once from
there; Back still does. Screens without an OK button, such as Load Game, did not change.

### The list of saves

The D-pad was the only way through Load Game and Save Game, one save at a time. With 80 saves, that is long, and Hiei- asked
why the right stick did nothing there. First version: the stick scrolled the list, without changing the selected save. No use,
he said, and he was right. It now goes from save to save, faster when pushed further, and LT / RT move by page.

Then LT / RT did nothing any more. They worked in the main menu, but not in a menu opened during a game: the mod held the
triggers back there, so that the weapon does not fire during the pause. The long lists, such as Item Refusal, promised
LT / RT in their legend and never got them in game. The triggers now reach the menu, and only the menu.

### Brightness with the D-pad

In Display, Brightness, it often took two presses of the D-pad to move the slider by one step (found by Hiei-). Revision
reloads all the textures at each step, and a quick press during that freeze was lost; the keyboard's are kept. They are now
reloaded once, a second after the last step, which is also smoother with the keyboard and the mouse. In a level, the
freeze is longer, so a message says when to wait.

![The Brightness page in a level, with a large PLEASE WAIT message](docs/screenshots/v2.0/brightness-wait.jpg)

### The training, with the gamepad

Hiei- played the training with the pad, and the instructors kept naming the keys of the keyboard and the mouse buttons.
With the gamepad in use, the text on screen now names its buttons: *"Open the door by pressing the X button"*, the RB
button for the light, the LT button for the scope... The voices are those of the game and still say "right mouse button".
Nothing changes with the keyboard and the mouse, nor in the other languages.

LT also did nothing at the shooting range, the first place where a player tries it: the targets are panes of glass on a
rail, not characters. The aim assist now locks on them, and a flick of the right stick goes to the next one. Only on
those: no door or window can be locked. The range of the UNATCO headquarters has the same targets.

Then came the room of the mines. A LAM on a wall beeps as soon as someone comes close, and leaves a few seconds to disarm
it: with a stick, aiming at something that small under pressure is hard. LT now turns to the mines set on the walls, up
to 12 m, with any weapon the aim assist works with or with empty hands, and stays on them while the player walks up. The
rest is up to him: the X button to disarm it, X again to take it, and the time left is the same. An enemy always comes
first, and the player's own mines are ignored. Hiei-'s verdict: not a single miss.
With the aim assist on, the instructor of that room now says so too: *"Hold the LT button to lock your aim on a LAM"*.

### Subtitles of the intro

Revision has a *UI Scaling* option, but always shows the intro at the smallest size: tiny subtitles, even close to
the screen. They are now scaled with the resolution, twice as large in 1920x1080, whatever the option says. The menus and
the game do not change.

| Before | After |
|---|---|
| ![The intro, with small subtitles](docs/screenshots/v2.0/intro-subtitles-before.jpg) | ![The same scene, with subtitles twice as large](docs/screenshots/v2.0/intro-subtitles-after.jpg) |

The long ones also have a margin on each side, and Hiei- chose himself where eight of them go to the next line, in
English. In the other languages, the game does it.

| Cut by the game | Cut by hand |
|---|---|
| ![Two subtitles with the end of the sentence on the second line](docs/screenshots/v2.0/intro-lines-before.jpg) | ![The same two, cut after a comma and a full stop](docs/screenshots/v2.0/intro-lines-after.jpg) |

### Shooting with RT held

- When a clip was empty, the weapon reloaded by itself, then waited for RT to be pressed again. If RT is still
  held, it now goes on shooting.
- With a grenade in hand, holding RT threw all of them, one after the other. It is now one grenade each time.

The game does the same with the mouse, where nothing was changed.

### Two bugs of the game: New Game, and items on top of each other

**Items of the previous game.** Hiei- started a new game from a game in progress, and found the items of the old one
in his inventory: three pistols, three prods, three batons, and the sniper rifle. The game empties the inventory, but
keeps links to the last weapon held. They go along to the next map, and that weapon takes with it everything that comes
after it in the inventory. With empty hands, nothing happens, which is why it is easy to miss. He then tried without
the mod, weapon in hand: the bug is in Revision, **and in the original Deus Ex too**. With the mod, those links are
cleared. Always on, no option. All that testing ended up fixing a bug of the original game, from 2000.

**Items on top of each other.** The game places the starting items without marking their squares as taken: the next
ones could land on the same squares, with or without the mod. In Hiei-'s saves, the baton was on the pistol, and a soda
on the prod. The squares are now marked.

### Gameplay Style and Map Type, changed together

Hiei- went from Shifter to HumanRev and from the Vanilla maps to the Revision ones in one go, restarted, and was still in
Shifter. It had happened to him the day before, and he had blamed himself. It is a bug of Revision, with or without the
mod: each of the two settings rewrites the whole list of the game's folders with the old value of the other one, and
each has its own Restart message. One of the two changes was lost. They are now saved together, with a single message.
Changing only one works as before.

Going back and forth between the Revision and Revision 2 maps also added the same folder to that list each time. Fixed
too.

### The log after a Restart

After a change of style, the game restarted without any log: it had to be started a second time. Revision starts the new game
before the old one has let go of `Revision.log`, and the new one cannot open it. The new game now writes to a file of its
own, `Revision-restart1.log`, `2` or `3` in turn. Hiei- found starting the game twice annoying, and he was right: the
advice is gone from the README too.

### Restore Defaults

"You know that Restore Defaults is weird in this menu?" (Hiei-). It was: on the Options screen, seven rows out of nine
were wrong. Gameplay Style and Map Type did not move. Weapon Auto-Reload, Crosshairs and Player Bob went back to the
last saved setting instead of the default. New Game Plus and Weather Effects went Off, although they are On in a new
installation. Every row now gets the value of a new installation, and nothing is saved before OK.

Eleven rows of other screens had the same kind of problem, and are fixed too: Always Run, Toggle Crouch, Invert Mouse,
Handedness, Inverted Spydrone View, Keypad Layout, the date format, UI Scaling, New Vision, the field of view and
Soundtrack.

### HDTP: None means off

To play with the original graphics, Hiei- set Global to None in HDTP Options, and every line below still said True. HDTP was
really off: with None or All, the game ignores the other lines, and only reads them with Custom. But nothing on the screen said so.
On the six pages, they now show what applies, False with None and True with All, greyed out. The choices made line
by line are kept, and come back with Custom.

### Item Refusal, and a crash

Hiei- had no room left for an augmentation canister, went to Item Refusal to leave the sodas on the floor, and the game
crashed. Every time. The button closes its own page to open the next one, but does not tell the game that the click has been
handled: the game goes on looking for a window to handle it, from one that no longer exists. Lay-D Denton Settings has the
same mistake; they are the only two in all of Revision's menus. Both are fixed.

### The baton that vanished in the sea

Hiei- came out of the water around Liberty Island without his baton. Nothing in the code could break it or take it away, and
the mystery lasted two hours, until he saw it fall on a desk as he left the game with Alt+Tab. Revision binds Tab to "drop the
item in hand", so Alt+Tab drops it, and in the sea, it sinks. Tab is now ignored while Alt is held. Tab alone still works.

**Not quite over**: during the keyboard and mouse tests, Alt+Tab threw his sniper rifle, every time. The fix relied on the
game having seen Alt go down, and it does not always. `DXCRev.dll` now asks Windows instead: Tab is ignored while Alt or
the Windows key is really held, while the game is not in front, and just after coming back. Hiei- tried again several times:
the rifle stays in hand, Tab alone still drops it, and the gamepad still answers afterwards.

### The same bulletin, several times in the notes

At the UNATCO HQ, Hiei- noticed that the same text could be added to the datavault several times. Revision greys the button
out after a click, but selecting another line and coming back turns it on again. For the emails, the game checks that the note
does not exist yet; for the bulletins, it does not, and adds one more. The mod now looks in the notes: if the text is already
there, the button stays grey and "Datavault" leaves the legend, for the emails too, and with the mouse as well.

![A bulletin already in the notes: the button is grey, and the legend no longer offers it](docs/screenshots/v2.0/bulletin-already-added.jpg)

### Left and right in the Yes / No messages

In every message with two buttons, the D-pad was the wrong way round: right to go to the button on the left, and left
for the one on the right. Always so, since v1.0; Hiei- noticed it with Restart and Revert. It now goes to the button on
that side.

### Cheats, done again

Hiei- went through the list of every console command and picked what stays. The page has 12 lines, and three
buttons at the bottom, on **Y**, **X** and **RB**:

| Cheats | Weapons | Items | Augs |
|---|---|---|---|
| ![The Cheats page](docs/screenshots/v2.0/cheats.jpg) | ![The Weapons page](docs/screenshots/v2.0/cheats-weapons.jpg) | ![The Items page](docs/screenshots/v2.0/cheats-items.jpg) | ![The Augmentations page](docs/screenshots/v2.0/cheats-augs.jpg) |

- **New on the main page**: Amphibious, Third-person view, Skill points, Go to a level (the list of the story
  levels; the game's own needs a mouse) and Survival wave.
- **Weapons**: the 24 weapons and the 8 weapon mods.
- **Items**: all the keys of the level, all the images, 12 items, the special ammo (Full ammo only fills the types
  already carried), and a few things for fun.
- **Augs**: every augmentation of the current style, one by one. Right adds it and raises its level, left lowers
  it and removes it.
- **Removed**: Heal and recharge (the medkits and bioelectric cells of the Items page do it) and Spawn an enemy.

Hiei- tested them all in the Normal style, one by one: each cheat, each weapon, each item, each augmentation. That is how he saw that EMP
Shield had one box too few in the game's Augs screen. Synthetic Heart lends a level to the others, even to some that
are not installed yet, and removing it with the cheat did not take that level back. Fixed.

**Good to know**: the "CHEATS ENABLED" mark in the list of saves is Revision's own. It only says that Enable cheats was On when the
game was saved, even if no cheat was used; the Gameplay Assists have nothing to do with it. What blocks the achievements
is using a cheat.

**Fixed**: in the main menu, the Cheats page showed Enable cheats Off even when it was On, and it was On again once in a game.
It now shows the real setting everywhere (seen by Hiei-).

What only exists in another style, such as the augmentations of HumanRev, was not tested one by one: the few he tried
work, and the others go through the same code.

### Vanilla, once more

The script that compares the mod with the five styles found a function missing in Vanilla, in the crosshair of
the third-person cover. The mod would not have loaded there. Rewritten without it before anyone ran into it. Hiei- then
tried the wheels, the third-person cover and saving in each of the five styles.

### One last crash, and the legend

Before the release, Hiei- installed the mod again from the zip, on a Revision with its original settings, like a new player.
Two things came out of it.

**A crash in HDTP Options.** RB on the first page, and a "General protection fault". Never seen before, and now almost every
time. The first suspect was the legend, changed a few minutes earlier: he went back to the version before, and it crashed too.
Then with the mouse, without the gamepad at all.

- Cause: on Next Page, the page closes itself, *then* asks for the next one through one of its own variables. The engine frees
  a window as soon as it closes, so the page was reading memory that was no longer its own. Most of the time the old value was
  still there, and nothing showed. It is a bug of Revision, on the six HDTP pages and the two Revision Settings pages.
- With the mod, the main window, which never closes, now turns these pages. Hiei- went round the HDTP pages with the
  mouse, the keyboard and the gamepad: no more crash.

**The legend over the buttons.** Hiei- plays with small menus. With the original settings of Revision, they are twice as large in
1920x1080, and the legend covered the buttons of the longest pages. It now goes to the first free place: under the menu,
just above its buttons, between them, to its right, or at the top, next to the title.

| Before | After |
|---|---|
| ![The legend covers Restore Defaults, Next Page and OK](docs/screenshots/v2.0/legend-before.jpg) | ![The legend above the buttons](docs/screenshots/v2.0/legend-after.jpg) |

Hiei- then went through the menus again, with the mouse and the gamepad in turn, Survival included: about 200 screens, no crash.
On the Cheats pages, the rows are now a little closer, to make room for it there too. Last run on the final version, with the
large menus: the statue, the HQ and Battery Park, clean log.

## v1.9 (no release): the Cheats page

To test without typing in the console (Hiei-'s request), a **Cheats** button at the bottom of the
Gameplay Assists page opens a page of 12 lines: Enable cheats (the other lines are greyed out while it
is off), Ghost, Invisible, God mode, Unlimited ammo, Full ammo, All items, Heal and recharge, All
skills, All augmentations, Credits, Spawn an enemy.

- **Weapons** sub-page: the 24 weapons, on two pages (LB/RB), each one straight into the inventory, or
  on the floor if the inventory is full.
- **Y** goes from the Controller page to Gameplay Assists, then to Cheats; the legend shows it.
- The game turned Enable cheats back off when a save was loaded. It now stays on.
- As with the console, using a cheat blocks the achievements for the current game (Revision's own rule).

The page stays in the mod; which lines are kept will be decided for the final version.

## v1.8 (no release): the Gameplay Assists page

All these changes are now options, on a new page: Settings > Controller > **Gameplay Assists**. They are
all off by default. The melee back assist and the baton also work with keyboard and mouse.

## v1.7 (no release): aim assist

With the pad, holding **LT** moves the crosshair to the torso of the target closest to it (enemies
first, then allies and civilians) in 0.12 s, then follows it. The right stick stays free, to aim at the
head for example. A short press on LT still turns the laser sight on, as before. The weapons themselves
are not changed: spread, damage and recoil are the game's. The settings of each weapon are on the
[aim assist page](AIM-ASSIST.md).

How it got there:

- **Following**: at first a single jump onto the target; a running target left the crosshair at once.
  The crosshair now follows it fully while LT is held.
- **Lock angle**: 30° to the side locked targets that were too far off. Now 12° for enemies (20° when
  they are closer than 5 m) and 8° for allies and civilians (first 14°).
- **The lock dropped after two or three shots**: each shot raises the view, and the game never brings it
  down. The aim assist took that for the player looking elsewhere. The crosshair now comes back after
  each shot, in 0.15 s, and only walls and doors hide a target.
- **Assault rifle**: in a burst, the crosshair stayed above the enemy, and stayed up when the target
  died. Fixed. Coming back in 0.05 s left about 1° of climb, too easy; 0.08 s leaves about 1.5°.
- **Sawed-off shotgun**: when a shot killed the target, the crosshair stayed up. After the target dies,
  while LT is held, it now comes back down.
- **Assault shotgun**: it was left with almost no recoil. Now the kick is free for 0.20 s after each
  shell, then the crosshair comes back in 0.07 s. Tried before: 0.15 s (too soft), 0.25 s and 0.04 s
  (coming back too abruptly).
- **Next target**: a click of the right stick was ruled out (it drops the weapon). A flick of the right
  stick to the left or right now picks the closest target on that side, up to 60°. At first it never
  went from an enemy to an ally; Hiei- found that realistic, so it is allowed.
- **Sniper rifle**: no aim assist, on purpose: aiming through the scope is easy enough.

During the tests, temporary messages show each hit or miss with its distance, and the recoil is
measured in the log. They will be removed before the release.

**Revision bug fixed**: the weapon in hand could become invisible, while still firing. Gas, poison and
alcohol narrow the field of view; if the game saved its settings during the effect (some option pages,
a quick load, a level change), it saved that narrower view, and the engine stopped drawing the weapon,
even after a restart. The mod now repairs the saved value, and the weapon also stays visible during
the gas.

## v1.6 (no release): stealth melee, a baton from the start, sniper zoom levels

**Melee back assist** (Hiei-'s idea, inspired by the takedowns of Deus Ex: Human Revolution). In the
base game, a melee hit from behind only counts as a torso hit in a narrow area of the back (the middle
third, above the waist), so sneaking up on someone often ends with a hit on an arm and an alarm. Now,
with a small melee weapon (baton, knife, crowbar, riot prod; not the swords), from behind, on someone
who has not noticed the player:

- arms, legs and torso count as the torso, +5 %; the head stays the head, +5 %;
- not on bosses (Anna, Gunther, Simons), robots, animals or invulnerable characters;
- it also works with keyboard and mouse.

With the baton in Normal, that makes 98 on the torso and 147 on the head. A `BackHitDebug` console
command shows each hit.

**Start with a baton**: a new game starts with the baton in the inventory. First try: it never reached
the belt, because the item was flagged as already being in the belt (`bInObjectBelt`); removing that
line fixed it.

**Sniper zoom levels**: the sniper rifle only had one zoom, at the maximum. It now has three, about x3,
x4.5 and x9, on the D-pad up/down or the mouse wheel. Each new aim starts at the weakest level, and
reloading while still aiming keeps the level.

## After v1.5.0: gameplay assists

The next versions are built on the `gameplay-assists` branch, without a release until the final one.
Everything in them is **off by default**. The guideline: what a console port of the PC game could have had.

## Multiplayer: tried, then dropped

Tested after v1.5.0 on two PCs over a local network (LAN Game, Deathmatch), to see what supporting
multiplayer would take. The two games find each other and the map loads, but:

- **Player with the mod, server without it**: disconnected on arrival, back to the main menu. The log
  says "Invalid RootWindow class, forcing disconnect". The server compares the player's interface
  (root window) and console classes with its own, and the mod replaces both. This is Revision's
  protection against modified clients, so the mod will not try to get around it.
- **The mod on both sides**: that check passes, then the host crashes with "Failed to load player
  class". The joining player asks for the mod's own player class, which a network game does not
  accept. Switching to Revision's class in multiplayer might solve this one; not tried.
- Unrelated to the mod: New Vision must be off on both PCs, otherwise joining fails with a "version
  mismatch" on a texture package.

At best, only players who all have the mod could have played together, for a lot of work. Hiei- decided
to keep the mod single player only: gamepad navigation will not be added to the multiplayer menus
either. To play online, put the original ini lines back.

## Release v1.5.0

Second public release, [revision-v1.5.0](https://github.com/davhuit/DXController-Revision/releases/tag/revision-v1.5.0): everything from v1.1 to
v1.5, in one package with the same three files as v1.0.0. The ini lines do not change.

## v1.5: Vanilla, Survival and Challenges

**Vanilla** is the closest to the original Deus Ex, and its interface lacks a few things Revision
added to the other styles. The mod would probably not have loaded there at all: it named six buttons
that do not exist in Vanilla's `DeusEx.u`. Spotted before anyone switched to it. Made on a separate
branch, merged once tested.

- **Terminals**: the "Add to datavault" button of the Emails and Bulletins screens is now found in
  the button bar instead of by name. Vanilla has no such button: A does nothing on the list there,
  and the legend does not offer it.
- **Goals**: the note filters (Datacubes, Literature, Emails, Other) are found the same way. Vanilla
  only has Delete Note and Add Note, so the D-pad only goes through these two.

  ![The Goals screen in Vanilla: no filters under the notes](docs/screenshots/vanilla-goals.jpg)

- A small script now reads everything `DXController.u` refers to and looks it up in the five
  styles' packages. Before the fix it listed exactly these six buttons, all in Vanilla; after it,
  nothing is missing in any style.
- Not a bug: in Vanilla, an augmentation cannister made with `summon` is empty. The other styles
  pick random augmentations for it; Vanilla does not. The ones placed in the levels are not affected.
- Tested in Vanilla by Hiei-, then the note filters and "Add to datavault" again in the Normal style.

**Survival and Challenges** only open once the game has been finished, so they had not been tried
yet. Revision just checks a setting, which the console can turn on:
`set Human bGameCompleted true` (`false` locks them again).

- Survival: **Wave Select** had no pad navigation at all. It has now.
- **Revision bugs fixed by the mod** on that screen: Restore Defaults did nothing, with the mouse
  either (found by Hiei-); the slider always showed 0 when the screen was opened again, whatever the
  wave chosen; and Cancel kept the new wave. The slider also raises the combat difficulty from wave
  150 up and never lowered it: Restore Defaults and Cancel now put it back.
- **Sorting with the pad** (Hiei-'s request) on the challenge list and the three stats screens
  (Stats, Global, Achievements), where it took a click on a column header: X sorts by the next
  column, a click of the right stick reverses the order.

  ![The challenge list, sorted by score](docs/screenshots/challenges-sort.jpg)

- Found while adding it: in a sorted challenge list, changing the difficulty highlighted another
  challenge than the one Start would launch. With the pad, the two match.
- In game, these modes use the same screens as the story. Tested.
- The **Nightmare** modifier only shows up after finishing the game five times. Unlocked the same way
  (`set Human LifeTimeWins 5`, then back to 0 after the test) and tested.

**Unrealistic difficulty**: in BioMod and Shifter, it is hidden behind a right click on Realistic. X
does the same with the pad, and the legend shows it. Tested in all five styles; the other three do
not have this difficulty.

**Not tested:** the multiplayer screens, which have no pad navigation yet.

## v1.4 (no release): HumanRev

**HumanRev** replaces the skills with augmentations bought with upgrade cannisters, so it changes
more than the other styles. Made on a separate branch first (Hiei-'s suggestion), then merged.

- **Augmentation wheel**: it could have crashed the game. HumanRev has its own augmentation
  manager, laid out differently in memory, and the mod would have read its list at the wrong
  place. Found by comparing the two versions of the code, before it was opened in game. The wheel
  now looks for the player's augmentations directly in this style.
- **Augmentations screen**: it shows eight categories around the body (Arms, Cranial, Eyes,
  Torso, Subdermal, Legs, Hacking, Radar), each with a page of up to 20 augmentations. The D-pad
  moves between the categories, A opens one. On a page: A toggles, X upgrades, Y uses a cell, and B
  goes back to the categories, on the one that was open.
- These pages are grids with gaps. Simulated with the real button positions, the usual "closest
  button" rule left the last button of the Legs page (bottom right) out of reach. Buttons in line
  with the D-pad are now preferred there.
- **LB / RB** skip the Skills tab, which this style does not have.
- **New Game**: there is no skills list; name, portrait and buttons work without it.
- Hacking a terminal (Y) needs the Computer Hacking augmentation instead of the Computer skill.
  That is the style's own rule: without it there is no Hack window.
- Tested in HumanRev, with hacking and the medical bot (Health only, no Augmentations tab), then
  the augmentations screen, wheel, tabs and New Game again in the Normal style.

## v1.3 (no release): Shifter, replacing an augmentation

**Shifter** tested with the pad by Hiei-: weapons (railgun, precision rifle, boomstick) with the
wheel, inventory, scope, ammo change and reload, and the Biomod/Shifter settings screen, where
the greyed No-Scope option is skipped by the D-pad. The rest is shared with the Normal and BioMod
styles and was not gone through again.

**Medical bot: replacing an installed augmentation.** In Shifter and BioMod (and in the Normal
style with the matching modifier), installing an augmentation whose slot is taken makes the game
wait for a click on the one to give up, on the body picture. The pad could not go there.

- After Install, the D-pad now picks one of the augmentations in that slot, A replaces it and B
  cancels. The legend follows.
- The "waiting for a choice" flag (`bInstallPending`) is read by name: HumanRev's `DeusEx.u` does
  not have it, and a direct reference would keep the mod from loading there.
- Testing depended on luck at first, as cannisters hold random augmentations. The console can
  set the first one: `set AugmentationCannister AddAugs AugRadarTrans`.
- Tested in Shifter, with two augmentations to choose from.

**Back sometimes failed to open the player menu** (found by Hiei-): a sound, a flicker of the HUD,
and no inventory, while the I key worked.

- Most likely cause, from the code (not reproduced on purpose): Back and Start close any menu, and
  that also stored the screen being closed as the last tab, even a medical bot screen. The next
  Back reopened it without a bot, and the game closed it at once. Opening a tab any other way
  cleared the problem. The code had been there since the start of the port.
- Only the real tabs are remembered now.
- Back and Start no longer do anything on the medical bot's screens: B and Exit close them, as the
  legend says (Hiei-'s request).
- Back tested in Shifter, BioMod and the Normal style.

**"Critical Error" when the game closes** (found by Hiei-): after choosing Restart to change the
gameplay style, or when quitting, a "General protection fault" window could show up. Nothing was
wrong in the game itself: the instance being closed crashed while the new one was starting.

![The error window](docs/screenshots/critical-error-on-exit.jpg)

- Cause, read from the window's call history: the choice is confirmed with A, and the game closes
  while the button is still down. On its way out, `DXCRev.dll` released the held buttons, which
  sent a key event to a console that was already destroyed.
- The DLL no longer sends anything while closing. Same code in v1.0.0, so it has the bug too.
- Tested by keeping A held down on purpose while quitting, and by changing style as
  before: no more error. This one is in
  `DXCRev.dll`, not in the script part.

## v1.2 (no release): BioMod, medical bot tabs

Revision's gameplay styles (Settings → Game Options → Gameplay Style) each load their own
`DeusEx.u`, while the mod is compiled against the one of the Normal style. Hiei- went through
**BioMod** with the pad:

- Movement, shooting, reload (B). B seemed not to reload at first: there were simply no spare
  bullets at the start of the game.
- Terminals, with hacking on Y (the Hack window needs the Computer skill at Trained, as in the
  Normal style), and keypads.
- Augmentations screen: A toggles, X upgrades with a canister, Y uses a bioelectric cell.
- Medkits (one body part or everything), medical bot and installing an augmentation.
- The Biomod/Shifter settings screen (Game Options, bottom buttons), which can only be opened
  in these styles.

Everything works, apart from the medical bot's tabs (below). BioMod's own code was also
compared with the Normal style's. One thing is not covered: its separate challenge list,
which seems to open only with the console command `challenges`, has no pad navigation
beyond B.

**Medical bot: from one tab to the other** (found by Hiei-, same in every gameplay style). The
medical bot opens on Health, or on Augmentations when the player carries an augmentation
cannister. The mouse could then switch between the two, the pad could not.

- LB / RB open the other tab, through the window's own tab buttons. Added to the legend.
- D-pad left / right follows the bar at the top, Health - Augmentations - Exit (Hiei-'s
  suggestion). With a cannister, it first picks one of its two augmentations, then goes on. On
  Exit, A closes the window; B still closes it from anywhere.
- First try: Exit seemed out of reach. It was selected, but Revision draws the buttons of this
  bar the same way with or without the focus. They now get the mod's selection frame.
- Tested in the Normal style and in BioMod.

## v1.1 (no release)

Everything in section 13, for Revision 1.7.5. Released as part of
v1.5.0, without the multiplayer screens (see [Multiplayer](#multiplayer-tried-then-dropped)).

## Release v1.0.0

First release, [revision-v1.0.0](https://github.com/davhuit/DXController-Revision/releases/tag/revision-v1.0.0):
one package with `DXCRev.dll`, `SDL3.dll` and `DXController.u` (the player subclass is
required), for Revision 1.7.5 (October 13, 2026, the latest version), checked with a clean Steam reinstall
of Deus Ex and Revision following
`README.txt` as a new player would.

Quickly tested with the French translation patch for Revision: everything seems to work
without change (the patch only adds localization files). The mod's screens stay in
English, and bug reports are only accepted for the English version of the game.

## Known gaps

- None known; longer playthrough testing pending.

## 13. Missed menus (after v1.0.0)

Hiei- found that several of Revision's own menus did nothing with the pad (A to enter and B
to leave only), in the English and French versions alike: they are Revision classes that do
not derive from the stock screens DXController knows.

- Option screens with the usual choices list, now on DXController's options navigation:
  Settings → Game Options (`RevMenuScreenOptions`), HDTP Options (`MenuScreenHDTP`, all
  pages), Revision (`RevMenuScreenRevision`, both pages), plus the Biomod/Shifter, custom
  difficulty and game mode screens of the same shape. Pages are changed with the action bar
  buttons.
- Stats (main menu → Stats, its Achievements / Global pages, and the challenge list):
  new `StatsNavController`. D-pad up/down walks the list (down past the end reaches the
  action bar), D-pad left/right or LB/RB switch the category (the screen's arrows), right
  stick scrolls.
- Tested: Game Options, HDTP Options, Revision settings (both pages) and the Stats screens.
- LB / RB turn the page on the multi-page option screens (Hiei-'s suggestion), through the
  screen's own Back Page / Next Page buttons; legend "LB Prev page / RB Next page". Tested.
- "Reset to Defaults" added to the Controller and Autosave screens (Hiei-'s suggestion; the
  original mod has none there). Controller: new `GamepadResetDefaults` command in
  `DXCRev.dll` (the defaults are those of the gamepad code: section emptied, defaults
  written back, script-side config re-read). Autosave: back to off / 300 s / 40 saves.
  Tested.
- **Revision bug fixed by the mod** (not a gamepad issue): Revision's "Reset to Defaults"
  set the mouse sensitivity to 8. Its sensitivity row resets to 1, then moves the slider with
  a value where a slider position is expected, and the slider lands on 8. Hiei- noticed it
  after a reset on an options screen. New `DXCMenuChoice_MouseSensitivity`, swapped in by
  `ControllerRootWindow.MutateNewChild`: the reset now gives 3, the value of a fresh Revision
  install (and of the original Deus Ex), with the slider on the right position. Revision's
  own files are not touched; without the mod, Revision's behaviour comes back. Tested.
- Stats screens, shortcuts: Hiei- found that the buttons at the bottom (Global, Achievements,
  Cancel) were practically out of reach, since the "All" list is very long and had to be
  walked row by row down to its end. Y now jumps straight to the bottom buttons, and back to
  the list on the row it was left on; LT / RT move one page up / down, and repeat while held.
  LB / RB still switch the category. The legend shows the new buttons; "RS Scroll" was taken
  out of it to keep it short (the right stick still scrolls). Same on Stats, Global,
  Achievements and the challenge list. Tested.
- Revision's On/Off lists: Gameplay Modifiers (New Game → Modifiers), Item Refusal
  (Settings → Revision, page 1, also in Controls) and Lay-D Denton Settings (Revision,
  page 2). New `ToggleListNavController`, built on the Stats one: D-pad walks the list, A
  switches the row (the screen's own Switch button), LT / RT move by page, Y goes to the
  bottom buttons and back. X sorts by value and back to names: modifiers that are ON, or
  entries set to False, come first. Tested.
- **Revision bug fixed by the mod**: Gameplay Modifiers opened with the description of
  "Trenchcoat", the first entry before the list is sorted, and not the one of the
  highlighted row, so Switch seemed to do nothing. Description and highlighted row now match
  (`DXCMenuModifiers`). Tested.
- "Reset to Defaults" on two of these lists (Hiei-'s suggestion; Revision has none there):
  - Gameplay Modifiers: everything back to OFF (`DXCMenuModifiers`).
  - Lay-D Denton Settings: Revision's defaults, everything True except Morpheus ("Everett's
    AI"), which Revision ships disabled; "All True" is therefore not a reset
    (`DXCMenuScreenLayD`).
  - Not on Item Refusal, on purpose: everything is True by default there, so Revision's own
    "All True" button already does exactly that.
  Tested.
- Custom Difficulty (New Game → Custom): LB / RB turn its four pages too (Hiei-'s
  suggestion). Revision only has a button for the next page, so LB opens the previous one
  directly; the pages go round in a loop and the values are saved on the way. Tested.
- Settings → Keyboard/Mouse is left out on purpose: rebinding keys from the pad could break
  the pad's own bindings; it stays usable with keyboard and mouse.
- Still missing: the multiplayer screens (a navigation for them was proposed upstream in
  DXController PR #9). Dropped since: see [Multiplayer](#multiplayer-tried-then-dropped).

## 12. Repository

- DXController's git history imported (merge with strategy `ours`, no file change), so
  its authors are credited in the repository's history and contributors list.

## 11. Additions beyond DXController

- R-stick click in game drops the item in hand (`DropItem`, like the Tab key). In
  DXController it does nothing outside menus; in the inventory it still drops the selected
  item. Tested.
- Y starts the hack directly on a hackable terminal (from any pane), like the dedicated
  hack button of later Deus Ex games. DXController's LB/RB (switch to the Hack pane) + A
  still works (tested). The terminal's button legend shows "Y Hack" while the hack is
  available (tested), and a Y glyph is also drawn just right of the terminal's own Hack
  button (new generic `MenuNavController.GetInlineGlyph` hook, drawn by
  `ControllerHintOverlay`). First placed on the left of the button, where it overlapped
  the panel frame, so it was moved to the right (tested OK):

  ![Y glyph first drawn left of the Hack button, over the frame](docs/screenshots/terminal-hack-glyph-left.jpg)

- **"Add to datavault" on terminal Emails / Bulletins** (a Revision-only button, not in
  the original game): the pad could not reach it (focus stays on the list, LB/RB switch
  terminal panes), mouse only. First mapped to Y; changed at Hiei-'s suggestion: **A on
  the list** now adds the message on display (legend "A Datavault" while the button is
  available), and D-pad down past the last row reaches the button bar on both screens. RB
  also goes from the list to the buttons and LB back (when the focus is not on the list /
  buttons, LB/RB still switch terminal panes, e.g. to the hacked accounts). Tested on a
  bulletin terminal (UNATCO HQ, near JC's office).
  Coming back up from the button bar keeps the selected email (it used to jump back to the
  first one, so only the last email could be added by D-pad).

  ![Revision's "Add to datavault" button on a bulletin screen](docs/screenshots/bulletins-add-to-datavault.jpg)

- **Note filters on the Goals screen** (Revision-only): Revision adds Other / Emails /
  Literature / Datacubes buttons under the notes (that is where "Add to datavault" lands:
  Emails). The pad could not reach them. They are now a 4th D-pad stop on the Goals screen:
  left/right picks a filter, A shows it.
- **Notes with the on-screen keyboard** (Hiei-'s idea; the original mod skips note
  editing): in the Goals notes area, D-pad up/down selects a note, A edits it with the
  mod's on-screen keyboard, X adds a note (keyboard opens on it, placeholder cleared),
  Y deletes the selected note (Revision's confirmation box if enabled). At Hiei-'s request
  the Add Note / Delete Note buttons are also on the D-pad button row (Delete Note acts on
  the last selected note), so both ways work. The note is saved when the keyboard closes.
  For notes only, the keyboard has a lower-case mode (Y toggles); terminal fields keep the
  upper-case-only keyboard (their codes ignore case). Game notes (emails, datacubes...) are
  read-only: the "A Edit note" legend only shows on the player's own notes.
  - First version gave the selected note engine focus: the note's edit field then
    swallowed every pad key and the screen locked up (Escape only). Notes are now selected
    without engine focus; the keyboard writes into the note directly.
  - The frame of a note below the visible part of the list was drawn off the panel; the
    list now scrolls to the selected note and the frame is cut to the visible part:

    ![Note frame drawn below the notes panel](docs/screenshots/notes-frame-offscreen.jpg)

    Fixed (tested: the list scrolls note by note, the frame stays inside):

    ![Selected note framed inside the list](docs/screenshots/notes-selection.jpg)

  - The keyboard opened by X got no input at all (could not even be closed): Revision's
    Add Note gives the new note field engine focus. Engine focus is now kept away from the
    note fields (re-checked every frame while the pad drives the notes). First parked on
    the Add Note button, which then showed its white "focused" text while browsing the
    notes, so reaching it later looked like no change. The screen itself refuses focus, so
    leaving the button row also left its last button white. Focus is now parked on an
    invisible 1-pixel selectable child window (a 0-size one was refused), Add Note only as
    a logged last resort. A second fallback (the goals text list) was tried, then removed
    once the log showed the sink window is always the one used. Tested: buttons only light
    up when the D-pad is on the row.

    ![Add Note already white while a note is selected](docs/screenshots/notes-addnote-white.jpg)

  - Tested: notes created and typed with the pad, deleted with Y, Add Note / Delete Note
    reached with the D-pad; the note survives closing the screen and a save / reload.
- **Start closes the on-screen keyboard** (Hiei-'s suggestion), like B: finishing a login
  field with B felt unintuitive. Keyboard legend: on login / ATM fields, where Start moves
  on to the next field, "Start Confirm" and "B Close" separately; elsewhere (notes...)
  "[B] [Start] Close". Tested on a computer and an ATM.
- **Login fields chain on Start** (Hiei-'s suggestion): on a computer login, Start in the
  keyboard after the user name closes it and moves to the password; Start after the
  password lands on the Login button. Same on ATMs (account -> PIN -> Login). B still just
  closes the keyboard. (First version reopened the keyboard on the password at once; it
  looked as if Start did nothing, so the keyboard now closes and A reopens it.) Tested on
  a computer and an ATM.

## 10. Audit against DXController

Every DXController edit to `DeusEx.u` and every launcher feature was compared with the port.
Already covered or not applicable: the save-list sort fix (Revision's own load screen sorts
by an integer key), the launcher-only fixes (GUI scaling, frame pacing, launcher dialogs...),
which Revision's launcher replaces. Missing pieces added:

- **Saves past the 1000th** (launcher `BytePatch`): `DeusEx.dll`'s save-index scan reads
  only the last three digits of `SaveNNNN`, so after `Save1000` every new save overwrites
  it. Revision ships the same `DeusEx.dll` (bytes checked), so `DXCRev.dll` applies the same
  9-byte patch at startup, only on an exact fingerprint match (logged either way).
- **Stuck Alt/Shift/Ctrl after Alt-Tab** (launcher): on focus regain, `DXCRev.dll` sends a
  release for each modifier Windows reports as up. Tested (log line present, Escape works
  in menus after Alt-Tab); the save-index patch is confirmed applied in the log.
- **Leg animation rate follows stick speed** (`Human.uc` edit): `DXCPlayer.PlayWalking` /
  `PlayRunning`; default rate when the stick is centered. Checked in-game on the reflective floor
  of Paul's office, about the only place the first-person player's legs show:

  ![Player legs reflected in the floor of Paul's office](docs/screenshots/leg-animation-reflection.jpg)

  First version was backwards: small steps animated very fast, big strides slower.
  DXController derives the rate from `GroundSpeed / default`, but here `GroundSpeed` is
  only scaled after Revision's `ProcessMove`, so when the animation restarts it reads full
  speed and the walk formula (fraction / 0.5) gave double rate. The rate now comes from the
  stick deflection itself (walk = 2 x deflection, run = deflection, same curve as
  DXController intends). Tested: the legs speed up with the stick; at the very smallest
  deflection the slowed walk cycle looks like a side-to-side shuffle, accepted (first-person
  game, legs almost never visible).
- **`AddSkillPoints <n>` cheat** (`DeusExPlayer` edit): exec function in `ControllerConsole` (e.g. `AddSkillPoints 5000`). Tested.
- **Physical Escape with the on-screen keyboard open** (`ComputerUIWindow` edit): closes
  the keyboard only (caught in `ControllerConsole.KeyEvent`). Tested.

- Skills screen: DXController had to fix B there in the original game (`PersonaScreenSkills`
  dropped Escape); Revision's screen does not have the bug. Tested: B closes it.
- **B did not close the credits** (found while testing): the credits window does not
  handle Escape itself, a real Escape bubbles up to the root window, which pops it. B sent
  Escape to the top window only; when that window does not handle it, B now falls back to
  the root window's own Escape handler, like a real key press. Tested; B still goes back one screen at a time elsewhere.

## 9. Player subclass

- `DXCPlayer` (subclass of `RevJCDentonMale`, selected in `RevisionUser.ini`
  `[DefaultPlayer]`; Revision's `ApproveClass` accepts subclasses) brings back
  DXController's `DeusExPlayer` edits without copying any of Revision's code: every hook
  runs Revision's function first and adjusts afterwards.
  - walk/run threshold from L-stick deflection (end of `HandleWalking`);
  - speed scaled by deflection: `GroundSpeed` right after `ProcessMove` computes it (physics
    uses it later in the tick), `WaterSpeed` every swim tick;
  - DXController's `UpdateRotation` (fractional carry, small scoped moves no longer lost);
  - `PreTravel` -> root window `PreTravelNotify`. Tested on a real level change (end of
    level by boat -> next level): no crash; with the wheel held through the transition it
    stays on screen during the end-of-level sequence and is still usable once control is
    back; releasing the stick closes it as usual.
- Trade-off: saves record the player class, so saves made with `DXCPlayer` need the mod.
  The original mod avoids this by editing `DeusEx.u` itself, which Revision does not
  allow. Two release packages (with / without the player subclass) were planned; in the
  end a single one, with `DXCPlayer` required: only saves from a new game started with the
  mod are supported (README, Saves).
- Tested: analog walk/run and speed, keyboard unchanged, scoped aiming, level change.

## 8. Conversations and terminals

- Mouse cursor in conversations: DXController gates the conversation window's
  `ShowCursor(True)` calls in gamepad mode. `DXCConWindowActive` hides the cursor again
  right after them instead (`AddButton`, `DestroyWindow`).
- Terminals: with the on-screen keyboard open, B closes the keyboard instead of the
  terminal screen (DXController's `ComputerUIWindow` gate, moved to the root window's B
  handler).

## 7. Settings menu

- `DXCMenuSettings` (subclass of Revision's `RevMenuSettings`, swapped in through
  `MutateNewChild`) inserts DXController's "Controller" and "Autosave" buttons before
  "Previous Menu". First version: wrong spacing (took the double gap before "Previous
  Menu" as the step) and a ghost "Previous Menu" at the top: Revision's
  `CreateMenuButtons` loops over 12 slots while `NewButtonNames` has 11, so a full list
  reads past the end. Fixed with a fixed 36 px step and a bounded `CreateMenuButtons`.

  | Before | After |
  |---|---|
  | ![Settings menu, first version](docs/screenshots/settings-menu-before-fix.jpg) | ![Settings menu, fixed](docs/screenshots/settings-menu.jpg) |

- The Controller and Autosave screens work (values changed with the D-pad).

  ![Controller settings](docs/screenshots/controller-settings.jpg)
  ![Autosave settings](docs/screenshots/autosave-settings.jpg)

- **Runaway loop when quitting** (main menu -> Quit -> Yes):
  `DeusExRootWindow.ClearWindowStack` only decrements `winCount` when the top entry is not
  None, so a None left on the window stack loops forever. Origin of the None not found
  yet; `ControllerRootWindow` now overrides `ClearWindowStack` to skip (and log) None
  entries. The same sequence no longer crashes.

## 6. Crash after the mission-start autosave

- Two reports of `General protection fault` in `TickAllActors <- ULevelPatch::Tick`, right
  after Revision's automatic save on entering a map (the save reloads the level), when
  jumping repeatedly with the pad. Not reproduced with the keyboard (Space). The log has no
  native detail beyond the call chain.
- First change: `IST_Hold` events moved from inside the level tick to the message pump.
  Crash reproduced again by spamming jump during the save.
- Current fix: no pad events during a save/load and for 0.5 s after it (game reports
  `LevelAction != None`, or a frame longer than 0.15 s). Spamming A during the save no
  longer crashes, and the pad does not feel disabled.

## 5. Step 2: the script part (`DXController.u`)

Compiled with UCC on Windows by the project owner (`DXCRev-make.bat` in `Revision\System`);
Claude reads `UCC.log`.

- First brick: `ControllerConsole` on top of `RevConsole` (RT fire, LT scope/laser,
  L-stick click crouch, `TogglePlayerMenuWindow`). The gamepad state DXController kept on
  `DeusExPlayer` is kept on the console instead. Compiled first try; RB no longer fires.
- Then the **whole script part** (75 classes): `ControllerRootWindow` on `RevRootWindow`
  (`Root=` in the ini), wheels, on-screen keyboard, settings screen, menu navigation. Ported
  edits: DeusExPlayer state/handlers moved to the console; security-camera pan/zoom moved
  into its nav controller; travel cleanup through the console's `PrePaintProgress` (no
  `PreTravel` hook without a player subclass); textures regenerated with the mod's asset
  scripts. Compile errors fixed: a function placed before `var` declarations, unnecessary
  casts (UnrealScript rejects them).
- First test: player, buttons and triggers fine, but **A and the D-pad did nothing in menus**
  (B did), and Start no longer skipped the intro.
  - Cause: Revision replaces most stock screens with subclasses (`MenuMain` ->
    `RevMenuMain`, `PersonaScreenInventory` -> `RevPersonaScreenInventory`...), and
    DXController looks up nav controllers by exact class. Now the most-derived registered
    ancestor matches. Persona-tab lookup does the same (excluding medbot screens).
  - Start: with no menu on screen (intro), it now reaches its binding (`ShowMainMenu`).
  - The DLL's temporary menu navigation is disabled when the script part is installed.
- Revision's own "Story" campaign screen (`RevMenuNewGame2`, not derived from a stock
  screen): generic `MenuUIMenuWindow` navigation fallback added.
- **A did not advance conversations**: Revision's `RFConWindowActive.VirtualKeyPressed`
  returns true for every key it does not handle, so pad buttons never bubble up to the root
  window. `DXCConWindowActive` lets them through and is swapped in through
  `MutateNewChild`. Works.
- Settings and debug flags were read from `DeusEx.ini` (`config(DeusEx)`); under Revision
  the system ini is `Revision.ini`. Fixed (this also makes the settings screen and the DLL
  share `[DXController.ControllerSettings]`).
- Tested: persona menu navigation, LB/RB tab switching, reopening on the last tab.
- **Wheels did not appear**: the travel cleanup called `Hide()` on the wheel, and
  `PrePaintProgress` also fires on the first map load, so the wheel stayed hidden. Fixed;
  weapon (LB) and augmentation (RB) wheels confirmed working.

  ![Augmentation wheel in Revision](docs/screenshots/aug-wheel.jpg)

## 4. Revision's script packages have no source

- `ucc batchexport` (UCC and `Editor.dll` from the Deus Ex SDK, now in `Script/UCC/`)
  exports 0 classes for `Revision.u`, `RF.u`, `RevisionUI.u` and only 9 for Revision's
  `DeusEx.u`: Revision strips the source text.
- Consequence: Revision's `DeusEx.u` cannot be rebuilt, so DXController's edits to it must
  move into our own classes.
- The project owner decompiled the packages with UE Explorer, as a private reference for
  interoperability only (never committed). It showed the class chain
  (`RevConsole` -> `RFConsole` -> `Console`, `RevRootWindow` -> `RFRootWindow` ->
  `DeusExRootWindow`, `RevJCDentonMale` -> `RFPlayer` -> `Human`) and the
  `MutateNewChild` hook Revision uses to swap stock windows for its own.

## 3. Step 1: DXController's real backend in the DLL

- Repository `DXController-Revision` created (GPLv3, like DXController).
- DXController's `CGamepad` (SDL3: analog sticks, radial deadzone, response curves,
  button/axis remapping through `[DXController.GamepadButtonMap]` /
  `[DXController.GamepadAxisMap]`) compiled unchanged into `DXCRev.dll`.
- The cross build has no C++ standard library for this target, so `Native/compat/` provides
  minimal `vector`/`wstring`/`function` and C runtime declarations (functions imported from
  `msvcr120.dll`, which ships with Revision). `check-imports.py` verifies every imported
  function exists in Revision's DLLs.
- Polling: once per frame, outside the level tick (`ReadInput` posts a message to the game
  window, the subclassed window procedure polls when the pump dispatches it).
- First test: sticks fine, but **A fired, the camera was 6x too fast, Back/Start/menus did
  nothing**. These were Revision's own old pad bindings (`Joy1=Fire`,
  `JoyU=Axis aturn speed=5.9`...): DXController's bindings were not applied.
- Fixes:
  - bindings applied by key number and **re-applied every frame**; the log then showed that
    Revision reloads its own pad bindings on every level change;
  - temporary menu navigation: D-pad/A/B/Start offered to the UI as arrows/Space/Escape;
  - **memory bug in the cross build**: the log showed a date, then a Windows path, instead
    of the pad name. With `wchar_t` = `TCHAR` (`/Zc:wchar_t-`), placement `new` on a
    `wchar_t` buffer picked Unreal's `operator new(size_t, const TCHAR*)`, which allocates
    instead of constructing, so every string of the gamepad code was garbage. Fixed with
    `static_cast<void*>`.
  - Back temporarily bound to the inventory (`TogglePlayerMenuWindow` is a DXController
    addition to `DeusExPlayer`).
- Tested: all buttons, button remapping (A and Y swapped through the ini), Start skips the
  intro, menu navigation, Back opens the inventory and B closes it.

## 2. Prototype `DXCRev.dll` (XInput)

Built from Linux with clang + lld-link against the UE1 headers/import libs shipped in the
DXController repo (no Visual Studio available). Required small fixes so clang accepts the
1999-era headers (missing `&` on a member-function pointer, `for` scope, friend default
arguments, a case mismatch in an include) and a hand-written DLL entry point that runs the
static constructors (class registration).

`DXCRev.PadInput` subclasses `Extension.InputExt`; activated with
`Input=DXCRev.PadInput` in `RevisionDefault.ini`. It reads the pad with XInput and sends
keyboard/mouse events (WASD-like movement keys looked up in the player's bindings, so AZERTY
works; right stick as mouse movement).

- **v1**: pad worked in the main menu, then **crash** on entering the game:
  `Assertion failed: initCount == 0` in `XRootWindow::InitializeWindows`
  (`XRFRootWindowNatives::PostRender`). Unplugging the pad avoided it.
  Cause: events were injected from `ReadInput`, i.e. in the middle of the level tick, while
  Revision's UI was creating its windows.
- **v2**: events moved to a Windows timer on the game window (message pump, between
  frames, like real keyboard/mouse). No more crash. Right stick (camera) worked; left stick
  did not move the player; A (jump) worked.
- **v3** (wrong guess): assumed WinDrv's `GetKeyState` reconciliation released the fake
  keys, and moved held actions to free `Joy*` slots. Movement still broken, and the D-pad
  stopped working in menus. Reverted.
- **v4**: the real cause was the missing `IST_Hold` event. The engine needs one every
  frame for held keys (this is what moves the player); WinDrv generates it for real keys
  only. The DLL now sends it. Player moves (slowly, since movement was digital) and
  automatic fire works when the trigger is held.

**Feasibility confirmed**: gamepad control of Revision with the stock `Revision.exe`, no
change to `DeusEx.u`, one DLL plus one ini line.

## 1. Feasibility study

- Revision runs on its own closed `Revision.exe`, which also hosts a native class
  (`RevisionInternal.LaunchSystem`). DXController's launcher cannot replace it.
- Revision's `DeusEx.dll` and `WinDrv.dll` are byte-identical to the stock ones; its input
  chain is the stock one (`Input=Extension.InputExt`, `UseJoystick=False`).
- Idea: Unreal Engine 1 loads `<Package>.dll` by itself as soon as an ini line names a
  class of that package (Revision already does this for `WinDrvLite`, `D3D9Drv`,
  `SteamDrv`). So the gamepad code can live in a native package DLL, without any launcher.

## 0. Starting point

- [DXController](https://github.com/dsgls/DXController) adds Xbox gamepad support to the
  original Deus Ex. Its gamepad backend (SDL3) lives in a custom `DeusEx.exe` launcher, and
  it modifies `DeusEx.u` (about 550 lines, mostly in `DeusExPlayer`).
- [DXController-French](https://github.com/davhuit/DXController-French) is the French adaptation.
- Question: can it run on Deus Ex: Revision?
