# DXController-Revision
Support manette pour Deus Ex: Revision. Portage de [DXController](https://github.com/dsgls/DXController)

[English version](README.md) · [Notes de version](RELEASES-FRENCH.md) · [Historique (CHANGELOG en français)](CHANGELOG-FRENCH.md) · [Les 255 succès](ACHIEVEMENTS-FRENCH.md)

[![Voir le trailer de la 2.0 sur YouTube](docs/screenshots/v2.0/trailer.jpg)](https://www.youtube.com/watch?v=H4j5eQ3DKWU)

▶ **[Voir le trailer de la 2.0 sur YouTube](https://www.youtube.com/watch?v=H4j5eQ3DKWU)**

**Téléchargement :** [dernière version](https://github.com/davhuit/DXController-Revision/releases/latest)
(`DXCRev.dll`, `SDL3.dll`, `DXController.u`), puis suivez l'[installation](#installation)
ou le [guide Steam en français](https://steamcommunity.com/sharedfiles/filedetails/?id=3855717726).

> [!NOTE]
> Cette page décrit la **version en cours** (v2.1). Pas encore dans la 2.0 à télécharger : les **marqueurs d'objectifs**, le
> **mod en français** (`DXController.frt`), et ce que l'[historique](CHANGELOG-FRENCH.md) liste dans la v2.1. Dans la 2.0, les
> menus du mod sont en anglais.

**Version prise en charge :** Deus Ex: Revision **1.7.5** (Steam, 13 octobre 2026), la dernière
version au moment de la sortie. Les autres versions ne sont pas prises en charge.

**Revision 2.0 (Echelon, janvier 2027) :** prise en charge par la prochaine version du mod, en cours. Elle remet les cartes de Revision 1 une seule fois, au premier lancement ; pour jouer sur les
nouvelles cartes, mettez **Type de niveaux** (*Map Type*) sur *Revision 2* (Configuration > Options du jeu), avant de commencer une nouvelle partie.

**Styles de jeu :** les cinq sont pris en charge (Normal, BioMod, Shifter, HumanRev et Vanilla). Le mod
a été adapté à chacun quand il le fallait, puis testé en jeu (voir le [journal](CHANGELOG-FRENCH.md)).

**Les noms des menus** sont ceux du jeu en français (patch de traduction de Revision), avec le nom anglais entre parenthèses la
première fois. Quelques captures viennent encore du jeu en anglais.

**Vous préférez le Deus Ex d'origine ?** Vous pouvez y jouer à travers Revision, et profiter quand même de tout ce que ce mod
ajoute et que DXController n'a pas ([la liste](#tous-les-ajouts)). Avant de commencer une nouvelle partie, réglez :

- **Style de Gameplay** (*Gameplay Style*) sur *Vanilla* (Configuration > Options du jeu)
- **Type de niveaux** (*Map Type*) sur *Original* (*Vanilla* en anglais ; Configuration > Options du jeu)
- **Bande-son Revision** (*Soundtrack*) sur *Deus Ex* (Configuration > Son)

Et pour les graphismes d'origine :

- **New Vision**, les textures HD, sur *Désactivé* (*Disabled* ; Configuration > Affichage)
- **HDTP**, les personnages et objets HD : *Global* sur *None* (*HDTP Options*, dans Configuration)

**Solo uniquement :** le multijoueur est laissé de côté volontairement, menus compris. Les serveurs de
Revision vérifient l'interface de chaque joueur et déconnectent ceux dont elle est modifiée, ce que
fait ce mod. Pour jouer en ligne, remettez d'abord les lignes ini d'origine (voir
[Installation](#installation)).

**Traductions :** rapidement testé avec le patch de traduction française de Revision, et tout
semble fonctionner (le patch n'ajoute que des fichiers de traduction et ne touche pas aux
paquets de code du jeu). Les écrans du mod sont aussi en français, avec un fichier de plus,
[`DXController.frt`](Install/DXController.frt), à copier à côté de `DXController.u` : un jeu en anglais l'ignore.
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
2. **Le plus rapide :** jeu fermé, double-cliquez sur `DXController-On.bat`, dans le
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

**Pour vérifier que ça marche :** le menu principal affiche `DXController-Revision v2.00` en bas, sous la version de Revision.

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
- Une nouvelle partie lancée depuis une partie en cours, une arme en main,
  gardait des objets de l'ancienne (un bug du Deus Ex d'origine aussi). Avec le mod, la nouvelle
  partie repart de zéro.
- Les objets ramassés pouvaient tomber sur les cases des objets de départ
  dans l'inventaire. Avec le mod, ces cases sont marquées comme prises.
- Les sous-titres de l'intro étaient toujours à la plus petite taille, quel
  que soit le réglage UI Scaling. Avec le mod, ils suivent la résolution.
- Gameplay Style et Map Type changés en même temps : un des deux était perdu.
  Avec le mod, les deux sont enregistrés, avec un seul message Restart.
- Restore Defaults ne faisait rien, ou pas ce qu'il faut, sur sept lignes de
  l'écran Options et onze d'autres écrans. Avec le mod, elles reprennent les valeurs d'une
  installation neuve.
- Ouvrir Item Refusal en pleine partie pouvait planter le jeu. Lay-D Denton Settings avait la
  même erreur. Avec le mod, les deux s'ouvrent normalement.
- Next Page et Back Page pouvaient faire planter le jeu sur les pages HDTP et Revision Settings, à la
  souris aussi. Avec le mod, les pages tournent normalement.
- Alt+Tab lâchait l'objet en main, parce que Revision met cette action sur Tab. Avec le mod, il reste
  en main ; Tab tout seul le lâche toujours.
- Un bulletin pouvait être ajouté au datavault encore et encore, avec une note de plus à chaque
  fois. Avec le mod, « Add to datavault » est grisé quand le texte est déjà dans vos notes.
- Avec Password Manager, la liste des comptes connus ne revenait pas après une déconnexion : il
  fallait quitter l'ordinateur et le rouvrir. Avec le mod, elle revient.
- Après un changement de style ou de cartes, le jeu redémarrait sans écrire de log. Avec le mod, cette
  session a le sien, `Revision-restart1.log`, `2` ou `3`.
- En français, Effets météo s'affichait toujours sur Désactivé, et sortir de la page avec OK coupait la pluie. Avec
  le mod, le bon réglage est affiché et gardé.
- Sur l'aérodrome des cartes de Revision, le digicode d'une porte du hangar avait un code au hasard, écrit nulle part, et ne se
  piratait pas. Avec le mod, il se pirate, comme celui de l'autre porte.
- Le jeu pouvait planter si un personnage explosait en pleine discussion. Le mod l'évite.
- *(spoiler de la mission 1)* Avec la réponse agressive au commandant de la statue, puis en le laissant en vie, le jeu ne donnait aucun objectif
  jusqu'à la discussion avec Paul. Avec le mod, celui du QG est donné, avec son marqueur.
- *(spoiler de la mission 2)* À Battery Park, Anna Navarre pouvait rester coincée dans une haie en allant à Castle Clinton. Avec le mod, elle passe.
- *(spoiler de la mission 2)* Une fois le générateur détruit, le jeu ne donnait aucun objectif pour l'hélicoptère du toit. Avec le mod, il
  est donné, avec son marqueur.
- *(spoiler de la mission 3)* Avec Anna Navarre morte, le jeu pouvait oublier de donner l'objectif de l'hélicoptère à la fin de la mission. Avec
  le mod, il est donné.

**Corrigé dans la version en cours, encore à tester davantage : la souris avec plusieurs écrans.** À la souris, un clic
pouvait faire passer le jeu en arrière-plan, comme un Alt+Tab, surtout après un vrai Alt+Tab. C'est un bug de Revision, et
[des joueurs le signalent depuis des années](https://steamcommunity.com/app/397550/discussions/0/135512291865052996/) (en
anglais) : le pointeur de Windows glisse sur l'autre écran, et le clic y tombe. Ça n'arrive jamais à la manette. Avec le
mod, le pointeur reste sur l'écran du jeu, en plein écran, et redevient libre dès que le jeu n'est plus devant. Le
correctif a encore peu servi à la souris : ce sera fait avant la prochaine sortie. Dans la 2.0 à télécharger, ce n'est pas
corrigé : coupez l'autre écran pendant que vous jouez (Windows+P, « Écran du PC uniquement »).

## Tous les ajouts

La liste complète, même les plus petits, en plus de ce que fait déjà DXController. Les corrections de bugs sont [plus haut](#bugs-de-revision-corrigés-par-le-mod), et les détails dans l'[historique](CHANGELOG-FRENCH.md).

**En jeu**

- Se pencher aux coins : croix gauche / droite tenue à l'arrêt, debout ou accroupi
- Cadre plus tolérant, seulement sur les petits objets (clés, multitools, crochets...) : viser jusqu'à environ 13 cm à côté suffit, et le cadre montre ce que X va prendre
- RT tenu : le tir reprend tout seul après le rechargement
- RT tenu avec des grenades : une seule est lancée par appui
- Une arme avec lunette et laser : appui bref sur LT pour le laser, maintenu pour la lunette
- Lunette ajoutée à une arme, avec l'aide à la visée : clic du stick droit en tenant LT pour l'ouvrir ou la fermer
- Le clic du stick droit ne lâche plus l'arme en jeu
- Entraînement : le texte des instructeurs donne les boutons de la manette (en anglais ; en français, pas encore essayé en jeu)
- Entraînement, salle des mines : le texte dit aussi que LT peut viser les mines, si l'aide à la visée est activée

**Aides de jeu (*Gameplay Assists*, au choix, tout est désactivé par défaut)**

- Coups de mêlée dans le dos plus fiables
- Matraque dès le début de la partie
- Trois niveaux de zoom pour le fusil de précision, le LAW et les jumelles
- Avec ces niveaux de zoom, le zoom reste quand le gaz, le poison ou l'alcool fait trembler la vue, en BioMod, Shifter et Vanilla aussi
- Aide à la visée avec LT, réglée arme par arme ; un coup de stick droit passe à la cible suivante
- L'aide à la visée vise aussi les cibles des stands de tir et les mines posées aux murs
- Couvert à la troisième personne, avec tir à l'aveugle
- Medkit et biocell utilisés depuis la roue, sans lâcher l'arme
- Roues des armes et des augmentations inversées
- X ne range plus l'arme ; le clic du stick droit la range et la ressort
- Marqueurs d'objectifs, à l'écran et sur le radar, avec la distance (*en cours : toute l'histoire est couverte, seules les missions 1 à 4 sont testées*)
- Objets au sol ramassés en marchant dessus, sauf ceux exclus dans le menu Refus d'objets (*Item Refusal*) de Revision
- Contenu des caisses cassées ramassé directement, sauf ceux exclus dans Refus d'objets
- Objets exclus dans le menu Refus d'objets de Revision jamais pris, même au deuxième appui
- Portes ouvertes directement quand on a la clé
- Pas de rechargement si l'arme est déjà pleine, ou si toutes les munitions restantes y sont déjà
- Sous cape, les ennemis ne vous tirent plus dessus, ils vous cherchent seulement ; les robots aussi, avec l'Invisibilité radar
- Une cellule bio-électrique est utilisée toute seule quand votre énergie est presque vide
- Radar dans tous les styles de jeu, avec les caméras et les tourelles
- Style HumanRev : l'option Radar installe toutes les augmentations du radar, et rend les points qui y ont été mis
- Style HumanRev : le radar du mod à la place de celui de Revision, dès que vous avez les augmentations, avec une mémoire plus longue : 30 secondes au lieu de 10, et 60 au lieu de 20 avec l'augmentation de mémoire, la même valeur que le radar des autres styles

**Roues**

- Choisir l'arme ou l'objet déjà en main le range
- Choisir un objet allumé (Tech Goggles, HazMat, armures...) l'éteint, sauf en Vanilla
- Le centre de la roue l'indique : RANGER ou ETEINDRE
- La roue des augmentations marche aussi en HumanRev
- Une case seulement effleurée en relâchant le stick n'est pas choisie : c'est celle d'avant qui l'est

**Inventaire et menu du personnage**

- Porte-clés et boîte de munitions accessibles à la croix, au bout de la grille
- Munitions : A cache ou affiche les descriptions, le stick droit fait défiler
- LT réorganise la grille : les gros objets d'abord, les petits dans les trous. La barre de raccourcis ne change pas
- Déplacer un objet sur d'autres les échange, et la croix continue tant qu'on reste appuyé
- Clic du stick droit maintenu : jette toute la pile
- Pose d'une modification : la croix ne passe que sur les armes qui l'acceptent
- Notes : créer, modifier et effacer à la manette, avec des minuscules sur le clavier virtuel
- Images : notes ajoutées sur les photos, modifiées, effacées, affichées ou cachées à la manette
- Notes : filtres (Datacubes, Literature, Emails, Other) à la croix
- HumanRev : écran des augmentations entièrement à la manette, onglet Skills sauté

**Ordinateurs, ATM et robot médical**

- Y lance le piratage, avec son icône à côté du bouton Hack
- X remplit un identifiant ou un numéro de compte déjà dans vos notes, puis A connecte. Il faut activer le Gestionnaire de mots de passe (*Password Manager*), dans la page Revision des options
- A ajoute un e-mail ou un bulletin au datavault (style HumanRev : avec l'augmentation Email Downloads, comme le demande le jeu)
- Start valide un champ et passe au suivant, et ferme le clavier virtuel
- Robot médical : LB / RB ou la croix pour changer d'onglet, Exit compris
- Robot médical : choix de l'augmentation à remplacer

**Menus**

- Tous les écrans de Revision à la manette, sauf l'affectation des touches et le multijoueur : Game Options, HDTP, Revision, Biomod / Shifter, Custom Difficulty, Stats, Achievements, Challenges, Survival...
- Start appuie sur OK : enregistre et revient à l'écran d'avant
- LB / RB changent de page dans les options, même en arrière dans Custom Difficulty
- Longues listes : le stick droit fait défiler, LT / RT avancent par page, Y va aux boutons du bas (All True, All False...), X trie, clic du stick droit inverse l'ordre
- Save Game : Y modifie le nom de la sauvegarde avec le clavier virtuel
- Clavier virtuel : X peut rester appuyé pour effacer
- Load Game et Save Game : le stick droit passe d'une sauvegarde à l'autre, plus vite quand on le pousse plus loin, et LT / RT avancent par page
- HDTP Options : avec Global sur None ou All, les autres lignes montrent ce qui s'applique vraiment, en gris
- La légende va à une place libre quand le menu prend toute la hauteur de l'écran
- Par défaut (*Restore Defaults*) sur les pages Manette, Sauvegarde auto, Modificateurs de jeu et Lay-D Denton
- Difficulté Unrealistic accessible avec X, sur Realistic (Biomod et Shifter)
- Luminosité : réglage plus fluide, avec un message quand il faut attendre
- Y passe de la page Manette à Aides de jeu, puis à Cheats
- Légende des boutons sur tous ces écrans
- Version du mod en bas du menu principal
- Textes d'aide de plus de deux lignes plus jamais coupés : le cadre s'agrandit avec eux
- Les lettres du clavier entre parenthèses après certains boutons, comme « Retour au jeu (B) », ne sont plus affichées
- « Annuler changements » devient « Par défaut » dans tous les menus : c'est ce que fait vraiment ce bouton
- « Claudication » devient « Balancement caméra » dans les options
- Les écrans du mod en français, avec le patch de traduction française
- Des fautes et des phrases manquantes des dialogues français corrigées, surtout dans l'intro et la première mission
- Les écrans de chargement des 13 chapitres en français (fichier pas encore disponible). Il n'y a pas de chapitre VII ni XIII :
  le jeu d'origine saute ces numéros
- « Head shot! », « Distance bonus! », « You earned » et « XP - Next: », restés en anglais dans le jeu, traduits en français

**Cheats, sans la console**

- Les cheats restent activés quand la carte change (le jeu oublie Mode Dieu, Fantôme, Invisible et Vue externe)
- Mode Dieu, Fantôme, Invisible, Amphibie, vue externe, munitions illimitées, compétences, points et crédits
- Aller à n'importe quel niveau de l'histoire
- Choix de la vague en Survival
- Armes, modifications, objets et augmentations un par un, ou tous d'un coup

**Installation**

- DXController-On.bat installe les réglages tout seul, DXController-Off.bat les enlève

## Succès

Revision a 255 succès Steam, et ils marchent toujours avec le mod. Beaucoup sont cachés, ou décrits par une blague :
**[la liste complète, et comment débloquer chacun](ACHIEVEMENTS-FRENCH.md)** (spoilers).

## À venir ?

En cours, pour la v2.1 (détails dans l'[historique](CHANGELOG-FRENCH.md)) :

- **Les marqueurs d'objectifs**, comme dans Human Revolution, à l'écran et sur le radar : toute l'histoire est couverte, les
  missions 1 à 4 sont testées en jeu, sur les cartes de Revision 1, de Revision 2 et du jeu d'origine. Les suivantes sont
  en cours de test.
- Le mod en français.
- La prise en charge de Revision 2.0 (Echelon).
- La souris gardée sur l'écran du jeu, avec plusieurs écrans : fait, encore à tester davantage
  ([voir plus haut](#bugs-de-revision-corrigés-par-le-mod)).

Une idée pour plus tard, rien n'est promis :

- The Nameless Mod 2.0 ?

## Rapports de bugs

Signalez les bugs dans les [issues GitHub](https://github.com/davhuit/DXController-Revision/issues)
de ce dépôt (pas sur le projet DXController d'origine), avec :

- ce que vous avez fait, ce qui s'est passé, et une capture d'écran si utile ;
- la **version du mod**, en bas du menu principal ;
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

<a id="gameplay-assists"></a>

## Aides de jeu (Gameplay Assists)

Des options sur leur propre page : Configuration > Manette > **Aides de jeu** (**Y** sur la page Manette).
Elles sont toutes **désactivées par défaut** : sans elles, le jeu se joue comme avant (seul le radar du style HumanRev est
remplacé dans tous les cas).

![Adam Jensen dans Human Revolution et JC Denton dans Revision avec le mod, tous deux à couvert](docs/screenshots/v2.0/adam-and-jc.jpg)

Deux pages, LB / RB passent de l'une à l'autre. Par défaut (*Restore Defaults*) désactive toutes les options d'un coup, depuis l'une
ou l'autre :

| Page 1 | Page 2 |
|---|---|
| ![La première page des Aides de jeu, ici avec presque tout activé](docs/screenshots/v2.1/gameplay-assists-1-french.jpg) | ![La deuxième page : l'inventaire, les marqueurs d'objectifs, la cape et les cellules](docs/screenshots/v2.1/gameplay-assists-2-cells-french.jpg) |

| Option | Effet |
|---|---|
| **Coups dans le dos** (*Melee back assist*) | Les coups dans le dos de quelqu'un qui ne vous a pas remarqué ne demandent plus de viser avec précision. Petites armes de mêlée seulement, pas sur les boss. Aussi au clavier et à la souris |
| **Matraque au départ** (*Start with a baton*) | Les nouvelles parties commencent avec une matraque |
| **Zooms de la lunette** (*Sniper zoom levels*) | Trois niveaux de zoom pour le fusil de précision, le LAW et les jumelles, avec la croix haut / bas ou la molette |
| **Aide à la visée** (*Aim assist*) | Maintenir LT pour viser la cible la plus proche et la suivre. Chaque arme a ses réglages : voir la [page de l'aide à la visée](AIM-ASSIST-FRENCH.md) |
| **Couverture en vue externe** (*Third-person cover*) | À l'arrêt près d'un coin, maintenir la croix à gauche ou à droite pour regarder derrière en restant caché, vu de l'extérieur comme dans Human Revolution. LT sort et vise, RT seul tire à l'aveugle. Accroupi, la tête de JC peut dépasser d'un muret à l'écran : les gardes ne se fient pas au dessin, seulement à la place qu'il occupe vraiment, qui est plus basse |
| **Soins rapides** (*Quick medkit and cell*) | Roue des armes ouverte (LB tenu), X utilise un medkit et Y une biocell |
| **Inverser les roues** (*Swap wheels*) | LB ouvre la roue des augmentations et RB celle des armes, au lieu de l'inverse. Soins rapides suit la roue des armes. Rien ne change dans les menus |
| **Garder l'arme en main** (*Keep weapon in hand*) | X ne range plus l'arme quand rien n'est à portée : on peut le marteler pour ramasser les objets. Un clic du stick droit range l'arme, un autre la ressort |
| **Clés automatiques** (*Automatic keys*) | Une porte verrouillée s'ouvre directement si vous avez sa clé, sans prendre le porte-clés en main. Il peut toujours servir à la reverrouiller. Aussi au clavier et à la souris |
| **Radar** | Ceux que vous avez déjà vus et ceux qui en ont après vous, à votre étage. Gris : calme, orange : cherche, rouge : attaque, vert : allié. Les caméras et les tourelles aussi. Dans le style HumanRev, le radar vient des augmentations : celui-ci remplace celui de Revision dès que vous les avez. Avec l'option, elles sont toutes installées gratuitement, et les points que vous y aviez mis vous sont rendus. Il montre aussi les autres étages, en plus foncé, et sans Radar Identify Friend Foe tout le monde est gris, alliés compris. Ceux qui sont calmes y restent 30 secondes au lieu de 10, et 60 au lieu de 20 avec Radar Memory Time Upgrade : une fois amélioré, il a la même mémoire que le radar des autres styles |
| **Ramasser en marchant** (*Walk over to pick up*) | Marcher sur un objet au sol, ou juste devant, le ramasse. Pas ce qui est sur une table, ce que vous venez de lâcher, ce qui appartient à quelqu'un, ni ce qui est exclu dans le menu Refus d'objets de Revision : X les prend toujours (voir Refus d'objets strict). Les corps sont toujours à fouiller. Aussi au clavier et à la souris |
| **Butin des caisses** (*Loot broken crates*) | Le contenu d'une caisse, d'un carton ou d'une poubelle cassés à portée de main, avec n'importe quelle arme, va directement dans l'inventaire. Il reste par terre s'il n'y a pas la place, si vous l'avez cassée de plus loin, ou s'il est refusé dans le menu Refus d'objets de Revision. Aussi au clavier et à la souris |
| **Refus d'objets strict** (*Strict Item Refusal*) | Pour les réglages Refus d'objets de Revision (Configuration > Revision). Le jeu prend quand même un objet refusé au deuxième appui, ou tout de suite si vous en avez déjà un. Avec cette option, jamais : X le laisse là, et la fouille d'un corps aussi. Une arme refusée que vous avez déjà donne quand même ses munitions. Aussi au clavier et à la souris |
| **Marqueurs d'objectifs** (*Objective markers*) | Montre où sont vos objectifs, et à quelle distance : doré pour les principaux, bleu pour les secondaires, à l'écran et sur le radar. Tous, Principal ou Secondaire. En cours : toute l'histoire est couverte, seules les missions 1 à 4 sont testées. Aussi au clavier et à la souris |
| **Pas de recharge inutile** (*No needless reload*) | Le jeu refait tout le rechargement même si l'arme est pleine. Avec cette option, le bouton ne fait alors rien, ni quand toutes les munitions restantes sont déjà dans l'arme. Changer de munitions marche comme avant. Aussi au clavier et à la souris |
| **Rangement auto** (*Automatic tidying*) | Le jeu refuse un objet quand aucune place libre n'a sa forme, même s'il reste assez de cases éparpillées. Avec cette option, l'inventaire est réorganisé pour lui faire de la place, si c'est possible. Aussi au clavier et à la souris |
| **Inventaire agrandi** (*Bigger inventory*) | 56 cases plus petites (7 x 8) au lieu de 30 (5 x 6), dans le même écran. Se change en cours de partie : pour la désactiver, il faut que les objets rentrent à nouveau dans 30 cases, sinon l'option refuse. Rien n'est jamais perdu. Sans effet dans les modes Trench-coat et Un objet de Revision. À désactiver avant de revenir à une version plus ancienne du mod. Aussi au clavier et à la souris |
| **Piles de 99** (*Stacks of 99*) | Le jeu s'arrête à 10 sodas, 15 médikits ou 20 passe-partout, même s'il reste des cases. *Nourriture* : jusqu'à 99 pour la nourriture et les boissons, 50 pour les cigarettes. *Tout* : aussi les médikits, passe-partout, décodeurs, cellules, fusées éclairantes, modifications d'armes... Une fois désactivé, vous gardez ce que vous avez. Les succès qui demandent une pile pleine (*Infiltrator*, *Ready for Action*) se débloquent aux valeurs d'origine du jeu : 20 passe-partout et 20 décodeurs, 15 médikits et 30 cellules. Aussi au clavier et à la souris |
| **Cape : ennemis semés** (*Cloak loses enemies*) | Dans le jeu, ceux qui vous attaquent continuent à vous viser et à tirer environ cinq secondes après votre disparition, et quelqu'un que vous assommez sous cape dit aux autres exactement où vous êtes. Avec cette option, personne ne vous tire dessus tant que la cape ou le camouflage thermo-optique est actif : ils vont chercher là où vous étiez. Pareil pour les robots avec l'Invisibilité radar. Si vous les bousculez, ils se retournent et cherchent, mais ne tirent que si vous restez collé à eux. Aussi au clavier et à la souris |
| **Cellules auto** (*Automatic cells*) | Dans le jeu, vos modifications s'arrêtent toutes quand l'énergie est à zéro, même avec un sac plein de cellules bio-électriques. Avec cette option, une cellule est utilisée juste avant, si une modification consomme de l'énergie, et une autre la fois suivante, tant qu'il vous en reste. Aussi au clavier et à la souris |

![Le couvert à la troisième personne et le radar : un garde, une caméra et une tourelle](docs/screenshots/v2.0/cover-and-radar.jpg)

Le bouton **Cheats** de ces pages (Y) ouvre les cheats du jeu dans des menus : mode Dieu, fantôme, armes, objets,
augmentations une par une, niveaux... En utiliser un bloque les succès pour la partie en cours, comme avec la console.
**Activer les cheats** tout seul ne bloque rien, mais tant qu'il est activé, les nouvelles sauvegardes portent la mention
« CHEATS ACTIVES », même sans aucun cheat utilisé : pensez à le désactiver ensuite.

**Les cheats peuvent casser l'histoire.** Le jeu lance souvent ses conversations et ses événements quand le joueur passe à un endroit, ou quand un personnage le voit. **Fantôme** traverse ces endroits sans rien
déclencher, et avec **Invisible**, un personnage qui attend de vous voir peut ne jamais venir. La suite peut alors être bloquée, bien plus tard et sans aucun message. *(spoiler de la mission 3)* Exemple : traversez l'héliport
en Fantôme, et un message radio est raté ; dans l'avion, Anna Navarre reste alors muette. Désactivez ces deux-là dès que vous n'en avez plus besoin, et gardez une sauvegarde d'avant.

Au menu principal, les cheats sont **bloqués sur Désactivé**, volontairement : ils agissent sur le personnage de la carte en
cours, et un nouveau est créé au lancement d'une partie. Tout ce qui serait activé là serait donc perdu. Lancez ou chargez
d'abord une partie, puis ouvrez la page. *Activer les cheats* est retenu d'une partie à l'autre ; les autres, comme le mode
Dieu, sont à activer dans la partie.

## Jouer depuis un canapé

Le texte est trop petit de là où vous êtes ? Mettez **Configuration > Affichage > Mise à l'échelle UI** (*UI Scaling*) sur **Dynamique**. Cette option de
Revision agrandit les menus, le HUD et les dialogues, le double en 1920x1080. Sur les
pages les plus longues, la légende se déplace alors, pour ne pas cacher les boutons.

![L'inventaire avec UI Scaling sur Dynamic, en 1920x1080](docs/screenshots/v2.0/ui-scaling-inventory.jpg)

## Commandes par défaut

**La visée va trop vite ?** La sensibilité du stick droit est de 0.40 par défaut (Configuration > Manette > Sensibilité (stick droit)). Hiei- joue à **0.25** avec une manette Xbox One, et le conseille : les petits gestes sont plus précis.

Les commandes de DXController, plus les ajouts de ce portage (marqués *portage*).

**En jeu**

| Manette | Action |
|---|---|
| Stick gauche | Se déplacer (la vitesse suit l'inclinaison : marche, puis course) |
| Stick droit | Regarder |
| A / B / X / Y | Sauter / Recharger / Utiliser / Changer de munitions |
| RT / LT | Tirer / Lunette (maintenir) ou laser (bascule ; appui bref si l'arme a aussi une lunette, ou avec l'aide à la visée) |
| LB (maintenir) | Roue des armes et objets ; choisir ce qui est déjà en main le range, ou l'éteint s'il est allumé (*portage*) ; avec l'option Soins rapides, X utilise un medkit et Y une biocell (*portage*). Avec l'option Inverser les roues : roue des augmentations (*portage*) |
| RB (maintenir) | Roue des augmentations. Avec l'option Inverser les roues : roue des armes et objets (*portage*) |
| Clic stick gauche | S'accroupir (maintenir, ou bascule selon le réglage du jeu) |
| Clic stick droit | Dans l'inventaire, lâcher l'objet sélectionné ; en jeu, en tenant LT avec l'aide à la visée activée, ouvrir / fermer une lunette ajoutée à l'arme ; avec l'option Garder l'arme en main, ranger l'objet en main ou le ressortir (*portage*) |
| Croix directionnelle | Emplacements 1 à 4 de la ceinture ; à l'arrêt, maintenir gauche / droite pour se pencher, en première personne ou, avec l'option Couverture en vue externe, vu de l'extérieur (*portage*) |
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
| Load Game, Save Game | Stick droit changer de sauvegarde, LT / RT page vers le haut / le bas, A charger / sauvegarder, X supprimer, Y modifier le nom de la sauvegarde (*portage* : stick, gâchettes et Y) |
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
