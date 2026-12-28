# Aim assist : comment chaque arme est équilibrée

*[English version](AIM-ASSIST.md)*

> Nouveau dans la version 2.0.

L'aim assist est **désactivé par défaut** : Configuration > Manette > Aides de jeu > Aide à la visée (en anglais : Settings > Controller > Gameplay Assists > Aim assist). Il ne marche qu'à la manette, tant que **LT** est tenu.

## Ce qu'il change, et ce qu'il ne change pas

Les armes elles-mêmes ne sont **pas modifiées**. Dégâts, précision, portée, cadence et recul sont ceux de Deus Ex: Revision. L'aim assist fait seulement deux choses :

1. **Il place le viseur** sur le torse de la cible, puis la suit tant que LT est tenu. Le stick droit reste libre, par exemple pour viser la tête.
2. **Il ramène le viseur** après le recul. Dans le jeu de base, la vue monte à chaque tir et ne redescend jamais seule : c'est au joueur de la ramener.

Un tir peut toujours rater : la dispersion de l'arme ne change pas. Monter une compétence d'arme reste aussi utile qu'avant, puisque l'arme devient plus précise et plus puissante.

Au clavier et à la souris, ou à la manette sans LT, tout se joue exactement comme dans le jeu de base.

## L'idée derrière les chiffres

- **S'il accroche, l'arme peut toucher.** La distance de chaque arme vient d'essais en jeu, faits à la main, sans l'aim assist. Les armes de mêlée font exception, voir plus bas.
- **L'aim assist, c'est pour l'action.** Les tirs lointains et posés se font toujours à la main.
- **Il ne doit pas rendre le jeu trop simple.** Les grosses armes gardent une forte secousse.

## Arme par arme

| Arme | Accroche jusqu'à | Lâche à | Angle (à moins de 5 m) | Recul avant | Recul après |
|---|---|---|---|---|---|
| Pistol | 30 m | 33 m | 12° (20°) | 3,2 à 6,5° | 2,6 à 4,7° |
| Stealth Pistol | 25 m | 28 m | 12° (20°) | 2,1 à 2,5° | 1,7 à 1,9° |
| Assault Rifle | 25 m | 28 m | 12° (20°) | 1,7° par balle, 26° après 15 | 1,5°, même en longue rafale |
| Sawed-off Shotgun | 20 m | 23 m | 12° (20°) | 52 à 54° | 21 à 24° |
| Assault Shotgun | 30 m | 33 m | 12° (20°) | 8,6 à 10,8° | 5,2 à 7,2° |
| GEP Gun | 35 m | 38 m | 12° (20°) | 22 à 35° | 17 à 21° |
| PS20 | 35 m | 38 m | 12° (20°) | aucun | aucun |
| LAW | pas d'aim assist | | | | |
| Sniper Rifle | pas d'aim assist | | | | |
| LAM, Gas, EMP et Scramble Grenades | pas d'aim assist | | | | |
| Mini-Crossbow | 28 m | 31 m | 12° (20°) | aucun | aucun |
| Plasma Rifle | 25 m | 28 m | 12° (20°) | 11,9 à 16,6° | 8,4 à 11,7° |
| Flamethrower | 8 m | 9,4 m | 20° (25°) | aucun | aucun |
| Pepper Gun | 8 m | 9,4 m | 20° (25°) | aucun | aucun |
| Throwing Knives | 18 m | 21 m | 12° (20°) | aucun | aucun |
| Baton, Combat Knife, Crowbar, Riot Prod | 20 m | 23 m | 30° (30°) | aucun | aucun |
| Sword, Dragon's Tooth | 20 m | 23 m | 30° (30°) | aucun | aucun |

- **Accroche jusqu'à :** la distance la plus grande à laquelle LT trouve une cible.
- **Lâche à :** un peu plus loin, pour ne pas perdre la cible dès qu'elle recule d'un pas.
- **Angle :** l'écart maximum, sur le côté du viseur, auquel un ennemi est accroché quand on appuie sur LT. Le second chiffre vaut pour les ennemis à moins de 5 m environ. Pour les alliés et les civils, c'est 8° avec toutes les armes.
- **Recul avant :** jeu de base, pour un tir. La vue reste en haut, et le tir suivant s'ajoute.
- **Recul après :** avec l'aim assist, au plus haut. Le viseur revient ensuite sur la cible.
- **Niveaux de compétence :** le recul est donné pour Untrained, le niveau le plus bas, et il baisse quand la compétence monte. Le Stealth Pistol n'en a plus dès Trained.

**Sniper Rifle et LAW :** pas d'aim assist, exprès : viser dans leur lunette est assez facile. Avec l'option Sniper zoom levels, les deux lunettes ont trois niveaux.

**Lunette ajoutée à une arme :** LT accroche sans ouvrir la lunette. Un clic du stick droit en tenant LT l'ouvre ou la ferme ; relâcher LT la ferme. Un appui bref sur LT allume ou éteint le laser, s'il y en a un.

**Couverture en vue externe** (*Third-person cover*, dans Aides de jeu, désactivée par défaut) : en se penchant à un coin, LT accroche aussi, jusqu'à 30° du viseur. Sans LT, RT tire à l'aveugle : le tir part jusqu'à environ 3° à côté du viseur, avec toutes les armes sauf celles de mêlée.

**Stands de tir** (entraînement, QG de l'UNATCO) : LT accroche aussi leurs cibles, aux mêmes distances. Pas avec les armes de mêlée.

**Mines aux murs** (LAM, grenades à gaz et EMP) : LT se tourne vers elles jusqu'à 12 m et reste dessus, pour avancer et les désamorcer avec X. Les mains vides aussi, mais pas avec les armes sans aim assist. Un ennemi passe toujours avant. Le temps avant l'explosion ne change pas.

**Grenades :** pas d'aim assist, exprès. Elles retombent dès qu'on les lance et rebondissent sur ce qu'elles touchent : on vise un endroit au sol, pas quelqu'un. En visant droit devant, elles tombent à environ 9 m (calculé d'après les valeurs du jeu).

**Mini-Crossbow :** les carreaux sont lents, donc une cible qui court est difficile à toucher. L'aim assist ne vise pas en avant de sa course.

**Assault Shotgun :** en Untrained, toute la gerbe de plombs part jusqu'à environ 8° à côté du viseur, surtout juste après une cartouche ou en bougeant : même un ennemi proche peut être raté. C'est la dispersion de l'arme elle-même : elle diminue en restant immobile, et beaucoup plus avec la compétence Rifles (toutes compétences en Master, 4 cartouches sur 4 touchent, et le recul tombe à 0,8° avec l'aim assist). Au-delà de 22 m environ, le jeu fait tomber les plombs : ils touchent surtout les jambes.

**GEP Gun :** les roquettes sont lentes, une cible qui bouge peut donc les éviter de loin. Au-delà de 35 m, on vise à la main. Une roquette par recharge : la forte secousse ne gêne presque pas.

**Flamethrower :** il accroche aussi des cibles plus éloignées du viseur que les autres armes car elles sont proches et bougent beaucoup. Une cible en feu qui s'enfuit est lâchée, mais elle continue de brûler.

**Pepper Gun :** le gaz n'atteint 8 m qu'avec une longue giclée. De plus près, une courte suffit.

**Throwing Knives :** ils sont lents et tombent en route, donc de loin ils touchent surtout les jambes. L'aim assist ne vise pas en avant de la cible : contre quelqu'un qui court sur le côté, il faut viser devant lui ou se placer face à lui.

**Armes de mêlée :** elles accrochent bien plus loin qu'elles ne touchent, exprès. L'accroche sert à foncer sur un ennemi, à tourner autour de lui en le gardant dans le viseur, et à rattraper celui qui s'enfuit. La portée elle-même ne change pas : environ 1,8 m entre les deux personnages, et environ 2,1 m avec la Sword et le Dragon's Tooth (calculé d'après les valeurs du jeu). Pour approcher quelqu'un en furtif, LT ne sert pas à grand-chose.

## Quelle cible il choisit

| | Valeur |
|---|---|
| Priorité | l'ennemi le plus proche du viseur, puis un allié ou un civil s'il n'y a pas d'ennemi |
| Temps pour atteindre la cible | 0,12 s |
| Cible suivante | coup franc du stick droit à gauche ou à droite, jusqu'à 60° de ce côté |
| Il lâche | quand LT est relâché, quand la cible meurt, quand le joueur se détourne de plus de 30°, ou après 0,3 s derrière un mur ou une porte |

## Comment ça a été mesuré

En jeu, dans le style de jeu Normal, avec les compétences Pistols au niveau **Trained**, Rifles et Heavy Weapons au niveau **Untrained**. La Mini-Crossbow et le PS20 dépendent de la compétence Pistols. Tirs faits à la main, sans l'aim assist :

| Arme | Résultat |
|---|---|
| Pistol | 5 tirs sur 6 touchés jusqu'à 30 m, 7 sur 13 de 30 à 35 m |
| Stealth Pistol | 8 sur 8 à 24 ou 25 m, 9 sur 12 de 27 à 31 m |
| Assault Rifle (rafales de 5) | 3 sur 4 de 20 à 25 m, environ 1 sur 2 à 26 ou 27 m |
| Sawed-off Shotgun | 4 sur 4 de 18 à 20 m, 1 sur 3 de 21 à 22 m |
| Assault Shotgun (cartouches normales) | 6 sur 10 de 29 à 32 m, seulement dans les jambes, 5 sur 15 de 33 à 41 m |
| GEP Gun | 9 roquettes sur 10 de 31 à 36 m ; plus près, l'explosion touche aussi |
| PS20 | 4 sur 4 de 36,5 à 38,4 m, 2 sur 5 de 41 à 44 m |
| Plasma Rifle | 6 sur 6 de 21,8 à 26,9 m, 1 sur 4 à 27,5 m, 0 sur 2 à 29 m |
| Flamethrower | touche toujours à 8,0 m, rarement à 8,2 m, jamais à 8,5 m |
| Pepper Gun | touche à 6,0 et 7,0 m avec une courte giclée, à 7,9 et 8,5 m avec une longue, 0 sur 3 de 12 à 21 m |
| Throwing Knives | 17 sur 17 de 14 à 19 m, 3 sur 4 juste avant 20 m, 0 sur 7 à 20 et 21 m |

Avec l'aim assist, sur des cibles en mouvement : 9 couteaux sur 10 touchent, de 1 à 6 m.

Les armes de mêlée ont été testées avec l'aim assist. Tous les coups à portée ont touché :

| Arme | Résultat |
|---|---|
| Baton | 12 sur 12 de 0,7 à 1,6 m |
| Combat Knife | 17 sur 17 de 0,7 à 1,5 m |
| Crowbar | 8 sur 8 de 0,7 à 1,7 m |
| Riot Prod | 4 sur 4 de 0,7 à 0,9 m |
| Sword | 6 sur 6 de 0,7 à 1,1 m |
| Dragon's Tooth | 4 sur 4 de 0,7 à 1,6 m |

Ce sont de petites séries : elles donnent un ordre de grandeur, pas un taux exact.

## Quelque chose ne va pas ?

Dites-nous quelle arme, à quelle distance, et avec quel niveau de compétence. Chaque arme a ses propres réglages, donc c'est facile à ajuster.

*Idée, choix des réglages et tests : Hiei-. Code et documentation : Claude.*
