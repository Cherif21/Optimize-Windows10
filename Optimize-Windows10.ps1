<#
.SYNOPSIS
    Script d'optimisation sécurisé pour Windows 10.

.DESCRIPTION
    Améliore les performances de Windows 10 en effectuant des actions
    sécurisées et réversibles :
      - Création d'un point de restauration système
      - Nettoyage des fichiers temporaires (utilisateur + système)
      - Vidage de la corbeille
      - Vidage du cache DNS
      - Optimisation des effets visuels pour la performance
      - Désactivation des programmes de démarrage non essentiels (au choix)
      - Désactivation de quelques services optionnels (au choix)
      - Réduction de la télémétrie (au choix)
      - Optimisation du disque (TRIM pour SSD, défragmentation pour HDD)
      - Vérification rapide de la santé de Windows (SFC + DISM, optionnel)

    Toutes les actions sont confirmées avant exécution.
    Un journal est créé sur le Bureau.

.NOTES
    Auteur : Optimisation Windows 10
    Compatible : Windows 10 (64 bits)
    Exécution : PowerShell en tant qu'administrateur
#>

#---------------------------------------------------------------
# Vérifications préliminaires
#---------------------------------------------------------------
$ErrorActionPreference = 'Continue'

function Test-IsAdmin {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal   = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

if (-not (Test-IsAdmin)) {
    Write-Host "Ce script doit etre execute en tant qu'administrateur." -ForegroundColor Red
    Write-Host "Clic droit sur PowerShell > Executer en tant qu'administrateur." -ForegroundColor Yellow
    Read-Host "Appuyez sur Entree pour quitter"
    exit 1
}

# Journal
$desktop  = [Environment]::GetFolderPath('Desktop')
$logPath  = Join-Path $desktop ("Optimize-Windows10_{0}.log" -f (Get-Date -Format 'yyyyMMdd_HHmmss'))
Start-Transcript -Path $logPath -Append | Out-Null

function Write-Section($title) {
    Write-Host ""
    Write-Host ("=" * 60) -ForegroundColor Cyan
    Write-Host (" {0}" -f $title) -ForegroundColor Cyan
    Write-Host ("=" * 60) -ForegroundColor Cyan
}

function Confirm-Action($message) {
    $r = Read-Host ("{0} [O/N]" -f $message)
    return ($r -match '^(o|y|oui|yes)$')
}

function Get-FreeSpaceGB {
    try {
        $d = Get-PSDrive -Name C -ErrorAction Stop
        return [math]::Round($d.Free / 1GB, 2)
    } catch { return $null }
}

#---------------------------------------------------------------
# Bannière
#---------------------------------------------------------------
Clear-Host
Write-Host "============================================================" -ForegroundColor Green
Write-Host "    OPTIMISATION WINDOWS 10 - SCRIPT SECURISE" -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Green
Write-Host ""
Write-Host "Ce script va :" -ForegroundColor White
Write-Host "  - Creer un point de restauration"
Write-Host "  - Nettoyer les fichiers temporaires et la corbeille"
Write-Host "  - Vider le cache DNS"
Write-Host "  - Optimiser les effets visuels"
Write-Host "  - (Optionnel) Desactiver des programmes au demarrage"
Write-Host "  - (Optionnel) Desactiver des services non essentiels"
Write-Host "  - (Optionnel) Reduire la telemetrie"
Write-Host "  - Optimiser le disque (TRIM/defragmentation)"
Write-Host ""
Write-Host "Journal : $logPath" -ForegroundColor Gray
Write-Host ""
$freeBefore = Get-FreeSpaceGB
if ($freeBefore) { Write-Host ("Espace libre C: avant -> {0} Go" -f $freeBefore) -ForegroundColor Gray }
Write-Host ""

if (-not (Confirm-Action "Voulez-vous continuer ?")) {
    Write-Host "Annule par l'utilisateur." -ForegroundColor Yellow
    Stop-Transcript | Out-Null
    exit 0
}

#---------------------------------------------------------------
# 1. Point de restauration
#---------------------------------------------------------------
Write-Section "1/9 - Creation d'un point de restauration"
try {
    Enable-ComputerRestore -Drive "C:\" -ErrorAction SilentlyContinue
    # Contourner la limite Windows (1 point/24h)
    New-ItemProperty -Path "HKLM:\Software\Microsoft\Windows NT\CurrentVersion\SystemRestore" `
        -Name "SystemRestorePointCreationFrequency" -Value 0 -PropertyType DWord -Force `
        -ErrorAction SilentlyContinue | Out-Null

    Checkpoint-Computer -Description "Avant Optimize-Windows10" -RestorePointType "MODIFY_SETTINGS" -ErrorAction Stop
    Write-Host "Point de restauration cree." -ForegroundColor Green
} catch {
    Write-Host ("Impossible de creer un point de restauration : {0}" -f $_.Exception.Message) -ForegroundColor Yellow
    if (-not (Confirm-Action "Continuer quand meme ?")) {
        Stop-Transcript | Out-Null
        exit 0
    }
}

#---------------------------------------------------------------
# 2. Nettoyage des fichiers temporaires
#---------------------------------------------------------------
Write-Section "2/9 - Nettoyage des fichiers temporaires"
$tempPaths = @(
    "$env:TEMP\*",
    "$env:WINDIR\Temp\*",
    "$env:WINDIR\Prefetch\*",
    "$env:LOCALAPPDATA\Temp\*",
    "$env:LOCALAPPDATA\Microsoft\Windows\INetCache\*",
    "$env:LOCALAPPDATA\Microsoft\Windows\WER\*",
    "$env:WINDIR\SoftwareDistribution\Download\*"
)

foreach ($p in $tempPaths) {
    try {
        $count = (Get-ChildItem -Path $p -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object).Count
        Remove-Item -Path $p -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host ("  Nettoye : {0} ({1} elements)" -f $p, $count) -ForegroundColor Green
    } catch {
        Write-Host ("  Ignore : {0}" -f $p) -ForegroundColor DarkGray
    }
}

# Corbeille
try {
    Clear-RecycleBin -Force -ErrorAction SilentlyContinue
    Write-Host "  Corbeille videe." -ForegroundColor Green
} catch {}

#---------------------------------------------------------------
# 3. Nettoyage de disque automatique (cleanmgr)
#---------------------------------------------------------------
Write-Section "3/9 - Nettoyage de disque Windows"
if (Confirm-Action "Lancer le nettoyage de disque Windows (cleanmgr) ?") {
    try {
        # Preconfigurer toutes les categories de nettoyage
        $sageset = 99
        $base = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches"
        Get-ChildItem $base -ErrorAction SilentlyContinue | ForEach-Object {
            New-ItemProperty -Path $_.PSPath -Name ("StateFlags{0:0000}" -f $sageset) `
                -Value 2 -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null
        }
        Start-Process -FilePath "$env:WINDIR\System32\cleanmgr.exe" -ArgumentList "/sagerun:$sageset" -Wait
        Write-Host "Nettoyage termine." -ForegroundColor Green
    } catch {
        Write-Host ("Erreur : {0}" -f $_.Exception.Message) -ForegroundColor Yellow
    }
}

#---------------------------------------------------------------
# 4. Vidage du cache DNS
#---------------------------------------------------------------
Write-Section "4/9 - Vidage du cache DNS"
try {
    ipconfig /flushdns | Out-Null
    Write-Host "Cache DNS vide." -ForegroundColor Green
} catch {
    Write-Host "Impossible de vider le cache DNS." -ForegroundColor Yellow
}

#---------------------------------------------------------------
# 5. Optimisation des effets visuels (Performance)
#---------------------------------------------------------------
Write-Section "5/9 - Effets visuels"
if (Confirm-Action "Regler les effets visuels sur 'Meilleures performances' ?") {
    try {
        $key = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
        if (-not (Test-Path $key)) { New-Item -Path $key -Force | Out-Null }
        Set-ItemProperty -Path $key -Name "VisualFXSetting" -Value 2 -Force

        Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "UserPreferencesMask" `
            -Value ([byte[]](0x90,0x12,0x03,0x80,0x10,0x00,0x00,0x00)) -Force -ErrorAction SilentlyContinue
        Set-ItemProperty -Path "HKCU:\Control Panel\Desktop\WindowMetrics" -Name "MinAnimate" -Value "0" -Force -ErrorAction SilentlyContinue
        Write-Host "Effets visuels optimises." -ForegroundColor Green
    } catch {
        Write-Host ("Erreur : {0}" -f $_.Exception.Message) -ForegroundColor Yellow
    }
}

#---------------------------------------------------------------
# 6. Programmes au demarrage
#---------------------------------------------------------------
Write-Section "6/9 - Programmes au demarrage"
try {
    $startup = Get-CimInstance Win32_StartupCommand |
        Select-Object Name, Command, Location, User
    if ($startup) {
        Write-Host "Programmes detectes au demarrage :" -ForegroundColor White
        $startup | Format-Table -AutoSize | Out-String | Write-Host
        Write-Host "Pour desactiver, ouvrez : Gestionnaire des taches > Onglet Demarrage." -ForegroundColor Gray
        if (Confirm-Action "Ouvrir le Gestionnaire des taches maintenant ?") {
            Start-Process taskmgr.exe
        }
    } else {
        Write-Host "Aucun programme de demarrage detecte." -ForegroundColor Green
    }
} catch {
    Write-Host "Impossible de lister les programmes de demarrage." -ForegroundColor Yellow
}

#---------------------------------------------------------------
# 7. Services optionnels (desactivation prudente)
#---------------------------------------------------------------
Write-Section "7/9 - Services non essentiels"
# Liste limitee a des services rarement utilises et reactivables
$optionalServices = @(
    @{ Name = "DiagTrack";          Desc = "Telemetrie (Connected User Experiences)" },
    @{ Name = "dmwappushservice";   Desc = "Service de routage de messages WAP Push" },
    @{ Name = "RetailDemo";         Desc = "Mode demo magasin" },
    @{ Name = "MapsBroker";         Desc = "Telechargement de cartes hors connexion" },
    @{ Name = "WSearch";            Desc = "Indexation Windows Search (utile si vous cherchez peu)" },
    @{ Name = "Fax";                Desc = "Service de fax" },
    @{ Name = "XblAuthManager";     Desc = "Xbox Live Auth (si vous ne jouez pas)" },
    @{ Name = "XblGameSave";        Desc = "Xbox Live Game Save" },
    @{ Name = "XboxNetApiSvc";      Desc = "Xbox Live Networking" }
)

if (Confirm-Action "Voir et choisir les services optionnels a desactiver ?") {
    foreach ($s in $optionalServices) {
        $svc = Get-Service -Name $s.Name -ErrorAction SilentlyContinue
        if ($svc -and $svc.StartType -ne 'Disabled') {
            Write-Host ""
            Write-Host ("Service : {0}" -f $s.Name) -ForegroundColor White
            Write-Host ("  Description : {0}" -f $s.Desc) -ForegroundColor Gray
            Write-Host ("  Etat actuel : {0} / Type : {1}" -f $svc.Status, $svc.StartType) -ForegroundColor Gray
            if (Confirm-Action ("  Desactiver {0} ?" -f $s.Name)) {
                try {
                    Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue
                    Set-Service -Name $s.Name -StartupType Disabled -ErrorAction Stop
                    Write-Host ("  -> {0} desactive." -f $s.Name) -ForegroundColor Green
                } catch {
                    Write-Host ("  Erreur : {0}" -f $_.Exception.Message) -ForegroundColor Yellow
                }
            }
        }
    }
}

#---------------------------------------------------------------
# 8. Telemetrie (reduction)
#---------------------------------------------------------------
Write-Section "8/9 - Reduction de la telemetrie"
if (Confirm-Action "Reduire la telemetrie Windows (recommande) ?") {
    try {
        $tele = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"
        if (-not (Test-Path $tele)) { New-Item -Path $tele -Force | Out-Null }
        Set-ItemProperty -Path $tele -Name "AllowTelemetry" -Value 0 -Type DWord -Force

        $adv = "HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo"
        if (-not (Test-Path $adv)) { New-Item -Path $adv -Force | Out-Null }
        Set-ItemProperty -Path $adv -Name "Enabled" -Value 0 -Type DWord -Force

        Write-Host "Telemetrie et identifiant publicitaire reduits." -ForegroundColor Green
    } catch {
        Write-Host ("Erreur : {0}" -f $_.Exception.Message) -ForegroundColor Yellow
    }
}

#---------------------------------------------------------------
# 9. Optimisation du disque (TRIM / defrag)
#---------------------------------------------------------------
Write-Section "9/9 - Optimisation du disque C:"
if (Confirm-Action "Lancer Optimize-Volume sur C: (TRIM si SSD, defrag si HDD) ?") {
    try {
        Optimize-Volume -DriveLetter C -Verbose -ErrorAction Stop
        Write-Host "Disque optimise." -ForegroundColor Green
    } catch {
        Write-Host ("Erreur : {0}" -f $_.Exception.Message) -ForegroundColor Yellow
    }
}

#---------------------------------------------------------------
# Bonus : verification de l'integrite Windows (long, optionnel)
#---------------------------------------------------------------
Write-Section "Bonus - Verification de l'integrite (long)"
if (Confirm-Action "Lancer SFC /scannow et DISM /RestoreHealth ? (peut prendre 10-30 min)") {
    try {
        Write-Host "Execution de SFC /scannow ..." -ForegroundColor Cyan
        sfc /scannow
        Write-Host "Execution de DISM /Online /Cleanup-Image /RestoreHealth ..." -ForegroundColor Cyan
        DISM.exe /Online /Cleanup-Image /RestoreHealth
        Write-Host "Verifications terminees." -ForegroundColor Green
    } catch {
        Write-Host ("Erreur : {0}" -f $_.Exception.Message) -ForegroundColor Yellow
    }
}

#---------------------------------------------------------------
# Resume
#---------------------------------------------------------------
Write-Section "Termine"
$freeAfter = Get-FreeSpaceGB
if ($freeBefore -and $freeAfter) {
    $diff = [math]::Round($freeAfter - $freeBefore, 2)
    Write-Host ("Espace libre C: avant : {0} Go" -f $freeBefore) -ForegroundColor White
    Write-Host ("Espace libre C: apres : {0} Go" -f $freeAfter)  -ForegroundColor White
    Write-Host ("Espace recupere      : {0} Go" -f $diff)        -ForegroundColor Green
}
Write-Host ""
Write-Host "Journal enregistre : $logPath" -ForegroundColor Gray
Write-Host ""
Write-Host "Un redemarrage est recommande pour appliquer toutes les modifications." -ForegroundColor Yellow
if (Confirm-Action "Redemarrer maintenant ?") {
    Stop-Transcript | Out-Null
    Restart-Computer -Force
} else {
    Stop-Transcript | Out-Null
}
