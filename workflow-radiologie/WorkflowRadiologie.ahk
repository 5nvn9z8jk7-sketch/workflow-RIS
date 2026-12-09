#Requires AutoHotkey v2.0
; WorkflowRadiologie — automatisation du cycle RIS (Eris / GXD5) :
;   F9 / Alt+F9  = déployer le dossier suivant (ordonnance Edge à gauche, CR Word à droite)
;   F11          = « patient suivant » : valider (F10 -> Y2 -> Y2), fermer Word et Edge,
;                  puis déployer automatiquement le dossier suivant
;   Échap        = arrêt d'urgence de la séquence en cours
;   F12          = suspendre / relancer le script
;
; MODE MESURE : chaque étape écrit sa durée réelle (ms) dans timing.log
; à côté du script. Lancez 5-10 dossiers, puis lisez timing.log pour
; régler les Sleep au plus juste.
;
; Les images de reconnaissance doivent être capturées sur CHAQUE poste
; et placées dans le même dossier que ce script (chemin relatif A_ScriptDir).

arret := false
imgOrdo := A_ScriptDir "\ordo.png"
imgOrdonnance := A_ScriptDir "\ordonnance.png"
imgOuvrirLocal := A_ScriptDir "\ouvrir-local.png"
imgCrayon := A_ScriptDir "\crayon.png"
imgModeleIA := A_ScriptDir "\modele-ia.png"
fichierTiming := A_ScriptDir "\timing.log"

Mesurer(nom, t0) {
    global fichierTiming
    FileAppend Format("{1}  {2}  {3} ms`n", A_Now, nom, A_TickCount - t0), fichierTiming
}

; ============ DEPLOIEMENT D'UN DOSSIER ============
DeployerDossier() {
    global arret, imgOrdo, imgOrdonnance, imgOuvrirLocal, imgCrayon, imgModeleIA
    arret := false
    t := A_TickCount

    if !WinExist("ahk_exe Eris.exe")
        return
    WinActivate("ahk_exe Eris.exe")
    Sleep 800
    Mesurer("00-activation-Eris", t)
    if arret
        return
    CoordMode "Mouse", "Window"
    CoordMode "Pixel", "Window"
    t := A_TickCount

    ; Ligne du dossier suivant dans la worklist
    Click 710, 264
    Sleep 2000
    Mesurer("01-clic-dossier", t)
    if arret
        return
    t := A_TickCount

    ; Recherche de la ligne ordonnance par reconnaissance d'image
    ; (« Ordo » ou « ordonnance » selon les dossiers),
    ; puis clic sur la loupe de CETTE ligne (loupe en x=1904)
    if (FileExist(imgOrdo) and ImageSearch(&ox, &oy, 1300, 150, 2200, 800, "*30 " imgOrdo))
        or (FileExist(imgOrdonnance) and ImageSearch(&ox, &oy, 1300, 150, 2200, 800, "*30 " imgOrdonnance)) {
        Click 1904, oy + 10
        Sleep 1500
    } else {
        ToolTip "Ordo non reperee : clic 1re ligne"
        SetTimer () => ToolTip(), -2000
        Click 1904, 238
        Sleep 1500
    }
    Mesurer("02-loupe-ordonnance", t)
    if arret
        return
    t := A_TickCount

    ; Ouvrir en local (icône reconnue par image, clic au centre)
    if FileExist(imgOuvrirLocal) and ImageSearch(&lx, &ly, 1300, 150, 2200, 800, "*30 " imgOuvrirLocal) {
        Click lx + 31, ly + 15
        Sleep 3000
    } else {
        ToolTip "Ouvrir-local non reperee : clic fixe"
        SetTimer () => ToolTip(), -2000
        Click 1425, 303
        Sleep 3000
    }
    Mesurer("03-ouvrir-local", t)
    if arret
        return
    t := A_TickCount

    if WinWait("ahk_exe msedge.exe",, 8) {
        Mesurer("04-ouverture-Edge (reelle)", t)
        WinActivate("ahk_exe msedge.exe")
        Sleep 500
        WinRestore("ahk_exe msedge.exe")
        w := A_ScreenWidth // 2 - 10
        WinMove(0, 0, w, A_ScreenHeight - 60, "ahk_exe msedge.exe")
        Sleep 500
    } else {
        Mesurer("04-ouverture-Edge (ECHEC 8s)", t)
    }
    if arret
        return
    t := A_TickCount

    WinActivate("ahk_exe Eris.exe")
    Sleep 800
    if !WinActive("ahk_exe Eris.exe") {
        WinActivate("ahk_exe Eris.exe")
        Sleep 800
    }
    MouseMove 40, 40
    Sleep 2000
    Mesurer("05-retour-Eris", t)
    if arret
        return
    t := A_TickCount

    ; Clic sur l'icône crayon (même ligne que le dossier, bandeau de droite)
    if FileExist(imgCrayon) and ImageSearch(&cx, &cy, 0, 100, 1300, 500, "*30 " imgCrayon) {
        Click cx + 32, cy + 24
        Sleep 3500
    } else {
        ToolTip "Crayon non repere : clic fixe"
        SetTimer () => ToolTip(), -2000
        Click 967, 266
        Sleep 3500
    }
    Mesurer("06-clic-crayon", t)
    if arret
        return
    t := A_TickCount

    ; Double-clic sur le modèle de CR commençant par « IA » (texte reconnu par image)
    CoordMode "Mouse", "Screen"
    CoordMode "Pixel", "Screen"
    WinActivate("ahk_exe Eris.exe")
    Sleep 300
    if FileExist(imgModeleIA) and ImageSearch(&mx, &my, 0, 0, A_ScreenWidth, A_ScreenHeight, "*30 " imgModeleIA) {
        Click mx + 80, my + 9, 2
        Sleep 3500
    } else {
        ToolTip "Modele IA non repere : double-clic fixe"
        SetTimer () => ToolTip(), -2000
        MouseMove 1017, 517
        Sleep 600
        Click 2
        Sleep 3500
    }
    Mesurer("07-double-clic-modele", t)
    if arret
        return
    t := A_TickCount

    ; ====== TUILAGE FINAL ======
    demi := A_ScreenWidth // 2
    H := A_ScreenHeight

    if WinExist("ahk_exe msedge.exe") {
        WinActivate("ahk_exe msedge.exe")
        Sleep 300
        WinRestore("ahk_exe msedge.exe")
        Sleep 300
        WinMove(0, 0, demi - 8, H, "ahk_exe msedge.exe")
        Sleep 300
    }
    if WinWait("ahk_exe WINWORD.EXE",, 10) {
        Mesurer("08-ouverture-Word (reelle)", t)
        WinActivate("ahk_exe WINWORD.EXE")
        Sleep 500
        WinRestore("ahk_exe WINWORD.EXE")
        Sleep 300
        WinMove(demi + 2, 0, demi - 6, H, "ahk_exe WINWORD.EXE")
        Sleep 500
    } else {
        Mesurer("08-ouverture-Word (ECHEC 10s)", t)
    }
    WinActivate("ahk_exe WINWORD.EXE")
    SetTimer () => (
        WinExist("ahk_exe WINWORD.EXE") ? WinActivate("ahk_exe WINWORD.EXE") : 0
    ), -2500
    SetTimer () => (
        WinExist("ahk_exe WINWORD.EXE") ? WinActivate("ahk_exe WINWORD.EXE") : 0
    ), -6000
}

; ============ F9 / Alt+F9 : DEPLOYER LE DOSSIER ============
F9::DeployerDossier()
!F9::DeployerDossier()

; ============ F11 : CLOTURER ET ENCHAINER ============
; Validation en cadence rapide (100 ms) car les KeyTips se referment seuls
; si aucune touche n'est reçue pendant trop longtemps.
F11:: {
    global arret
    arret := false
    t := A_TickCount

    if !WinExist("ahk_exe WINWORD.EXE")
        return
    WinActivate("ahk_exe WINWORD.EXE")
    Sleep 800
    if !WinActive("ahk_exe WINWORD.EXE") {
        WinActivate("ahk_exe WINWORD.EXE")
        Sleep 800
    }
    Mesurer("10-activation-Word", t)
    if arret
        return
    t := A_TickCount

    ; F10 -> Y2 (enregistrement) -> Y2 (validation PDF, crayon vert)
    Send "{F10}"
    Sleep 100
    Send "y"
    Sleep 100
    Send "2"
    Sleep 100
    Send "y"
    Sleep 100
    Send "2"

    ; Laisser la validation et la fermeture se faire
    Sleep 2000
    t2 := A_TickCount
    WinWaitClose("ahk_exe WINWORD.EXE",, 20)
    Mesurer("11-validation-jusqua-fermeture-Word (reelle)", t)
    Mesurer("11b-apres-attente-fixe-2s", t2)
    Sleep 800

    ; Fermer l'ordonnance Edge
    t := A_TickCount
    if WinExist("ahk_exe msedge.exe") {
        WinActivate("ahk_exe msedge.exe")
        Sleep 400
        WinClose("ahk_exe msedge.exe")
        Sleep 600
    }
    Mesurer("12-fermeture-Edge", t)
    if arret
        return
    t := A_TickCount

    ; Retour worklist + attente de la réorganisation de la liste
    ; (la ligne du dossier validé reste affichée ~1 s puis disparaît,
    ;  et la ligne suivante remonte d'une position)
    if WinExist("ahk_exe Eris.exe") {
        WinActivate("ahk_exe Eris.exe")
        Sleep 3500
        Mesurer("13-attente-reorganisation-worklist", t)
        if arret
            return
    }

    ; Enchaînement automatique : dossier suivant
    DeployerDossier()
}

; ============ ESC : ARRETER ============
Esc:: {
    global arret
    arret := true
    ToolTip "Sequence interrompue - appuyez sur F9 pour reprendre"
    SetTimer () => ToolTip(), -2500
}

; ============ F12 : suspendre / relancer le script ============
F12::Suspend(-1)
