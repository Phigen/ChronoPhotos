# ChronoPhotos

<img width="1518" height="1526" alt="Capture CP" src="https://github.com/user-attachments/assets/4faf98b5-e670-40d6-89c3-f0f4c8473843" />


**ChronoPhotos** est un utilitaire macOS natif développé en SwiftUI permettant d'ajuster en lot les dates, heures et titres des photos sélectionnées directement dans **Apple Photos**.

Idéal pour réorganiser des photos numérisées, corriger un décalage d'horloge d'appareil photo ou imposer un ordre chronologique précis (à la seconde près) dans un album sans avoir à exporter puis réimporter vos fichiers.

---

## ✨ Fonctionnalités

* **Connexion directe à Apple Photos** : lit et modifie directement la sélection active dans l'application Photos (aucune exportation requise).
* **Décalage chronologique séquentiel** : applique un pas positif ou négatif personnalisable (saisie directe au clavier ou via les flèches) en **secondes**, **minutes**, **heures** ou **jours** à partir de la première photo sélectionnée.
* **Date et heure de départ personnalisables** : permet de conserver la date d'origine de la première photo ou de définir une nouvelle date de référence réglable à la seconde près.
* **Inversion de l'ordre** : inverse instantanément l'ordre de traitement de la sélection en un clic.
* **Renommage automatique du titre** : met à jour le titre interne dans Apple Photos au format normalisé `AAAA-MM-JJ_HHhMMmSS_01` (pratique pour le tri et l'exportation).
* **Aperçu en direct (Avant / Après)** : visualise les nouvelles dates et les nouveaux titres dans un tableau récapitulatif avant toute modification.

---

## 🛠 Prérequis

* **macOS 14.0 (Sonoma)** ou ultérieur
* **Xcode 15** ou ultérieur (pour compiler l'application depuis les sources)
* **Apple Photos**

---

## 🚀 Installation

### Option 1 : Télécharger l'application prête à l'emploi (Recommandé)

1. Rendez-vous dans la section **[Releases](../../releases)** de ce dépôt.
2. Téléchargez la dernière archive **`ChronoPhotos.zip`** (ou `ChronoPhotos.dmg`).
3. Décompressez l'archive et glissez **`ChronoPhotos.app`** dans votre dossier **Applications**.
4. *(Note Gatekeeper)* Si l'application n'est pas signée avec un certificat Apple Developer, faites un **clic droit > Ouvrir** sur `ChronoPhotos.app` lors du tout premier lancement (ou autorisez-la dans **Réglages Système > Confidentialité et sécurité**).

### Option 2 : Compiler depuis les sources (Xcode)

1. **Cloner le dépôt**

   ```bash
   git clone https://github.com
   cd ChronoPhotos
   ```

2. **Ouvrir dans Xcode**

   Ouvrez le fichier `ChronoPhotos.xcodeproj`.

3. **Vérifier les permissions (déjà configurées dans le projet)**
   * **App Sandbox** : désactivé (nécessaire pour envoyer des événements AppleScript à Apple Photos).
   * **Info.plist** : clé `NSAppleEventsUsageDescription` (*Privacy - AppleEvents Sending Usage Description*) renseignée.

4. **Compiler et exporter**
   * Pour tester directement : appuyez sur `Cmd + R`.
   * Pour générer l'application autonome : menu **Product > Archive > Distribute App > Custom > Copy App**, puis glissez `ChronoPhotos.app` dans votre dossier **Applications**.

---

## 📖 Mode d'emploi

1. Ouvrez **Apple Photos** et sélectionnez les images souhaitées dans un album (l'ordre de sélection détermine l'ordre d'incrémentation).
2. Lancez **ChronoPhotos** (ou cliquez sur **Actualiser** si l'application est déjà ouverte).
3. *(Optionnel)* Activez **Définir une nouvelle date/heure de départ** pour fixer l'horodatage de la première photo.
4. Saisissez la valeur de l'**incrément** (ex. `+1`, `-5`, `15`) et choisissez l'unité (**Secondes**, **Minutes**, **Heures**, **Jours**).
5. Vérifiez le résultat dans le tableau **Aperçu de la sélection**.
6. Cliquez sur **Appliquer à Photos**.

> **Astuce :** Pour afficher les nouveaux titres sous vos vignettes dans Apple Photos, activez **Présentation > Métadonnées > Titres** dans la barre de menus de Photos.

---

## 🔐 Autorisations macOS

Lors de la première utilisation, macOS vous demandera l'autorisation suivante :

> *« ChronoPhotos » souhaite contrôler « Photos ». Autoriser ?*

Cliquez sur **OK**. Si vous avez refusé par erreur, vous pouvez réactiver l'accès dans **Réglages Système > Confidentialité et sécurité > Automatisation**.

---

## 🏗 Architecture technique

* **Interface** : Swift & SwiftUI (`Table`, `Form`, `DatePicker`)
* **Communication avec Apple Photos** : `NSAppleScript` exécuté de manière asynchrone (`DispatchQueue`) pour préserver la fluidité de l'interface.
* **Dépendances externes** : Aucune (100 % natif macOS).

---

## 📄 Licence

Ce projet est distribué gratuitement sous licence MIT. Vous êtes libre de l'utiliser, le modifier et le partager.

---

## 🤝 Crédits

Application conçue et développée avec l'assistance de **Gemini** (Google).

