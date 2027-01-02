# Historique des modifications

![Anna Navarre devant Castle Clinton, où elle pouvait ne jamais arriver](docs/screenshots/v2.1/anna-castle-clinton.jpg)

*Les dernières nouveautés : les missions 1 à 4 vérifiées sur les cartes de Revision 1, de Revision 2 et du jeu d'origine, et les bugs trouvés en route corrigés, comme Anna Navarre coincée dans une haie de Battery Park. Les sauvegardes peuvent aussi être nommées à la manette.*

[English version](CHANGELOG.md) · [README en français](README-FRENCH.md)

Historique du portage de DXController vers Deus Ex: Revision, impasses comprises. La
version la plus récente est en premier. Dans la version en cours, les dernières modifications sont aussi en premier ; dans les
plus anciennes, c'est l'ordre dans lequel les choses ont été faites.

Tout le code, les analyses et les corrections de ce portage ont été faits par Claude
(l'assistant IA d'Anthropic). Hiei- a eu l'idée de départ, a fait des suggestions, a compilé
la partie script (UCC sous Windows) et s'est chargé de tous les tests en jeu (manette Xbox One,
clavier AZERTY français) ; les « plante », « ça marche », etc. ci-dessous sont ses retours.

## v2.1 (en cours) : les marqueurs d'objectifs, et le mod en français

Commencée le 27 décembre, juste après la sortie de la v2.0, sur la branche `objective-markers`, fusionnée dans la
principale le 28 décembre. Rien de tout cela n'est encore dans une release. Cette partie s'écrit au fur et à mesure, tests compris, avec ce qui n'a pas marché.

### L'entraînement, en français, sur les nouvelles cartes

Revision 2.0 apporte aussi de nouvelles cartes pour l'entraînement. Hiei- l'a fait du début à la fin à la manette, avec le jeu en français, en style Normal : les instructeurs citent les boutons de la manette, en français,
et rien n'est coupé. Leurs phrases n'ont pas changé avec la 2.0. C'était le dernier texte du mod jamais vu en français dans le jeu.

![Gunther explique comment désamorcer une GLO à la manette](docs/screenshots/v2.1/training-french.jpg)

### Explosé en pleine discussion

*(spoiler de la mission 3)* Hiei- s'est fait sauter avec Anna Navarre, juste au moment où une discussion commençait : « General protection fault ». La caméra des dialogues se souvient des personnages qu'elle montre, et rien ne la prévient
quand l'un d'eux disparaît. Elle cherchait encore Anna. Un point faible du jeu, qui peut arriver dans n'importe quelle discussion, sans cheats.

Dans le build 2.0.68, le mod les vérifie avant chaque image, et montre le joueur à la place dès que l'un d'eux a disparu. Hiei- a réessayé avec le build précédent, et ça n'a pas replanté : cette cause est la plus probable, pas une certitude. Avec le build 2.0.68, les dialogues sont inchangés, et il n'est pas revenu.

### Gunther n'attend plus dehors

*(spoiler de la mission 3)* Quand Anna Navarre est morte, le mod donne déjà l'objectif de l'hélicoptère (build 2.0.45, plus bas), mais seulement une fois sorti de l'avion. En revérifiant les trois fins à pied, Hiei- l'a tuée, a attendu, et a cru la correction cassée.
Dans le build 2.0.66, le message de Gunther arrive dans l'avion même : cinq secondes après le dernier message radio ou la dernière discussion, pour qu'Alex puisse d'abord dire ce qu'il en pense. Hors de l'avion, il arrive toujours tout de suite. **Vérifié par Hiei-** sur les cartes de Revision 2.

Il a aussi remarqué qu'Alex parlait maintenant en dernier : le jeu ne lance son message que près de la sortie de l'avion. Dans le build 2.0.67, le mod lance les deux, dans le bon ordre : Alex environ trois secondes après la mort d'Anna, puis Gunther. **Vérifié par Hiei-**, jusqu'à la fin de la mission, sur les cartes de Revision 1, de Revision 2 et d'origine.

### Quand les cheats cassent l'histoire

*(spoiler de la mission 3)* Pendant le contrôle de la mission 3 avec les cheats, Anna Navarre venait vers Hiei- dans l'avion et ne disait rien. Pas un bug : elle ne parle qu'à un joueur qui a entendu un message radio à l'entrée de l'héliport,
et le cheat Fantôme traverse cet endroit sans le déclencher. Jock, à la fin de la mission, a besoin du même message. Claude l'a d'abord pris pour un trou du jeu et a écrit une correction (build 2.0.65), retirée avant même d'être compilée :
sans cheats, personne ne peut rater ce message. Refait à pied, il est bien là. Le README prévient maintenant.

![Le message raté par Fantôme, à l'entrée de l'héliport](docs/screenshots/v2.1/helibase-message-french.jpg)

### Anna Navarre, coincée dans un buisson

*(spoiler de la mission 2)* À Battery Park, Anna court vers Castle Clinton, et parfois n'y arrive jamais : elle reste dans une haie, contre un lampadaire. Vu par Hiei- et par un autre joueur sur Steam après la mise à jour de Revision 2.0,
puis filmé par Hiei- sur les cartes de Revision 1 aussi.

![Anna contre la haie et le lampadaire, à Battery Park](docs/screenshots/v2.1/anna-bush.jpg)

Le chemin qu'elle doit suivre passe en plein dans un buisson que Revision a ajouté à l'entrée ; la carte d'origine n'a pas de haie à cet endroit. La carte et ses buissons sont les mêmes qu'avant Revision 2.0, mais Hiei- avait
joué ce passage plein de fois sans jamais le voir : le piège était là, et quelque chose dans le code de la 2.0 l'y envoie sans doute, même si ce n'est pas à chaque fois. Quoi exactement, ce n'est pas trouvé. Dans le build 2.0.64, les deux buissons autour de ce lampadaire n'arrêtent plus que le joueur, et plus les personnages. Si elle y reste quand même six secondes, le mod la met de l'autre côté de la haie.
C'est une correction à part, facile à retirer, et qui s'éteint toute seule si Revision déplace ces buissons. **Vérifié par Hiei-**, qui l'a suivie jusqu'au bout, sur les cartes de Revision 1 (style Human Revolution) et sur celles de Revision 2 (Normal) : elle y arrive toute seule les deux fois.

![Anna devant Castle Clinton, avec le build 2.0.64](docs/screenshots/v2.1/anna-castle-clinton.jpg)

### Nommer une sauvegarde à la manette

En cherchant le clavier virtuel pour tester la correction ci-dessous, Hiei- a ouvert l'écran de sauvegarde : il n'y en avait pas. Le nom d'une sauvegarde ne se tapait qu'au vrai clavier, un oubli qui datait de la première version du mod.

Dans le build 2.0.63, **Y** ouvre le clavier virtuel sur le nom, avec majuscules et minuscules, et la légende le dit. A sauvegarde ensuite avec ce nom. Comme les noms du jeu sont longs, X peut maintenant rester appuyé pour effacer, ici et partout où ce clavier s'ouvre. **Vérifié par Hiei-**.

### Un plantage en chargeant une sauvegarde

En passant d'une sauvegarde à l'autre, en appuyant beaucoup sur A, Hiei- a eu un « General protection fault ». La fenêtre d'erreur cite une fonction du mod. Quand un niveau se charge, les fenêtres du jeu sont détruites une par une,
et pour chacune, le mod regardait son clavier virtuel, même quand celui-ci n'existait déjà plus. La plupart du temps, ça ne se voit pas ; cette fois, ça a planté.

Dans le build 2.0.62, le mod oublie chacune de ses fenêtres dès qu'elle est détruite. Le plantage n'a pas été reproduit : cette cause est donc la plus probable, pas une certitude. Il n'est pas revenu pour l'instant dans les parties de Hiei-.

### Le commandant épargné, et plus rien à faire

*(spoiler de la mission 1)* De retour à la Statue pour une autre vérification, Hiei- a donné la réponse agressive au commandant, puis l'a laissé en vie : pas de message radio, et plus aucun objectif. Le jeu donne celui du QG
après la réponse calme, ou une fois le commandant mort, et oublie cette troisième voie, alors qu'un succès l'attend (All Bark, No Bite). Le jeu d'origine fait pareil.

Dans le build 2.0.61, le mod donne cet objectif, avec le texte du jeu, et son marqueur mène au QG. Paul le ferme, comme d'habitude. **Vérifié par Hiei-** sur les cartes de Revision 1, de Revision 2 et d'origine.

### Sur le terrain d'aviation, un objectif sans marqueur

*(spoiler de la mission 3)* Vu par Hiei- sur le terrain d'aviation, pendant son contrôle des cartes de Revision 2 : un objectif dans la liste, mais pas de marqueur. « Localisez le terrain d'aviation » guidait jusqu'à cette carte, puis n'avait plus rien à montrer,
alors que le jeu ne le ferme que quand un message radio donne l'objectif suivant, près des quais ou à la sortie de l'ascenseur. Ses sauvegardes montrent le même trou dans son run principal, sur les cartes de Revision 1. Le cheat Fantôme le fait durer : il traverse cet endroit sans déclencher le message.

Dans le build 2.0.60, le marqueur montre le plus proche des deux endroits où le message se lance, puis passe à l'objectif suivant. Ce sont les mêmes sur les cartes de Revision et sur celles d'origine. **Vérifié par Hiei-** avec les cartes de Revision 2 en style Normal, puis avec celles de Revision 1 en style Human Revolution : le message attend au bout du tuyau. Bon aussi sur la carte d'origine.

### Les marqueurs sur les cartes d'origine

Jusqu'ici, les marqueurs sur les cartes du jeu d'origine n'avaient été vérifiés que dans les fichiers. Hiei- y a commencé une partie, en style Biomod, avec les cheats : **les missions 1 à 4 sont bonnes**.
Les suivantes viendront au rythme de son run principal, une mission à la fois.

### Encore un hélicoptère sans objectif

*(spoiler de la mission 2)* Une fois le générateur détruit, Alex annonce à la radio qu'un hélicoptère attend sur le toit, et ferme l'objectif. Aucun autre ne le remplace : vu par Hiei-, revenu en mission 2
pour les cartes Echelon. Ce n'est pas nouveau : le message est le même dans le jeu d'origine. Dans le build 2.0.58, le mod ajoute l'objectif manquant, et son marqueur montre le toit, ou le chemin de l'entrepôt.
Vérifié dans les fichiers pour les cartes de Revision et pour celles d'origine, comme l'objectif de la mission 3 plus bas. **Vérifié en jeu par Hiei-** sur les cartes de Revision, en style Normal et, avec une ancienne sauvegarde, en style Human Revolution.

Mais il restait dans la liste en mission 3, vu par Hiei- de retour sur Liberty Island : entre deux missions, le jeu n'efface que les objectifs secondaires et ceux qui sont terminés, et rien ne fermait celui-là.
Dans le build 2.0.59, le mod l'enlève dès qu'on quitte la mission 2. **Vérifié par Hiei-**, qui a repris l'hélicoptère du toit dans ses trois parties.

### Une porte qui ne s'ouvrait pas pour un homme invisible

En essayant le nouveau QG avec les cheats, Hiei- est resté bloqué devant une porte vitrée, en bas des marches. Ce n'est pas un bug de Revision : elle est automatique, et le cheat Invisible cache
le joueur à tout, même aux déclencheurs du jeu. Des événements de l'histoire pouvaient être ratés de la même façon. Avec le mod, ils le remarquent à nouveau, et les gardes toujours pas.

Dans le build 2.0.56, la porte restait fermée quand même. La raison : une sauvegarde garde la liste des événements que son joueur écoute, et la sienne datait d'avant cette correction. Le build 2.0.57 met cette liste à jour : avec la même sauvegarde, la porte s'ouvre. **Vérifié par Hiei-**.

### Revision 2.0, « Echelon »

Revision est passé en 2.0 le 1er janvier, en plein milieu du run de Hiei-, avec de nouvelles cartes pour l'entraînement, Liberty Island et le QG de l'UNATCO. Comparé
avant de compiler : tout ce que le mod utilise est toujours là dans les cinq styles, et sur les neuf nouvelles cartes de l'histoire, aucun objectif n'a perdu son marqueur ; ils suivent les nouveaux emplacements. Les
cartes de Revision 1 n'ont pas bougé, et se choisissent dans les options du jeu (Map Type) : Hiei- finit son run dessus. Le build 2.0.53 a été compilé pour
la nouvelle version.

Revision 2.0 active ses nouvelles cartes tout seul, même en pleine partie, alors que son propre menu dit de ne changer de cartes qu'avant d'en commencer une nouvelle. Hiei- voulait les cartes de Revision 1
par défaut avec le mod : il les remet **une seule fois**, au premier lancement avec Revision 2.0, et redémarre le jeu. Ensuite, le Type de niveaux (Map Type) reste comme le joueur l'a réglé. Build 2.0.54 ; les marqueurs
sont en cours de vérification sur les cartes Echelon, mission par mission.

![Le message du mod, par-dessus le menu principal de Revision 2.0](docs/screenshots/v2.1/maps-message-french.jpg)

**Une des corrections du mod cassait le Type de niveaux avec Revision 2.0.** Elle enlevait les deux dossiers de cartes de la liste, et comptait sur Revision pour remettre ceux qu'il faut ; Revision 2.0
ne le fait plus. Choisir Revision 2 ne laissait que ses propres cartes et celles du jeu d'origine : la mission 2 se serait jouée sur celles d'origine. Trouvé dans les réglages de Hiei-
avant qu'il y arrive, et corrigé dans le build 2.0.55.

**Missions 1 à 4 sur les cartes Echelon : tous les marqueurs sont bons, vérifié par Hiei-.** Il ne reste que la mission 5. Dans la mission 1, l'un d'eux contredit le texte de son objectif, et c'est le texte qui a tort : Anna attend toujours
« au Niveau Un », en anglais aussi, alors que la nouvelle salle de repos est au même étage que le bureau de Manderley.

### La mission 4, la fin

Hiei- a fini la mission 4 avec le build 2.0.52 : l'assaut de l'hôtel, la rue, le métro, Battery Park. Les marqueurs étaient bons tout du long, et rien du mod dans le journal.
Une faute de plus dans les dialogues français, dans une réplique de Gunther.

### Des cellules qui s'utilisent toutes seules

Dans le jeu, quand l'énergie est vide, toutes les modifications s'arrêtent, et il faut utiliser une cellule à la main, même avec dix dans le sac : en plein combat, sous
cape, c'est le pire moment. L'idée de Hiei- : tant qu'il reste des cellules, la recharge devrait se faire toute seule. Nouvelle option, **Cellules auto** (*Aides de jeu*,
deuxième page, désactivée par défaut) : une seule cellule à la fois, quand l'énergie est presque à zéro, et seulement si quelque chose en consomme. Build 2.0.51. **Vérifié par Hiei-** dans le métro, sous cape : une cellule utilisée, 25 points rendus, la cape toujours active (image en haut de cette page). Modifications éteintes, aucune cellule ne part.

![La deuxième page des Aides de jeu, maintenant pleine, avec la nouvelle option en bas](docs/screenshots/v2.1/gameplay-assists-2-cells-french.jpg)

Les deux pages ont maintenant dix options chacune, mais pas la même hauteur : Hiei- a vu tout sauter en passant de l'une à l'autre avec LB et RB. Même taille pour les deux dans le build 2.0.52, **vérifié par Hiei-** (image ci-dessus).

![Une cellule bio-électrique utilisée toute seule, les deux capes toujours actives](docs/screenshots/v2.1/auto-cell.jpg)

### Un robot-mec trop bavard

![La fenêtre du robot-mec : le texte est coupé en haut et en bas](docs/screenshots/v2.1/repair-bot-before-french.jpg)

Pendant qu'un robot-mec se recharge, son message en français prend une ligne de plus que la fenêtre : comme le texte est centré, tout remonte, et il est coupé des deux côtés.
Hiei- l'a vu décentré « des fois » : c'était seulement pendant la recharge. Le mod y met maintenant un message plus court, pour le robot-med aussi. Et l'aide en bas affichait
« A Recharger » même avec le bouton grisé : plus maintenant.

Cinq fautes de plus dans les dialogues français, dont une faite 14 fois (« grand'chose », qui s'écrit « grand-chose » depuis longtemps). Build 2.0.50.

![La même fenêtre maintenant, juste après une recharge : l'aide ne propose plus que « Fermer »](docs/screenshots/v2.1/repair-bot-after-french.jpg)

Essayé plusieurs fois, le texte reste en place : **vérifié par Hiei-**.

### La cape, et la roue qui glissait

Dans l'entrepôt de la mission 4, Hiei- a vu des soldats dans l'escalier, s'est mis sur le côté, a activé sa cape, et ils lui ont tiré dessus quand même.
L'enregistrement a montré deux choses différentes.

**La roue a choisi la mauvaise augmentation.** La cape était bien sélectionnée, mais au moment de relâcher, le stick a glissé sur la case voisine pendant une image,
un trentième de seconde, juste avant que la roue se ferme : c'est l'Invisibilité radar qui s'est activée. Son arme, qui devient transparente avec la cape,
n'avait pas changé. Une case seulement effleurée en relâchant ne compte plus : c'est celle tenue juste avant qui est choisie, sur la roue des armes aussi.

**Même avec la bonne cape, ils auraient continué à tirer.** Le jeu rend invisible un joueur sous cape, mais ceux qui l'attaquent déjà visent sa vraie
position tant qu'ils n'ont pas passé environ cinq secondes sans le voir. Nouvelle option, **Cape : ennemis semés** (*Aides de jeu*, deuxième page, désactivée
par défaut) : quand une cape se met à agir, ceux qui attaquent partent tout de suite à sa recherche, là où il était. Pareil avec l'Invisibilité radar pour les robots ;
les tourelles et les caméras le perdaient déjà tout de suite. Quelqu'un qu'il bouscule réagit toujours. Build 2.0.48.

**Le premier essai ne suffisait pas.** Toujours sous cape, Hiei- a assommé un soldat à la matraque, et les deux d'à côté lui ont tiré dessus. Dans le jeu, la victime
prévient les autres, et cette alerte leur donne la position exacte du joueur : ils repassaient à l'attaque, pour cinq secondes de plus. Le premier essai
n'agissait qu'au moment où la cape s'active ; il agit maintenant tant qu'il est invisible. Ils s'alarment et cherchent, c'est normal, mais ne tirent pas sur ce qu'ils
ne voient pas, sauf s'il les touche. Build 2.0.49.

![Le même soldat, avant et après la cape](docs/screenshots/v2.1/cloak-before-after.jpg)

**Vu sur l'enregistrement suivant de Hiei- :** sous le feu, il active la cape, et le soldat s'arrête aussitôt (« Il a réussi à s'enfuir », dit-il). Plus tard, toujours sous cape, il assomme deux
soldats proches l'un de l'autre, l'un après l'autre, et personne ne lui tire dessus. Bousculés, ils se retournent et bougent, mais ne tirent pas :
gardé comme ça, **vérifié par Hiei-**. Un robot, avec l'Invisibilité radar : il arrête
de tirer quand il disparaît, et le tue quand il réapparaît devant lui. **Vérifié par Hiei-** aussi.

### La mission 4, première partie

**La première partie de la mission 4,** 54 minutes en deux enregistrements, une image toutes les vingt secondes : les marqueurs sont bons sauf un, du QG de l'UNATCO
aux deux ordinateurs de l'entrepôt. Trois fautes de plus dans les dialogues français, dont une faite 22 fois (« Et bien » pour « Eh bien »), corrigées dans le build 2.0.46.

Hiei- a vu ce que les images n'avaient pas montré : après la discussion avec Manderley, aucun marqueur dans le QG de l'UNATCO, seulement une fois dehors. Cet
objectif, aller à l'héliport, sert dans deux missions, et la sortie du QG n'était connue que pour l'autre. Build 2.0.47, **vérifié par Hiei-**.

### Le retour, à la fin de la mission 3

*(spoiler de la mission 3)* Avec Anna Navarre morte, rien ne disait à Hiei- de retourner à l'hélicoptère : l'objectif sur
Lebedev restait ouvert, et son marqueur montrait l'avion ; et s'il le tue, il se ferme, mais rien ne le remplace. Le jeu a un message radio qui ferme cet objectif et donne celui de l'hélicoptère, mais
il ne s'est pas joué chez lui. Le mod le lance maintenant à la sortie de l'avion, et le marqueur suit. Build 2.0.45, **vérifié par Hiei-** dans les deux cas, et avec Anna vivante, où
le jeu donne l'objectif lui-même et le mod ne s'en mêle pas.

### Le radar du style Human Revolution, gratuit

Dans les autres styles, l'option Radar donne tout le radar d'un coup. Dans le style Human Revolution, elle ne faisait rien : le radar y est fait
de sept augmentations, à un point chacune. Hiei-, en plein milieu de sa partie, a remarqué que les premiers points y passent tous : ce style
était donc plus dur que les autres, sans bonne raison.

L'option y marche maintenant aussi : elle installe les sept augmentations, sonar compris, et **rend les points** déjà dépensés, même dans une partie
en cours. Désactivée, elle reprend ce qu'elle a donné : impossible de gagner les points deux fois.

**Le premier essai n'a rien fait.** Hiei- avait acheté les sept, et son stock est resté à 3 points au lieu de 10. Ce style range ses augmentations
dans une classe à lui, organisée autrement : le mod lisait la liste des autres styles, vide ici. Le nom resté sans son espace
avait la même cause. Corrigé dans le build 2.0.43, **vérifié par Hiei-**, dans sa partie en cours et dans une nouvelle.

### Des cheats perdus dans un ascenseur

| Avant l'ascenseur | En haut |
|---|---|
| ![Mode Dieu et Invisible sont activés](docs/screenshots/v2.1/cheats-lift-before.jpg) | ![Les deux sont désactivés](docs/screenshots/v2.1/cheats-lift-after.jpg) |

Hiei- prend un ascenseur pendant un test, et ses cheats sont désactivés en haut. Cet ascenseur mène à une autre carte, et le jeu oublie Mode Dieu, Fantôme,
Invisible et Vue externe à chaque changement de carte. Ils restent maintenant activés jusqu'à ce qu'on les désactive, comme Munitions illimitées
et Amphibie le faisaient déjà. Build 2.0.42, **vérifié par Hiei-** avec le même ascenseur.

### Un digicode sans code

Hiei- a perdu du temps sur l'aérodrome, devant une porte du hangar (seulement sur les cartes de Revision).

![La porte du hangar et son digicode](docs/screenshots/v2.1/hangar-keypad.jpg)

Les créateurs de la carte ont écrit `????` comme code. Pour le jeu, ça veut dire quatre chiffres au hasard : ils ne sont écrits
nulle part, et le digicode ne se piratait pas non plus. Il voyait trois solutions : lui donner un code qui existe, le désactiver, ou le rendre
piratable. C'est la dernière qui a été retenue : il demande autant de décodeurs que l'autre porte du hangar, dont le code se trouve. Build 2.0.39, **vérifié par Hiei-** en jeu.

### La mission 3, jouée sur les cartes de Revision

**La mission 3, presque entière,** en cinq enregistrements, près de deux heures et demie, avec le build 2.0.38. Cette fois,
une image toutes les vingt secondes a été regardée : sur toutes celles en jeu où il y avait un objectif, le marqueur était là, d'une
carte à l'autre, l'étage et la distance suivant ses déplacements. Trois fautes de plus dans les sous-titres français (des pluriels, et « Sécessioniste »),
corrigées dans le build 2.0.39.

### 509 sodas

Le sac plein, Hiei- s'est demandé combien de sodas tiennent dans une case : 10, et le jeu refuse le 11e même s'il reste des cases.
Aucune raison technique, juste un nombre dans chaque objet. Sa première idée était 99, puis un doute : y a-t-il seulement 99 médikits
dans le jeu ? Les cartes ont été comptées, au sol et dans les caisses, sans ce que portent les personnages :

| | Limite du jeu | Cartes Revision | Cartes d'origine |
|---|---|---|---|
| Médikits | 15 | 111 | 66 |
| Décodeurs | 20 | 150 | 128 |
| Passe-partout | 20 | 74 | 55 |
| Cellules bioélectriques | 30 | 186 | 125 |
| Sodas | 10 | **509** | 198 |
| Gnôles | 10 | 341 | 177 |

D'où *Piles de 99*, une nouvelle option, **désactivée par défaut** : *Nourriture* (avec les boissons, et les cigarettes jusqu'à 50) ou
*Tout*. Si on la désactive avec 40 sodas, on les garde, et le jeu n'en prend plus tant qu'il en reste 10 ou plus. Build 2.0.35,
premier essai en jeu : 99 sojas dans une case, et le 100e refusé.

Deux succès demandent de porter le maximum : *Infiltrator* (passe-partout et décodeurs) et *Ready for Action* (médikits et cellules
bioélectriques). Le jeu compare avec la limite, donc *Tout* en demandait 99 de chaque, alors que les cartes n'ont que 74 passe-partout.
Le mod les donne maintenant aux nombres habituels, 20 et 20, 15 et 30, avec la fonction du jeu : toujours pas après des cheats (idée de
Hiei-, build 2.0.38, *pas encore testé*).

![L'inventaire agrandi, avec 99 sojas dans une case](docs/screenshots/v2.1/stack-99-french.jpg)

### 56 cases au lieu de 30

L'idée suivante de Hiei-, toujours pour le même sac : *Inventaire agrandi*, une nouvelle option des Aides de jeu, **désactivée par
défaut**. Le jeu a un mode où chaque arme ne prend qu'une case, mais un fusil aussi gros qu'un soda, ça ne lui plaisait pas. Les
objets gardent donc leur forme, et ce sont les cases qui rétrécissent : 7 x 8 dans le même cadre. Builds 2.0.30 à 2.0.35, tout
vérifié en jeu : LT, le ramassage au-delà de 30 cases, l'échange à la manette et à la souris, le chargement d'une sauvegarde, le
changement de carte.

| Sans l'option | Avec |
|---|---|
| ![L'inventaire habituel, 30 cases](docs/screenshots/v2.1/bag-30-french.jpg) | ![Les mêmes objets dans 56 cases](docs/screenshots/v2.1/bag-56-french.jpg) |

![Le même inventaire après LT](docs/screenshots/v2.1/bag-56-tidied-french.jpg)

*Un appui sur LT, et la moitié du sac est libre.*

- **La grille** fait partie de l'image de fond du jeu. Le mod dessine l'image autour, et la nouvelle grille avec des morceaux de
  l'ancienne : aucune image nouvelle, et les couleurs suivent toujours le thème.
- **Les icônes.** Le jeu coupe une icône trop grande au lieu de la réduire : le mod dessine donc les objets lui-même. Un nombre
  d'exemplaires n'est plus qu'un chiffre, car « Nombre: 5 » est plus large qu'une case. Une fois le sac plein, ces chiffres se
  lisaient mal sur les icônes chargées, comme les boîtes de modifications d'armes : ils sont maintenant dans le coin, avec un
  contour noir (build 2.0.31, vérifié en jeu). Certains objets montraient alors deux chiffres tout seuls, celui du haut étant leur
  place dans la barre de raccourcis : la quantité s'écrit maintenant « x7 », et le numéro de la barre est en blanc, dans le coin opposé,
  en haut à gauche (build 2.0.34, vérifié en jeu).

![Les 56 cases pleines](docs/screenshots/v2.1/bag-56-full-french.jpg)

- **Trente, partout.** Le jeu retient les cases prises dans une liste de 30, pas une de plus. Le mod a la sienne, de 64.
- **La désactiver** avec plus de 30 cases d'objets : l'option cherche d'abord comment tout mettre dans la petite grille, et refuse
  s'il n'y a pas moyen. Rien n'est jeté.

![L'option refuse de se désactiver avec un sac plein](docs/screenshots/v2.1/bag-56-refused-french.jpg)

Avec 28 cases prises, elle accepte, et remet tout dans la petite grille :

![Retour à 30 cases, avec tous les objets](docs/screenshots/v2.1/bag-back-to-30-french.jpg)

Et une sauvegarde faite avec le grand sac, chargée avec l'option désactivée ? Hiei- a posé la question, puis essayé : le sac restait
grand, vu le nombre d'objets, mais le menu disait *Désactivé* avec 56 cases sous les yeux, et il aurait rétréci tout seul plus tard.
Maintenant, c'est la sauvegarde qui décide : faite avec le grand sac, elle réactive l'option, et seul le joueur la désactive (idée de
Hiei-, build 2.0.37, vérifié en jeu).

### Un inventaire qui n'est plus un casse-tête

Hiei- s'est battu avec son inventaire pendant toute la deuxième mission, et a dû refuser des sodas qui l'auraient bien aidé
ensuite. *Deus Ex* cherche une place libre de la bonne forme, et refuse l'objet s'il n'y en a pas, même s'il reste assez de cases
éparpillées. À la souris, on peut poser un objet sur un autre pour les échanger. À la manette, la case devenait seulement rouge :
dans un sac plein, on ne pouvait presque rien bouger. Dans le build 2.0.29, vérifié en jeu :

- **Échanger :** un objet peut être posé sur d'autres. Ils prennent sa place, ou vont à la place libre la plus proche.
- **LT réorganise** la grille : les gros objets d'abord, les petits dans les trous. Rien ne bouge si cela ne libère pas une plus
  grande place, et la barre de raccourcis ne change pas.
- La croix continue tant qu'on reste appuyé en déplaçant un objet, et le clic du stick droit maintenu jette toute la pile.
- **Rangement auto**, une nouvelle option des Aides de jeu, désactivée par défaut : un objet qui ne rentre pas est pris si on peut lui
  faire de la place en réorganisant. Essayé d'abord sur 2 415 sacs inventés où l'objet était refusé alors qu'il restait assez de
  cases : 2 412 ont pu le prendre.

Hiei- a ensuite tout éparpillé exprès pour tester l'option : 15 cases vides, et un fusil d'assaut qui demande une place de 2 x 2.

| Sans l'option | Avec |
|---|---|
| ![L'inventaire éparpillé](docs/screenshots/v2.1/inventory-before-french.jpg) | ![L'inventaire après avoir tout ramassé](docs/screenshots/v2.1/inventory-after-french.jpg) |
| ![Le fusil d'assaut est refusé](docs/screenshots/v2.1/inventory-refused-french.jpg) | En plus du fusil d'assaut, le fusil à lunette, le canon scié, l'arbalète et une bière rentrent aussi |

![La deuxième page des Aides de jeu, avec maintenant six options](docs/screenshots/v2.1/gameplay-assists-2-tidying-french.jpg)

### La mission 2, jouée sur les cartes de Revision

**La suite de la mission 2, Hell's Kitchen et le quartier des entrepôts,** une heure quarante avec le build 2.0.26. Les
marqueurs sont encore bons : objectifs principal et secondaires en même temps, chemin à travers les autres cartes, étage
au-dessus ou en dessous. Les dialogues vus dans la vidéo ont été relus, et 13 petites fautes de français sont corrigées. Build
2.0.28, *à vérifier*.

**Le début de la mission 2, Battery Park,** une heure enregistrée avec le build 2.0.25. Les marqueurs sont bons d'un bout à
l'autre : le baril, puis la personne à qui faire son rapport, puis le chemin vers la carte suivante, avec le triangle vers le
haut ou vers le bas quand l'objectif est à un autre étage. Les dialogues de cette vidéo ont aussi tous été relus. Une réplique
corrigée par le mod pendant la conversation restait fausse dans la page Conversations, qui garde le texte du jeu : la page est
maintenant corrigée aussi, y compris pour les conversations déjà enregistrées, vérifié en jeu avec le build 2.0.29. Un accent
manquant est aussi corrigé.

![La page Conversations, avec la réplique de Billy en entier](docs/screenshots/v2.1/conversations-billy-french.jpg)

### Recharger une arme pleine

En commençant la deuxième mission, Hiei- se demande pourquoi le jeu permet de recharger plusieurs fois sans tirer. Cela vient du
jeu : il ne regarde jamais ce qui reste dans l'arme. Cela ne coûte pas de munitions, seulement le temps du rechargement, et cela
n'aide pas à savoir si l'arme est pleine. Une nouvelle option des Aides de jeu, désactivée par défaut comme les autres, l'empêche :
le bouton ne fait rien, et un message dit que le chargeur est plein. Build 2.0.25, vérifié en jeu à la manette, au clavier et à la
souris.

En plein combat, Hiei- appuie tout le temps sur B, et le message revient sans arrêt. Il disparaît dans le build 2.0.26, *à
vérifier* : le bouton ne fait simplement rien, comme dans les autres jeux. Le message, pour mémoire :

![Le pistolet en main, et le message « Chargeur déjà plein »](docs/screenshots/v2.1/reload-full-french.jpg)

![La deuxième page des Aides de jeu, avec la nouvelle option](docs/screenshots/v2.1/gameplay-assists-2-french.jpg)

### L'enfant de Battery Park

Hiei- demande si ses dialogues, au début de la deuxième mission, ont été vérifiés. Pas vraiment : Claude n'en avait vu que
quelques phrases dans une vidéo, et l'avait confondu avec un autre enfant de la même mission. Tous ses textes ont maintenant été
comparés avec l'anglais : rien ne manque, et il n'y avait que deux petites fautes à corriger. L'une est dans une réponse de JC à
choisir, et le mod ne corrigeait pas encore les réponses : il le fait maintenant. Build 2.0.24, *à vérifier*.

### Les écrans de chapitre en français

| Avant | Après |
|---|---|
| ![L'écran de chargement du chapitre I, en anglais](docs/screenshots/v2.1/chapter-english.jpg) | ![Le même en français](docs/screenshots/v2.1/chapter-french.jpg) |

Une idée de Hiei- : chaque chapitre commence par un écran de chargement, resté en anglais dans un jeu en français. Le titre n'est
pas un texte, il fait partie de l'image, une pour chacun des 13 chapitres. L'anglais a été effacé et le français dessiné à la
place, avec les couleurs de chaque titre. Un premier essai utilisait une police ressemblante : Hiei- a trouvé ses lettres
bizarres et moins lisibles. Ce sont donc maintenant les vraies, découpées dans les 13 titres anglais, avec seulement les accents
en plus, et la même taille dans tous les chapitres. « Chapitre » est fait avec les lettres de « Chapter », déplacées. Plusieurs
titres sont des phrases des dialogues : ils restent donc proches de la version française.

Ils sont dans un fichier à part, `DXCChapitresFR.utx` : celui de Revision n'est pas modifié, et un jeu en anglais, ou sans ce
fichier, garde les écrans d'origine. Build 2.0.23, les deux premiers chapitres vus en jeu. Le fichier lui-même n'est pas encore sur GitHub.

Il n'y a pas de chapitre VII ni XIII : le jeu d'origine saute ces numéros, il ne manque rien.

### Des notes sur les images

![La page Images, avec une note écrite sur la photo du chef des terroristes](docs/screenshots/v2.1/image-note-french.jpg)

La page Images du PersOrdinateur permet d'écrire des notes sur les photos, mais elle attend un clic de souris : à la manette,
Hiei- ne pouvait que passer d'une image à l'autre. Maintenant, X affiche un petit cadre, à déplacer avec la croix ou le stick
droit, et A écrit la note à cet endroit, avec le clavier virtuel. La croix, à gauche et à droite, passe d'une note à l'autre :
A la modifie, Y la supprime. Une note laissée vide disparaît.

Build 2.0.18, où Hiei- a écrit celle de l'image, et trouvé deux erreurs. Sans note choisie, A les affiche ou les cache
toutes : la légende disait toujours « Voir les notes », même pour les cacher, et une fois cachées, le bouton A disparaissait, sans
moyen de les faire revenir. Corrigé dans le build 2.0.19.

Il a ensuite cherché comment supprimer une note : il fallait d'abord la choisir, et rien ne le disait, alors qu'à la souris la
dernière s'efface directement. Maintenant, la légende dit comment choisir une note, et Y est toujours là : il supprime la seule
note de l'image, ou, s'il y en a plusieurs, en choisit d'abord une pour montrer laquelle va partir. Build 2.0.20.

Puis une fausse alerte : pour une deuxième note, le cadre ne bougeait plus. Hiei- utilisait le stick gauche, alors que seuls la
croix et le stick droit marchaient. Le build 2.0.21 cherchait une autre cause, les touches gardées par la note qui vient d'être
écrite : il n'en reste qu'un cadre plus grand et une précaution. Mais le stick gauche est le plus naturel pour déplacer quelque
chose : il marche donc aussi depuis le build 2.0.22, avec lequel il a écrit trois notes
de suite.

### Les cheats, seulement une fois une partie lancée

Pour vérifier les marqueurs rapidement, Hiei- active *Activer les cheats* et *Mode Dieu* depuis le menu principal, lance une
partie : pas de mode Dieu. C'est normal, mais trompeur : un cheat agit sur le personnage de la carte en cours, et le menu
principal a le sien, remplacé par un nouveau au lancement d'une partie. Son idée : les bloquer à cet endroit. Au menu
principal, toute la page reste maintenant sur *Désactivé* et grisée, Armes, Objets et Modif. compris. La première ligne peut
encore être sélectionnée, juste pour lire pourquoi. *Activer les cheats* est retenu, et revient dans la partie. Build 2.0.17,
**vérifié par Hiei-**.

### Toute l'histoire d'un coup

La mission 2 était la suivante, un niveau à la fois comme prévu. Puis Hiei- demande : pourquoi pas tous d'un coup ? En effet :
ce qui dessine et suit les marqueurs est le même code partout, et chaque objectif a sa propre ligne dans une liste. Attendre
un test entre deux niveaux ne servait qu'à le faire attendre.

- Les **126 objectifs** du jeu ont maintenant une cible, avec les cartes de Revision et avec celles d'origine.
- Quand un objectif est dans une autre carte, le marqueur montre la porte la plus proche qui y mène, même s'il faut en
  traverser plusieurs. Les ascenseurs, les bateaux et les hélicoptères comptent comme des portes.
- Quand un objectif peut se faire à plusieurs endroits, c'est le plus proche qui est montré : le marqueur peut changer
  pendant qu'on marche.
- Un script lit maintenant toutes les cartes du jeu et dit où va chaque marqueur, et ce qui a changé depuis la dernière
  fois : corriger un niveau ne peut plus en casser un autre sans qu'on le voie.

Pas de liste ici de ce qui est marqué, pour ne pas dévoiler l'histoire : Hiei- est en pleine partie. Builds 2.0.15 et 2.0.16.
**Seule la mission 1 a été jouée avec les marqueurs.** Les autres viennent des fichiers du jeu : un marqueur peut encore viser
derrière un mur ou une porte fermée. Ils seront corrigés niveau par niveau, au fil de sa partie.

**Encore la mission 1, pour être sûr.** Comme le code a beaucoup grossi, Hiei- l'a refaite avec le build 2.0.17, en douze minutes
avec les cheats, et l'a enregistrée : les mêmes marqueurs aux mêmes endroits que dans la vidéo de la nuit, et pas de
ralentissement. Un seul lui a paru faux : en sortant de la statue, le QG est indiqué à droite, alors qu'il faut contourner par la
gauche. Il est juste : un marqueur montre **où** est l'objectif, pas le chemin pour y aller, comme dans *Human Revolution*.

### Une heure de vidéo

Hiei- finit la mission 1 d'une traite, sur les cartes de Revision, en Moyen, et l'enregistre : une heure, une seule mort, et
**tous les marqueurs justes** jusqu'au bateau. Il remarque seulement que la secrétaire de Manderley parle bizarrement : son
« Bienvenue au QG de l'UNATCO » était passé dans la réplique suivante.

| Avant | Après |
|---|---|
| ![Janice Reed, première phrase coupée](docs/screenshots/v2.1/janice-before.jpg) | ![La même phrase, entière](docs/screenshots/v2.1/janice-after.jpg) |

La vidéo a ensuite été regardée, une image toutes les dix secondes, et a montré d'autres petites choses :

- Trois fautes de plus dans les dialogues : Paul, le chef des terroristes, et JC devant Anna Navarre.
- Des messages en anglais, écrits directement dans le code du jeu : « Head shot! », « Distance bonus! » et « You earned »
  sont maintenant traduits.
- « XP - Next: », sur l'écran des modifications en style Human Revolution, devient « XP - Suiv.: ». « Prochain » en entier
  ne tenait pas dans l'onglet.
- « Piratage rapideMKI » devait retrouver son espace. Hiei- a vu le 31 décembre, avec le build 2.0.39, qu'il manquait toujours :
  le titre affiché est maintenant corrigé lui-même, dans le build 2.0.40, **vérifié par Hiei-**.

Quelques phrases raccourcies, plus loin dans le jeu, ont aussi été complétées. Build 2.0.14, **vérifié par Hiei-** pour
la secrétaire, l'écran des modifications et le tir en pleine tête ; les autres seront vus pendant la suite de sa partie.

### Des dialogues manquants, sur Liberty Island

Pendant sa partie, Hiei- remarque que deux personnages du premier niveau ne disent pas tout en français. Tous les dialogues
du jeu, près de 2 000 conversations, ont alors été comparés avec l'anglais.

- **La vendeuse d'armes**, à côté de Filben : ses munitions 30.06 à 300 crédits et son conseil d'entrer par l'arrière manquaient.
  À la fin de sa conversation, dans les cartes d'origine, les textes avaient deux répliques de décalage avec la voix : « Attendez
  une minute » s'affichait pendant qu'elle disait « I'd give you a break ». Deux répliques, « Merci » et celle sur son frère
  mort, n'existaient nulle part.
- **Filben** ne disait pas pourquoi il veut le chef vivant. L'auteur du patch l'avait déjà ajouté pour les cartes de Revision,
  mais pas pour celles d'origine : c'est sa phrase qui est reprise. La clé était aussi devenue un « code ».
- **Billy**, le gamin de Battery Park, ne demandait plus à manger. Même chose : la phrase n'était que dans les cartes de Revision.

C'est la seule de tout le jeu dont les textes sont décalés. Comme la même phrase peut être bonne à un endroit et fausse à un
autre, le mod reconnaît ces répliques au numéro de la voix enregistrée. Build 2.0.12, **vérifié par Hiei-** sur Liberty Island.

Son nom aussi : la traduction appelle « SDF » tous les sans-abri du jeu, alors que l'anglais fait des différences. Elle
s'appelle maintenant « Vagabonde » (Drifter Woman), les deux Hobo « Vagabond », et les quatre Homeless « Sans-abri ». Les
autres, appelés simplement Bum, restent « SDF ». Build 2.0.13, vérifié pour elle.

![La vendeuse d'armes de Liberty Island, avec sa phrase entière en français](docs/screenshots/v2.1/dialogue-corrected.jpg)

### Une caméra qui boite

*Player Bob*, la caméra qui monte et descend en marchant, s'appelait « Claudication » en français, ce qui veut dire boiter.
Hiei- s'est demandé ce que c'était. Avec le mod, c'est « Balancement caméra ». Build 2.0.11, vérifié.

![La page Options en français](docs/screenshots/v2.1/options-french.jpg)

### Plus de pluie en français, un bug de Revision

Avant de lancer l'enregistrement, Hiei- active *Effets météo*, revient sur la page : désactivé. En français, le jeu écrit
« Vrai » et « Faux », et cette ligne cherche le mot « True ». Elle affichait donc toujours Désactivé, et sortir de la page avec
OK coupait alors la pluie pour de bon.

Toutes les autres options de Revision ont été vérifiées, jusque dans le moteur : elles comprennent les deux. Mais le mod
faisait lui-même la même erreur à deux endroits : pour le choix de la modification à remplacer au robot médical, à la manette,
et pour une option de BioMod qui cache le viseur des armes à lunette. Tout est corrigé dans le build 2.0.10. **Météo et robot
médical vérifiés par Hiei-** (images ci-dessous, en style BioMod), pas encore le viseur.

| Le robot médical demande quelle modification remplacer | C'est fait |
|---|---|
| ![Course silencieuse choisie sur le corps, A pour remplacer et B pour annuler](docs/screenshots/v2.1/medbot-replace.jpg) | ![Amplificateur de vitesse installé à sa place](docs/screenshots/v2.1/medbot-replaced.jpg) |

### Des fautes dans les dialogues français

Hiei- commence sa partie, en français, et voit des fautes dans l'intro : « un nouvelle ère », « la ville mythique sur la
Montage »... Il y en a sept, déjà présentes dans les fichiers français du jeu d'origine. « Primary unit » était aussi devenu
« première équipe », alors que Page parle d'une seule personne. Le mod corrige ces phrases quand elles s'affichent, sans toucher
aux fichiers de la traduction. Les fautes trouvées pendant la partie pourront s'ajouter à la liste. Au début, seules les
conversations étaient concernées ; depuis le build 2.0.14, les messages radio et les phrases dites en passant aussi. Build 2.0.9, vu pendant la partie.

### Invisible, sans le cheat

Au menu principal, Hiei- a coupé puis remis *Activer les cheats* : *Invisible* était déjà activé (première image). Ce n'était pas le cheat. Au menu principal et dans les cinématiques, le jeu cache lui-même le joueur à
tout le monde, et la ligne de la page Cheats montre le vrai état du joueur. Elle y est maintenant désactivée et grisée.
Build 2.0.8, vérifié par Hiei- au menu principal, avec les cheats activés puis coupés.

| Avant : *Invisible* déjà activé, au menu principal | Après |
|---|---|
| ![La page Cheats, Invisible activé](docs/screenshots/v2.1/cheats-french.jpg) | ![La même page, Invisible désactivé et grisé](docs/screenshots/v2.1/cheats-french-2.0.8.jpg) |

### Le mod en français

Pour sa propre partie, en français, Hiei- a installé le patch de traduction française de Revision (par DXM). Il n'ajoute que
des fichiers de langue, mais les écrans du mod restaient en anglais au milieu. Ils sont maintenant traduits : menus,
descriptions, messages, légendes, roues, radar et clavier à l'écran, avec les mots de la version française officielle de
*Deus Ex*, comme le patch. Il faut un fichier de plus, `DXController.frt`, qu'un jeu en anglais ignore.
Dans cette page, les versions plus anciennes gardent les noms anglais : les menus du mod l'étaient encore.

| Avant | Après, avec le patch de traduction française | Le menu principal, sans les lettres entre parenthèses |
|---|---|---|
| ![La page Gameplay Assists en anglais](docs/screenshots/v2.0/gameplay-assists.jpg) | ![La même page en français](docs/screenshots/v2.1/gameplay-assists-french.jpg) | ![Le menu principal en français](docs/screenshots/v2.1/main-menu-french.jpg) |

- **L'entraînement.** Le mod remplace les touches du clavier citées par les instructeurs par les boutons de la manette,
  mais il cherchait les phrases anglaises. Il connaît maintenant aussi les françaises. *Vérifié sur les fichiers de
  texte, pas encore en jeu.*
- **Des textes d'aide coupés.** Le cadre en bas des menus contient deux lignes, et il en faut plus en français pour
  certaines options, comme Style de Gameplay. Le cadre s'agrandit maintenant avec le texte.
- **Un bouton par-dessus un autre.** Vu par Hiei- sur ses captures : sur les deux pages Aides de jeu, « Page suiv. » ou « Page préc. »
  recouvrait le « O » de OK. Le patch appelle Restore Defaults « Annuler changements » : trop long, et ce n'est pas ce
  que fait le bouton. Avec le mod, il devient « Par défaut » dans tous les menus, ceux de Revision compris.
- **Les lettres entre parenthèses.** « Difficile (H) », « Retour au jeu (B) » : la lettre soulignée est le raccourci
  clavier, et le patch l'ajoute derrière quand le mot français ne la contient pas. « Charger (L) » en avait même
  deux, et Hiei- a remarqué que c'est Alt+C qui marche : le L était un reste. L'anglais en a aussi quelques-unes,
  « Equip (U) ». Hiei- : c'est un mod manette, on peut les enlever, et sans le mod, le patch les affiche toujours. Le mod
  les cache dans tous les menus, sans toucher aux fichiers du patch ; les raccourcis eux-mêmes devraient encore marcher (*pas vérifié*).

Les deux premiers sont dans le build 2.0.6, les deux derniers dans le 2.0.7. **Vérifié par Hiei-** dans les menus, en français, avec un
journal propre ; l'entraînement a été fait en français plus tard (voir plus haut).

**De petites choses, en passant.** Deux objectifs visibles côte à côte : l'étiquette de l'un passe à gauche au lieu de
couvrir l'icône de l'autre (*à vérifier*). Et le jeu écrit maintenant son journal après un changement de cartes seul, ou de
New Vision, et plus seulement après un changement de style : vérifié.

### La souris avec deux écrans

Un bug de Revision, connu depuis des années, et laissé de côté dans la v2.0 : avec deux écrans, le pointeur de Windows
glisse sur l'autre, et le clic suivant envoie le jeu en arrière-plan. Revision lit la souris directement, sans ramener le
pointeur au centre, et ne le bloque dans l'écran que de temps en temps. Windows enlève ce blocage à chaque Alt+Tab. Le
mod le remet maintenant quand il manque, en plein écran seulement, et libère la souris dès que le jeu n'est plus devant.

Premier test : une demi-heure à la manette avec plusieurs Alt+Tab, sans plantage, et le journal montre que le blocage a
été remis huit fois. **Reste à le tester à la souris.**

### La mission 1, jouée et rejouée

Hiei- joue le niveau et l'enregistre, puis la vidéo est vérifiée image par image. Il connaît maintenant la mission 1
par cœur : tout ce qui servira aux autres niveaux se règle donc là.

| Ce qui n'allait pas | Maintenant |
|---|---|
| Avec *UI Scaling*, les marqueurs étaient énormes | dessinés plus petits |
| Deux marqueurs proches se recouvraient | les étiquettes s'empilent |
| Des marqueurs sous le radar, les messages ou la ceinture | ils s'arrêtent à côté |
| Quelqu'un derrière, en regardant le sol : la flèche indiquait le mauvais côté | calculée avec les angles, comparée au radar |
| Deux objectifs chez Manderley : deux fois le même marqueur | un seul |

Un deuxième passage, sur toute la mission, en a trouvé d'autres. Corrigé dans le build 2.0.1 :

- **Le mauvais étage.** Au QG de l'UNATCO, Anna Navarre avait une croix depuis le Level 2, alors qu'elle est au Level 1,
  et Manderley aussi depuis l'étage au-dessus de lui. On le voit sur l'image de la partie plus bas : S1, c'est Anna, et sa
  croix devrait être un triangle. Les étages du QG sont proches, environ 2 mètres entre Manderley et la salle de pause,
  et le mod en voulait 3. Il comparait aussi le milieu des corps, et Manderley est assis, sur une estrade.
  Il compare maintenant le sol sous chacun, avec des hauteurs lues dans les sauvegardes de Hiei-. **Vérifié**
  en retournant au QG : plus d'erreur d'étage.
- **Une étiquette loin de son icône.** Près du bord droit, ou à côté d'un marqueur hors de vue, une étiquette pouvait se
  retrouver sous une autre. Ceux qui sont visibles sont maintenant placés en premier.
- **Par-dessus la roue des armes.** Les marqueurs sont maintenant cachés tant qu'une roue est ouverte.
- Le menu principal affiche le numéro du build de test, pour être sûr de celui qui est installé.

**Avec les cartes d'origine aussi.** Hiei- a ensuite joué la mission sur les cartes de 2000 : tous les marqueurs et les
étages sont justes, avec la même liste. La salle de pause d'Anna y est un étage plus bas, à côté de la salle de réunion, et
son marqueur suit tout seul.

### Savoir où aller, comme dans Human Revolution

| Avant | Après |
|---|---|
| ![Le QG de l'UNATCO, sans marqueurs](docs/screenshots/v2.1/markers-off.jpg) | ![Le même endroit, avec les objectifs à l'écran et sur le radar](docs/screenshots/v2.1/markers-on.jpg) |

Une idée de Hiei-, qui ne connaît pas le jeu par cœur : les objectifs de *Deus Ex* ne sont que des textes, et rien ne
montre où ils se trouvent. Dans *Human Revolution*, un marqueur le fait. *Marqueurs d'objectifs* (*Objective markers*),
sur la deuxième page des Aides de jeu (*Gameplay Assists*), est **désactivé par défaut**, et marche aussi au clavier et à la souris.

- **Doré** pour les objectifs principaux (M1, M2...), **bleu** pour les secondaires (S1, S2...), avec la distance en
  mètres. Les numéros suivent la liste de l'écran Goals, l'objectif le plus récent en premier : ils **peuvent donc
  changer** en cours de route. Manderley passe de M1 à M3 quand deux nouveaux objectifs arrivent, puis remonte quand ils sont faits.
- Deux objectifs sur la même personne **ne font qu'un marqueur**, avec le numéro du plus récent : encore Manderley, pour
  lui faire le rapport et pour le briefing. Un principal et un secondaire restent séparés, puisque leur couleur diffère.
- Une **croix** au même étage, un **triangle** quand c'est au-dessus ou en dessous.
- Hors de vue, le marqueur glisse sur un ovale autour du réticule, avec une petite flèche qui dit où tourner. L'ovale
  a été mesuré sur des captures de Human Revolution.
- Le radar montre les mêmes icônes.
- Au choix : *Tous* (*All*), *Principal* (*Primary*) ou *Secondaire* (*Secondary*).

**Comment il trouve l'endroit.** Les fichiers du jeu disent quand chaque objectif commence et finit, mais pas où il se
trouve. Le mod vise un personnage, un objet ou une porte vers une autre carte, pas un point fixe. Un marqueur suit donc
quelqu'un qui s'en va, et la même liste marche avec les cartes de Revision et avec celles d'origine. Au début, les
objectifs étaient ajoutés un niveau à la fois ; depuis le build 2.0.16, le mod les connaît tous ([voir plus haut](#toute-lhistoire-dun-coup)).

## v2.0 : la vue à couvert, le radar, et tout ce qui a commencé depuis la v1.5

![Adam Jensen dans Human Revolution et JC Denton dans Revision avec le mod, tous deux à couvert](docs/screenshots/v2.0/adam-and-jc.jpg)

Troisième version publique, [revision-v2.0.0](https://github.com/davhuit/DXController-Revision/releases/tag/revision-v2.0.0).

Tout ce qui va de la v1.6 à la v1.9 est terminé ici, avec quelques nouveautés. La branche `gameplay-assists` a
été fusionnée dans la branche principale. Les options de la page Gameplay Assists sont toujours toutes
**désactivées par défaut**, et il y en a maintenant treize, sur deux pages.

| Page 1 | Page 2 |
|---|---|
| ![La première page de Gameplay Assists](docs/screenshots/v2.0/gameplay-assists.jpg) | ![La deuxième page : ce qui va dans l'inventaire](docs/screenshots/v2.0/gameplay-assists-2.jpg) |

**Ce qui change depuis la v1.5**

| | Avant | Dans la v2.0 |
|---|---|---|
| Viser à la manette | seulement à la main | *Aim assist*, réglé arme par arme |
| Les coins de mur | impossible de se pencher à la manette | croix gauche / droite ; *Third-person cover* pour le faire caché, vu de l'extérieur |
| Radar | seulement dans le style Human Revolution | *Radar* dans tous les styles |
| Medkit, biocell | à prendre en main, puis à utiliser | *Quick medkit and cell* : LB tenu, puis X ou Y |
| Les objets par terre | un appui chacun | *Walk over to pick up* : ramassés en marchant |
| Contenu d'une caisse cassée | à ramasser par terre | *Loot broken crates* : directement dans l'inventaire |
| Porte verrouillée, avec sa clé | prendre le porte-clés, déverrouiller, puis ouvrir | *Automatic keys* : s'ouvre directement |
| Roues des armes et des augmentations | LB et RB, fixes | *Swap wheels* : l'inverse |
| Coup de mêlée dans le dos | une zone étroite du dos | *Melee back assist* |
| Début de partie | pas de matraque pour assommer | *Start with a baton* |
| Fusil de précision et LAW | un seul zoom | *Sniper zoom levels* : trois |
| Lunette et laser sur la même arme | laser inaccessible à la manette | appui bref sur LT pour le laser, maintenu pour la lunette |
| Clic du stick droit en jeu | lâchait l'arme | ne lâche plus rien ; *Keep weapon in hand* : la range, ou la ressort |
| Cheats | à taper dans la console | cinq pages de menus |

### Se pencher aux coins : du miroir au couvert d'Adam Jensen

L'idée, et le modèle à suivre, sont de Hiei-. Voici comment ça s'est passé, étape par étape.

**1. Se pencher.** Le jeu sait le faire, mais la manette n'avait pas de bouton pour ça. À l'arrêt, maintenir la
croix à gauche ou à droite pendant 0,2 s penche maintenant le personnage ; un appui bref prend toujours
l'emplacement 2 ou 3 de la ceinture, comme n'importe quel appui en marchant. Ça marche aussi accroupi, et ça
ne dépend d'aucune option.

| Caché | Penché | Avec LT, l'aim assist accroche |
|---|---|---|
| ![Première personne, caché derrière le coin](docs/screenshots/v2.0/lean-hidden.jpg) | ![Première personne, penché au coin](docs/screenshots/v2.0/lean-out.jpg) | ![Première personne, penché avec l'aim assist](docs/screenshots/v2.0/lean-lt.jpg) |

Pendant les essais, Hiei- est tombé sur un miroir et a vu à quoi ressemble JC quand il se penche :

![JC penché, vu dans un miroir](docs/screenshots/v2.0/lean-mirror.jpg)

D'où son idée : passer à la troisième personne quand on se penche, comme dans Human Revolution.

**2. La caméra passe derrière.** Première version : seule la caméra passe le coin et JC reste caché, mais il est
face au mur. C'était joli, et raté : les tirs partaient toujours de JC, donc les fléchettes finissaient dans
le mur.

| JC face au mur | Les fléchettes de l'arbalète, dans le mur |
|---|---|
| ![Troisième personne, JC face au mur](docs/screenshots/v2.0/cover-facing-wall.jpg) | ![Trois fléchettes plantées dans le mur devant le joueur](docs/screenshots/v2.0/cover-darts-in-wall.jpg) |

Maintenant, la caméra, les tirs et l'aim assist partent tous du même point, à côté de JC.

**3. Dos au mur.** Encore une idée de Hiei-, en regardant Adam : JC se met dos au mur, des deux côtés. La
boussole se retournait avec lui ; corrigé.

| Coin à droite | Coin à gauche |
|---|---|
| ![JC dos au mur, coin à droite](docs/screenshots/v2.0/cover-right.jpg) | ![JC dos au mur, coin à gauche](docs/screenshots/v2.0/cover-left.jpg) |

**4. Avec LT, il sort vraiment.** Caché, RT tire à l'aveugle : le tir part jusqu'à 3° environ à côté du viseur.
Avec LT, JC se penche pour de bon et l'aim assist accroche, jusqu'à 30° du viseur. Il peut alors être vu. La
première version le faisait sortir de 40 unités, c'était trop ; c'est maintenant 20. Le viseur n'y passait pas
au rouge sur les ennemis : le jeu regardait depuis les yeux de JC, donc dans le mur. Corrigé aussi.

![Avec LT, JC se penche et vise](docs/screenshots/v2.0/cover-right-lt.jpg)

**5. Accroupi.** Oublié jusqu'au dernier soir. La caméra était si basse que JC remplissait l'écran ; elle est
maintenant plus haute. Sa tête peut dépasser d'un muret à l'écran : c'est seulement le dessin, plus grand que la place
qu'il occupe vraiment, et les gardes ne regardent que cette place.

| Avant | Après, caché | Après, avec LT |
|---|---|---|
| ![JC cache presque tout l'écran](docs/screenshots/v2.0/cover-crouched-before.jpg) | ![Accroupi, dos au mur](docs/screenshots/v2.0/cover-crouched.jpg) | ![Accroupi, penché](docs/screenshots/v2.0/cover-crouched-lt.jpg) |

**6. D'un côté à l'autre.** Basculer vite de gauche à droite pouvait être ignoré : la croix peut signaler le nouveau côté
avant que l'ancien soit relâché. La vue change maintenant de côté tout de suite.

**7. En s'éloignant.** Croix toujours tenue, JC quittait le couvert et la vue restait à l'extérieur : on le regardait
marcher. Elle repasse maintenant à la première personne dès qu'il bouge, et revient à couvert s'il s'arrête, croix toujours
tenue. Elle pouvait aussi rester à l'extérieur quand on relâchait la croix dans un menu ; corrigé aussi.

**Côte à côte avec Human Revolution**

| Human Revolution | Deus Ex: Revision, avec le mod |
|---|---|
| ![Adam à couvert](docs/screenshots/v2.0/hr-cover.jpg) | ![JC à couvert](docs/screenshots/v2.0/cover-right.jpg) |
| ![Adam tire à couvert](docs/screenshots/v2.0/hr-cover-shooting.jpg) | ![JC se penche](docs/screenshots/v2.0/cover-right-lt.jpg) |
| ![Adam à couvert, accroupi](docs/screenshots/v2.0/hr-cover-crouched.jpg) | ![JC à couvert, accroupi, sur Liberty Island](docs/screenshots/v2.0/cover-crouched-liberty-island.jpg) |

C'est devenu l'option **Third-person cover**. Sur Off, on se penche en première personne. Passer d'un couvert
à l'autre, comme Adam, a été laissé de côté volontairement.

### Le radar

Revision a un radar, mais seulement dans le style Human Revolution. Premier essai : l'afficher dans les autres
styles. Il était difficile à lire, et Hiei- n'aimait pas son mode sonar, qui montre tout le monde à travers
les murs. Il a donc été redessiné d'après des captures qu'il a faites dans le vrai Human Revolution : alliés,
calme, en recherche, en attaque.

![Le radar de Human Revolution : alliés, calme, en recherche, en attaque](docs/screenshots/v2.0/radar-hr.jpg)

![Le radar du mod : un ennemi qui cherche, puis quatre qui attaquent](docs/screenshots/v2.0/radar-revision.jpg)

- Le joueur est en jaune, les alliés en vert, les ennemis en gris, en orange quand ils cherchent (ALARMED) et en
  rouge quand ils attaquent (HOSTILE). Les flèches montrent où chacun regarde.
- Il montre les personnages du même étage que le joueur a déjà vus, pendant une minute. Ceux qui en ont après
  lui y sont toujours, même depuis la pièce d'à côté. Portée : environ 45 m sur les côtés, 30 m devant.
- Dans la grande salle sous la Statue, un garde bien visible semblait manquer : il était collé au bord d'un cadre
  trop petit. La portée et le cadre ont été agrandis, et un ennemi tout proche ne se cache plus sous la flèche
  du joueur.
- Les flèches rouges qui montrent d'où viennent les tirs sont maintenant sous le radar.
- **Les caméras et les tourelles** (idée de Hiei-, qui a trouvé leurs icônes dans une vidéo de Human Revolution) : un
  anneau avec l'objectif qui dépasse pour une caméra, un corps et deux canons pour une tourelle, tournés vers ce
  qu'elles regardent. Gris au calme. Une caméra est orange tant qu'elle voit le joueur, et rouge quand l'alarme
  sonne. Une tourelle est rouge quand elle le vise, et verte si elle a été retournée contre les autres. Celles qui
  sont coupées ne s'affichent pas.
- Dans le style Human Revolution, ce radar remplace celui de Revision (encore une idée de Hiei-), et rien n'est gratuit : la
  portée, les couleurs, les caméras et tourelles, la mémoire et le sonar s'achètent toujours avec les augmentations. Au
  début, l'option y avait quatre choix, dont le dessin de Revision. Aux derniers tests, Hiei- a trouvé que c'était trop :
  il ne reste que le nôtre, sans rien à activer, et l'option est grisée dans ce style. Les
  ennemis calmes restent 30 secondes au lieu de 10, et 60 au lieu de 20 avec l'augmentation de mémoire : avec les valeurs du
  jeu, ce style était plus dur que les autres. Une fois améliorée, la mémoire est maintenant la même que dans les autres
  styles, et l'icône de cette augmentation affiche 1:00 au lieu de 0:20. Les descriptions de trois augmentations du radar disent aussi
  ce que le jeu ne dit pas : les autres étages sont plus foncés, le sens des couleurs, et la durée de la mémoire (en anglais).

| Avant | Après |
|---|---|
| ![Les augmentations du radar dans le style Human Revolution : celle de la mémoire affiche 0:20](docs/screenshots/v2.0/radar-memory-before.jpg) | ![Le même écran : elle affiche maintenant 1:00](docs/screenshots/v2.0/radar-memory-after.jpg) |

![Les descriptions des trois augmentations, avec les lignes ajoutées par le mod](docs/screenshots/v2.0/radar-descriptions.jpg)

| Première taille | Taille finale |
|---|---|
| ![À couvert, avec le premier radar, plus petit](docs/screenshots/v2.0/radar-first-frame.jpg) | ![Le radar final, avec un ennemi qui cherche](docs/screenshots/v2.0/radar-alarmed.jpg) |

Quatre ennemis autour, quatre flèches (l'un d'eux est dans l'escalier, à gauche) :

![Quatre ennemis et quatre flèches rouges sur le radar](docs/screenshots/v2.0/radar-hostile.jpg)

Une caméra voit le joueur (orange), puis l'alarme sonne et la tourelle le vise (rouge). Enfin, depuis un ordinateur
de sécurité, la caméra est coupée et la tourelle est de son côté (verte) :

![Sur le radar : une caméra en orange, puis la caméra et la tourelle en rouge, puis la tourelle en vert](docs/screenshots/v2.0/radar-camera-turret.jpg)

### Medkit et biocell rapides

Roue des armes ouverte (LB tenu), **X** utilise un medkit et **Y** une biocell, et l'arme reste en main. La
légende sous la roue indique combien il en reste. En choisir un dans la roue l'utilise aussi.

### Inverser les roues

Demandé par un joueur du mod d'origine, et transmis par Hiei-. Avec l'option *Swap wheels*, **LB** ouvre la roue
des augmentations et **RB** celle des armes. *Quick medkit and cell* suit la roue des armes : RB tenu, puis X ou Y.
Seules les roues changent : dans les menus, LB et RB changent toujours d'onglet. Testé par Hiei- dans le style
Vanilla, y compris en changeant l'option en pleine partie.

### Garder l'arme en main

Dans le jeu d'origine, le bouton pour utiliser (clic droit, X à la manette) range l'objet en main quand rien n'est
visé. Hiei- martelait X pour ramasser des objets, les ratait, et se retrouvait les mains vides. Avec l'option *Keep
weapon in hand*, X ne fait plus que ramasser et utiliser, et pose toujours un corps ou une caisse. Un clic du **stick
droit** range l'arme, et un deuxième la ressort. Avec LT tenu, ce clic ouvre toujours la lunette
ajoutée. Manette seulement : rien ne change à la souris.

### Ramasser en marchant

Hiei- ratait toujours des objets, et sa première idée était de tenir X pour tout ramasser. Le premier essai demandait de
viser chaque objet : impossible, X et le stick droit sont sous le même pouce. Le deuxième prenait tout ce qui est devant le
joueur, et marchait, une fois ceci trouvé : quand le jeu reçoit l'appui d'un bouton, il le croit relâché à l'image
suivante, même s'il est toujours tenu.

Puis il a eu une meilleure idée, sans aucun bouton : marcher sur un objet au sol, ou juste devant, le ramasse, comme dans
d'autres jeux de tir (option *Walk over to pick up*). Elle remplace la première.

- Pas ce qui est sur une table : X, comme avant. Les corps sont toujours à fouiller.
- Ce que le joueur vient de lâcher ne revient pas tout de suite.
- Ce qui appartient à quelqu'un est laissé, pour ne pas voler sans le vouloir.
- Le menu Item Refusal de Revision s'applique : cochez-y les sodas, et ils restent par terre.
- S'il n'y a plus de place, le message du jeu s'affiche une fois, pas en boucle.

Ça marche aussi au clavier et à la souris.

### Ramasser le contenu des caisses

Une idée de Hiei- : casser une caisse, et ce qu'il y a dedans va directement dans l'inventaire (option *Loot broken
crates*). C'était d'abord prévu pour les armes de mêlée seulement. Tout le monde n'en a pas une, donc toutes les armes
marchent maintenant, tant que la caisse est à portée de main, à la distance où on ramasse un objet (environ 2 m). Cassée
de plus loin, elle laisse son contenu par terre. Les règles et les messages du jeu s'appliquent : inventaire plein, trop
de munitions... et l'objet reste alors par terre aussi. Ce qui était déjà posé à côté de la caisse n'est pas touché. Ça
marche aussi au clavier et à la souris.

Les objets mis sur False dans le menu Item Refusal de Revision restent par terre, même si vous en avez déjà un : le jeu
l'aurait ajouté aux autres. Hiei- l'a vérifié en refusant tout d'un coup.

### Strict Item Refusal, et une deuxième page

Hiei- avait dit à Revision de refuser les sodas. Le premier appui sur X répond que le Soda est refusé, le deuxième le prend :
« c'est con ». Avec l'option *Strict Item Refusal*, X ne le prend jamais, quel que soit le nombre d'appuis, et un objet refusé
reste par terre quand on fouille un corps, même si on en porte déjà un. Le message change aussi : celui du jeu dit de
réessayer, et donne le mauvais menu.

![Cinq appuis sur le Soda, cinq sur la Candy Bar : les deux sont toujours sur le bureau](docs/screenshots/v2.0/strict-refusal.jpg)

La page Gameplay Assists était pleine, avec douze lignes. Il en fallait une deuxième, qui laisse aussi de la place pour la
suite : *Walk over to pick up*, *Loot broken crates* et celle-ci y sont, puisque les trois concernent ce qui va dans
l'inventaire. LB / RB changent de page. Restore Defaults n'agissait d'abord que sur sa page ; « dans ma tête, ça doit
tout restaurer », a dit Hiei-. Il remet maintenant les treize options sur Off d'un coup, depuis l'une ou l'autre page.

### Les clés automatiques

Hiei- avait la clé, a appuyé sur X devant la porte, et elle est restée verrouillée : le jeu veut d'abord le porte-clés en
main. Avec l'option *Automatic keys*, la porte se déverrouille et s'ouvre d'un seul appui si sa clé est dans le
porte-clés, l'arme en main. Les règles restent celles du jeu : les portes qui ne s'ouvrent que de l'autre côté, ou sans
clé, ne changent pas. Le porte-clés garde son utilité, pour reverrouiller une porte et voir la liste des clés. Ça marche
aussi au clavier et à la souris.

### Aim assist : chaque arme a ses réglages

Dans la v1.7, la distance était presque la même pour toutes les armes. Chacune a maintenant été testée en jeu : la
distance à laquelle elle touche à la main donne celle à laquelle LT accroche. Le tableau et les mesures sont sur la
[page de l'aim assist](AIM-ASSIST-FRENCH.md).

- **Les armes de mêlée** accrochent plus loin qu'elles ne touchent, exprès : pour foncer sur un ennemi, tourner
  autour, ou rattraper un fuyard.
- **Pas d'aim assist** avec le fusil de précision, le LAW et les grenades. Un essai a été fait pour les grenades,
  avec un arc calculé selon la distance : elles rebondissaient sur l'ennemi et revenaient de 3 m environ. Leur
  façon de voler n'a pas été touchée.
- **Toujours pas de visée en avance** sur une cible qui bouge : avec les projectiles lents (fléchettes, couteaux,
  roquettes), c'est au joueur de viser devant. Hiei- a trouvé que le contraire serait trop facile.
- Tous les messages et mesures temporaires des tests ont été retirés.

### Lunette, laser, stick droit

- Une arme avec une lunette et un laser : le laser ne pouvait pas être allumé à la manette (dans la v1.5 aussi).
  Un appui bref sur LT le fait maintenant.
- Lunette ajoutée à une arme, avec l'aim assist : LT accroche sans zoomer, et un clic du stick droit ouvre ou
  ferme la lunette tant que LT est tenu.
- **Le clic du stick droit ne lâche plus l'arme en jeu**, pour éviter de la perdre par erreur. C'était un ajout de
  ce portage. Il lâche toujours l'objet sélectionné dans l'inventaire. L'option *Keep weapon in hand*, plus haut, lui
  donne un autre usage.
- Le LAW a les mêmes trois niveaux de zoom que le fusil de précision.

### Inventaire

En posant une modification d'arme, la sélection pouvait aller sur des boutons de munitions cachés, et le cadre
sortait de la grille (dans la v1.5 aussi). Corrigé, et la croix ne passe plus que sur les armes qui acceptent la
modification, en vert.

| Sur un pistolet qui n'accepte pas la lunette | Puis hors de la grille |
|---|---|
| ![Le cadre est sur une arme qui n'est pas verte](docs/screenshots/v2.0/inventory-before-1.jpg) | ![Le cadre est hors de la grille de l'inventaire](docs/screenshots/v2.0/inventory-before-2.jpg) |

Le **porte-clés** et la **boîte de munitions**, en bas à droite, n'étaient accessibles qu'à la souris. Ils sont
maintenant au bout de la grille : droite mène au porte-clés, puis aux munitions, puis ramène à la grille. Le stick
droit fait défiler la liste, et **A** cache ou affiche les descriptions des munitions.

### Cadre plus tolérant sur les petits objets

Au tout début de l'entraînement, une clé minuscule est posée sur une table à côté d'une lampe, et Hiei- a demandé une zone
un poil plus grande autour des objets aussi petits, à condition de ne rien casser. À la manette, les clés, multitools,
crochets, munitions et autres sont maintenant sélectionnés en visant jusqu'à environ 13 cm à côté. Le cadre garde la taille
de l'objet, et montre toujours ce que X va prendre. Le jeu choisit d'abord : un personnage, une porte, un bouton, un
ordinateur ou un objet pile sous le viseur garde la priorité. S'il y en a plusieurs côte à côte, c'est le plus proche du
viseur. Rien ne change à la souris.

C'était 6 cm au départ. Au QG de l'UNATCO, la clé posée sur le bureau de la secrétaire de Manderley était encore ratée
de peu : Hiei- a fait élargir la zone.

| 6 cm | 13 cm |
|---|---|
| ![Le viseur à côté de la clé : rien n'est sélectionné](docs/screenshots/v2.0/small-items-before.jpg) | ![Le viseur aussi loin de la clé : elle est sélectionnée](docs/screenshots/v2.0/small-items-after.jpg) |

### Trois niveaux de zoom pour les jumelles

Hiei- a ouvert les jumelles au QG de l'UNATCO : un seul zoom, comme dans le jeu d'origine. *Sniper zoom levels* s'applique
maintenant à elles aussi, avec la même croix haut / bas (ou la molette) et la même légende. Le fusil de précision part de
niveaux plus faibles, jusqu'au zoom du jeu. Les jumelles font l'inverse : elles s'ouvrent avec le zoom du jeu, puis vont
environ deux et trois fois plus près.

| Niveau 1, celui du jeu | Niveau 2 | Niveau 3 |
|---|---|---|
| ![Un couloir vu aux jumelles, la porte du fond est petite](docs/screenshots/v2.0/binoculars-zoom-1.jpg) | ![La même porte, deux fois plus grande](docs/screenshots/v2.0/binoculars-zoom-2.jpg) | ![La même porte, presque trois fois plus grande](docs/screenshots/v2.0/binoculars-zoom-3.jpg) |

Vu dans le code au passage : avec *Third-person cover*, ouvrir les jumelles au coin d'un mur aurait pu passer en vue
extérieure. Elles gardent maintenant la vue à la première personne, comme les lunettes de visée.

### Le zoom du sniper, quand la vue tremble

En BioMod, Hiei- a vu le zoom du sniper disparaître après des dégâts, pendant que la vue tremblait ; il est revenu ensuite.
Le gaz, le poison et l'alcool resserrent le champ de vision, et le jeu le réécrit alors à chaque image, par-dessus le
zoom de la lunette. Revision l'a corrigé en Normal et en HumanRev, mais pas en BioMod, Shifter et Vanilla. Avec Sniper zoom
levels sur On, le mod garde maintenant le zoom dans tous les styles ; sur Off, ces trois-là restent comme avant. Testé par
Hiei- en BioMod et en Vanilla.

Trouvé au passage : en Shifter, et en BioMod si on coupe son augmentation Tracking dans les options, l'augmentation Targeting a
son propre zoom, et la lunette s'ouvrait avec celui-là : directement au plus fort au dernier niveau, parfois sans son
cadre noir. Les trois niveaux passent maintenant en premier là aussi. Testé en Shifter.

### La roue range aussi, et éteint

En Biomod, les Tech Goggles, le Thermoptic Camo et les armures quittent la main dès qu'on les allume, et le jeu refuse de
les reprendre tant qu'ils sont allumés : seul l'inventaire pouvait les éteindre. En choisir un dans la roue pendant qu'il
est allumé l'éteint maintenant, en main ou non, dans tous les styles sauf Vanilla, où le jeu d'origine ne le permet pas.

Puis Hiei- a voulu ranger sa combinaison HazMat avec la roue, et il ne se passait rien : le jeu ignore un objet déjà en
main. Son idée : faire comme les augmentations, où choisir celle qui est active l'éteint. Choisir l'arme ou l'objet en main
le range maintenant, et le centre de la roue dit ce qui va se passer : *PUT AWAY* ou *TURN OFF*.

### Les codes connus sur les ordinateurs

Avec son option Password Manager, Revision liste à gauche de l'écran de connexion les comptes trouvés dans vos notes. Il ne les
tape pas : il fallait cliquer sur la ligne à la souris, et la manette ne pouvait pas atteindre cette liste. X remplit maintenant
les deux cases et se place sur Login : X puis A suffisent, et X encore passe au compte suivant. Les distributeurs de billets
fonctionnent pareil. Trouvé devant une caméra de Liberty Island, à 4 secondes de l'alarme : pas le moment de taper
« smashthestate » lettre par lettre.

| Avant | Après X |
|---|---|
| ![Cases vides, la liste de gauche hors d'atteinte](docs/screenshots/v2.0/known-login-before.jpg) | ![Les deux cases remplies, Login sélectionné](docs/screenshots/v2.0/known-login-after.jpg) |

Plus tard, sur l'ordinateur d'Alex Jacobson au QG de l'UNATCO, avec trois comptes connus, Hiei- est entré avec le premier,
est revenu avec B, et la liste avait disparu : il fallait quitter l'ordinateur et le rouvrir. Un oubli de Revision, qui ferme la
liste à la connexion et, au retour, ne remet que la fenêtre de hack. La liste revient maintenant aussi, et X reprend au
compte suivant, pour pouvoir tous les visiter à la suite.

### Sur une installation neuve

Hiei- a installé le mod sur un autre PC, branché à une télé, pour vérifier que le texte se lit de loin. Il y a trouvé un
bug invisible sur son propre PC, où les réglages existent depuis les premiers jours du projet : au tout premier
lancement, la page Controller affichait des zéros partout. Les sticks marchaient, mais changer une seule ligne
enregistrait tous les zéros, et seul Restore Defaults réparait. Dans la v1.5 aussi. Les bonnes valeurs sont maintenant là
dès le début, et les réglages abîmés de cette façon se réparent tout seuls.

L'installation est aussi plus simple (son idée) : `DXController-On.bat` modifie les fichiers ini à la place du joueur, et
`DXController-Off.bat` les remet comme avant. La méthode à la main marche toujours.

### La version du mod dans le menu principal

Une idée de Hiei- : `DXController-Revision v2.00`, en bas du menu principal, sous la version de Revision. On voit tout de suite
que le mod est installé, et dans quelle version, par exemple pour un rapport de bug.

![La version du mod en bas du menu principal](docs/screenshots/v2.0/menu-version.jpg)

### Start dans les menus

Dans tous les écrans qui ont un bouton OK (options, manette, Biomod et Shifter, HDTP, Revision, clavier...), **Start**
appuie maintenant dessus : il enregistre et revient à l'écran d'avant (idée de Hiei-). En jeu, Start fermait jusque-là
tous les menus d'un coup depuis ces écrans ; Back le fait toujours. Les écrans sans bouton OK, comme Load Game, n'ont
pas changé.

### La liste des sauvegardes

Seule la croix permettait de parcourir Load Game et Save Game, une sauvegarde à la fois. Avec 80 sauvegardes, c'est long, et
Hiei- a demandé pourquoi le stick droit ne faisait rien. Première version : le stick faisait défiler la liste, sans changer la
sauvegarde choisie. Ça ne sert à rien, a-t-il dit, et il avait raison. Il passe maintenant d'une sauvegarde à l'autre, plus vite
quand on le pousse plus loin, et LT / RT avancent par page.

Puis LT / RT ne faisaient plus rien. Ils marchaient au menu principal, mais pas dans un menu ouvert en pleine partie : le mod y
retenait les gâchettes, pour que l'arme ne tire pas pendant la pause. Les longues listes, comme Item Refusal, promettaient
LT / RT dans leur légende et ne les avaient jamais eus en jeu. Les gâchettes arrivent maintenant au menu, et à lui seul.

### La luminosité à la croix

Dans Display, Brightness, il fallait souvent deux appuis sur la croix pour déplacer le curseur d'un cran (trouvé par
Hiei-). Revision recharge toutes les textures à chaque cran, et un appui rapide pendant ce gel était perdu ; ceux du clavier
sont gardés. Elles ne sont maintenant rechargées qu'une fois, une seconde après le dernier cran, et c'est aussi plus
fluide au clavier et à la souris. En pleine partie, le gel est plus long : un message dit quand attendre.

![La page Brightness en pleine partie, avec un grand message PLEASE WAIT](docs/screenshots/v2.0/brightness-wait.jpg)

### L'entraînement, à la manette

Hiei- a fait l'entraînement à la manette, et les instructeurs parlaient toujours des touches du clavier et des boutons de
la souris. Quand la manette est utilisée, le texte à l'écran donne maintenant ses boutons, en anglais comme le reste du
mod : *« Open the door by pressing the X button »*, le bouton RB pour la lampe, LT pour la lunette... Les voix sont celles
du jeu et disent toujours « right mouse button ». Rien ne change au clavier et à la souris, ni dans les autres langues.

LT ne faisait rien non plus au stand de tir, le premier endroit où un joueur l'essaie : les cibles sont des vitres sur un
rail, pas des personnages. L'aim assist les accroche maintenant, et un petit coup de stick droit passe à la suivante.
Seulement celles-là : aucune porte ni fenêtre ne peut être accrochée. Le stand du QG de l'UNATCO a les mêmes cibles.

Puis il y a eu la salle des mines. Une LAM au mur bipe dès qu'on approche, et laisse quelques secondes pour la désamorcer :
au stick, viser quelque chose d'aussi petit sous pression, c'est dur. LT se tourne maintenant vers les mines posées aux
murs, jusqu'à 12 m, avec toute arme compatible avec l'aim assist ou les mains vides, et reste dessus pendant que le joueur
avance. Le reste, c'est à lui : le bouton X pour la désamorcer, X encore pour la prendre, et le temps restant est le même.
Un ennemi passe toujours avant, et les mines du joueur sont ignorées. Verdict de Hiei- : aucun raté.
Avec l'aim assist activé, l'instructeur de cette salle le dit maintenant aussi : *« Hold the LT button to lock your aim on
a LAM »*.

### Les sous-titres de l'intro

Revision a une option *UI Scaling*, mais affiche toujours l'intro à la plus petite taille : des sous-titres minuscules,
même de près. Leur taille suit maintenant la résolution, le double en 1920x1080, quel que soit le réglage. Les menus et le
jeu ne changent pas.

| Avant | Après |
|---|---|
| ![L'intro, avec de petits sous-titres](docs/screenshots/v2.0/intro-subtitles-before.jpg) | ![La même scène, avec des sous-titres deux fois plus grands](docs/screenshots/v2.0/intro-subtitles-after.jpg) |

Les plus longs ont aussi une marge de chaque côté, et Hiei- a choisi lui-même où huit d'entre eux passent à la ligne, en
anglais. Dans les autres langues, c'est le jeu qui le fait.

| Coupés par le jeu | Coupés à la main |
|---|---|
| ![Deux sous-titres avec la fin de la phrase sur la deuxième ligne](docs/screenshots/v2.0/intro-lines-before.jpg) | ![Les deux mêmes, coupés après une virgule et un point](docs/screenshots/v2.0/intro-lines-after.jpg) |

### Tirer en gardant RT

- Quand le chargeur était vide, l'arme se rechargeait toute seule, puis attendait un nouvel appui. Si RT est
  toujours tenu, le tir reprend maintenant.
- Une grenade en main, garder RT les lançait toutes, l'une après l'autre. C'est maintenant une grenade par appui.

Le jeu fait la même chose à la souris, où rien n'a été changé.

### Deux bugs du jeu : la nouvelle partie, et les objets superposés

**Les objets de la partie d'avant.** Hiei- a lancé une nouvelle partie depuis une partie en cours, et a retrouvé les
objets de l'ancienne dans son inventaire : trois pistolets, trois aiguillons, trois matraques et le fusil de précision.
Le jeu vide l'inventaire, mais garde des liens vers la dernière arme tenue. Ils passent à la carte suivante, et l'arme
emporte tout ce qui vient après elle dans l'inventaire. Les mains vides, il ne se passe rien, d'où un bug facile à
manquer. Il a ensuite essayé sans le mod, arme en main : le bug est dans Revision, **et aussi dans le Deus Ex
d'origine**. Avec le mod, ces liens sont effacés. Toujours actif, sans option. À force de tester, on a
fini par corriger un bug du jeu original, celui de 2000.

**Les objets superposés.** Le jeu place les objets de départ sans marquer leurs cases comme prises : les suivants
pouvaient tomber sur les mêmes cases, avec ou sans le mod. Dans les sauvegardes de Hiei-, la matraque était sur le
pistolet, et un soda sur l'aiguillon. Les cases sont maintenant marquées.

### Gameplay Style et Map Type, changés ensemble

Hiei- est passé de Shifter à HumanRev et des cartes Vanilla à celles de Revision d'un seul coup, a redémarré, et s'est
retrouvé toujours en Shifter. Ça lui était arrivé la veille, et il avait cru que c'était sa faute. C'est un bug de
Revision, avec ou sans le mod : chacun des deux réglages réécrit toute la liste des dossiers du jeu avec l'ancienne
valeur de l'autre, et chacun a son propre message Restart. Un des deux changements était perdu. Ils sont maintenant
enregistrés ensemble, avec un seul message. N'en changer qu'un marche comme avant.

Passer des cartes Revision à Revision 2 et inversement ajoutait aussi le même dossier à cette liste à chaque fois.
Corrigé aussi.

### Le log après un Restart

Après un changement de style, le jeu redémarrait sans aucun log : il fallait le lancer une deuxième fois. Revision lance le
nouveau jeu avant que l'ancien ait lâché `Revision.log`, et le nouveau ne peut pas l'ouvrir. Il écrit maintenant dans son
propre fichier, `Revision-restart1.log`, `2` ou `3` à tour de rôle. Hiei- trouvait pénible de lancer le jeu deux fois, et il
avait raison : le conseil a aussi disparu du README.

### Restore Defaults

« Tu sais que Restore Defaults est bizarre dans ce menu ? » (Hiei-). Il l'était : dans l'écran Options, sept lignes sur
neuf étaient fausses. Gameplay Style et Map Type ne bougeaient pas. Weapon Auto-Reload, Crosshairs et Player Bob
revenaient au dernier réglage enregistré au lieu de la valeur par défaut. New Game Plus et Weather Effects passaient sur
Off, alors qu'ils sont sur On dans une installation neuve. Chaque ligne reprend maintenant la valeur d'une installation
neuve, et rien n'est enregistré avant OK.

Onze lignes d'autres écrans avaient le même genre de problème, corrigé aussi : Always Run, Toggle Crouch, Invert Mouse,
Handedness, Inverted Spydrone View, Keypad Layout, le format de la date, UI Scaling, New Vision, le champ de vision et
Soundtrack.

### HDTP : None veut dire éteint

Pour jouer avec les graphismes d'origine, Hiei- a mis Global sur None dans HDTP Options, et toutes les lignes en dessous
affichaient encore True. HDTP était bien coupé : avec None ou All, le jeu ignore les autres lignes, et ne les lit qu'avec
Custom. Mais rien à l'écran ne le disait. Sur les six pages, elles montrent maintenant ce qui s'applique, False avec None et
True avec All, en gris. Les choix faits ligne par ligne sont gardés, et reviennent avec Custom.

### Item Refusal, et un plantage

Hiei- n'avait plus de place pour une augmentation, est allé dans Item Refusal pour laisser les sodas par terre, et le jeu a
planté. À chaque fois. Le bouton ferme sa propre page pour ouvrir la suivante, mais ne dit pas au jeu que l'appui a été
traité : le jeu continue à chercher une fenêtre pour s'en occuper, à partir d'une qui n'existe plus. Lay-D Denton Settings
a la même erreur ; ce sont les deux seuls dans tous les menus de Revision. Les deux sont corrigés.

### La matraque disparue dans la mer

Hiei- est ressorti de l'eau autour de Liberty Island sans sa matraque. Rien dans le code ne pouvait la casser ni l'enlever,
et le mystère a duré deux heures, jusqu'à ce qu'il la voie tomber sur un bureau en quittant le jeu avec Alt+Tab. Revision met
« lâcher l'objet en main » sur Tab : Alt+Tab le lâche donc, et dans la mer, il coule. Tab est maintenant ignoré tant qu'Alt
est tenu. Tab tout seul marche toujours.

**Pas tout à fait fini** : pendant les tests au clavier et à la souris, Alt+Tab jetait son fusil de sniper, à chaque fois. Le
correctif comptait sur le fait que le jeu ait vu Alt s'enfoncer, et ce n'est pas toujours le cas. `DXCRev.dll` demande
maintenant à Windows : Tab est ignoré tant qu'Alt ou la touche Windows est vraiment enfoncée, quand le jeu n'est pas au
premier plan, et juste après y être revenu. Hiei- a réessayé plusieurs fois : le fusil reste en main, Tab tout seul le lâche
toujours, et la manette répond encore après.

### Le même bulletin, plusieurs fois dans les notes

Au QG de l'UNATCO, Hiei- a remarqué que le même texte pouvait être ajouté plusieurs fois au datavault. Revision grise le
bouton après un appui, mais il suffit de passer sur une autre ligne et de revenir pour le rallumer. Pour les e-mails, le jeu
vérifie que la note n'existe pas encore ; pour les bulletins, non, et il en ajoute une de plus. Le mod regarde maintenant
dans les notes : si le texte y est déjà, le bouton reste gris et « Datavault » disparaît de la légende, pour les e-mails
aussi, et à la souris également.

![Un bulletin déjà dans les notes : le bouton est gris, et la légende ne le propose plus](docs/screenshots/v2.0/bulletin-already-added.jpg)

### Gauche et droite dans les messages Oui / Non

Dans tous les messages à deux boutons, la croix était à l'envers : droite pour aller sur le bouton de gauche, et gauche
pour celui de droite. Depuis toujours, dès la v1.0 ; Hiei- l'a remarqué avec Restart et Revert. Elle va maintenant sur le
bouton qui est de ce côté.

### Les cheats, refaits

Hiei- a parcouru la liste de toutes les commandes de la console et choisi ce qui reste. La page a 12 lignes, et
trois boutons en bas, sur **Y**, **X** et **RB** :

| Cheats | Weapons | Items | Augs |
|---|---|---|---|
| ![La page Cheats](docs/screenshots/v2.0/cheats.jpg) | ![La page Weapons](docs/screenshots/v2.0/cheats-weapons.jpg) | ![La page Items](docs/screenshots/v2.0/cheats-items.jpg) | ![La page Augmentations](docs/screenshots/v2.0/cheats-augs.jpg) |

- **Nouveau sur la page principale** : Amphibious (ne jamais manquer d'air), Third-person view, Skill points, Go to a
  level (la liste des niveaux de l'histoire ; celle du jeu demande une souris) et Survival wave.
- **Weapons** : les 24 armes et les 8 modifications d'armes.
- **Items** : toutes les clés du niveau, toutes les images, 12 objets, les munitions spéciales (Full ammo ne remplit
  que celles qu'on porte déjà), et quelques bricoles pour s'amuser.
- **Augs** : toutes les augmentations du style en cours, une par une. Droite l'ajoute et monte son niveau, gauche le
  baisse puis la retire.
- **Retirés** : Heal and recharge (les medkits et les biocells de la page Items suffisent) et Spawn an enemy.

Hiei- les a tous testés dans le style Normal, un par un : chaque cheat, chaque arme, chaque objet, chaque augmentation. C'est comme ça qu'il a
vu qu'il manquait une case à EMP Shield dans l'écran Augs du jeu. Synthetic Heart prête un niveau aux autres
augmentations, même à certaines qui ne sont pas encore installées, et le retirer avec le cheat ne reprenait pas ce
niveau. Corrigé.

**Bon à savoir** : la mention « CHEATS ENABLED » dans la liste des sauvegardes vient de Revision. Elle dit seulement qu'Enable
cheats était sur On au moment de sauvegarder, même sans aucun cheat utilisé ; les Gameplay Assists n'y sont pour rien. Ce
qui bloque les succès, c'est d'utiliser un cheat.

**Corrigé** : au menu principal, la page Cheats montrait Enable cheats sur Off même quand il était sur On, et il était de
nouveau sur On une fois en jeu. Elle montre maintenant le vrai réglage partout (vu par Hiei-).

Ce qui n'existe que dans un autre style, comme les augmentations de HumanRev, n'a pas été testé une par une : celles qu'il
a essayées marchent, et les autres passent par le même code.

### Vanilla, encore

Le script qui compare le mod aux cinq styles a trouvé une fonction absente de Vanilla, dans le viseur de la vue à
couvert. Le mod ne s'y serait pas chargé. Réécrit sans elle avant que quelqu'un ne tombe dessus. Hiei-
a ensuite essayé les roues, la vue à couvert et la sauvegarde dans chacun des cinq styles.

### Un dernier plantage, et la légende

Avant la sortie, Hiei- a réinstallé le mod depuis le zip, sur un Revision avec ses réglages d'origine, comme un nouveau
joueur. Deux choses en sont sorties.

**Un plantage dans HDTP Options.** RB sur la première page, et un « General protection fault ». Jamais vu avant, et maintenant
presque à chaque fois. Premier suspect : la légende, modifiée quelques minutes plus tôt. Il est revenu à la version d'avant, et
ça plantait aussi. Puis à la souris, sans toucher à la manette.

- Cause : sur Next Page, la page se ferme, *puis* demande la suivante avec une de ses propres variables. Le moteur libère une
  fenêtre dès qu'elle se ferme : la page lisait donc une mémoire qui n'était plus à elle. La plupart du temps, l'ancienne
  valeur y était encore, et rien ne se voyait. C'est un bug de Revision, sur les six pages HDTP et les deux pages de Revision
  Settings.
- Avec le mod, c'est la fenêtre principale, qui ne se ferme jamais, qui tourne ces pages. Hiei- a fait le tour des pages HDTP
  à la souris, au clavier et à la manette : plus de plantage.

**La légende sur les boutons.** Hiei- joue avec de petits menus. Avec les réglages d'origine de Revision, ils sont deux fois
plus grands en 1920x1080, et la légende cachait les boutons des pages les plus longues. Elle va maintenant à la première place
libre : sous le menu, juste au-dessus de ses boutons, entre eux, à sa droite, ou en haut, à côté du titre.

| Avant | Après |
|---|---|
| ![La légende cache Restore Defaults, Next Page et OK](docs/screenshots/v2.0/legend-before.jpg) | ![La légende au-dessus des boutons](docs/screenshots/v2.0/legend-after.jpg) |

Hiei- a ensuite refait le tour des menus, à la souris et à la manette tour à tour, Survival compris : environ 200 écrans, aucun
plantage. Sur les pages Cheats, les lignes sont un peu plus serrées, pour lui faire de la place là aussi. Dernière partie sur la
version finale, avec les grands menus : la statue, le QG et Battery Park, log propre.

## v1.9 (sans release) : la page Cheats

Pour tester sans taper dans la console (demande de Hiei-), un bouton **Cheats** en bas de la page
Gameplay Assists ouvre une page de 12 lignes : Enable cheats (les autres lignes sont grisées tant
qu'il est sur Off), Ghost, Invisible, God mode, Unlimited ammo, Full ammo, All items, Heal and
recharge, All skills, All augmentations, Credits, Spawn an enemy.

- Sous-page **Weapons** : les 24 armes, sur deux pages (LB/RB), chacune directement dans l'inventaire,
  ou au sol si l'inventaire est plein.
- **Y** passe de la page Controller à Gameplay Assists, puis à Cheats ; la légende l'indique.
- Le jeu remettait Enable cheats sur Off au chargement d'une sauvegarde. Il reste maintenant activé.
- Comme avec la console, un cheat bloque les succès pour la partie en cours (règle de Revision).

La page reste dans le mod ; le choix des lignes gardées se fera pour la version finale.

## v1.8 (sans release) : la page Gameplay Assists

Tous ces changements sont maintenant des options, sur une nouvelle page : Settings > Controller >
**Gameplay Assists**. Elles sont toutes désactivées par défaut. Les coups dans le dos et la matraque
marchent aussi au clavier et à la souris.

## v1.7 (sans release) : l'aim assist

À la manette, maintenir **LT** amène le viseur en 0,12 s sur le torse de la cible la plus proche de
lui (les ennemis d'abord, puis les alliés et les civils), puis le fait suivre. Le stick droit reste
libre, par exemple pour viser la tête. Un appui bref sur LT allume toujours le laser, comme avant. Les
armes elles-mêmes ne changent pas : dispersion, dégâts et recul sont ceux du jeu. Les réglages de
chaque arme sont sur la [page de l'aim assist](AIM-ASSIST-FRENCH.md).

Comment on en est arrivé là :

- **Suivi** : au début, un seul saut vers la cible ; une cible qui courait sortait aussitôt du viseur.
  Le viseur la suit maintenant entièrement tant que LT est tenu.
- **Angle d'accroche** : à 30° sur le côté, il accrochait des cibles trop éloignées du viseur.
  Maintenant 12° pour les ennemis (20° à moins de 5 m) et 8° pour les alliés et les civils (d'abord 14°).
- **Il décrochait après deux ou trois tirs** : chaque tir relève la vue, et le jeu ne la redescend
  jamais. L'aim assist croyait que le joueur regardait ailleurs. Le viseur revient maintenant après
  chaque tir, en 0,15 s, et seuls les murs et les portes cachent une cible.
- **Fusil d'assaut** : en rafale, le viseur restait au-dessus de l'ennemi, et restait en l'air quand la
  cible mourait. Corrigé. Revenir en 0,05 s ne laissait qu'environ 1° de montée, trop facile ; 0,08 s
  en laisse environ 1,5°.
- **Fusil à canon scié** : quand un tir tuait la cible, le viseur restait en haut. Après la mort de la
  cible, tant que LT est tenu, il redescend maintenant.
- **Fusil à pompe d'assaut** : il ne lui restait presque plus de recul. Maintenant la secousse est libre
  pendant 0,20 s après chaque cartouche, puis le viseur revient en 0,07 s. Essayés avant : 0,15 s (trop
  mou), 0,25 s et 0,04 s (retour trop brusque).
- **Cible suivante** : le clic du stick droit a été écarté (il jette l'arme). Un coup franc du stick
  droit à gauche ou à droite prend la cible la plus proche de ce côté, jusqu'à 60°. Au début, il ne
  passait jamais d'un ennemi à un allié ; Hiei- trouvait ça réaliste, c'est donc permis.
- **Fusil de précision** : pas d'aim assist, exprès : viser à la lunette est assez facile.

Pendant les tests, des messages temporaires affichent chaque tir touché ou raté avec sa distance, et le
recul est mesuré dans le journal. Ils seront retirés avant la release.

**Bug de Revision corrigé** : l'arme en main pouvait devenir invisible, tout en tirant encore. Le gaz,
le poison et l'alcool réduisent le champ de vision ; si le jeu enregistrait ses réglages pendant
l'effet (certaines pages d'options, un chargement rapide, un changement de niveau), il enregistrait ce
champ réduit, et le moteur ne dessinait plus l'arme, même après un redémarrage. Le mod répare
maintenant la valeur enregistrée, et l'arme reste aussi visible pendant le gaz.

## v1.6 (sans release) : mêlée furtive, matraque dès le départ, zoom du fusil de précision

**Coups de mêlée dans le dos** (idée de Hiei-, inspirée des éliminations de Deus Ex: Human Revolution).
Dans le jeu de base, un coup de mêlée dans le dos ne compte comme un coup au torse que dans une petite
zone du dos (le tiers central, au-dessus de la taille) : s'approcher en douce finit souvent par un coup
au bras et une alerte. Maintenant, avec une petite arme de mêlée (matraque, couteau, pied-de-biche,
matraque électrique ; pas les épées), dans le dos de quelqu'un qui n'a pas repéré le joueur :

- bras, jambes et torse comptent comme le torse, +5 % ; la tête reste la tête, +5 % ;
- pas sur les boss (Anna, Gunther, Simons), les robots, les animaux ni les personnages invincibles ;
- ça marche aussi au clavier et à la souris.

À la matraque, en Normal, ça fait 98 au torse et 147 à la tête. La commande console `BackHitDebug`
affiche chaque coup.

**Matraque dès le départ** : une nouvelle partie commence avec la matraque dans l'inventaire. Premier
essai : elle n'arrivait jamais dans la ceinture, parce que l'objet était marqué comme déjà dedans
(`bInObjectBelt`) ; retirer cette ligne a suffi.

**Niveaux de zoom du fusil de précision** : il n'avait qu'un zoom, au maximum. Il en a maintenant trois,
environ x3, x4,5 et x9, à la croix haut/bas ou à la molette. Chaque visée repart du plus faible, et
recharger en gardant la visée garde le niveau.

## Après la v1.5.0 : les aides de jeu

Les versions suivantes sont faites sur la branche `gameplay-assists`, sans release jusqu'à la version
finale. Tout ce qu'elles ajoutent est **désactivé par défaut**. Ligne directrice : ce qu'aurait pu avoir un
portage console du jeu PC.

## Multijoueur : essayé, puis abandonné

Testé après la v1.5.0 sur deux PC en réseau local (LAN Game, Deathmatch), pour voir ce que demanderait
la prise en charge du multijoueur. Les deux jeux se trouvent et la carte se charge, mais :

- **Joueur avec le mod, serveur sans** : déconnecté dès l'arrivée, retour au menu principal. Le journal
  indique « Invalid RootWindow class, forcing disconnect ». Le serveur compare les classes de
  l'interface (root window) et de la console du joueur avec les siennes, et le mod remplace les deux.
  C'est la protection de Revision contre les clients modifiés : le mod n'essaiera donc pas de la
  contourner.
- **Le mod des deux côtés** : cette vérification passe, puis l'hôte plante avec « Failed to load player
  class ». Le joueur qui arrive demande la classe de joueur du mod, qu'une partie en réseau n'accepte
  pas. Revenir à la classe de Revision en multijoueur réglerait peut-être ce point ; pas essayé.
- Sans rapport avec le mod : New Vision doit être désactivé sur les deux PC, sinon la connexion échoue
  avec un « version mismatch » sur un paquet de textures.

Au mieux, seuls des joueurs ayant tous le mod auraient pu jouer ensemble, pour beaucoup de travail.
Hiei- a décidé de garder le mod en solo uniquement : la navigation à la manette ne sera donc pas
ajoutée non plus aux menus multijoueur. Pour jouer en ligne, remettez les lignes ini
d'origine.

## Version v1.5.0

Deuxième version publique, [revision-v1.5.0](https://github.com/davhuit/DXController-Revision/releases/tag/revision-v1.5.0) :
tout ce qui va de la v1.1 à la v1.5, dans un seul paquet avec les trois mêmes fichiers que la v1.0.0.
Les lignes des fichiers ini ne changent pas.

## v1.5 : Vanilla, Survival et Challenges

**Vanilla** est le style le plus proche du Deus Ex d'origine, et il manque à son interface quelques
éléments que Revision a ajoutés aux autres styles. Le mod ne s'y serait sans doute pas chargé du tout :
il citait six boutons qui n'existent pas dans le `DeusEx.u` de Vanilla. Repéré avant que quelqu'un
n'active ce style. Fait sur une branche à part, fusionnée une fois testée.

- **Terminaux** : le bouton « Add to datavault » des écrans Emails et Bulletins est maintenant
  cherché dans la barre de boutons au lieu d'être cité par son nom. Vanilla n'a pas ce bouton : A n'y
  fait rien sur la liste, et la légende ne le propose pas.
- **Goals** : les filtres de notes (Datacubes, Literature, Emails, Other) sont trouvés de la même
  façon. Vanilla n'a que Delete Note et Add Note : la croix ne passe donc que par ces deux-là.

  ![L'écran Goals en Vanilla : pas de filtres sous les notes](docs/screenshots/vanilla-goals.jpg)

- Un petit script lit maintenant tout ce que `DXController.u` utilise et le cherche dans les paquets
  des cinq styles. Avant la correction, il listait exactement ces six boutons, tous en Vanilla ;
  après, il ne manque rien dans aucun style.
- Pas un bug : en Vanilla, une capsule d'augmentation créée avec `summon` est vide. Les autres styles
  y tirent des augmentations au sort, pas Vanilla. Celles placées dans les niveaux ne sont pas
  concernées.
- Testé en Vanilla par Hiei-, puis les filtres de notes et « Add to datavault » à nouveau dans le
  style Normal.

**Survival et Challenges** ne s'ouvrent qu'une fois le jeu terminé : ils n'avaient donc pas encore été
essayés. Revision vérifie seulement un réglage, que la console peut activer :
`set Human bGameCompleted true` (`false` les reverrouille).

- Survival : **Wave Select** n'avait aucune navigation à la manette. C'est fait.
- **Bugs de Revision corrigés par le mod** sur cet écran : Restore Defaults ne faisait rien, même à la
  souris (trouvé par Hiei-) ; le curseur affichait toujours 0 à la réouverture, quelle que soit la
  vague choisie ; et Cancel gardait la nouvelle vague. Ce curseur augmente aussi la difficulté des
  combats à partir de la vague 150 et ne la rebaissait jamais : Restore Defaults et Cancel la
  remettent maintenant comme avant.
- **Tri à la manette** (demande de Hiei-) dans la liste des défis et les trois écrans de statistiques
  (Stats, Global, Achievements), où il fallait cliquer sur un titre de colonne : X trie par la colonne
  suivante, un clic du stick droit inverse l'ordre.

  ![La liste des défis, triée par score](docs/screenshots/challenges-sort.jpg)

- Trouvé en l'ajoutant : dans une liste de défis triée, changer de difficulté surlignait un autre défi
  que celui que Start allait lancer. À la manette, les deux correspondent.
- En jeu, ces modes utilisent les mêmes écrans que l'histoire. Testé.
- Le modificateur **Nightmare** n'apparaît qu'après avoir fini le jeu cinq fois. Débloqué de la même
  façon (`set Human LifeTimeWins 5`, puis retour à 0 après le test) et testé.

**Difficulté Unrealistic** : en BioMod et Shifter, elle est cachée derrière un clic droit sur
Realistic. X fait pareil à la manette, et la légende l'indique. Testé dans les cinq styles ; les trois
autres n'ont pas cette difficulté.

**Non testé :** les écrans multijoueur, qui n'ont pas encore de navigation à la manette.

## v1.4 (sans release) : HumanRev

**HumanRev** remplace les compétences par des augmentations achetées avec des cartouches
d'amélioration : il change donc plus de choses que les autres styles. Fait d'abord sur une branche à
part (suggestion de Hiei-), puis fusionné.

- **Roue des augmentations** : elle aurait pu faire planter le jeu. HumanRev a son propre
  gestionnaire d'augmentations, organisé autrement en mémoire, et le mod aurait lu sa liste au
  mauvais endroit. Trouvé en comparant les deux versions du code, avant de l'ouvrir en jeu. Dans ce
  style, la roue cherche maintenant directement les augmentations du joueur.
- **Écran Augmentations** : il montre huit catégories autour du corps (Arms, Cranial, Eyes, Torso,
  Subdermal, Legs, Hacking, Radar), chacune avec une page allant jusqu'à 20 augmentations. La croix
  passe d'une catégorie à l'autre, A en ouvre une. Sur une page : A active, X améliore, Y utilise une
  cellule, et B revient aux catégories, sur celle qui était ouverte.
- Ces pages sont des grilles avec des trous. Simulée avec la position réelle des boutons, la règle
  habituelle du « bouton le plus proche » laissait le dernier bouton de la page Legs (en bas à
  droite) hors d'atteinte. Les boutons alignés avec la croix y sont maintenant préférés.
- **LB / RB** sautent l'onglet Skills, qui n'existe pas dans ce style.
- **Nouvelle partie** : il n'y a pas de liste de compétences ; le nom, le portrait et les boutons
  marchent sans elle.
- Pirater un terminal (Y) demande l'augmentation Computer Hacking au lieu de la compétence Computer.
  C'est la règle de ce style : sans elle, il n'y a pas de fenêtre Hack.
- Testé en HumanRev, avec le piratage et le robot médical (Health seulement, pas d'onglet
  Augmentations), puis l'écran Augmentations, la roue, les onglets et la nouvelle partie à nouveau
  dans le style Normal.

## v1.3 (sans release) : Shifter, remplacer une augmentation

**Shifter** testé à la manette par Hiei- : armes (railgun, fusil de précision, boomstick) avec la
roue, l'inventaire, la lunette, le changement de munitions et le rechargement, et l'écran de
réglages Biomod/Shifter, où l'option No-Scope grisée est sautée par la croix. Le reste est commun
aux styles Normal et BioMod et n'a pas été reparcouru.

**Robot médical : remplacer une augmentation installée.** En Shifter et en BioMod (et dans le style
Normal avec le modificateur correspondant), installer une augmentation dont l'emplacement est pris
fait attendre au jeu un clic sur celle à abandonner, sur le dessin du corps. La manette ne pouvait
pas y aller.

- Après Install, la croix choisit maintenant l'une des augmentations de cet emplacement, A la
  remplace et B annule. La légende suit.
- L'indicateur « en attente d'un choix » (`bInstallPending`) est lu par son nom : le `DeusEx.u` de
  HumanRev ne l'a pas, et une référence directe empêcherait le mod de s'y charger.
- Les essais dépendaient d'abord de la chance, car les cartouches contiennent des augmentations au
  hasard. La console permet de fixer la première :
  `set AugmentationCannister AddAugs AugRadarTrans`.
- Testé en Shifter, avec deux augmentations au choix.

**Back n'ouvrait parfois plus le menu du personnage** (trouvé par Hiei-) : un bruit, un clignotement
de l'affichage, et pas d'inventaire, alors que la touche I marchait.

- Cause la plus probable, d'après le code (pas reproduite volontairement) : Back et Start ferment
  n'importe quel menu, et l'écran fermé était alors retenu comme dernier onglet, même un écran du
  robot médical. Le Back suivant le rouvrait sans robot, et le jeu le refermait aussitôt. Ouvrir un
  onglet autrement faisait disparaître le problème. Ce code était là depuis le début du portage.
- Seuls les vrais onglets sont retenus maintenant.
- Back et Start ne font plus rien sur les écrans du robot médical : B et Exit les ferment, comme
  l'indique la légende (demande de Hiei-).
- Back testé en Shifter, en BioMod et dans le style Normal.

**« Critical Error » à la fermeture du jeu** (trouvé par Hiei-) : après avoir choisi Restart pour
changer de style de jeu, ou en quittant, une fenêtre « General protection fault » pouvait
apparaître. Rien d'anormal dans le jeu lui-même : c'est l'instance en train de se fermer qui
plantait, pendant que la nouvelle démarrait.

![La fenêtre d'erreur](docs/screenshots/critical-error-on-exit.jpg)

- Cause, lue dans l'historique affiché par la fenêtre : on valide avec A, et le jeu se ferme alors
  que le bouton est encore enfoncé. En partant, `DXCRev.dll` relâchait les boutons tenus, ce qui
  envoyait une touche à une console déjà détruite.
- La DLL n'envoie plus rien pendant la fermeture. Le code est le même dans la v1.0.0, qui a donc
  aussi ce bug.
- Testé en gardant volontairement A enfoncé en quittant, et en changeant de style
  comme avant : plus d'erreur. Ce correctif est dans
  `DXCRev.dll`, pas dans la partie script.

## v1.2 (sans release) : BioMod, onglets du robot médical

Les styles de jeu de Revision (Settings → Game Options → Gameplay Style) chargent chacun leur
propre `DeusEx.u`, alors que le mod est compilé avec celui du style Normal. Hiei- a parcouru
**BioMod** à la manette :

- Déplacement, tir, rechargement (B). B semblait d'abord ne pas recharger : il n'y avait
  simplement pas de balles en réserve en début de partie.
- Terminaux, avec le piratage sur Y (la fenêtre Hack demande la compétence Computer au niveau
  Trained, comme dans le style Normal), et digicodes.
- Écran Augmentations : A active, X améliore avec une cartouche, Y utilise une cellule
  bioélectrique.
- Medkits (une partie du corps ou tout), robot médical et installation d'une augmentation.
- L'écran de réglages Biomod/Shifter (Game Options, boutons du bas), qui ne s'ouvre que dans ces
  styles.

Tout fonctionne, sauf les onglets du robot médical (ci-dessous). Le code propre à BioMod a
aussi été comparé à celui du style Normal. Une seule chose n'est pas couverte : sa liste de
défis séparée, qui semble ne s'ouvrir qu'avec la commande console `challenges`, n'a pas de
navigation à la manette en dehors de B.

**Robot médical : passer d'un onglet à l'autre** (trouvé par Hiei-, pareil dans tous les styles
de jeu). Le robot médical s'ouvre sur Health, ou sur Augmentations si le joueur a une cartouche
d'augmentation. On pouvait ensuite passer de l'un à l'autre à la souris, mais pas à la manette.

- LB / RB ouvrent l'autre onglet, via les boutons de la fenêtre. Ajouté à la légende.
- Croix gauche / droite : suit la barre du haut, Health - Augmentations - Exit (suggestion de
  Hiei-). Avec une cartouche, elle choisit d'abord l'une de ses deux augmentations, puis
  continue. Sur Exit, A ferme la fenêtre ; B la ferme toujours depuis n'importe où.
- Premier essai : Exit semblait hors d'atteinte. Il était bien sélectionné, mais Revision
  dessine les boutons de cette barre de la même façon avec ou sans le focus. Ils ont maintenant
  le cadre de sélection du mod.
- Testé dans le style Normal et en BioMod.

## v1.1 (sans release)

Tout ce qui est dans la section 13, pour Revision 1.7.5. Publié avec la
v1.5.0, sans les écrans multijoueur (voir [Multijoueur](#multijoueur--essayé-puis-abandonné)).

## Version v1.0.0

Première version, [revision-v1.0.0](https://github.com/davhuit/DXController-Revision/releases/tag/revision-v1.0.0) :
un seul paquet avec `DXCRev.dll`, `SDL3.dll` et `DXController.u` (la sous-classe du joueur
est obligatoire), pour Revision 1.7.5 (13 octobre 2026, la dernière version), vérifié avec
une réinstallation propre de Deus Ex et Revision sur Steam en suivant `README.txt` comme un
nouveau joueur.

Rapidement testé avec le patch de traduction française de Revision : tout semble
fonctionner sans modification (le patch n'ajoute que des fichiers de traduction). Les écrans
du mod restent en anglais, et les rapports de bugs ne sont acceptés que pour la version
anglaise du jeu.

## Limites connues

- Aucune connue ; des tests sur une partie plus longue restent à faire.

## 13. Menus oubliés (après la v1.0.0)

Hiei- a trouvé que plusieurs menus propres à Revision ne réagissaient pas à la manette (on
pouvait seulement y entrer avec A et en sortir avec B), en version anglaise comme française :
ce sont des classes de Revision qui ne dérivent pas des écrans d'origine que DXController
connaît.

- Écrans d'options avec la liste de réglages habituelle, maintenant sur la navigation des
  options de DXController : Settings → Game Options (`RevMenuScreenOptions`), HDTP Options
  (`MenuScreenHDTP`, toutes les pages), Revision (`RevMenuScreenRevision`, les deux pages),
  plus les écrans Biomod/Shifter, difficulté personnalisée et modes de jeu de même forme. On
  change de page avec les boutons de la barre d'action.
- Statistiques (menu principal → Stats, ses pages Achievements / Global, et la liste des
  défis) : nouveau `StatsNavController`. Croix haut/bas pour parcourir la liste (vers le bas
  après la fin, on arrive à la barre d'action), croix gauche/droite ou LB/RB pour changer de
  catégorie (les flèches de l'écran), stick droit pour faire défiler.
- Testé : Game Options, HDTP Options, réglages Revision (les deux pages) et les écrans Stats.
- LB / RB changent de page sur les écrans d'options à plusieurs pages (suggestion de Hiei-),
  via les boutons Back Page / Next Page de l'écran ; aide « LB Prev page / RB Next page ». Testé.
- Bouton « Reset to Defaults » ajouté aux écrans Controller et Autosave (suggestion de
  Hiei- ; le mod d'origine n'en a pas). Controller : nouvelle commande
  `GamepadResetDefaults` dans `DXCRev.dll` (les valeurs par défaut sont celles du code de la
  manette : section vidée, valeurs réécrites, configuration côté script relue). Autosave :
  retour à désactivé / 300 s / 40 sauvegardes. Testé.
- **Bug de Revision corrigé par le mod** (rien à voir avec la manette) : le « Reset to
  Defaults » de Revision mettait la sensibilité de la souris à 8. Son réglage de sensibilité
  revient à 1, puis déplace le curseur avec une valeur là où il attend une position, et le
  curseur tombe sur 8. Hiei- l'a remarqué après un Reset sur un écran d'options. Nouveau
  `DXCMenuChoice_MouseSensitivity`, mis à la place par `ControllerRootWindow.MutateNewChild` :
  le Reset donne maintenant 3, la valeur d'une installation neuve de Revision (et du Deus Ex
  d'origine), avec le curseur à la bonne position. Les fichiers de Revision ne sont pas
  touchés ; sans le mod, le comportement de Revision revient. Testé.
- Écrans Stats, raccourcis : Hiei- a remarqué que les boutons du bas (Global, Achievements,
  Cancel) étaient pratiquement hors d'atteinte, car la liste « All » est très longue et il
  fallait la descendre ligne par ligne jusqu'au bout. Y va maintenant directement aux boutons
  du bas, puis revient à la liste sur la ligne où on l'avait laissée ; LT / RT avancent d'une
  page vers le haut / le bas, en continu si on reste appuyé. LB / RB changent toujours de
  catégorie. La légende affiche les nouveaux boutons ; « RS Scroll » en a été retiré pour
  qu'elle reste courte (le stick droit fait toujours défiler). Pareil sur Stats, Global,
  Achievements et la liste des défis. Testé.
- Listes On/Off de Revision : Gameplay Modifiers (New Game → Modifiers), Item Refusal
  (Settings → Revision, page 1, aussi dans Controls) et Lay-D Denton Settings (Revision,
  page 2). Nouveau `ToggleListNavController`, basé sur celui des Stats : la croix parcourt la
  liste, A change la ligne (le bouton Switch de l'écran), LT / RT avancent par page, Y va aux
  boutons du bas et en revient. X trie par valeur, puis de nouveau par nom : les modes sur
  ON, ou les lignes sur False, passent en premier. Testé.
- **Bug de Revision corrigé par le mod** : Gameplay Modifiers s'ouvrait avec la description
  de « Trenchcoat », la première entrée avant le tri de la liste, et non celle de la ligne
  surlignée ; Switch semblait donc ne rien faire. La description et la ligne surlignée
  correspondent maintenant (`DXCMenuModifiers`). Testé.
- « Reset to Defaults » sur deux de ces listes (suggestion de Hiei- ; Revision n'en a pas) :
  - Gameplay Modifiers : tout revient sur OFF (`DXCMenuModifiers`).
  - Lay-D Denton Settings : les réglages d'origine de Revision, tout sur True sauf Morpheus
    (« Everett's AI »), désactivé d'origine ; « All True » n'est donc pas une remise à zéro
    (`DXCMenuScreenLayD`).
  - Pas sur Item Refusal, volontairement : tout y est sur True d'origine, donc le bouton
    « All True » de Revision fait déjà exactement ça.
  Testé.
- Custom Difficulty (New Game → Custom) : LB / RB changent aussi ses quatre pages
  (suggestion de Hiei-). Revision n'a qu'un bouton pour la page suivante, donc LB ouvre
  directement la précédente ; les pages tournent en boucle et les valeurs sont enregistrées
  au passage. Testé.
- Settings → Keyboard/Mouse est laissé de côté volontairement : réaffecter les touches depuis
  la manette pourrait casser les liaisons de la manette elle-même ; il reste utilisable au
  clavier et à la souris.
- Encore manquants : les écrans multijoueur (une navigation a été proposée dans la PR #9 de
  DXController). Abandonné depuis : voir [Multijoueur](#multijoueur--essayé-puis-abandonné).

## 12. Dépôt

- L'historique git de DXController est importé (fusion avec la stratégie `ours`, sans
  changement de fichier), pour que ses auteurs soient crédités dans l'historique et la liste
  des contributeurs du dépôt.

## 11. Ajouts par rapport à DXController

- En jeu, le clic du stick droit lâche l'objet en main (`DropItem`, comme la touche Tab).
  Dans DXController, il ne fait rien hors des menus ; dans l'inventaire, il lâche toujours
  l'objet sélectionné. Testé.
- Y lance directement le piratage sur un terminal piratable (depuis n'importe quel panneau),
  comme le bouton dédié des Deus Ex suivants. LB/RB (vers le panneau Hack) + A de DXController
  marche toujours (testé). L'aide en bas du terminal affiche « Y Hack » tant que le
  piratage est possible (testé), et une icône Y est aussi dessinée juste à droite du bouton
  Hack du terminal (nouvelle accroche générique `MenuNavController.GetInlineGlyph`, dessinée
  par `ControllerHintOverlay`). D'abord placée à gauche du bouton, où elle chevauchait le
  cadre du panneau, elle a été déplacée à droite (testé) :

  ![Icône Y d'abord dessinée à gauche du bouton Hack, sur le cadre](docs/screenshots/terminal-hack-glyph-left.jpg)

- **« Add to datavault » dans les Emails / Bulletins des terminaux** (bouton propre à
  Revision, absent du jeu d'origine) : la manette ne pouvait pas l'atteindre (la sélection
  reste dans la liste, LB/RB changent de panneau du terminal), seulement la souris. D'abord
  attribué à Y, puis changé à la suggestion de Hiei- : **A sur la liste** ajoute maintenant
  le message affiché (aide « A Datavault » tant que le bouton est disponible), et la croix
  vers le bas après la dernière ligne mène à la rangée de boutons sur les deux écrans. RB va
  aussi de la liste aux boutons et LB revient (quand la sélection n'est ni sur la liste ni
  sur les boutons, LB/RB changent toujours de panneau, par exemple vers les comptes piratés).
  En remontant de la rangée de boutons, l'email sélectionné est conservé (avant, la
  sélection revenait au premier email, si bien que seul le dernier pouvait être ajouté à la
  croix). Testé sur un terminal de bulletins (QG de l'UNATCO, près du bureau de JC).

  ![Le bouton « Add to datavault » de Revision sur un écran de bulletins](docs/screenshots/bulletins-add-to-datavault.jpg)

- **Filtres de notes de l'écran Goals** (propres à Revision) : Revision ajoute les boutons
  Other / Emails / Literature / Datacubes sous les notes (c'est là qu'arrivent les éléments
  « Add to datavault » : Emails). La manette ne pouvait pas les atteindre. Ils forment
  maintenant une 4e zone de l'écran Goals à la croix : gauche/droite choisit un filtre, A
  l'affiche.
- **Notes au clavier virtuel** (idée de Hiei- ; le mod d'origine ne permet pas de modifier
  les notes) : dans la zone des notes de l'écran Goals, la croix haut/bas sélectionne une
  note, A la modifie avec le clavier virtuel du mod, X ajoute une note (le clavier s'ouvre
  dessus, sans le texte par défaut), Y efface la note sélectionnée (avec la confirmation de
  Revision si elle est activée). À la demande de Hiei-, les boutons Add Note / Delete Note
  sont aussi dans la rangée de boutons à la croix (Delete Note agit sur la dernière note
  sélectionnée) : les deux façons marchent. La note est enregistrée à la fermeture du
  clavier. Pour les notes seulement, le clavier a un mode minuscules (Y bascule) ; les champs
  des terminaux gardent le clavier en majuscules (leurs codes ignorent la casse). Les notes
  du jeu (emails, datacubes…) sont en lecture seule : l'aide « A Edit note » n'apparaît que
  sur les notes du joueur.
  - Première version : la note sélectionnée recevait le focus du moteur ; son champ de
    texte avalait alors toutes les touches de la manette et l'écran se bloquait (Échap
    seulement). Les notes sont maintenant sélectionnées sans focus ; le clavier écrit
    directement dans la note.
  - Le cadre d'une note située sous la partie visible de la liste était dessiné hors du
    panneau ; la liste défile maintenant jusqu'à la note sélectionnée et le cadre est coupé
    à la partie visible :

    ![Cadre de note dessiné sous le panneau des notes](docs/screenshots/notes-frame-offscreen.jpg)

    Corrigé (testé : la liste défile note par note, le cadre reste à l'intérieur) :

    ![Note sélectionnée encadrée dans la liste](docs/screenshots/notes-selection.jpg)

  - Le clavier ouvert par X ne recevait aucune touche (impossible même de le fermer) :
    l'« Add Note » de Revision donne le focus du moteur au champ de la nouvelle note.
    Le focus est maintenant gardé loin des champs de notes (vérifié à chaque image pendant
    que la manette pilote les notes). D'abord placé sur le bouton Add Note, qui affichait
    alors son texte blanc « sélectionné » pendant qu'on parcourait les notes, si bien que
    l'atteindre ensuite ne changeait rien à l'œil. L'écran lui-même refuse le focus, donc en
    quittant la rangée de boutons, le dernier bouton restait blanc. Le focus est maintenant
    placé sur une fenêtre enfant invisible et sélectionnable de 1 pixel (une fenêtre de
    taille 0 était refusée), avec Add Note seulement en dernier recours noté dans le log. Une
    deuxième solution de secours (la liste des objectifs) a été essayée, puis retirée une
    fois le log montrant que la fenêtre invisible est toujours celle utilisée. Testé : les
    boutons ne s'allument que quand la croix est sur la rangée.

    ![Add Note déjà blanc alors qu'une note est sélectionnée](docs/screenshots/notes-addnote-white.jpg)

  - Testé : notes créées et tapées à la manette, effacées avec Y, Add Note / Delete Note
    atteints à la croix ; la note reste après fermeture de l'écran et après une
    sauvegarde / un chargement.
- **Start ferme le clavier virtuel** (suggestion de Hiei-), comme B : terminer un champ de
  connexion avec B n'était pas intuitif. Aide du clavier : sur les champs de connexion et des
  ATM, où Start passe au champ suivant, « Start Confirm » et « B Close » séparément ;
  ailleurs (notes…) « [B] [Start] Close ». Testé sur un ordinateur et un ATM.
- **Les champs de connexion s'enchaînent avec Start** (suggestion de Hiei-) : sur la
  connexion d'un ordinateur, Start dans le clavier après le nom d'utilisateur le ferme et
  passe au mot de passe ; Start après le mot de passe amène sur le bouton Login. Même chose
  sur les ATM (compte -> code PIN -> Login). B ferme simplement le clavier. (La première
  version rouvrait aussitôt le clavier sur le mot de passe ; on avait l'impression que Start
  ne faisait rien, donc le clavier se ferme maintenant et A le rouvre.) Testé sur un
  ordinateur et un ATM.

## 10. Comparaison avec DXController

Chaque modification de `DeusEx.u` par DXController et chaque fonction de son lanceur ont été
comparées avec le portage. Déjà couverts ou sans objet : la correction du tri de la liste
des sauvegardes (l'écran de chargement de Revision trie avec une clé entière), les
corrections propres au lanceur (mise à l'échelle de l'interface, cadence d'images, fenêtres
du lanceur…), que le lanceur de Revision remplace. Éléments manquants ajoutés :

- **Sauvegardes au-delà de la 1000e** (`BytePatch` du lanceur) : la recherche du numéro de
  sauvegarde de `DeusEx.dll` ne lit que les trois derniers chiffres de `SaveNNNN`, donc après
  `Save1000` chaque nouvelle sauvegarde l'écrase. Revision fournit le même `DeusEx.dll`
  (octets vérifiés), donc `DXCRev.dll` applique le même correctif de 9 octets au démarrage,
  seulement si les octets correspondent exactement (noté dans le log dans les deux cas).
- **Alt/Shift/Ctrl bloqués après un Alt-Tab** (lanceur) : au retour du focus, `DXCRev.dll`
  envoie un relâchement pour chaque touche que Windows signale comme relâchée. Testé (ligne
  présente dans le log, Échap marche dans les menus après un Alt-Tab) ; le correctif des
  sauvegardes est confirmé appliqué dans le log.
- **Vitesse d'animation des jambes selon le stick** (modification de `Human.uc`) :
  `DXCPlayer.PlayWalking` / `PlayRunning` ; vitesse par défaut quand le stick est au centre.
  Vérifié en jeu sur le sol réfléchissant du bureau de Paul, à peu près le seul endroit où
  l'on voit les jambes du joueur en vue subjective :

  ![Jambes du joueur reflétées dans le sol du bureau de Paul](docs/screenshots/leg-animation-reflection.jpg)

  La première version était à l'envers : les petits pas étaient animés très vite, les
  grandes foulées plus lentement. DXController calcule la vitesse à partir de
  `GroundSpeed / valeur par défaut`, mais ici `GroundSpeed` n'est ajusté qu'après le
  `ProcessMove` de Revision : quand l'animation redémarre, elle lit la pleine vitesse, et la
  formule de marche (fraction / 0,5) donnait le double. La vitesse vient maintenant
  directement de l'inclinaison du stick (marche = 2 x inclinaison, course = inclinaison, la
  courbe voulue par DXController). Testé : les jambes accélèrent avec le stick ; à la plus
  petite inclinaison, le cycle de marche ralenti ressemble à un dandinement, accepté (jeu en
  vue subjective, jambes presque jamais visibles).
- **Cheat `AddSkillPoints <n>`** (modification de `DeusExPlayer`) : fonction console dans
  `ControllerConsole` (par exemple `AddSkillPoints 5000`). Testé.
- **Échap au clavier physique avec le clavier virtuel ouvert** (modification de
  `ComputerUIWindow`) : ferme seulement le clavier virtuel (intercepté dans
  `ControllerConsole.KeyEvent`). Testé.
- Écran des compétences : DXController avait dû corriger B dans le jeu d'origine
  (`PersonaScreenSkills` ignorait Échap) ; l'écran de Revision n'a pas ce bug. Testé : B le
  ferme.
- **B ne fermait pas les crédits** (trouvé pendant les tests) : la fenêtre des crédits ne
  gère pas Échap elle-même, une vraie touche Échap remonte jusqu'à la fenêtre racine, qui la
  ferme. B n'envoyait Échap qu'à la fenêtre du dessus ; quand celle-ci ne le gère pas, B
  passe maintenant par la gestion d'Échap de la fenêtre racine, comme une vraie touche.
  Testé ; ailleurs, B recule toujours d'un seul écran à la fois.

## 9. Sous-classe du joueur

- `DXCPlayer` (sous-classe de `RevJCDentonMale`, choisie dans `[DefaultPlayer]` de
  `RevisionUser.ini` ; le `ApproveClass` de Revision accepte les sous-classes) rétablit les
  modifications de `DeusExPlayer` faites par DXController sans copier de code de Revision :
  chaque accroche lance d'abord la fonction de Revision, puis ajuste.
  - seuil marche/course selon l'inclinaison du stick gauche (fin de `HandleWalking`) ;
  - vitesse ajustée selon l'inclinaison : `GroundSpeed` juste après son calcul par
    `ProcessMove` (la physique l'utilise plus tard dans la même image), `WaterSpeed` à chaque
    image de nage ;
  - le `UpdateRotation` de DXController (report des fractions : les petits mouvements à la
    lunette ne sont plus perdus) ;
  - `PreTravel` -> `PreTravelNotify` de la fenêtre racine. Testé sur un vrai changement de
    niveau (fin de niveau en bateau -> niveau suivant) : pas de plantage ; avec la roue
    maintenue pendant la transition, elle reste à l'écran pendant la séquence de fin de
    niveau et reste utilisable une fois la main rendue ; relâcher le stick la ferme
    normalement.
- Contrepartie : les sauvegardes enregistrent la classe du joueur, donc les sauvegardes
  faites avec `DXCPlayer` ont besoin du mod. Le mod d'origine l'évite en modifiant
  `DeusEx.u` lui-même, ce que Revision ne permet pas. Deux paquets (avec / sans la
  sous-classe du joueur) étaient prévus ; finalement un seul, avec `DXCPlayer` obligatoire :
  seules les sauvegardes d'une nouvelle partie lancée avec le mod sont prises en charge
  (README, Sauvegardes).
- Testé : marche/course analogiques et vitesse, clavier inchangé, visée à la lunette,
  changement de niveau.

## 8. Dialogues et terminaux

- Curseur de souris dans les dialogues : DXController bloque les appels
  `ShowCursor(True)` de la fenêtre de dialogue en mode manette. `DXCConWindowActive` recache
  le curseur juste après ces appels (`AddButton`, `DestroyWindow`).
- Terminaux : avec le clavier virtuel ouvert, B ferme le clavier au lieu de l'écran du
  terminal (le filtre `ComputerUIWindow` de DXController, déplacé dans la gestion de B de la
  fenêtre racine).

## 7. Menu des réglages

- `DXCMenuSettings` (sous-classe du `RevMenuSettings` de Revision, mise en place via
  `MutateNewChild`) ajoute les boutons « Controller » et « Autosave » de DXController avant
  « Previous Menu ». Première version : espacement faux (le double espace avant « Previous
  Menu » était pris comme pas) et un « Previous Menu » fantôme en haut : le
  `CreateMenuButtons` de Revision parcourt 12 emplacements alors que `NewButtonNames` en a
  11, donc une liste pleine lit au-delà de la fin. Corrigé avec un pas fixe de 36 px et un
  `CreateMenuButtons` borné.

  | Avant | Après |
  |---|---|
  | ![Menu des réglages, première version](docs/screenshots/settings-menu-before-fix.jpg) | ![Menu des réglages, corrigé](docs/screenshots/settings-menu.jpg) |

- Les écrans Controller et Autosave fonctionnent (valeurs modifiées à la croix).

  ![Réglages de la manette](docs/screenshots/controller-settings.jpg)
  ![Réglages de la sauvegarde automatique](docs/screenshots/autosave-settings.jpg)

- **Boucle infinie en quittant** (menu principal -> Quit -> Yes) :
  `DeusExRootWindow.ClearWindowStack` ne décrémente `winCount` que si l'entrée du haut n'est
  pas None, donc un None resté dans la pile de fenêtres boucle à l'infini. L'origine de ce
  None n'est pas encore trouvée ; `ControllerRootWindow` remplace maintenant
  `ClearWindowStack` pour ignorer (et noter dans le log) les entrées None. La même séquence
  ne plante plus.

## 6. Plantage après la sauvegarde automatique de début de mission

- Deux signalements de `General protection fault` dans `TickAllActors <- ULevelPatch::Tick`,
  juste après la sauvegarde automatique de Revision à l'entrée d'une carte (la sauvegarde
  recharge le niveau), en sautant plusieurs fois avec la manette. Pas reproduit au clavier
  (Espace). Le log ne donne rien de plus que la chaîne d'appels.
- Premier changement : événements `IST_Hold` déplacés de la mise à jour du niveau vers la
  boucle de messages. Plantage reproduit à nouveau en enchaînant les sauts pendant la
  sauvegarde.
- Correction actuelle : aucun événement manette pendant une sauvegarde ou un chargement, ni
  pendant 0,5 s après (le jeu signale `LevelAction != None`, ou une image de plus de
  0,15 s). Enchaîner A pendant la sauvegarde ne plante plus, et la manette ne paraît pas
  désactivée.

## 5. Étape 2 : la partie script (`DXController.u`)

Compilée avec UCC sous Windows par le propriétaire du projet (`DXCRev-make.bat` dans
`Revision\System`) ; Claude lit `UCC.log`.

- Première brique : `ControllerConsole` par-dessus `RevConsole` (RT tir, LT lunette/laser,
  clic du stick gauche pour s'accroupir, `TogglePlayerMenuWindow`). L'état de la manette que
  DXController gardait dans `DeusExPlayer` est gardé dans la console. Compilé du premier coup ;
  RB ne tire plus.
- Puis **toute la partie script** (75 classes) : `ControllerRootWindow` sur `RevRootWindow`
  (`Root=` dans l'ini), roues, clavier virtuel, écran des réglages, navigation dans les
  menus. Modifications reprises : état et gestionnaires de `DeusExPlayer` déplacés dans la
  console ; panoramique et zoom des caméras de sécurité déplacés dans leur contrôleur de
  navigation ; nettoyage au changement de niveau via `PrePaintProgress` de la console (pas
  d'accroche `PreTravel` sans sous-classe du joueur) ; textures régénérées avec les scripts
  du mod. Erreurs de compilation corrigées : une fonction placée avant les déclarations
  `var`, des conversions de type inutiles (UnrealScript les refuse).
- Premier test : joueur, boutons et gâchettes corrects, mais **A et la croix ne faisaient
  rien dans les menus** (B marchait), et Start ne passait plus l'intro.
  - Cause : Revision remplace la plupart des écrans d'origine par des sous-classes
    (`MenuMain` -> `RevMenuMain`, `PersonaScreenInventory` -> `RevPersonaScreenInventory`…),
    et DXController cherche les contrôleurs de navigation par classe exacte. C'est maintenant
    l'ancêtre enregistré le plus proche qui est retenu. Même chose pour les onglets du menu
    du personnage (hors écrans du medbot).
  - Start : sans menu à l'écran (intro), il atteint maintenant sa liaison (`ShowMainMenu`).
  - La navigation provisoire de la DLL est désactivée quand la partie script est installée.
- Écran de campagne « Story » propre à Revision (`RevMenuNewGame2`, qui ne dérive pas d'un
  écran d'origine) : ajout d'une navigation générique de secours `MenuUIMenuWindow`.
- **A ne faisait pas avancer les dialogues** : le `RFConWindowActive.VirtualKeyPressed` de
  Revision renvoie vrai pour toute touche qu'il ne gère pas, donc les boutons de la manette
  ne remontent jamais jusqu'à la fenêtre racine. `DXCConWindowActive` les laisse passer et
  est mis en place via `MutateNewChild`. Ça marche.
- Les réglages et les options de débogage étaient lus dans `DeusEx.ini`
  (`config(DeusEx)`) ; sous Revision, l'ini système est `Revision.ini`. Corrigé (l'écran des
  réglages et la DLL partagent ainsi `[DXController.ControllerSettings]`).
- Testé : navigation dans le menu du personnage, changement d'onglet avec LB/RB, réouverture
  sur le dernier onglet.
- **Les roues n'apparaissaient pas** : le nettoyage au changement de niveau appelait
  `Hide()` sur la roue, et `PrePaintProgress` se déclenche aussi au premier chargement de
  carte, donc la roue restait cachée. Corrigé ; roues des armes (LB) et des augmentations
  (RB) confirmées.

  ![Roue des augmentations dans Revision](docs/screenshots/aug-wheel.jpg)

## 4. Les paquets script de Revision n'ont pas de code source

- `ucc batchexport` (UCC et `Editor.dll` du SDK de Deus Ex, maintenant dans `Script/UCC/`)
  exporte 0 classe pour `Revision.u`, `RF.u`, `RevisionUI.u` et seulement 9 pour le
  `DeusEx.u` de Revision : Revision retire le texte source.
- Conséquence : le `DeusEx.u` de Revision ne peut pas être recompilé, donc les modifications
  que DXController y fait doivent passer dans nos propres classes.
- Le propriétaire du projet a décompilé les paquets avec UE Explorer, comme référence privée
  pour l'interopérabilité uniquement (jamais publiée). Cela a montré la chaîne des classes
  (`RevConsole` -> `RFConsole` -> `Console`, `RevRootWindow` -> `RFRootWindow` ->
  `DeusExRootWindow`, `RevJCDentonMale` -> `RFPlayer` -> `Human`) et le point d'accroche
  `MutateNewChild` que Revision utilise pour remplacer les fenêtres d'origine par les
  siennes.

## 3. Étape 1 : la vraie gestion de manette de DXController dans la DLL

- Dépôt `DXController-Revision` créé (GPLv3, comme DXController).
- Le `CGamepad` de DXController (SDL3 : sticks analogiques, zone morte radiale, courbes de
  réponse, réaffectation des boutons et des axes via `[DXController.GamepadButtonMap]` /
  `[DXController.GamepadAxisMap]`) est compilé sans modification dans `DXCRev.dll`.
- La compilation croisée n'a pas de bibliothèque standard C++ pour cette cible, donc
  `Native/compat/` fournit des `vector` / `wstring` / `function` minimaux et les déclarations
  du runtime C (fonctions importées de `msvcr120.dll`, fournie avec Revision).
  `check-imports.py` vérifie que chaque fonction importée existe dans les DLL de Revision.
- Lecture de la manette : une fois par image, en dehors de la mise à jour du niveau
  (`ReadInput` poste un message à la fenêtre du jeu, et la procédure de fenêtre détournée lit
  la manette quand la boucle de messages le traite).
- Premier test : sticks corrects, mais **A tirait, la caméra était 6 fois trop rapide,
  Back / Start / les menus ne faisaient rien**. C'étaient les anciennes liaisons manette de
  Revision (`Joy1=Fire`, `JoyU=Axis aturn speed=5.9`…) : celles de DXController n'étaient pas
  appliquées.
- Corrections :
  - liaisons appliquées par numéro de touche et **réappliquées à chaque image** ; le log a
    ensuite montré que Revision recharge ses propres liaisons manette à chaque changement de
    niveau ;
  - navigation provisoire dans les menus : croix / A / B / Start transmis à l'interface comme
    flèches / Espace / Échap ;
  - **bug mémoire de la compilation croisée** : le log affichait une date, puis un chemin
    Windows, à la place du nom de la manette. Avec `wchar_t` = `TCHAR` (`/Zc:wchar_t-`), le
    `new` de placement sur un tampon `wchar_t` choisissait l'`operator new(size_t, const
    TCHAR*)` d'Unreal, qui alloue au lieu de construire : toutes les chaînes du code manette
    étaient donc corrompues. Corrigé avec `static_cast<void*>`.
  - Back lié provisoirement à l'inventaire (`TogglePlayerMenuWindow` est un ajout de
    DXController à `DeusExPlayer`).
- Testé : tous les boutons, la réaffectation des boutons (A et Y échangés via l'ini), Start
  qui passe l'intro, la navigation dans les menus, Back qui ouvre l'inventaire et B qui le
  ferme.

## 2. Prototype `DXCRev.dll` (XInput)

Compilé depuis Linux avec clang + lld-link, avec les en-têtes et bibliothèques d'import UE1
fournis dans le dépôt DXController (pas de Visual Studio disponible). Il a fallu de petites
corrections pour que clang accepte ces en-têtes de 1999 (`&` manquant sur un pointeur de
fonction membre, portée des `for`, arguments par défaut sur des `friend`, casse différente
dans un include) et un point d'entrée de DLL écrit à la main qui lance les constructeurs
statiques (enregistrement des classes).

`DXCRev.PadInput` hérite de `Extension.InputExt` ; il s'active avec `Input=DXCRev.PadInput`
dans `RevisionDefault.ini`. Il lit la manette avec XInput et envoie des événements clavier et
souris (touches de déplacement façon WASD cherchées dans les liaisons du joueur, donc l'AZERTY
fonctionne ; stick droit comme mouvement de souris).

- **v1** : la manette marchait dans le menu principal, puis **plantage** en entrant en jeu :
  `Assertion failed: initCount == 0` dans `XRootWindow::InitializeWindows`
  (`XRFRootWindowNatives::PostRender`). Débrancher la manette l'évitait.
  Cause : les événements étaient injectés depuis `ReadInput`, c'est-à-dire en plein milieu de
  la mise à jour du niveau, pendant que l'interface de Revision créait ses fenêtres.
- **v2** : événements déplacés vers un minuteur Windows sur la fenêtre du jeu (boucle de
  messages, entre deux images, comme un vrai clavier et une vraie souris). Plus de plantage.
  Le stick droit (caméra) marchait ; le stick gauche ne faisait pas bouger le joueur ; A
  (saut) marchait.
- **v3** (mauvaise piste) : supposé que la vérification `GetKeyState` de WinDrv relâchait les
  fausses touches, et actions maintenues déplacées vers des emplacements `Joy*` libres. Le
  déplacement restait cassé, et la croix ne marchait plus dans les menus. Annulé.
- **v4** : la vraie cause était l'événement `IST_Hold` manquant. Le moteur en a besoin à
  chaque image pour les touches maintenues (c'est ce qui fait avancer le joueur) ; WinDrv ne
  le génère que pour les vraies touches. La DLL l'envoie maintenant. Le joueur avance
  (lentement, le déplacement étant encore tout ou rien) et le tir automatique marche quand
  la gâchette est maintenue.

**Faisabilité confirmée** : contrôle de Revision à la manette avec le `Revision.exe`
d'origine, sans modifier `DeusEx.u`, avec une DLL et une ligne d'ini.

## 1. Étude de faisabilité

- Revision utilise son propre `Revision.exe`, fermé, qui contient aussi une classe native
  (`RevisionInternal.LaunchSystem`). Le lanceur de DXController ne peut pas le remplacer.
- Les `DeusEx.dll` et `WinDrv.dll` de Revision sont identiques octet pour octet à ceux
  d'origine ; sa chaîne d'entrées est celle d'origine (`Input=Extension.InputExt`,
  `UseJoystick=False`).
- Idée : l'Unreal Engine 1 charge tout seul `<Paquet>.dll` dès qu'une ligne d'ini nomme une
  classe de ce paquet (Revision le fait déjà pour `WinDrvLite`, `D3D9Drv`, `SteamDrv`). Le
  code de la manette peut donc vivre dans une DLL de paquet native, sans aucun lanceur.

## 0. Point de départ

- [DXController](https://github.com/dsgls/DXController) ajoute le support des manettes Xbox
  au Deus Ex d'origine. Sa gestion de la manette (SDL3) se trouve dans un lanceur
  `DeusEx.exe` modifié, et il modifie `DeusEx.u` (environ 550 lignes, surtout dans
  `DeusExPlayer`).
- [DXController-French](https://github.com/davhuit/DXController-French) en est l'adaptation
  française.
- Question : peut-il fonctionner sur Deus Ex: Revision ?
