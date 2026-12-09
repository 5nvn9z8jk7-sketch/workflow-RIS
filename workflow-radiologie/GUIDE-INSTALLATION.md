# WorkflowRadiologie — guide d'installation sur un nouveau poste

Script AutoHotkey v2 qui automatise le cycle du RIS (Eris / GXD5) :
un geste pour ouvrir le dossier, une phrase (« patient suivant » via
Dragon/SpeechMike envoyant F11) pour valider et enchaîner.

## Touches

| Touche | Action |
|---|---|
| `F9` / `Alt+F9` | Déployer le dossier suivant (ordonnance Edge à gauche, CR Word à droite) |
| `F11` | Valider le CR (F10 → Y2 → Y2), fermer Word et Edge, déployer le suivant |
| `Échap` | Arrêt d'urgence de la séquence en cours |
| `F12` | Suspendre / relancer le script |

## Prérequis par poste

- Eris (GXD5 Ris) **agrandi** sur l'écran principal, échelle d'affichage **100 %**
- Edge et Word installés
- AutoHotkey v2 (portable, sans droits admin)

## Étapes d'installation (une par une)

### 1. Télécharger AutoHotkey v2 stable (le ZIP, pas le setup.exe)

```powershell
Invoke-WebRequest -Uri "https://github.com/AutoHotkey/AutoHotkey/releases/download/v2.0.19/AutoHotkey_2.0.19.zip" -OutFile "$env:USERPROFILE\Downloads\AutoHotkey_2.0.19.zip"
Expand-Archive "$env:USERPROFILE\Downloads\AutoHotkey_2.0.19.zip" -DestinationPath "$env:USERPROFILE" -Force
Get-ChildItem "$env:USERPROFILE" -Recurse -Filter "AutoHotkey64.exe" -Depth 3 -ErrorAction SilentlyContinue | Select-Object FullName
```

Notez le chemin complet de `AutoHotkey64.exe` affiché (ex.
`C:\Users\<nom>\AutoHotkey_2.0.19\AutoHotkey64.exe`).

### 2. Débloquer les fichiers téléchargés (Mark of the Web)

```powershell
Get-ChildItem "$env:USERPROFILE\AutoHotkey*" -Recurse | Unblock-File
```

### 3. Créer le script

Copier `WorkflowRadiologie.ahk` (ce dossier) dans le dossier utilisateur :
`C:\Users\<nom>\WorkflowRadiologie.ahk`, puis :

```powershell
Get-Item "$env:USERPROFILE\WorkflowRadiologie.ahk" | Unblock-File
```

### 4. Capturer l'image « Ordo » SUR CE POSTE (obligatoire)

L'image dépend de l'affichage du poste ; elle ne se transfère pas telle quelle.

1. Dans Eris, ouvrez un dossier patient pour afficher la fenêtre des éléments scannés
2. `Win+Maj+S` → sélectionnez uniquement le mot « Ordo », le plus serré possible
3. Enregistrez sous `ordo.png` dans `C:\Users\<nom>\` (même dossier que le `.ahk`,
   le script la cherche à côté de lui grâce à `A_ScriptDir`)

### 5. Lancer le script

```powershell
& "C:\Users\<nom>\AutoHotkey_2.0.19\AutoHotkey64.exe" "$env:USERPROFILE\WorkflowRadiologie.ahk"
```

L'icône verte « H » apparaît près de l'horloge : le script est actif.

### 6. Test à blanc sur un dossier de test

1. `Alt+F9` → vérifier chaque étape : clic dossier → « Ordo » reconnu
   (sinon info-bulle « Ordo non repérée » → re-capturer `ordo.png`) →
   PDF Edge à gauche → CR Word à droite
2. Dictez deux mots → le texte doit apparaître dans le CR
3. `F11` → validation F10-Y2-Y2, fermeture de Word et Edge, dossier suivant déployé

### 7. Raccourci Bureau + démarrage automatique (une fois validé)

```powershell
$WshShell = New-Object -ComObject WScript.Shell
$Shortcut = $WshShell.CreateShortcut("$env:USERPROFILE\Desktop\Workflow Radio.lnk")
$Shortcut.TargetPath = "C:\Users\<nom>\AutoHotkey_2.0.19\AutoHotkey64.exe"
$Shortcut.Arguments = "$env:USERPROFILE\WorkflowRadiologie.ahk"
$Shortcut.WorkingDirectory = "$env:USERPROFILE"
$Shortcut.Save()
```

Puis `Windows+R` → `shell:startup` → Entrée → copier le raccourci dans le
dossier Démarrage.

## Dépannage

| Symptôme | Cause probable | Solution |
|---|---|---|
| Clics dans le vide | Eris non agrandi, sur le mauvais écran, ou échelle ≠ 100 % | Eris agrandi sur l'écran principal, échelle 100 % ; sinon recalibrer les coordonnées à la Window Spy de ce poste |
| « Ordo non repérée » | Échelle d'affichage différente | Re-capturer `ordo.png` sur ce poste, ou ajuster la tolérance `*30` |
| F9 ne fait rien / fait autre chose | Conflit avec un autre logiciel de raccourcis (ex. DictéeCR utilisait aussi F9) | Utiliser `Alt+F9`, ou déplacer les touches du script |
| F11 ne valide pas | KeyTips Word refermés trop tôt | La cadence est déjà à 100 ms ; ne pas rallonger les `Sleep` entre les frappes |
| Le clic ouvre le mauvais dossier | La worklist n'est pas encore réorganisée | Augmenter le `Sleep 3500` dans F11 (jusqu'à 5000 ms) |

## Notes de sécurité

- `Échap` intercepte la touche Échap tant que le script tourne (arrêt d'urgence).
  `F12` suspend le script ; clic droit sur l'icône « H » → Exit pour le fermer.
- Ne pas s'éloigner du poste pendant un enchaînement automatique : le script clique tout seul.
- Les coordonnées de clic sont relatives à la fenêtre Eris agrandie en 1920×1080 à 100 % ;
  tout changement de disposition nécessite un recalibrage local (Window Spy).
