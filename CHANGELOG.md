# Changelog

## v2.1 (Android 10+)

### Nouveautés
- **Compatibilité universelle des icônes rétro** : détection par nom affiché et par mots-clés pour appliquer les icônes TouchWiz sur tous les constructeurs Android (Samsung, Xiaomi, Oppo, Honor, Google, etc.), avec repli automatique sur l’icône native de l’application si aucune correspondance n’est trouvée.

### Technique
- Version : `2.1` (`versionCode` 6).
- `minSdkVersion=29` / `targetSdkVersion=30` (Android 10+).
- Build sans Gradle via script : `powershell -ExecutionPolicy Bypass -File .\build.ps1` (APK : `LLauncher-Retro.apk`).

## v2.0 (Android 10+)

### Nouveautés
- **Écran de verrouillage rétro dynamique** adapté au thème actif :
  - **Galaxy S2** : déverrouillage par glissement (l’écran se déplace sous le doigt).
  - **Galaxy S3** : effet d’ondulation d’eau au toucher/glissement avant le déverrouillage.
- **Sélecteur de fonds d’écran système intégré au menu bureau** : choix parmi 3 fonds rétro (Galaxy S2 classique, Galaxy S3 Pissenlit, Galaxy S3 Eau) depuis le menu normal du bureau (appui long / bouton Menu), appliqué au fond du système via `WallpaperManager` et au fond interne du launcher.
- **Premier lancement** : application automatique du fond **Galaxy S2** comme fond d’écran système par défaut, avec boîte d’info "Compris" (conseil de désactivation du PIN/schéma Android pour éviter le double verrouillage).

### Améliorations
- Service/receiver léger pour afficher l’écran de verrouillage au réveil (`ACTION_SCREEN_ON` / `ACTION_SCREEN_OFF`), avec gestion de la permission de superposition (`SYSTEM_ALERT_WINDOW`) et option de test depuis le menu/paramètres.
- Point d’extension `onUnlockSuccess()` prévu pour de futurs sons de déverrouillage.
- Animation S3 adoucie (propagation ~700–900 ms, `DecelerateInterpolator`, déverrouillage légèrement différé pour laisser l’ondulation visible).

### Technique
- Version : `2.0` (`versionCode` 5).
- Permissions ajoutées : `SET_WALLPAPER`, `SYSTEM_ALERT_WINDOW`, `DISABLE_KEYGUARD`.

## v1.3 (Android 10+)

### Nouveautés
- **Deux thèmes rétro** (sélection en temps réel) : **Galaxy S2** (TouchWiz 4.0) et **Galaxy S3** (Nature UX).
- **Icônes d’origine TouchWiz** pour les apps principales (`s2_*` / `s3_*`), avec repli automatique sur l’icône native si aucune icône thémée n’est disponible.
- **Fonds d’écran rétro intégrés** (3 choix) : Galaxy S2 (classique), Galaxy S3 Pissenlit, Galaxy S3 Eau.
- **Sélecteur de fond d’écran personnalisé** accessible depuis le menu normal du bureau.

### Améliorations
- Fond choisi appliqué au système via `WallpaperManager` et synchronisé avec le fond interne du launcher (`centerCrop`, API 29+).
- Premier lancement : application automatique du fond Galaxy S2 par défaut.
- Dock : résolution dynamique des raccourcis (Contacts / apps par défaut) sur Android 10+.
- Suppression du thème Galaxy S (S1) et des ressources associées.

### Technique
- Version : `1.3` (`versionCode` 4).
- Build sans Gradle via script : `powershell -ExecutionPolicy Bypass -File .\build.ps1`.
