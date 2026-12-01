# CyberFit

Votre santé numérique, sous contrôle. Application mobile Flutter de cyber-hygiène gamifiée qui transforme la cybersécurité en habitude quotidienne.

**Public cible** : Grand public français (18-45 ans), particuliers et organisations souhaitant améliorer leur hygiène numérique.

## Les 3 piliers

### Apprendre — Le coach cyber
- **Défis quotidiens** : 1 défi par jour (3-5 min) avec tutoriels step-by-step
- **Quiz rapides** : 6 quiz de 5 questions par catégorie cyber
- **Bibliothèque de guides** : tutoriels filtrables par plateforme et catégorie
- **Gamification** : streaks, points, niveaux (Débutant → Maître Cyber), 16 badges

### Se protéger — La boîte à outils cyber
- **Password Checker** : évaluation locale de la robustesse d'un mot de passe
- **Email Exposure** : vérification des fuites de données associées à un email
- **Analyse d'URL** : détection de liens suspects, typosquatting, phishing
- **Security Checklist** : suivi des actions de sécurisation (20 items, 5 catégories)
- **Simulateur de phishing** : 10 scénarios réalistes pour tester ses réflexes
- **Scanner QR** : vérification des destinations (à venir)

### Suivre — Le tableau de bord CyberFit
- **Score CyberFit** : score /100 sur 5 domaines, évolution graphique
- **Radar chart** : visualisation par domaine avec breakdown détaillé
- **Activité hebdomadaire** : historique et statistiques détaillées
- **Classement** : top 50, podium top 3, onglets Points/Score/Streak

## CyberFit Business (B2B)

Offre destinée aux organisations (PME, associations, collectivités) pour piloter la sensibilisation cyber de leurs équipes.

- **Espace organisation** : création d'une organisation, adhésion des collaborateurs via code d'invitation
- **Gestion des sièges** : limite de sièges par plan, gestion des membres et des administrateurs
- **Tableau de bord admin** : indicateurs agrégés (score moyen, taux de complétion, membres actifs, membres à risque, score par domaine)
- **Rapport de conformité** : export d'un rapport agrégé et anonymisé (NIS2 / assureurs cyber)
- **Plans** : Starter (49 €/mois, 10 sièges), Pro (99 €/mois, 50 sièges), Plus (199 €/mois, 200 sièges)

## Conformité & RGPD

- **Barrière de consentement** : consentement obligatoire (CGU + confidentialité) à la connexion, versionné, re-consentement automatique en cas d'évolution des conditions
- **Documents légaux intégrés** : politique de confidentialité, CGU et mentions légales (contenu RGPD complet, écrans natifs)
- **Droit à la portabilité** : export de toutes ses données en JSON (art. 20 RGPD)
- **Droit à l'effacement** : suppression du compte et de toutes les données associées (art. 17 RGPD)
- **Consentement analytics** : mesure d'audience désactivée par défaut, activable/désactivable à tout moment, appliquée à Firebase Analytics
- **Règles de sécurité Firestore** : isolation des données, accès restreint par propriété et rôle organisation (`firestore.rules`)

## Stack technique

| Composant | Technologie |
|-----------|-------------|
| Frontend | Flutter 3.x / Dart 3.x |
| Backend | Firebase (Auth, Firestore, Messaging, Analytics) |
| State management | Riverpod |
| Stockage local | shared_preferences, Hive (cache offline) |
| Graphiques | fl_chart |
| Notifications | flutter_local_notifications + FCM |

## Structure du projet

```
lib/
├── core/             # Thème, constantes, légal (RGPD), utilitaires
├── models/           # Modèles de données (User, Challenge, Badge, Guide, Organization)
├── providers/        # State management Riverpod
├── screens/          # Écrans par feature
│   ├── auth/         # Login, register
│   ├── onboarding/   # Welcome, questionnaire, résultats
│   ├── home/         # Défi du jour, score, streaks
│   ├── tools/        # Boîte à outils cyber (password, email, URL, checklist, phishing)
│   ├── leaderboard/  # Classement entre joueurs
│   ├── progress/     # Dashboard, graphiques, historique
│   ├── guides/       # Bibliothèque tutoriels
│   ├── profile/      # Profil, badges
│   ├── settings/     # Réglages (thème, notifications, compte)
│   ├── legal/        # Consentement RGPD, documents légaux, mes données
│   └── business/     # CyberFit Business (setup, dashboard, membres)
├── widgets/          # Composants réutilisables
└── services/         # Firebase, notifications, stockage local
```

## Prérequis

- Flutter SDK 3.x ([installation](https://docs.flutter.dev/get-started/install))
- Dart SDK 3.x
- Firebase CLI (`npm install -g firebase-tools`)
- Un projet Firebase configuré (Auth + Firestore + Messaging)
- Android Studio ou Xcode pour les émulateurs

## Installation

```bash
# Cloner le repo
git clone https://github.com/alexisboizard/cyberfit.git
cd cyberfit

# Installer les dépendances
flutter pub get

# Configurer Firebase (suivre les instructions FlutterFire CLI)
dart run flutterfire_cli:flutterfire configure

# Lancer l'app
flutter run
```

## CI/CD

Trois workflows GitHub Actions sont configurés :

| Workflow | Déclencheur | Résultat |
|----------|-------------|----------|
| **CI** | Push/PR sur `main` | Lint, analyse, tests |
| **Build** | Push `main`, tags `v*`, manuel | APK + IPA en artifacts |
| **Distribute** | Manuel | Envoi aux testeurs via Firebase App Distribution |

### Tester sur un device

**Android** — Télécharger l'APK depuis l'onglet Actions → Build → artifact

**iOS** — Deux options :
1. **Firebase App Distribution** (recommandé) : les testeurs recoivent un lien par email
2. **TestFlight** : uploader l'IPA manuellement sur App Store Connect

### Secrets GitHub requis

| Secret | Usage |
|--------|-------|
| `KEYSTORE_BASE64` | Keystore Android (base64) |
| `KEY_PROPERTIES` | Config signing Android |
| `P12_BASE64` | Certificat Apple (base64) |
| `P12_PASSWORD` | Mot de passe du certificat |
| `PROVISIONING_PROFILE_BASE64` | Provisioning profile Ad Hoc (base64) |
| `FIREBASE_APP_ID_ANDROID` | App ID Firebase Android |
| `FIREBASE_APP_ID_IOS` | App ID Firebase iOS |
| `FIREBASE_TOKEN` | Token CI (`firebase login:ci`) |

## Documentation

| Document | Description |
|----------|-------------|
| [Spécifications](docs/SPEC.md) | Fonctionnalités détaillées, formats, systèmes de jeu |
| [Architecture](docs/ARCHITECTURE.md) | Schéma Firestore, design system, sécurité, packages |
| [Roadmap](docs/ROADMAP.md) | Plan de développement 4 semaines + post-MVP |
| [Contenu](docs/CONTENT.md) | Défis, guides et badges à créer |

## Modèle économique

- **CyberFit Free** : 3 défis/semaine, score de base, 5 badges, 10 guides, outils de base
- **CyberFit Premium** (4,99 €/mois ou 49,99 €/an) : défis illimités, tous les badges, bibliothèque complète, outils avancés, simulateur de phishing, protection de streak

## Roadmap Features

Suivi des fonctionnalités à implémenter. Cocher au fur et à mesure.

### Implémenté

- [x] Authentification (email + Google Sign-In)
- [x] Onboarding (questionnaire initial + score de départ)
- [x] 28 défis quotidiens avec tutoriels step-by-step
- [x] Système de score /100 sur 5 domaines
- [x] Gamification : streaks, points, niveaux, badges
- [x] Bibliothèque de guides (filtres, recherche, favoris)
- [x] Profil complet (stats, badges, paramètres, suppression compte)
- [x] Notifications quotidiennes configurables
- [x] Modèle freemium (3 défis/semaine, limites guides/badges)
- [x] Paywall RevenueCat (abonnement mensuel/annuel)
- [x] Analytics Firebase
- [x] CI/CD (lint, build, Firebase App Distribution)

### À implémenter

- [x] **Leaderboard** — classement entre utilisateurs, top 50, podium top 3, onglets Points/Score/Streak
- [x] **Partage social** — partager son profil (image générée), son classement, ou ses défis complétés
- [x] **Notifications push ciblées** — alerte streak en danger, rappel après inactivité, nouveau défi disponible
- [x] **Quiz rapides** — 6 quiz de 5 questions par catégorie, avec explications et partage de score
- [x] **Statistiques détaillées** — radar chart, barres par catégorie, activité hebdomadaire, stats détaillées
- [x] **Actualités cybersécurité** — fil d'actus via RSS (Cybermalveillance, CNIL, Numerama)
- [x] **Mode sombre** — thème dark complet avec détection automatique du système
- [x] **Refonte UI** — design system revu, custom gauges, meilleure hiérarchie visuelle, bordures arrondies 20px
- [x] **Écran Réglages** — thème, notifications, abonnement, à propos, gestion du compte
- [x] **Guides favoris** — onglet favoris dans la bibliothèque, bookmark/unbookmark

### Pilier "Se protéger" — Outils cyber

- [x] **Password Checker** — évaluation locale de la force d'un mot de passe, score 0-100, estimation du temps de crack
- [x] **Email Exposure** — vérification des fuites de données (mode démo avec 8 breaches simulées)
- [x] **Analyse d'URL** — détection de phishing, typosquatting, TLD suspects, 9 checks automatiques
- [x] **Security Checklist** — 20 items en 5 catégories, persistance locale, progression visuelle
- [x] **Simulateur de phishing** — 10 scénarios réalistes (emails FR), scoring, explications détaillées
- [x] **Navigation restructurée** — onglet "Outils" dans la barre de navigation, hub avec grille d'outils

### Idées futures (post-MVP)

- [ ] Scanner QR Code (vérification des destinations)
- [ ] Email Exposure via API réelle (Have I Been Pwned)
- [ ] Défis thématiques hebdomadaires (semaine phishing, semaine mots de passe...)
- [ ] Mode hors-ligne complet (cache Hive)
- [ ] CyberFit Family (59,99 €/an)
- [ ] Dashboard entreprise B2B (CyberFit Business)
- [ ] Rapports de conformité (NIS2, ANSSI)
- [ ] Multi-langue (EN, ES, DE)
- [ ] Privacy Checkup guidé

## Licence

Projet privé — tous droits réservés.

---

Développé par Alexis Boizard
