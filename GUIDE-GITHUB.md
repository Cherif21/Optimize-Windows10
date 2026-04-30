# Guide — Publier ce projet sur GitHub manuellement

Suivez ces étapes pour mettre le projet **Optimize-Windows10** en public sur GitHub avec le compte **diouckcherif12@gmail.com**.

---

## 1. Informations à utiliser sur GitHub

### Nom du dépôt (Repository name)
```
Optimize-Windows10
```

### Description courte (à coller dans le champ « Description »)
```
Script PowerShell sécurisé pour optimiser et accélérer Windows 10 — point de restauration automatique, confirmation à chaque étape, 100 % réversible.
```

### Visibilité
- Cochez **Public**

### Initialisation
- **Ne cochez pas** « Add a README file » (le README est déjà inclus)
- **Ne cochez pas** « Add .gitignore » (déjà inclus)
- **Ne cochez pas** « Choose a license » (LICENSE MIT déjà inclus)

### Topics / Tags (à ajouter après création — onglet About → roue dentée)
```
windows
windows-10
powershell
optimization
performance
cleanup
script
batch
system-tools
windows-tweaks
francais
debloat
```

### Site web (champ « Website » dans About — facultatif)
Laissez vide ou mettez votre profil GitHub.

---

## 2. Créer le dépôt sur GitHub

1. Connectez-vous sur https://github.com avec **diouckcherif12@gmail.com**
2. Cliquez sur le bouton vert **New** (ou allez sur https://github.com/new)
3. Remplissez :
   - **Repository name** : `Optimize-Windows10`
   - **Description** : voir ci-dessus
   - **Public** : coché
4. Cliquez sur **Create repository**

GitHub vous affichera ensuite une page avec des commandes Git. Passez à l'étape 3.

---

## 3. Téléverser les fichiers

Vous avez deux méthodes au choix.

### Méthode A — Glisser-déposer (la plus simple, sans Git)

1. Sur la page de votre nouveau dépôt vide, cliquez sur **uploading an existing file** (lien bleu au milieu).
2. Glissez-déposez tous les fichiers du dossier `scripts-windows` :
   - `Optimize-Windows10.ps1`
   - `Lancer-Optimisation.bat`
   - `README.md`
   - `LICENSE`
   - `.gitignore`
   - `README.txt` (optionnel)
3. En bas de la page :
   - **Commit message** : `Première version du script d'optimisation Windows 10`
   - Laissez **Commit directly to the main branch**
4. Cliquez sur **Commit changes**.

### Méthode B — Avec Git en ligne de commande

Depuis le dossier `scripts-windows` :

```bash
git init
git add .
git commit -m "Première version du script d'optimisation Windows 10"
git branch -M main
git remote add origin https://github.com/VOTRE-NOM-UTILISATEUR/Optimize-Windows10.git
git push -u origin main
```

Remplacez `VOTRE-NOM-UTILISATEUR` par votre nom d'utilisateur GitHub.

---

## 4. Finaliser la présentation du dépôt

Une fois les fichiers en ligne :

1. Sur la page du dépôt, cliquez sur la roue dentée à côté de **About** (en haut à droite)
2. Collez la **description** (voir étape 1)
3. Ajoutez les **topics** (un par un ou collés ensemble)
4. Cochez :
   - ☑ **Releases** (optionnel)
   - ☑ **Packages** (optionnel)
5. Cliquez sur **Save changes**

Le README.md s'affichera automatiquement sur la page d'accueil du dépôt avec une mise en forme complète.

---

## 5. (Optionnel) Créer une première Release

1. Sur la page du dépôt → **Releases** (à droite) → **Create a new release**
2. **Tag version** : `v1.0.0`
3. **Release title** : `Optimize-Windows10 v1.0.0`
4. **Description** :
   ```markdown
   Première version stable.

   ## Fonctionnalités
   - Création d'un point de restauration
   - Nettoyage des fichiers temporaires + corbeille + cache DNS
   - Optimisation des effets visuels
   - Désactivation de services optionnels (au choix)
   - Réduction de la télémétrie
   - Optimisation du disque (TRIM / défragmentation)
   - Vérification d'intégrité Windows (SFC + DISM)

   ## Installation
   Téléchargez le ZIP, décompressez-le, double-cliquez sur `Lancer-Optimisation.bat`.
   ```
5. Cliquez sur **Publish release**.

---

## 6. Récapitulatif des fichiers à uploader

| Fichier | Description |
|---|---|
| `Optimize-Windows10.ps1` | Script PowerShell principal |
| `Lancer-Optimisation.bat` | Lanceur en un clic (admin auto) |
| `README.md` | Page d'accueil du dépôt |
| `LICENSE` | Licence MIT |
| `.gitignore` | Fichiers ignorés par Git |
| `README.txt` | Mode d'emploi en texte brut (optionnel) |

---

C'est tout ! Votre dépôt sera ensuite visible publiquement à l'adresse :
`https://github.com/VOTRE-NOM-UTILISATEUR/Optimize-Windows10`
