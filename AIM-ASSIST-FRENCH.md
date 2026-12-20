# Aim assist : comment chaque arme est équilibrée

*[English version](AIM-ASSIST.md)*

> **En cours.** Cette option est préparée pour la version 1.6, elle n'est dans aucune release pour l'instant. Certaines armes ne sont pas encore réglées.

L'aim assist est **désactivé par défaut** : Settings > Controller > Gameplay Assists > Aim assist. Il ne marche qu'à la manette, tant que **LT** est tenu.

## Ce qu'il change, et ce qu'il ne change pas

Les armes elles-mêmes ne sont **pas modifiées**. Dégâts, précision, portée, cadence et recul sont ceux de Deus Ex: Revision. L'aim assist fait seulement deux choses :

1. **Il place le viseur** sur le torse de la cible, puis la suit tant que LT est tenu. Le stick droit reste libre, par exemple pour viser la tête.
2. **Il ramène le viseur** après le recul. Dans le jeu de base, la vue monte à chaque tir et ne redescend jamais seule : c'est au joueur de la ramener.

Un tir peut toujours rater : la dispersion de l'arme ne change pas. Monter une compétence d'arme reste aussi utile qu'avant, puisque l'arme devient plus précise et plus puissante.

Au clavier et à la souris, ou à la manette sans LT, tout se joue exactement comme dans le jeu de base.

## L'idée derrière les chiffres

- **S'il accroche, l'arme peut toucher.** La distance de chaque arme vient d'essais en jeu, faits à la main, sans l'aim assist.
- **L'aim assist, c'est pour l'action.** Les tirs lointains et posés se font toujours à la main.
- **Il ne doit pas rendre le jeu trop simple.** Les grosses armes gardent une forte secousse.

## Arme par arme

| Arme | Accroche jusqu'à | Lâche à | Angle (à moins de 5 m) | Recul avant | Recul après |
|---|---|---|---|---|---|
| Pistol | 30 m | 33 m | 12° (20°) | Untrained : environ 6° †<br>Trained : 1,9° | Untrained : environ 4° †<br>Trained : 1,4° |
| Stealth Pistol | 25 m | 28 m | 12° (20°) | Untrained : environ 2° †<br>Trained : aucun | Untrained : environ 1,5° †<br>Trained : aucun |
| Assault Rifle | 45 m * | 45 m * | 12° (20°) | 1,7° par balle, 26° après 15 | 1,5°, même en longue rafale |
| Sawed-off Shotgun | 20 m | 23 m | 12° (20°) | 52 à 54° | 21 à 24° |
| Assault Shotgun | 45 m * | 45 m * | 12° (20°) | 8,6 à 9,7° | 6,5 à 7,1° |
| Sniper Rifle | pas d'aim assist | | | | |
| Mini-Crossbow | 28 m | 31 m | 12° (20°) | aucun | aucun |
| Plasma Rifle | 45 m * | 45 m * | 12° (20°) | 13 à 16,6° | 10 à 11,7° |
| Flamethrower | 8 m | 9,4 m | 20° (25°) | aucun | aucun |

\* Distance par défaut, pas encore réglée pour cette arme. Les armes absentes du tableau n'ont pas encore été testées.

† Calculé d'après le code du jeu, pas mesuré. Tout le reste a été mesuré en jeu.

- **Accroche jusqu'à :** la distance la plus grande à laquelle LT trouve une cible.
- **Lâche à :** un peu plus loin, pour ne pas perdre la cible dès qu'elle recule d'un pas.
- **Angle :** l'écart maximum, sur le côté du viseur, auquel un ennemi est accroché quand on appuie sur LT. Le second chiffre vaut pour les ennemis à moins de 5 m environ. Pour les alliés et les civils, c'est 8° avec toutes les armes.
- **Recul avant :** jeu de base, pour un tir. La vue reste en haut, et le tir suivant s'ajoute.
- **Recul après :** avec l'aim assist, au plus haut. Le viseur revient ensuite sur la cible.
- **Niveaux de compétence :** le recul est donné pour Untrained, le niveau le plus bas, et il baisse quand la compétence monte. Les deux pistolets ont aussi Trained, le niveau utilisé pour les tests.

**Sniper Rifle :** pas d'aim assist, exprès : viser dans la lunette est assez facile.

**Mini-Crossbow :** les carreaux sont lents, donc une cible qui court est difficile à toucher. L'aim assist ne vise pas en avant de sa course.

**Flamethrower :** il accroche aussi des cibles plus éloignées du viseur que les autres armes car elles sont proches et bougent beaucoup. Une cible en feu qui s'enfuit est lâchée, mais elle continue de brûler.

## Quelle cible il choisit

| | Valeur |
|---|---|
| Priorité | l'ennemi le plus proche du viseur, puis un allié ou un civil s'il n'y a pas d'ennemi |
| Temps pour atteindre la cible | 0,12 s |
| Cible suivante | coup franc du stick droit à gauche ou à droite, jusqu'à 60° de ce côté |
| Il lâche | quand LT est relâché, quand la cible meurt, quand le joueur se détourne de plus de 30°, ou après 0,3 s derrière un mur ou une porte |

## Comment ça a été mesuré

En jeu, dans le style de jeu Normal, avec les compétences Pistols au niveau **Trained**, Rifles et Heavy Weapons au niveau **Untrained**. La Mini-Crossbow dépend de la compétence Pistols. Tirs faits à la main, sans l'aim assist :

| Arme | Résultat |
|---|---|
| Pistol | 5 tirs sur 6 touchés jusqu'à 30 m, 7 sur 13 de 30 à 35 m |
| Stealth Pistol | 8 sur 8 à 24 ou 25 m, 9 sur 12 de 27 à 31 m |
| Sawed-off Shotgun | 4 sur 4 de 18 à 20 m, 1 sur 3 de 21 à 22 m |
| Flamethrower | touche toujours à 8,0 m, rarement à 8,2 m, jamais à 8,5 m |

Ce sont de petites séries : elles donnent un ordre de grandeur, pas un taux exact.

## Quelque chose ne va pas ?

Dites-nous quelle arme, à quelle distance, et avec quel niveau de compétence. Chaque arme a ses propres réglages, donc c'est facile à ajuster.

*Idée, choix des réglages et tests : Hiei-. Code et documentation : Claude.*
