# Bilan du Projet : Application de Gestion des Notes Universitaires

Ce document résume l'ensemble des travaux réalisés pour transformer l'application statique en une plateforme académique complète, sécurisée et dotée d'un design premium de style **iOS Liquid Glass / Monochrome**.

---

## 🛠️ 1. Architecture Backend & Base de données

### 🗄️ Base de données (PostgreSQL & Prisma)
- **Mise à jour du schéma (`backend/prisma/schema.prisma`)** :
  - **Modèle `User`** : Gère les comptes avec `email`, `password` (haché avec `bcrypt`) et le rôle académique (`STUDENT`, `TEACHER`, `ADMIN`).
  - **Modèle `Student`** : Liaison unique (1-à-1) à `User`, ajout des attributs de niveau d'étude (`level`) et de classe/groupe (`class`).
  - **Modèle `Teacher`** : Liaison unique (1-à-1) à `User`.
  - **Modèle `Subject`** : Liaison optionnelle vers un enseignant assigné (`teacherId`).
  - **Modèle `Grade`** : Ajout d'un statut de validation (`isValidated`) pour gérer les notes brouillons et validées.
- **Seeding de la base de données (`backend/prisma/seed.ts`)** :
  - Purge et initialisation complète avec des comptes de test :
    - **Admin** : `admin@univ.edu` (mdp: `password`)
    - **Enseignant** : `teacher@univ.edu` (mdp: `password`) (Albert Einstein)
    - **Étudiants** : `student@univ.edu` (John Doe) & `jane@univ.edu` (Jane Smith) (mdp: `password`)
  - Initialisation de matières, notes d'exemple et notifications de départ.

### 🌐 API Express (`backend/src/index.ts`)
- **Authentification & Session** :
  - Génération de tokens **JWT** (durée de validité 24h) lors de la connexion `/api/auth/login`.
  - Middleware `authenticateToken` pour intercepter les requêtes, valider le token et injecter le profil de l'utilisateur (`studentId` ou `teacherId`).
- **Sécurisation par Rôle (RBAC)** :
  - Middleware `requireRole` pour restreindre l'accès à certaines actions.
- **Endpoints développés** :
  - **Authentification** : Connexion et récupération de profil (`/api/auth/login`, `/api/profile`).
  - **Administration (Admin Only)** :
    - CRUD Utilisateurs (`/api/users`).
    - CRUD Matières (`/api/subjects`) avec assignation/changement de professeur.
    - Validation et publication de notes (`/api/grades/:id/validate`) avec envoi automatique de notifications aux étudiants.
  - **Saisie des Notes (Teacher / Admin)** :
    - Enregistrement de nouvelles notes en mode brouillon. Un enseignant ne peut noter que dans sa matière et modifier que si la note n'est pas encore validée par l'admin.
  - **Calcul des Résultats** :
    - `/api/results` calcule dynamiquement la moyenne par matière, la moyenne générale pondérée par les coefficients/crédits, les crédits ECTS validés, et le statut académique final (Admis, Admis par compensation, Ajourné).
  - **Notifications** :
    - Système d'alertes en temps réel à chaque publication de note.

---

## 📱 2. Application Mobile Flutter

### 🔒 Gestion de l'état global & Persistance (`mobile/lib/providers/`)
- **`AuthProvider`** :
  - Gère l'état de connexion, le token JWT et le rôle de l'utilisateur.
  - Persiste automatiquement la session locale grâce à la bibliothèque `SharedPreferences` pour éviter de se reconnecter à chaque redémarrage de l'application.
- **`DataProvider`** :
  - Synchronisé avec `AuthProvider` via un `ChangeNotifierProxyProvider`.
  - Effectue toutes les requêtes HTTP authentifiées à l'API (avec l'en-tête `Authorization: Bearer <token>`).
  - Propose des méthodes CRUD réactives pour la gestion des utilisateurs, des matières, des notes, des notifications, et des validations par l'administration.

---

## 🎨 3. Design Premium "iOS Liquid Glass & Monochrome"

Le design de l'application a été entièrement refondu pour adopter les codes visuels d'Apple (frosted glass de l'iPhone) alliés à un style monochrome noir et blanc épuré mettant en valeur les transparences :

- **`premium_backdrop.dart`** : Un arrière-plan sombre absolu (`#0F0F12`) sur lequel flottent des sphères lumineuses (blanches et silver) avec de grands dégradés radiaux floutés, créant un effet de profondeur.
- **`glass_card.dart`** :
  - **Flou iOS Ultra-Doux** : Augmentation du flou gaussien à un niveau très élevé (`BackdropFilter` à `sigmaX: 25`, `sigmaY: 25`).
  - **Haute Translucidité** : Opacité du blanc réduite à `0.12` et `0.04` pour que les sphères de l'arrière-plan transparaissent de façon fluide et réaliste.
  - **Bordures de Précision** : Bordures de `1.0px` blanches translucides (`opacity: 0.18`) simulant les reflets de lumière sur les angles du verre.
- **`main.dart`** : Thème sombre monochrome intégral avec polices Poppins adaptées (blanches et gris clair de style OLED).

---

## 🚪 4. Bouton de Déconnexion persistant et Vues par Rôle

### 👤 Barre d'application supérieure partagée
- Ajout d'une **`AppBar` translucide fixe** au sommet du `MainScreen`.
- Elle affiche l'espace actuel ("Espace Étudiant", "Espace Enseignant", etc.) et inclut à droite un **bouton de déconnexion circulaire vitré ultra-accessible**, visible en permanence peu importe l'onglet ou le rôle actif.

### 🎓 1. Espace Étudiant
- **Dashboard** : Affiche la moyenne générale (en vert ou rouge OLED), la jauge de crédits ECTS et les dernières notes validées.
- **Matières** : Liste complète des matières avec la moyenne de l'étudiant pour chacune d'elles et le détail des examens/CC.
- **Notifications** : Clignote à chaque note validée par l'administration.
- **Profil** : Affiche le matricule étudiant unique (`ETU-XXX`), la classe/groupe, le niveau d'études, et le statut académique officiel.

### 👨‍🏫 2. Espace Enseignant
- **Statistiques** : Vue d'ensemble du nombre de matières à charge, des notes saisies et de l'état des validations.
- **Saisie des Notes** :
  - Formulaire de saisie pour ajouter une note sur 20 à un étudiant dans une matière spécifique.
  - Permet d'éditer ou corriger une note tant qu'elle n'est pas validée par la scolarité.

### 👑 3. Espace Administration
- **Validations** : Liste des notes soumises par les professeurs. L'admin clique sur "Valider" pour publier officiellement la note (ce qui envoie instantanément une alerte à l'étudiant).
- **Comptes** : CRUD complet des utilisateurs (création d'étudiants avec attribution de groupe, d'enseignants, modification de mot de passe, suppression de compte).
- **Matières** : Liste académique des matières avec modification du nom, des crédits ECTS, et assignation d'un enseignant via un menu déroulant dynamique.
