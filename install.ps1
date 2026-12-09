#Requires -Version 5.1
# ============================================================
#  WorkflowRadiologie — installateur en une seule fois
#  À exécuter UNE SEULE FOIS dans PowerShell (clic droit
#  "Exécuter avec PowerShell" ou copier-coller dans une
#  console PowerShell ouverte dans le dossier téléchargé).
#
#  Ce script :
#    1. télécharge AutoHotkey v2.0.19 (ZIP portable, pas d'admin)
#    2. télécharge le projet depuis GitHub (workflow-RIS)
#    3. installe tout dans %USERPROFILE%\WorkflowRadiologie
#    4. débloque les fichiers téléchargés (Mark of the Web)
#    5. crée le raccourci Bureau « Workflow Radio »
#    6. lance le script (icône « H » verte dans la barre des tâches)
# ============================================================

$ErrorActionPreference = "Stop"
$dest = "$env:USERPROFILE\WorkflowRadiologie"
$ahkZip = "$env:USERPROFILE\Downloads\AutoHotkey_2.0.19.zip"
$repoZip = "$env:USERPROFILE\Downloads\workflow-RIS-main.zip"

Write-Host "=== 1/6 Telechargement d'AutoHotkey v2.0.19 ==="
Invoke-WebRequest -Uri "https://github.com/AutoHotkey/AutoHotkey/releases/download/v2.0.19/AutoHotkey_2.0.19.zip" -OutFile $ahkZip

Write-Host "=== 2/6 Telechargement du projet workflow-RIS ==="
Invoke-WebRequest -Uri "https://github.com/5nvn9z8jk7-sketch/workflow-RIS/archive/refs/heads/main.zip" -OutFile $repoZip

Write-Host "=== 3/6 Extraction ==="
Expand-Archive $ahkZip -DestinationPath "$env:USERPROFILE" -Force
Expand-Archive $repoZip -DestinationPath "$env:USERPROFILE\Downloads" -Force
New-Item -ItemType Directory -Path $dest -Force | Out-Null
Copy-Item "$env:USERPROFILE\Downloads\workflow-RIS-main\workflow-radiologie\*" -Destination $dest -Force

Write-Host "=== 4/6 Deblocage des fichiers ==="
Get-ChildItem "$env:USERPROFILE\AutoHotkey_2.0.19" -Recurse -ErrorAction SilentlyContinue | Unblock-File
Get-ChildItem $dest -Recurse | Unblock-File

$ahkExe = Get-ChildItem "$env:USERPROFILE\AutoHotkey_2.0.19" -Recurse -Filter "AutoHotkey64.exe" -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
if (-not $ahkExe) { throw "AutoHotkey64.exe introuvable apres extraction." }

Write-Host "=== 5/6 Raccourci Bureau ==="
$WshShell = New-Object -ComObject WScript.Shell
$Shortcut = $WshShell.CreateShortcut("$env:USERPROFILE\Desktop\Workflow Radio.lnk")
$Shortcut.TargetPath = $ahkExe
$Shortcut.Arguments = "`"$dest\WorkflowRadiologie.ahk`""
$Shortcut.WorkingDirectory = $dest
$Shortcut.Save()

Write-Host "=== 6/6 Lancement ==="
& $ahkExe "$dest\WorkflowRadiologie.ahk"

Write-Host ""
Write-Host "INSTALLATION TERMINEE."
Write-Host "  - Raccourci Bureau : 'Workflow Radio'"
Write-Host "  - F9 / Alt+F9 : deployer un dossier"
Write-Host "  - F11 ('patient suivant') : valider et enchainer"
Write-Host "  - Echap : arret d'urgence, F12 : pause"
Write-Host "  - Pour lancer au demarrage de Windows : Windows+R -> shell:startup -> copier le raccourci."
Write-Host "  - Si une icône n'est pas reconnue sur ce poste (échelle d'affichage différente),"
Write-Host "    re-capturez les PNG dans $dest avec Win+Maj+S."
