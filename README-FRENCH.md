# DXController-Revision
Support manette pour Deus Ex: Revision. Portage de [DXController](https://github.com/dsgls/DXController)

[English version](README.md) · [Notes de version](RELEASES-FRENCH.md) · [Historique (CHANGELOG en français)](CHANGELOG-FRENCH.md)

**Téléchargement :** [dernière version](https://github.com/davhuit/DXController-Revision/releases/latest)
(`DXCRev.dll`, `SDL3.dll`, `DXController.u`), puis suivez l'[installation](#installation)
ou le [guide Steam en français](https://steamcommunity.com/sharedfiles/filedetails/?id=3855717726).

**Version prise en charge :** Deus Ex: Revision **1.7.5** (Steam, 13 octobre 2026), la dernière
version au moment de la sortie. Les autres versions ne sont pas prises en charge.

**Styles de jeu :** les cinq sont pris en charge (Normal, BioMod, Shifter, HumanRev et Vanilla). Le mod
a été adapté à chacun quand il le fallait, puis testé en jeu (voir le [journal](CHANGELOG-FRENCH.md)).

**Vous préférez le Deus Ex d'origine ?** Vous pouvez y jouer à travers Revision, et profiter quand même de tout ce que ce mod
ajoute et que DXController n'a pas ([la liste](#tous-les-ajouts)). Avant de commencer une nouvelle partie, réglez :

- **Gameplay Style** sur *Vanilla* (Settings > Game Options)
- **Map Type** sur *Vanilla* (Settings > Game Options)
- **Soundtrack** sur *Deus Ex* (Settings > Sound)

Et pour les graphismes d'origine :

- **New Vision**, les textures HD, sur *Disabled* (Settings > Display)
- **HDTP**, les personnages et objets HD : *Global* sur *None* (Settings > HDTP Options)

**Solo uniquement :** le multijoueur est laissé de côté volontairement, menus compris. Les serveurs de
Revision vérifient l'interface de chaque joueur et déconnectent ceux dont elle est modifiée, ce que
fait ce mod. Pour jouer en ligne, remettez d'abord les lignes ini d'origine (voir
[Installation](#installation)).

**Traductions :** rapidement testé avec le patch de traduction française de Revision, et tout
semble fonctionner (le patch n'ajoute que des fichiers de traduction et ne touche pas aux
paquets de code du jeu). Les écrans et les aides propres au mod restent en anglais.
**Les rapports de bugs ne sont acceptés que pour la version anglaise du jeu.**

## Crédits

- [DXController](https://github.com/dsgls/DXController) par dsgls : le mod d'origine, dont ce
  portage reprend la gestion de la manette et toute la partie script.
- Ce portage a été entièrement écrit par Claude (l'assistant IA d'Anthropic). Hiei- a eu
  l'idée de départ, a fait des suggestions, et s'est chargé de toute la compilation et de
  tous les tests en jeu.

## Pourquoi un portage

DXController fournit la gestion de la manette dans un lanceur `DeusEx.exe` modifié. Revision
utilise son propre `Revision.exe`, dont le code n'est pas public et qui ne peut pas être
remplacé.

Ce portage déplace cette gestion dans une **DLL de paquet native** (`DXCRev.dll`). L'Unreal
Engine 1 charge tout seul la DLL d'un paquet dès qu'une ligne d'ini nomme une de ses classes,
donc aucun lanceur n'est nécessaire : la DLL fournit `DXCRev.PadInput`, une sous-classe du
gestionnaire d'entrées de Revision (`Extension.InputExt`), choisie par une ligne d'ini.

## Installation

> [!NOTE]
> Revision doit avoir été lancé au moins une fois (jusqu'au menu principal) avant
> d'installer le mod : le premier lancement crée `Revision.ini` et `RevisionUser.ini`. Avec
> Steam Cloud, `RevisionUser.ini` peut déjà exister depuis une installation précédente.

1. Copiez `DXCRev.dll`, `SDL3.dll` et `DXController.u` dans `Deus Ex\Revision\System\`.
2. **Le plus rapide (prévu pour la 2.0) :** jeu fermé, double-cliquez sur `DXController-On.bat`, dans le
   même dossier. Il change les lignes ci-dessous pour vous, et garde une copie des fichiers ini.
   `DXController-Off.bat` remet les lignes d'origine. Les deux sont [ici](Install), si vous voulez les
   lire avant.

   **À la main :** jeu fermé, modifiez les fichiers ini de `Deus Ex\Revision\System\` :
   - **À la fois** `Revision.ini` **et** `RevisionDefault.ini` (le jeu reconstruit
     `Revision.ini` à partir de ce dernier après une réinitialisation des réglages), section
     `[Engine.Engine]`, remplacez
     ```
     Input=Extension.InputExt
     Console=Revision.RevConsole
     Root=Revision.RevRootWindow
     ```
     par
     ```
     Input=DXCRev.PadInput
     Console=DXController.ControllerConsole
     Root=DXController.ControllerRootWindow
     ```
   - `RevisionUser.ini`, section `[DefaultPlayer]`, remplacez
     `Class=Revision.RevJCDentonMale` par `Class=DXController.DXCPlayer`. Cette sous-classe du
     joueur apporte le comportement de DXController côté joueur : la marche, la course et la
     vitesse suivent l'inclinaison du stick gauche, les petits mouvements du stick droit ne
     sont plus perdus à la lunette, et les roues sont fermées proprement aux changements de
     niveau. Le jeu au clavier et à la souris ne change pas.
     **Les sauvegardes faites ainsi ont besoin du mod pour se charger** (voir
     [Sauvegardes](#sauvegardes)).
3. Dans Steam, désactivez Steam Input pour Deus Ex (Propriétés → Manette), sinon Steam
   traduit la manette en clavier/souris en plus du mod.

**Pour vérifier que ça marche :** le menu principal affiche `DXController-Revision v2.00` en bas, sous la version de Revision
(prévu pour la 2.0).

![La version du mod en bas du menu principal](docs/screenshots/v2.0/menu-version.jpg)

Pour désinstaller, remettez les lignes d'origine (ou utilisez `DXController-Off.bat`).

**Mettre à jour depuis une version précédente :** jeu fermé, remplacez les trois fichiers de l'étape 1 ;
les lignes ini ne changent pas.

## Sauvegardes

> [!IMPORTANT]
> **Seules les sauvegardes d'une nouvelle partie lancée avec le mod sont prises en charge.**
> Les rapports de bugs concernant d'autres sauvegardes ne seront pas traités.

Les sauvegardes faites avec le mod enregistrent la classe du joueur du mod
(`DXController.DXCPlayer`) : elles ont donc besoin de `DXController.u` pour se charger.

Tout le reste est expérimental, déconseillé et non testé :

- Charger une sauvegarde faite sans le mod : le support manette devrait fonctionner, sans
  les fonctions côté joueur (vitesse et animation des jambes qui suivent le stick gauche,
  petits mouvements du stick droit conservés à la lunette, roues fermées par le joueur aux
  changements de niveau), qui n'arrivent qu'avec une nouvelle partie.
- Arrêter le mod en gardant ses sauvegardes : laisser `DXController.u` dans
  `Revision\System` et retirer seulement les lignes d'ini de l'étape 2 devrait redonner un
  jeu identique à Revision sans mod.

**Désinstallation :** remettez les lignes d'ini d'origine (dans `RevisionUser.ini` :
`Class=Revision.RevJCDentonMale`) avant de supprimer les fichiers du mod. Steam Cloud peut
synchroniser `RevisionUser.ini` entre plusieurs PC : sur un autre PC sans le mod, remettez
aussi cette ligne.

## Bugs de Revision corrigés par le mod

Rien à voir avec la manette ; les fichiers de Revision ne sont pas modifiés.

Hiei- a tellement testé le mod qu'il est aussi tombé sur des bugs du jeu lui-même : plusieurs dans
Revision, et même un qui était déjà dans le Deus Ex d'origine, en 2000. Ils sont corrigés ici.

- Dans Revision, « Reset to Defaults » sur les écrans de réglages met la sensibilité de la
  souris à 8 (un bug du réglage de sensibilité de Revision). Avec le mod, elle revient à 3, la
  valeur d'une installation neuve de Revision.
- Gameplay Modifiers s'ouvrait avec la description de « Trenchcoat » au lieu de celle de la
  ligne surlignée. Avec le mod, les deux correspondent.
- Wave Select du mode Survival : Restore Defaults ne faisait rien, Cancel gardait la nouvelle
  vague, et le curseur affichait toujours 0 à la réouverture. Les trois marchent avec le mod.
- (Prévu pour la 2.0) Une nouvelle partie lancée depuis une partie en cours, une arme en main,
  gardait des objets de l'ancienne (un bug du Deus Ex d'origine aussi). Avec le mod, la nouvelle
  partie repart de zéro.
- (Prévu pour la 2.0) Les objets ramassés pouvaient tomber sur les cases des objets de départ
  dans l'inventaire. Avec le mod, ces cases sont marquées comme prises.
- (Prévu pour la 2.0) Les sous-titres de l'intro étaient toujours à la plus petite taille, quel
  que soit le réglage UI Scaling. Avec le mod, ils suivent la résolution.
- (Prévu pour la 2.0) Gameplay Style et Map Type changés en même temps : un des deux était perdu.
  Avec le mod, les deux sont enregistrés, avec un seul message Restart.
- (Prévu pour la 2.0) Restore Defaults ne faisait rien, ou pas ce qu'il faut, sur sept lignes de
  l'écran Options et onze d'autres écrans. Avec le mod, elles reprennent les valeurs d'une
  installation neuve.
- (Prévu pour la 2.0) Ouvrir Item Refusal en pleine partie pouvait planter le jeu. Lay-D Denton Settings avait la
  même erreur. Avec le mod, les deux s'ouvrent normalement.
- (Prévu pour la 2.0) Next Page et Back Page pouvaient faire planter le jeu sur les pages HDTP et Revision Settings, à la
  souris aussi. Avec le mod, les pages tournent normalement.
- (Prévu pour la 2.0) Alt+Tab lâchait l'objet en main, parce que Revision met cette action sur Tab. Avec le mod, il reste
  en main ; Tab tout seul le lâche toujours.
- (Prévu pour la 2.0) Un bulletin pouvait être ajouté au datavault encore et encore, avec une note de plus à chaque
  fois. Avec le mod, « Add to datavault » est grisé quand le texte est déjà dans vos notes.
- (Prévu pour la 2.0) Avec Password Manager, la liste des comptes connus ne revenait pas après une déconnexion : il
  fallait quitter l'ordinateur et le rouvrir. Avec le mod, elle revient.
- (Prévu pour la 2.0) Après un changement de style ou de cartes, le jeu redémarrait sans écrire de log. Avec le mod, cette
  session a le sien, `Revision-restart1.log`, `2` ou `3`.

**Pas corrigé : la souris avec plusieurs écrans.** À la souris, un clic peut faire passer le jeu en arrière-plan, comme un
Alt+Tab, surtout après un vrai Alt+Tab. C'est un bug de Revision, pas du mod, et
[des joueurs le signalent depuis des années](https://steamcommunity.com/app/397550/discussions/0/135512291865052996/) (en
anglais) : le pointeur de Windows glisse sur l'autre écran, et le clic y tombe. Ça n'arrive jamais à la manette. Ce sera
peut-être corrigé dans la prochaine version : tout a été testé pour la 2.0, et un changement comme celui-là demande de
rejouer un certain temps pour être sûr. Pas question de risquer de tout casser juste avant la sortie. En attendant, coupez l'autre écran pendant que vous jouez (Windows+P, « Écran du PC uniquement »).

## Tous les ajouts

La liste complète, même les plus petits, en plus de ce que fait déjà DXController. Les corrections de bugs sont [plus haut](#bugs-de-revision-corrigés-par-le-mod), et les détails dans l'[historique](CHANGELOG-FRENCH.md).

**(2.0)** : prévu pour la 2.0, pas encore sortie.

**En jeu**

- Se pencher aux coins : croix gauche / droite tenue à l'arrêt, debout ou accroupi **(2.0)**
- Cadre plus tolérant, seulement sur les petits objets (clés, multitools, crochets...) : viser jusqu'à environ 13 cm à côté suffit, et le cadre montre ce que X va prendre **(2.0)**
- RT tenu : le tir reprend tout seul après le rechargement **(2.0)**
- RT tenu avec des grenades : une seule est lancée par appui **(2.0)**
- Une arme avec lunette et laser : appui bref sur LT pour le laser, maintenu pour la lunette **(2.0)**
- Lunette ajoutée à une arme, avec l'aim assist : clic du stick droit en tenant LT pour l'ouvrir ou la fermer **(2.0)**
- Le clic du stick droit ne lâche plus l'arme en jeu **(2.0)**
- Entraînement : le texte des instructeurs donne les boutons de la manette (en anglais) **(2.0)**
- Entraînement, salle des mines : le texte dit aussi que LT peut viser les mines, si l'aim assist est activé **(2.0)**

**Gameplay Assists (au choix, tout est désactivé par défaut)**

- Coups de mêlée dans le dos plus fiables **(2.0)**
- Matraque dès le début de la partie **(2.0)**
- Trois niveaux de zoom pour le fusil de précision, le LAW et les jumelles **(2.0)**
- Avec ces niveaux de zoom, le zoom reste quand le gaz, le poison ou l'alcool fait trembler la vue, en BioMod, Shifter et Vanilla aussi **(2.0)**
- Aim assist avec LT, réglé arme par arme ; un coup de stick droit passe à la cible suivante **(2.0)**
- L'aim assist vise aussi les cibles des stands de tir et les mines posées aux murs **(2.0)**
- Couvert à la troisième personne, avec tir à l'aveugle **(2.0)**
- Medkit et biocell utilisés depuis la roue, sans lâcher l'arme **(2.0)**
- Roues des armes et des augmentations inversées **(2.0)**
- X ne range plus l'arme ; le clic du stick droit la range et la ressort **(2.0)**
- Objets au sol ramassés en marchant dessus, sauf ceux mis sur False dans le menu Item Refusal de Revision **(2.0)**
- Contenu des caisses cassées ramassé directement, sauf les objets refusés dans Item Refusal **(2.0)**
- Objets refusés dans le menu Item Refusal de Revision jamais pris, même au deuxième appui **(2.0)**
- Portes ouvertes directement quand on a la clé **(2.0)**
- Radar dans tous les styles de jeu, avec les caméras et les tourelles **(2.0)**
- Style HumanRev : le radar du mod à la place de celui de Revision, dès que vous avez les augmentations, avec une mémoire plus longue : 30 secondes au lieu de 10, et 60 au lieu de 20 avec l'augmentation de mémoire, la même valeur que le radar des autres styles **(2.0)**

**Roues**

- Choisir l'arme ou l'objet déjà en main le range **(2.0)**
- Choisir un objet allumé (Tech Goggles, HazMat, armures...) l'éteint, sauf en Vanilla **(2.0)**
- Le centre de la roue l'indique : PUT AWAY ou TURN OFF **(2.0)**
- La roue des augmentations marche aussi en HumanRev

**Inventaire et menu du personnage**

- Porte-clés et boîte de munitions accessibles à la croix, au bout de la grille **(2.0)**
- Munitions : A cache ou affiche les descriptions, le stick droit fait défiler **(2.0)**
- Pose d'une modification : la croix ne passe que sur les armes qui l'acceptent **(2.0)**
- Notes : créer, modifier et effacer à la manette, avec des minuscules sur le clavier virtuel
- Notes : filtres (Datacubes, Literature, Emails, Other) à la croix
- HumanRev : écran des augmentations entièrement à la manette, onglet Skills sauté

**Ordinateurs, ATM et robot médical**

- Y lance le piratage, avec son icône à côté du bouton Hack
- X remplit un identifiant ou un numéro de compte déjà dans vos notes, puis A connecte. Il faut activer Password Manager, dans la page Revision des options **(2.0)**
- A ajoute un e-mail ou un bulletin au datavault (style HumanRev : avec l'augmentation Email Downloads, comme le demande le jeu)
- Start valide un champ et passe au suivant, et ferme le clavier virtuel
- Robot médical : LB / RB ou la croix pour changer d'onglet, Exit compris
- Robot médical : choix de l'augmentation à remplacer

**Menus**

- Tous les écrans de Revision à la manette, sauf l'affectation des touches et le multijoueur : Game Options, HDTP, Revision, Biomod / Shifter, Custom Difficulty, Stats, Achievements, Challenges, Survival...
- Start appuie sur OK : enregistre et revient à l'écran d'avant **(2.0)**
- LB / RB changent de page dans les options, même en arrière dans Custom Difficulty
- Longues listes : le stick droit fait défiler, LT / RT avancent par page, Y va aux boutons du bas (All True, All False...), X trie, clic du stick droit inverse l'ordre
- Load Game et Save Game : le stick droit passe d'une sauvegarde à l'autre, plus vite quand on le pousse plus loin, et LT / RT avancent par page **(2.0)**
- HDTP Options : avec Global sur None ou All, les autres lignes montrent ce qui s'applique vraiment, en gris **(2.0)**
- La légende va à une place libre quand le menu prend toute la hauteur de l'écran **(2.0)**
- Reset to Defaults sur les pages Controller, Autosave, Gameplay Modifiers et Lay-D Denton
- Difficulté Unrealistic accessible avec X, sur Realistic (Biomod et Shifter)
- Luminosité : réglage plus fluide, avec un message quand il faut attendre **(2.0)**
- Y passe de la page Controller à Gameplay Assists, puis à Cheats **(2.0)**
- Légende des boutons sur tous ces écrans
- Version du mod en bas du menu principal **(2.0)**

**Cheats, sans la console**

- God mode, Ghost, Invisible, Amphibious, vue à la troisième personne, munitions illimitées, compétences, points et crédits **(2.0)**
- Aller à n'importe quel niveau de l'histoire **(2.0)**
- Choix de la vague en Survival **(2.0)**
- Armes, modifications, objets et augmentations un par un, ou tous d'un coup **(2.0)**

**Installation**

- DXController-On.bat installe les réglages tout seul, DXController-Off.bat les enlève **(2.0)**

## À venir ?

Des idées pour après la 2.0, rien n'est promis :

- The Nameless Mod 2.0 ?
- Des repères d'objectifs, comme dans Human Revolution ?
- La souris gardée sur l'écran du jeu, avec plusieurs écrans ([voir plus haut](#bugs-de-revision-corrigés-par-le-mod)) ?

## Rapports de bugs

Signalez les bugs dans les [issues GitHub](https://github.com/davhuit/DXController-Revision/issues)
de ce dépôt (pas sur le projet DXController d'origine), avec :

- ce que vous avez fait, ce qui s'est passé, et une capture d'écran si utile ;
- la **version du mod**, en bas du menu principal (à partir de la 2.0) ;
- le **style de jeu** (Normal, HumanRev, BioMod, Shifter ou Vanilla) et le **type de cartes** (Map Type :
  Vanilla, Revision ou Revision 2) ;
- le log le plus récent de `Revision\System` : `Revision.log`, ou `Revision-restart1.log`, `2` ou `3` si le jeu a
  redémarré tout seul après un changement de style ou de cartes.

> [!IMPORTANT]
> **Pour avoir un log complet :**
> 1. Reproduisez le bug.
> 2. **Quittez le jeu**, puis copiez le log avant de le relancer : un nouveau lancement peut le remplacer.
>
> Les premières lignes du log contiennent le nom de votre ordinateur et de votre utilisateur Windows. Vous pouvez
> les effacer.

Seules les sauvegardes d'une nouvelle partie lancée avec le mod, sur la **version anglaise** du jeu, sont prises en
charge (voir [Sauvegardes](#sauvegardes)).

## Gameplay Assists

> [!NOTE]
> Prévu pour la version 2.0, en cours et pas encore sortie. La dernière release, la v1.5.0, n'a pas cette page.

Des options sur leur propre page : Settings > Controller > **Gameplay Assists** (**Y** sur la page Controller).
Elles sont toutes **désactivées par défaut** : sans elles, le jeu se joue comme avant (seul le radar du style HumanRev est
remplacé dans tous les cas).

![Adam Jensen dans Human Revolution et JC Denton dans Revision avec le mod, tous deux à couvert](docs/screenshots/v2.0/adam-and-jc.jpg)

Deux pages, LB / RB passent de l'une à l'autre. Restore Defaults remet toutes les options sur Off d'un coup, depuis l'une
ou l'autre :

| Page 1 | Page 2 |
|---|---|
| ![La première page de Gameplay Assists, ici avec presque tout activé](docs/screenshots/v2.0/gameplay-assists.jpg) | ![La deuxième page : ce qui va dans l'inventaire](docs/screenshots/v2.0/gameplay-assists-2.jpg) |

| Option | Effet |
|---|---|
| Melee back assist | Les coups dans le dos de quelqu'un qui ne vous a pas remarqué ne demandent plus de viser avec précision. Petites armes de mêlée seulement, pas sur les boss. Aussi au clavier et à la souris |
| Start with a baton | Les nouvelles parties commencent avec une matraque |
| Sniper zoom levels | Trois niveaux de zoom pour le fusil de précision, le LAW et les jumelles, avec la croix haut / bas ou la molette |
| Aim assist | Maintenir LT pour viser la cible la plus proche et la suivre. Chaque arme a ses réglages : voir la [page de l'aim assist](AIM-ASSIST-FRENCH.md) |
| Third-person cover | À l'arrêt près d'un coin, maintenir la croix à gauche ou à droite pour regarder derrière en restant caché, vu de l'extérieur comme dans Human Revolution. LT sort et vise, RT seul tire à l'aveugle. Accroupi, la tête de JC peut dépasser d'un muret à l'écran : les gardes ne se fient pas au dessin, seulement à la place qu'il occupe vraiment, qui est plus basse |
| Quick medkit and cell | Roue des armes ouverte (LB tenu), X utilise un medkit et Y une biocell |
| Swap wheels | LB ouvre la roue des augmentations et RB celle des armes, au lieu de l'inverse. Quick medkit and cell suit la roue des armes. Rien ne change dans les menus |
| Keep weapon in hand | X ne range plus l'arme quand rien n'est à portée : on peut le marteler pour ramasser les objets. Un clic du stick droit range l'arme, un autre la ressort |
| Automatic keys | Une porte verrouillée s'ouvre directement si vous avez sa clé, sans prendre le porte-clés en main. Il peut toujours servir à la reverrouiller. Aussi au clavier et à la souris |
| Radar | Ceux que vous avez déjà vus et ceux qui en ont après vous, à votre étage. Gris : calme, orange : cherche, rouge : attaque, vert : allié. Les caméras et les tourelles aussi. Dans le style HumanRev, le radar vient des augmentations : celui-ci remplace celui de Revision dès que vous les avez, et il n'y a rien à choisir ici. Il montre aussi les autres étages, en plus foncé, et sans Radar Identify Friend Foe tout le monde est gris, alliés compris. Ceux qui sont calmes y restent 30 secondes au lieu de 10, et 60 au lieu de 20 avec Radar Memory Time Upgrade : une fois amélioré, il a la même mémoire que le radar des autres styles |
| Walk over to pick up | Marcher sur un objet au sol, ou juste devant, le ramasse. Pas ce qui est sur une table, ce que vous venez de lâcher, ce qui appartient à quelqu'un, ni ce qui est exclu dans le menu Item Refusal de Revision : X les prend toujours (voir Strict Item Refusal). Les corps sont toujours à fouiller. Aussi au clavier et à la souris |
| Loot broken crates | Le contenu d'une caisse, d'un carton ou d'une poubelle cassés à portée de main, avec n'importe quelle arme, va directement dans l'inventaire. Il reste par terre s'il n'y a pas la place, si vous l'avez cassée de plus loin, ou s'il est refusé dans le menu Item Refusal de Revision. Aussi au clavier et à la souris |
| Strict Item Refusal | Pour les réglages Item Refusal de Revision (Settings > Revision). Le jeu prend quand même un objet refusé au deuxième appui, ou tout de suite si vous en avez déjà un. Avec cette option, jamais : X le laisse là, et la fouille d'un corps aussi. Une arme refusée que vous avez déjà donne quand même ses munitions. Aussi au clavier et à la souris |

![Le couvert à la troisième personne et le radar : un garde, une caméra et une tourelle](docs/screenshots/v2.0/cover-and-radar.jpg)

Le bouton **Cheats** de ces pages (Y) ouvre les cheats du jeu dans des menus : god mode, ghost, armes, objets,
augmentations une par une, niveaux... En utiliser un bloque les succès pour la partie en cours, comme avec la console.
**Enable cheats** tout seul ne bloque rien, mais tant qu'il est sur On, les nouvelles sauvegardes portent la mention
« CHEATS ENABLED », même sans aucun cheat utilisé : pensez à le remettre sur Off ensuite.

## Jouer depuis un canapé

Le texte est trop petit de là où vous êtes ? Mettez **Settings > Display > UI Scaling** sur **Dynamic**. Cette option de
Revision agrandit les menus, le HUD et les dialogues, le double en 1920x1080. Sur les
pages les plus longues, la légende se déplace alors, pour ne pas cacher les boutons.

![L'inventaire avec UI Scaling sur Dynamic, en 1920x1080](docs/screenshots/v2.0/ui-scaling-inventory.jpg)

## Commandes par défaut

**La visée va trop vite ?** La sensibilité du stick droit est de 0.40 par défaut (Settings > Controller > Right stick
sensitivity). Hiei- joue à **0.25** avec une manette Xbox One, et le conseille : les petits gestes sont plus précis.

Les commandes de DXController, plus les ajouts de ce portage (marqués *portage*).

**En jeu**

| Manette | Action |
|---|---|
| Stick gauche | Se déplacer (la vitesse suit l'inclinaison : marche, puis course) |
| Stick droit | Regarder |
| A / B / X / Y | Sauter / Recharger / Utiliser / Changer de munitions |
| RT / LT | Tirer / Lunette (maintenir) ou laser (bascule ; appui bref si l'arme a aussi une lunette, ou avec l'aim assist) |
| LB (maintenir) | Roue des armes et objets ; choisir ce qui est déjà en main le range, ou l'éteint s'il est allumé (*portage*) ; avec l'option Quick medkit and cell, X utilise un medkit et Y une biocell (*portage*). Avec l'option Swap wheels : roue des augmentations (*portage*) |
| RB (maintenir) | Roue des augmentations. Avec l'option Swap wheels : roue des armes et objets (*portage*) |
| Clic stick gauche | S'accroupir (maintenir, ou bascule selon le réglage du jeu) |
| Clic stick droit | Dans l'inventaire, lâcher l'objet sélectionné ; en jeu, en tenant LT avec l'aim assist activé, ouvrir / fermer une lunette ajoutée à l'arme ; avec l'option Keep weapon in hand, ranger l'objet en main ou le ressortir (*portage*) |
| Croix directionnelle | Emplacements 1 à 4 de la ceinture ; à l'arrêt, maintenir gauche / droite pour se pencher, en première personne ou, avec l'option Third-person cover, vu de l'extérieur (*portage*) |
| Back / Start | Menu du personnage (bascule, rouvre le dernier onglet) / Menu principal |

**Dans les menus et les écrans** (une aide en bas de l'écran indique les boutons disponibles)

| Manette | Action |
|---|---|
| Croix directionnelle | Déplacer la sélection |
| A / B | Valider / Retour |
| LB / RB | Onglet précédent / suivant (menu du personnage), panneau (terminaux) |
| Stick droit | Faire défiler le texte |
| Écrans d'options à plusieurs pages | LB / RB page précédente / suivante (*portage*) |
| New Game, sur Realistic | X pour Unrealistic et retour (*portage*, BioMod et Shifter seulement) |
| Load Game, Save Game | Stick droit changer de sauvegarde, LT / RT page vers le haut / le bas, A charger / sauvegarder, X supprimer (*portage* : stick et gâchettes) |
| Écrans Stats, Challenges | LB / RB catégorie ou difficulté, X trier par la colonne suivante, clic du stick droit inverser l'ordre, stick droit défiler, LT / RT page vers le haut / le bas, Y boutons du bas et retour (*portage*) |
| Modifiers, Item Refusal, Lay-D Denton | A changer, X trier par valeur / nom, stick droit défiler, LT / RT page vers le haut / le bas, Y boutons du bas (Switch, All True, All False) et retour (*portage*) |
| Robot médical | LB / RB autre onglet ; croix gauche / droite Health, Augmentations, Exit ; si l'emplacement est pris, croix puis A pour choisir l'augmentation à remplacer (*portage*) |
| Augmentations (HumanRev) | Croix et A pour ouvrir une catégorie ; sur sa page, A activer, X améliorer, B retour (*portage*) |
| Y sur un terminal | Pirater (*portage* ; LB/RB vers le panneau Hack + A marche aussi) |
| A sur les Emails / Bulletins d'un terminal | Ajouter au datavault (*portage*, bouton propre à Revision, absent en Vanilla) |
| Écran Goals | Croix jusqu'aux filtres de notes (absents en Vanilla) et à Add / Delete Note ; sur une note : A modifier, X nouvelle, Y effacer (*portage*) |
| Clavier virtuel | A taper, X effacer, Y minuscules (notes), Start valider / fermer, B fermer (*portage* : Start, minuscules) |

## Compilation

`Native/build.sh` compile la DLL depuis Linux avec clang + lld-link (pas besoin de Visual
Studio). Il faut `clang`, `lld`, `llvm-dlltool` et les bibliothèques d'import mingw-w64
(`mingw-w64-i686-dev` sous Debian/Ubuntu) ; SDL3 est téléchargé par
`Native/fetch-sdl3.sh`. `Native/compat/` contient les en-têtes C/C++ minimaux utilisés par
cette compilation croisée.

`Native/check-imports.py build/DXCRev.dll <Revision\System>` vérifie que chaque fonction
importée par la DLL existe dans les DLL du jeu.

Partie script (`DXController.u`), compilée avec UCC sous Windows. À partir d'une installation
neuve de Revision :

1. Copiez `Script\UCC\UCC.exe`, `Editor.dll` et `Editor.int` dans `Revision\System`
   (Revision ne les fournit pas ; ce sont les fichiers du SDK de Deus Ex d'origine).
2. Copiez le dossier `Script\DXController` du dépôt (avec `Classes` et `Textures`) dans
   `Revision\`, pour obtenir `Revision\DXController\Classes`.
3. Copiez `Script\DXCRev-make.bat` dans `Revision\System` et lancez-le. Au premier lancement,
   il crée `DXCRevBuild.ini` (= `Revision.ini` + `EditPackages=DXController`, avec la console
   de Revision) et produit `Revision\System\DXController.u` ; les erreurs vont dans
   `UCC.log`.

La DLL (`DXCRev.dll`) et `SDL3.dll` viennent de la compilation native ci-dessus (ou d'une
release), puis il reste les lignes d'ini de l'[installation](#installation).

## Licence

GPLv3, comme DXController. `Script/UCC/` contient les fichiers `UCC.exe` / `Editor.dll` /
`Editor.int` de Deus Ex (Ion Storm / Epic), fournis par commodité et non couverts par cette
licence. Les en-têtes de l'Unreal Engine 1 / du SDK de Deus Ex dans `Native/sdk/` viennent du
dépôt DXController (avec de petites corrections pour que clang les accepte).
