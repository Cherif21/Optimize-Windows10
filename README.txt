OPTIMISATION WINDOWS 10 - SCRIPT SECURISE
==========================================

Fichiers fournis :
- Optimize-Windows10.ps1   : le script principal (PowerShell)
- Lancer-Optimisation.bat  : lanceur (double-cliquez dessus)
- README.txt               : ce fichier

Comment l'utiliser
------------------
1) Copiez le dossier "scripts-windows" sur votre PC Windows 10.
2) Double-cliquez sur "Lancer-Optimisation.bat".
3) Acceptez l'invite de Controle de compte d'utilisateur (UAC).
4) Repondez O (oui) ou N (non) a chaque etape : tout est optionnel.

Ce que fait le script (toutes les actions sont confirmees)
----------------------------------------------------------
1. Cree un POINT DE RESTAURATION systeme (rollback possible)
2. Nettoie les fichiers temporaires (utilisateur + Windows)
3. Vide la corbeille
4. Lance le Nettoyage de disque Windows (cleanmgr)
5. Vide le cache DNS (resolution reseau plus saine)
6. Regle les effets visuels sur "Meilleures performances"
7. Affiche les programmes au demarrage et propose d'ouvrir
   le Gestionnaire des taches pour les desactiver
8. Propose de desactiver des services optionnels
   (telemetrie, Xbox, fax, indexation...) - un par un
9. Reduit la telemetrie Windows et l'identifiant publicitaire
10. Optimise le disque C: (TRIM si SSD, defragmentation si HDD)
11. (Bonus) Verifie l'integrite de Windows avec SFC + DISM

Securite
--------
- Demande les droits administrateur (UAC)
- Cree un point de restauration AVANT toute modification
- Demande confirmation a chaque etape
- Ne touche pas aux fichiers personnels
- Toutes les modifications sont reversibles
- Genere un journal complet sur le Bureau
  (fichier : Optimize-Windows10_AAAAMMJJ_HHMMSS.log)

En cas de probleme
------------------
Restaurer Windows :
   Panneau de configuration > Recuperation > Ouvrir la Restauration
   du systeme > choisir "Avant Optimize-Windows10"

Reactiver un service desactive :
   services.msc > clic droit sur le service > Proprietes >
   Type de demarrage : Automatique ou Manuel > Demarrer

Compatibilite
-------------
- Windows 10 (toutes editions, 64 bits)
- Compatible Windows 11 (la majorite des etapes fonctionnent)

Recommandations
---------------
- Faites une sauvegarde de vos fichiers importants avant utilisation.
- Redemarrez le PC apres execution pour appliquer toutes les modifications.
