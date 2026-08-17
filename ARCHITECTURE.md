# Architecture du Projet - Application de Gestion des Notes Universitaires

## Vue d'ensemble

Le projet est divisé en deux parties principales :
1. **Backend (Node.js + Express + Prisma + PostgreSQL)** : Fournit une API RESTful pour gérer les données de l'application.
2. **Frontend Mobile (Flutter)** : L'application utilisateur avec une interface moderne "Liquid Glass" (Glassmorphism).

## 1. Backend (Node.js)

Le backend est responsable de la persistance des données et de la logique métier.

### Technologies utilisées
*   **Node.js & Express** : Pour la création de l'API REST.
*   **Prisma ORM** : Pour interagir facilement avec la base de données.
*   **PostgreSQL** : Système de gestion de base de données relationnelle local.

### Modèle de Données (Prisma Schema)
Le schéma de base de données est composé de :
*   **Student** : Représente un étudiant (pourrait être étendu pour l'authentification).
*   **Subject (Matière)** : Contient le nom de la matière, le coefficient/crédits associés.
*   **Grade (Note)** : Associée à un étudiant et une matière. Possède une valeur et un type (ex: CC, Examen).
*   **Notification** : Pour envoyer des alertes sur les nouvelles notes ou les résultats.

### Endpoints de l'API
*   `GET /api/subjects` : Lister les matières.
*   `GET /api/grades` : Obtenir les notes de l'étudiant.
*   `POST /api/grades` : Ajouter une note.
*   `GET /api/results` : Calculer et obtenir la moyenne générale et les crédits validés.
*   `GET /api/notifications` : Obtenir les notifications.

## 2. Frontend Mobile (Flutter)

L'application Flutter consomme l'API REST pour afficher les données.

### Technologies & Architecture
*   **Flutter** : Framework UI.
*   **Provider** (ou Riverpod) : Pour la gestion d'état.
*   **http** ou **dio** : Pour les requêtes réseau vers le backend.
*   **Glassmorphism** : Utilisation de `BackdropFilter` et de conteneurs avec transparence et bordures floues pour obtenir l'effet "Liquid Glass" d'Apple.

### Fonctionnalités de l'UI
*   **Tableau de bord (Dashboard)** : Vue globale avec la moyenne, le total des crédits et les dernières notifications.
*   **Matières & Notes** : Liste détaillée des matières avec les notes associées et calcul des moyennes par matière.
*   **Résultats** : Bilan du semestre/année.
*   **Design** : Thème clair (Light theme) avec des accents de couleurs (dégradés pastel, bleu/violet) et des cartes translucides par-dessus des fonds colorés pour faire ressortir l'effet de verre.

## Flux de données
1. L'utilisateur ouvre l'application Flutter.
2. L'application fetch les données depuis l'API Node.js (`http://localhost:3000/api/...`).
3. Le backend interroge la base PostgreSQL via Prisma.
4. Les données sont renvoyées et l'UI se met à jour grâce au State Management (Provider).
