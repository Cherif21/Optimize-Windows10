# Optimize-Windows10

> Script PowerShell sécurisé pour optimiser et accélérer Windows 10 — toutes les actions sont réversibles, confirmées une par une, et un point de restauration est créé avant toute modification.

![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?logo=powershell&logoColor=white)
![Windows 10](https://img.shields.io/badge/Windows-10-0078D6?logo=windows&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-green)
![Status](https://img.shields.io/badge/status-stable-brightgreen)

---

## Sommaire

- [Aperçu](#aperçu)
- [Fonctionnalités](#fonctionnalités)
- [Sécurité](#sécurité)
- [Installation](#installation)
- [Utilisation](#utilisation)
- [Détail des optimisations](#détail-des-optimisations)
- [En cas de problème](#en-cas-de-problème)
- [Compatibilité](#compatibilité)
- [Contribuer](#contribuer)
- [Licence](#licence)

---

## Aperçu

**Optimize-Windows10** est un script PowerShell qui nettoie, allège et accélère un PC Windows 10 sans risque pour vos données personnelles. Il a été conçu pour être :

- **Sécurisé** : point de restauration créé avant toute modification
- **Transparent** : chaque étape est confirmée par l'utilisateur (O/N)
- **Réversible** : aucune modification destructive
- **Documenté** : un journal complet est enregistré sur le Bureau

---

## Fonctionnalités

- Création automatique d'un point de restauration système
- Nettoyage des fichiers temporaires (utilisateur + Windows)
- Vidage de la corbeille
- Nettoyage de disque Windows complet (`cleanmgr /sagerun`)
- Vidage du cache DNS
- Réglage des effets visuels sur "Meilleures performances"
- Liste des programmes au démarrage + accès au Gestionnaire des tâches
- Désactivation choisie de services non essentiels (télémétrie, Xbox, Fax, etc.)
- Réduction de la télémétrie Windows + identifiant publicitaire
- Optimisation du disque (TRIM pour SSD, défragmentation pour HDD)
- Vérification d'intégrité de Windows (`SFC /scannow` + `DISM /RestoreHealth`)
- Rapport final avec espace disque libéré

---

## Sécurité

| Mesure | Détail |
|---|---|
| Droits administrateur | Vérifiés au démarrage du script |
| Point de restauration | Créé automatiquement avant toute action |
| Confirmation | Chaque étape demande O/N à l'utilisateur |
| Fichiers personnels | **Jamais** touchés |
| Journal | Enregistré sur le Bureau (`Optimize-Windows10_AAAAMMJJ_HHMMSS.log`) |
| Réversibilité | Toutes les modifications peuvent être annulées |

---

## Installation

1. Téléchargez les fichiers du dépôt (bouton vert **Code → Download ZIP**).
2. Décompressez l'archive sur votre PC Windows 10.
3. Aucune installation supplémentaire : tout est natif PowerShell.

---

## Utilisation

### Méthode simple (recommandée)

Double-cliquez sur **`Lancer-Optimisation.bat`**.
Acceptez l'invite de Contrôle de compte d'utilisateur (UAC), puis répondez `O` ou `N` à chaque étape.

### Méthode manuelle (PowerShell)

1. Ouvrez **PowerShell en tant qu'administrateur**.
2. Autorisez l'exécution pour cette session :
   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   ```
3. Lancez le script :
   ```powershell
   .\Optimize-Windows10.ps1
   ```

---

## Détail des optimisations

### 1. Point de restauration
Crée un point de restauration `Avant Optimize-Windows10` via `Checkpoint-Computer`.

### 2. Fichiers temporaires
Nettoie : `%TEMP%`, `%WINDIR%\Temp`, `%WINDIR%\Prefetch`, cache Internet, rapports d'erreurs, `SoftwareDistribution\Download`.

### 3. Nettoyage de disque
Préconfigure toutes les catégories de `cleanmgr` puis l'exécute en silencieux.

### 4. Cache DNS
`ipconfig /flushdns` — résout les soucis de résolution réseau.

### 5. Effets visuels
Règle `VisualFXSetting = 2` (Meilleures performances).

### 6. Programmes au démarrage
Liste les entrées via `Win32_StartupCommand` et propose d'ouvrir le Gestionnaire des tâches.

### 7. Services optionnels
Permet de désactiver, un par un :
`DiagTrack`, `dmwappushservice`, `RetailDemo`, `MapsBroker`, `WSearch`, `Fax`, `XblAuthManager`, `XblGameSave`, `XboxNetApiSvc`.

### 8. Télémétrie
Met `AllowTelemetry = 0` et désactive l'identifiant publicitaire.

### 9. Optimisation du disque
`Optimize-Volume -DriveLetter C` (TRIM pour SSD, défragmentation pour HDD).

### Bonus — Intégrité Windows
`sfc /scannow` puis `DISM /Online /Cleanup-Image /RestoreHealth`.

---

## En cas de problème

### Restaurer Windows à l'état d'avant le script
**Panneau de configuration** → **Récupération** → **Ouvrir la Restauration du système** → choisir **« Avant Optimize-Windows10 »**.

### Réactiver un service désactivé
1. `Win + R` → `services.msc`
2. Clic droit sur le service → **Propriétés**
3. **Type de démarrage** : `Automatique` ou `Manuel`
4. Cliquer sur **Démarrer**

### Le script ne se lance pas
Vérifiez que vous êtes bien en **administrateur**. Si PowerShell bloque l'exécution :
```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

---

## Compatibilité

| Système | Statut |
|---|---|
| Windows 10 (toutes éditions, 64 bits) | Pleinement supporté |
| Windows 11 | Compatible (la majorité des étapes fonctionnent) |
| Windows 8.1 / 7 | Non supporté |

PowerShell 5.1 ou supérieur requis (inclus par défaut dans Windows 10).

---

## Contribuer

Les contributions sont les bienvenues !

1. Fork du projet
2. Créez une branche : `git checkout -b ma-fonctionnalite`
3. Commit : `git commit -m "Ajout de ma-fonctionnalite"`
4. Push : `git push origin ma-fonctionnalite`
5. Ouvrez une Pull Request

Merci de bien tester sur une machine virtuelle avant de proposer des changements destructifs.

---

## Licence

Ce projet est distribué sous licence **MIT**. Voir le fichier [`LICENSE`](LICENSE) pour les détails.

---

## Avertissement

Ce script modifie des paramètres système de Windows. Bien qu'il soit conçu pour être sûr et réversible, **l'auteur n'est pas responsable de dommages éventuels**. Faites toujours une sauvegarde de vos fichiers importants avant utilisation.
