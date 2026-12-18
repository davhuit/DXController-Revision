# Notes de version

[Téléchargements](https://github.com/davhuit/DXController-Revision/releases) · [README en français](README-FRENCH.md) · [Historique complet](CHANGELOG-FRENCH.md)

## v1.5.0 (18 décembre 2026)

[Page de la version, en anglais](https://github.com/davhuit/DXController-Revision/releases/tag/revision-v1.5.0)

Deuxième version publique de **DXController-Revision**, le support des manettes pour *Deus Ex: Revision* 1.7.5 (Steam). Elle regroupe tout ce qui a été fait depuis la v1.0.0 (versions 1.1 à 1.5 de l'historique).

### Les cinq styles de jeu sont maintenant pris en charge
La v1.0.0 était faite pour le style Normal seulement. Chacun des autres styles charge sa propre version du code du jeu : le mod a donc été vérifié avec chacun, adapté quand il le fallait, puis testé en jeu.
- **Vanilla** : le mod s'appuyait sur des boutons qui n'existent pas dans ce style et ne se serait sans doute pas chargé du tout. Les terminaux et l'écran Goals ont été revus.
- **HumanRev** : la roue des augmentations aurait pu faire planter le jeu et a été refaite pour ce style. Nouvelle navigation pour ses huit catégories d'augmentations et leurs pages ; LB / RB sautent l'onglet Skills, qu'il n'a pas.
- **BioMod et Shifter** : leur écran de réglages, le remplacement d'une augmentation installée au robot médical et la difficulté cachée Unrealistic (X sur Realistic) sont maintenant utilisables à la manette.

### Nouveau à la manette
- Les menus propres à Revision : Game Options, HDTP Options, réglages Revision, Custom Difficulty, Gameplay Modifiers, Item Refusal, Lay-D Denton Settings, Stats, Global et Achievements. LB / RB tournent les pages.
- Survival et Challenges, y compris Wave Select.
- Tri : X dans les listes de modificateurs, les écrans de statistiques et la liste des défis ; dans les deux derniers, un clic du stick droit inverse l'ordre.
- Robot médical : passer de Health à Augmentations.
- « Reset to Defaults » sur les écrans Controller, Autosave, Gameplay Modifiers et Lay-D Denton.

### Corrections
- Fenêtre « General protection fault » quand le jeu se fermait avec un bouton tenu.
- Back n'ouvrait parfois pas le menu du joueur après l'utilisation d'un robot médical.
- Bugs de Revision corrigés par le mod (les fichiers de Revision ne sont pas modifiés) : sensibilité de la souris remise à 8, mauvaise description à l'ouverture de Gameplay Modifiers, et Restore Defaults / Cancel de Wave Select.

### Non pris en charge
- **Multijoueur** : ce mod est pour le solo uniquement. Les serveurs de Revision vérifient l'interface de chaque joueur et déconnectent ceux dont elle est modifiée, ce que fait ce mod. Pour la même raison, la navigation à la manette ne sera pas ajoutée à ses menus. Pour jouer en ligne, remettez d'abord les lignes ini d'origine (voir [Installation](README-FRENCH.md#installation)).
- **Settings → Keyboard/Mouse** reste au clavier et à la souris : changer les touches à la manette pourrait casser les réglages de la manette elle-même.

### Mise à jour depuis la v1.0.0
Jeu fermé, copiez le dossier `Revision` du zip dans votre dossier `Deus Ex` et remplacez les fichiers. Les fichiers ini ne changent pas.

### Nouvelle installation
Revision doit avoir été lancé au moins une fois. Copiez le dossier `Revision` du zip dans votre dossier `Deus Ex`, modifiez `Revision.ini`, `RevisionDefault.ini` et `RevisionUser.ini` comme indiqué dans le [README](README-FRENCH.md#installation), désactivez Steam Input et commencez une **nouvelle partie**.

> [!IMPORTANT]
> Seules les sauvegardes d'une nouvelle partie commencée avec le mod sont prises en charge. Les sauvegardes faites avec le mod ont besoin de `DXController.u` pour se charger. Voir [Sauvegardes](README-FRENCH.md#sauvegardes).

### Rapports de bugs
Utilisez les [issues](https://github.com/davhuit/DXController-Revision/issues) de ce dépôt, avec `Revision\System\Revision.log`. Version anglaise du jeu uniquement.

### Crédits
[DXController](https://github.com/dsgls/DXController) par dsgls. Ce portage a été entièrement écrit par Claude (l'assistant IA d'Anthropic) ; Hiei- a eu l'idée de départ, a fait des suggestions et s'est chargé de toute la compilation et des tests en jeu.

## v1.0.0 (13 décembre 2026)

[Page de la version, en anglais](https://github.com/davhuit/DXController-Revision/releases/tag/revision-v1.0.0)

Première version de **DXController-Revision** : le support des manettes pour *Deus Ex: Revision* (Steam), un portage de [DXController](https://github.com/dsgls/DXController).

Revision utilise son propre `Revision.exe`, fermé : le lanceur de DXController ne peut donc pas servir. La gestion de la manette se trouve maintenant dans une DLL de paquet native (`DXCRev.dll`), chargée par les fichiers ini, et toute la partie script de DXController (roues, clavier virtuel, navigation complète des menus, conversations et terminaux, réglages de la manette, sauvegarde automatique) est refaite dans `DXController.u`, par-dessus les classes de Revision.

### Ajouts de ce portage
- Écrans propres à Revision accessibles à la manette : « Add to datavault » sur les Emails / Bulletins des terminaux, filtres de notes de l'écran Goals.
- Notes : créer, modifier et effacer des notes avec le clavier virtuel (minuscules possibles pour les notes).
- Clavier virtuel : Start le ferme ; sur les champs d'identification et des distributeurs, il valide et passe au suivant (nom d'utilisateur → mot de passe → Login).
- Terminaux : Y pirate, avec son icône à côté du bouton Hack.
- Un clic du stick droit lâche l'objet en main.
- Repris du lanceur de DXController, dans la DLL : les sauvegardes au-delà de la 1000e ne s'écrasent plus entre elles ; Alt/Maj/Ctrl ne restent plus bloqués après Alt-Tab.
- Corrections trouvées pendant le portage : B ferme les crédits, l'animation des jambes suit la vitesse du stick.
