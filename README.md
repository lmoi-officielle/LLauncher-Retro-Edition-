# LLauncher (Retro Edition)

Launcher Android inspiré de **Samsung TouchWiz** des Galaxy S / Galaxy S II / Galaxy S III.

## APK
- **Fichier prêt à installer :** `LLauncher-Retro.apk` (signé debug)

## Fonctionnalités
- Écran d'accueil style TouchWiz avec grille d'applications (4x4)
- Dock inférieur avec 4 raccourcis + bouton **Applications** au centre (style Galaxy)
- Tiroir d'applications complet (liste de toutes les apps installées)
- Horloge/date style widget TouchWiz sur l'écran d'accueil
- Indicateur de pages + balayage gauche/droite entre les pages d'accueil
- Balayage vers le haut pour ouvrir le tiroir
- Appui long sur une app : ajouter à l'accueil, infos, désinstaller
- Menu (dans le tiroir) : fond d'écran, paramètres, gestion des apps, **log d'erreur**
- 2 styles : **Galaxy S / SII (TouchWiz 4, bleu)** et **Galaxy SIII (Nature UX, teal)**
- Réglages : changer le thème, réinitialiser la disposition, définir comme launcher par défaut
- Fonctionne comme launcher HOME (remplaçable depuis les paramètres Android)

## Mode sans échec (diagnostic)
Si le launcher plante au démarrage, au lancement suivant il affiche automatiquement un **mode sans échec** avec le log de crash et un bouton de réinitialisation. Un raccourci **LLauncher Log** est aussi ajouté pour consulter le dernier crash à tout moment.

## Installation
1. Copiez `LLauncher-Retro.apk` sur votre téléphone Android.
2. Activez l'installation depuis des sources inconnues si nécessaire.
3. Installez l'APK.
4. Appuyez sur le bouton Home et choisissez **LLauncher Retro** (ou allez dans Paramètres > Applications par défaut > Application d'accueil).

## Recompiler
Prérequis : Android SDK (platform + build-tools) et JDK.

```powershell
powershell -ExecutionPolicy Bypass -File .\build.ps1
```

Le script utilise par défaut `%LOCALAPPDATA%\Android\Sdk`, build-tools `36.0.0`, platform `android-37.0`. Vous pouvez les surcharger :

```powershell
powershell -ExecutionPolicy Bypass -File .\build.ps1 -Sdk "C:\Android\Sdk" -BuildTools "34.0.0" -Platform "android-34"
```

## Structure du projet
- `app/src/main/AndroidManifest.xml` — manifeste (launcher HOME + log viewer)
- `app/src/main/java/com/llauncher/retro/` — code Java (MainActivity, SettingsActivity, RetroApp, CrashLogActivity, etc.)
- `app/src/main/res/` — layouts, drawables, couleurs, strings
- `build.ps1` — script de build APK (aapt2 + javac + d8 + apksigner)

## Notes
- C'est un launcher inspiré TouchWiz (pas une copie binaire du firmware Samsung). Il reproduit l'organisation et le style (dock 5 icônes avec tiroir central, grille, tiroir, horloge, thèmes S2/S3).
- Pour un rendu encore plus fidèle, vous pouvez remplacer le fond d'écran par un fond TouchWiz d'origine et utiliser un pack d'icônes TouchWiz.
- En cas de crash : ouvrez l'application **LLauncher Log** (icône séparée) ou allez dans Paramètres > Log d'erreur pour lire la pile d'appels.
