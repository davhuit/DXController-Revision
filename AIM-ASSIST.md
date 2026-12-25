# Aim assist: how each weapon is balanced

*[Version française](AIM-ASSIST-FRENCH.md)*

> New in version 2.0 (in progress, not released yet).

The aim assist is **off by default**: Settings > Controller > Gameplay Assists > Aim assist. It only works with a gamepad, while **LT** is held.

## What it changes, and what it does not

The weapons themselves are **not modified**. Damage, accuracy, range, rate of fire and recoil are those of Deus Ex: Revision. The aim assist only does two things:

1. **It places the crosshair** on the torso of the target, then follows it while LT is held. The right stick stays free, to aim at the head for example.
2. **It brings the crosshair back** after the recoil. In the base game the view climbs with each shot and never comes down by itself: the player has to pull it back.

A shot can still miss: the spread of the weapon is untouched. Raising a weapon skill is as useful as before, since it makes the weapon more accurate and more powerful.

Keyboard and mouse, and gamepad shots without LT, play exactly as in the base game.

## The idea behind the numbers

- **If it locks, the weapon can hit.** The range of each weapon comes from tests in the game, made by hand without the aim assist. Melee weapons are the exception, see below.
- **Aim assist is for the action.** Long, careful shots are still made by hand.
- **It must not make the game too easy.** Heavy weapons keep a strong kick.

## Weapon by weapon

| Weapon | Locks up to | Lets go at | Angle (closer than 5 m) | Recoil before | Recoil after |
|---|---|---|---|---|---|
| Pistol | 30 m | 33 m | 12° (20°) | 3.2 to 6.5° | 2.6 to 4.7° |
| Stealth Pistol | 25 m | 28 m | 12° (20°) | 2.1 to 2.5° | 1.7 to 1.9° |
| Assault Rifle | 25 m | 28 m | 12° (20°) | 1.7° per bullet, 26° after 15 | 1.5°, even in a long burst |
| Sawed-off Shotgun | 20 m | 23 m | 12° (20°) | 52 to 54° | 21 to 24° |
| Assault Shotgun | 30 m | 33 m | 12° (20°) | 8.6 to 10.8° | 5.2 to 7.2° |
| GEP Gun | 35 m | 38 m | 12° (20°) | 22 to 35° | 17 to 21° |
| PS20 | 35 m | 38 m | 12° (20°) | none | none |
| LAW | no aim assist | | | | |
| Sniper Rifle | no aim assist | | | | |
| LAM, Gas, EMP and Scramble Grenades | no aim assist | | | | |
| Mini-Crossbow | 28 m | 31 m | 12° (20°) | none | none |
| Plasma Rifle | 25 m | 28 m | 12° (20°) | 11.9 to 16.6° | 8.4 to 11.7° |
| Flamethrower | 8 m | 9.4 m | 20° (25°) | none | none |
| Pepper Gun | 8 m | 9.4 m | 20° (25°) | none | none |
| Throwing Knives | 18 m | 21 m | 12° (20°) | none | none |
| Baton, Combat Knife, Crowbar, Riot Prod | 20 m | 23 m | 30° (30°) | none | none |
| Sword, Dragon's Tooth | 20 m | 23 m | 30° (30°) | none | none |

- **Locks up to:** the farthest distance at which LT finds a target.
- **Lets go at:** a little farther, so that the lock does not drop when the target steps back.
- **Angle:** how far to the side of the crosshair an enemy can be when LT is pressed. The second number is for enemies closer than about 5 m. For allies and civilians it is 8° with every weapon.
- **Recoil before:** base game, for one shot. The view stays up, and the next shot adds to it.
- **Recoil after:** with the aim assist, the highest point. The crosshair then comes back to the target.
- **Skill levels:** recoil is given for Untrained, the lowest level, and it drops as the skill goes up. The Stealth Pistol has none left from Trained.

**Sniper Rifle and LAW:** no aim assist on purpose, aiming through their scope is easy enough. With the Sniper zoom levels option, both scopes have three levels.

**Scope added to a weapon:** LT locks without opening the scope. Click the right stick while holding LT to open or close it; letting LT go closes it. A tap on LT toggles the laser, if there is one.

**Third-person cover** (Gameplay Assists, off by default): when leaning around a corner, LT also locks, up to 30° from the crosshair. Without LT, RT fires blind: the shot goes up to about 3° off the crosshair, with every weapon except melee.

**Shooting ranges** (training, UNATCO headquarters): LT locks on their targets too, at the same distances. Not with melee weapons.

**Mines on the walls** (LAM, gas and EMP grenades): LT turns to them up to 12 m and stays on them, to walk up and disarm them with X. With empty hands too, but not with the weapons that have no aim assist. An enemy always comes first. The time before they explode does not change.

**Grenades:** no aim assist on purpose. They fall as soon as they are thrown and bounce off whatever they hit, so they are aimed at a spot on the ground, not at someone. Aiming straight ahead, they land about 9 m away (computed from the game's own values).

**Mini-Crossbow:** darts are slow, so a running target is hard to hit. The aim assist does not lead the target.

**Assault Shotgun:** at Untrained, the whole cloud of pellets lands up to about 8° away from the crosshair, worst right after a shell or while moving, so even a close enemy can be missed. This is the weapon's own spread: it shrinks when standing still, and much more with the Rifles skill (with every skill at Master, 4 shells out of 4 hit, and the recoil drops to 0.8° with the aim assist). Past about 22 m, the game makes the pellets drop: they mostly hit the legs.

**GEP Gun:** rockets are slow, so a moving target can dodge them at long range. Farther than 35 m, aim by hand. One rocket per reload, so the big kick hardly matters.

**Flamethrower:** it also locks targets farther from the crosshair than the other weapons because they are close and move a lot. A target that runs away on fire is let go, but it keeps burning.

**Pepper Gun:** the gas reaches 8 m only with a long burst. Closer, a short one is enough.

**Throwing Knives:** they are slow and drop on the way, so from afar they mostly hit the legs. The aim assist does not lead the target: against someone running sideways, aim ahead of him or get in front of him.

**Melee weapons:** they lock much farther than they can hit, on purpose. The lock is there to run at an enemy, to circle around him while the view stays on him, and to catch one who runs away. The reach itself is unchanged: about 1.8 m between the two characters, and about 2.1 m with the Sword and the Dragon's Tooth (computed from the game's own values). To sneak up on someone, LT is of little use.

## Which target it picks

| | Value |
|---|---|
| Priority | the enemy closest to the crosshair, then an ally or a civilian if there is no enemy |
| Time to reach the target | 0.12 s |
| Next target | flick the right stick left or right, up to 60° on that side |
| It lets go | when LT is released, when the target dies, when the player turns more than 30° away, or after 0.3 s behind a wall or a door |

## How it was measured

In the game, in the Normal gameplay style, with Pistols at **Trained**, and Rifles and Heavy Weapons at **Untrained**. The Mini-Crossbow and the PS20 use the Pistols skill. Shots fired by hand, without the aim assist:

| Weapon | Result |
|---|---|
| Pistol | 5 hits out of 6 up to 30 m, 7 out of 13 from 30 to 35 m |
| Stealth Pistol | 8 out of 8 at 24 to 25 m, 9 out of 12 from 27 to 31 m |
| Assault Rifle (bursts of 5) | 3 out of 4 from 20 to 25 m, about 1 out of 2 at 26 to 27 m |
| Sawed-off Shotgun | 4 out of 4 from 18 to 20 m, 1 out of 3 from 21 to 22 m |
| Assault Shotgun (normal shells) | 6 out of 10 from 29 to 32 m, only in the legs, 5 out of 15 from 33 to 41 m |
| GEP Gun | 9 rockets out of 10 from 31 to 36 m; closer, the blast also hurts |
| PS20 | 4 out of 4 from 36.5 to 38.4 m, 2 out of 5 from 41 to 44 m |
| Plasma Rifle | 6 out of 6 from 21.8 to 26.9 m, 1 out of 4 at 27.5 m, 0 out of 2 at 29 m |
| Flamethrower | always hits at 8.0 m, rarely at 8.2 m, never at 8.5 m |
| Pepper Gun | hits at 6.0 and 7.0 m with a short burst, at 7.9 and 8.5 m with a long one, 0 out of 3 from 12 to 21 m |
| Throwing Knives | 17 out of 17 from 14 to 19 m, 3 out of 4 just under 20 m, 0 out of 7 at 20 and 21 m |

With the aim assist, on moving targets: 9 throwing knives out of 10 hit from 1 to 6 m.

Melee weapons were tested with the aim assist on. Every blow within reach hit:

| Weapon | Result |
|---|---|
| Baton | 12 out of 12 from 0.7 to 1.6 m |
| Combat Knife | 17 out of 17 from 0.7 to 1.5 m |
| Crowbar | 8 out of 8 from 0.7 to 1.7 m |
| Riot Prod | 4 out of 4 from 0.7 to 0.9 m |
| Sword | 6 out of 6 from 0.7 to 1.1 m |
| Dragon's Tooth | 4 out of 4 from 0.7 to 1.6 m |

These are small samples, so they give an order of magnitude, not an exact hit rate.

## Something feels wrong?

Tell us which weapon, at which distance, and with which skill level. Each weapon has its own settings, so they are easy to adjust.

*Idea, tuning choices and tests: Hiei-. Code and documentation: Claude.*
