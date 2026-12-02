# Rapport Technique & Fonctionnel — KlassTrack

**Établissement :** ISET Nabeul  
**Projet :** KlassTrack — Plateforme Intelligente de Gestion & Traçabilité des Absences  
**Technologies :** Flutter (Android / Web), Dart, Supabase (PostgreSQL, Auth, Storage), Google ML Kit, LocalAuth  

---

## 1. Présentation Générale
**KlassTrack** est une application multiplateforme (Android & Web) conçue pour digitaliser, sécuriser et automatiser le suivi de l'assiduité universitaire à l'**ISET Nabeul** pour l'ensemble des 5 départements académiques :
- **TI** (Technologies de l'Informatique)
- **GE** (Génie Électrique)
- **GM** (Génie Mécanique)
- **GC** (Génie Civil)
- **SEG** (Sciences Économiques & Gestion)

---

## 2. Architecture du Projet (`frontend/lib/`)
- **`core/`** : Configuration et initialisation du client Supabase (`supabase_config.dart`).
- **`models/`** : Modèles métier (`UserModel`, `SessionModel`, `AttendanceHistoryItem`, `ClaimModel`, `NotificationModel`, `DirectorStatsModel`, `AuditLogItem`).
- **`services/`** :
  - `supabase_service.dart` : Authentification, emploi du temps, feuilles d'appel, auto-émargement, réclamations, KPIs temps réel, notifications, audit.
  - `biometric_service.dart` : Authentification par empreinte digitale (`local_auth`).
  - `face_recognition_service.dart` : Détection faciale et vérification du vivant (*Liveness Detection*) via Google ML Kit (`google_mlkit_face_detection`).
- **`screens/`** : Interfaces dédiées par rôle (`auth/`, `student/`, `teacher/`, `director/`).
- **`widgets/`** : Composants réutilisables (`interactive_timetable.dart`, `klass_header.dart`, `klass_notifications_sheet.dart`, `klass_status_badge.dart`).
- **`utils/`** : Exportation multiplateforme des rapports d'assiduité au format CSV (`csv_downloader`).

---

## 3. Fonctionnalités Clés par Rôle

### A. Étudiant
- **Inscription complète :** Choix du département, de la classe et du sous-groupe TP/TD (`Grp A` / `Grp B`) avec confirmation de mot de passe.
- **Emploi du temps filtré :** Affichage uniquement des séances correspondant à sa classe et son sous-groupe, avec date, horaire, salle et statut en temps réel (`Planifié`, `En cours`, `Appel Clôturé`).
- **Auto-émargement biométrique :**
  - Empreinte digitale matérielle (`local_auth`), Reconnaissance faciale (*Liveness* Google ML Kit), ou Code de séance.
  - Protection contre le double émargement simultané sur deux séances qui se chevauchent.
- **Déclaration préventive d'Absence ou de Retard :** Ouverte avant la séance selon la fenêtre configurée par la Direction (`institution_settings`), avec possibilité de joindre un **justificatif PDF ou Image** (`file_picker`).
- **Historique, KPIs & Recours :** Suivi des présences, retards, absences justifiées/injustifiées, taux d'assiduité et dépôt de contestations.

### B. Enseignant
- **KPIs de la semaine active :** Séances assignées, appels clôturés, en attente d'appel, recours à traiter.
- **Feuille d'émargement sécurisée :** Bouton `Faire l'Appel` actif uniquement lorsque la séance est `En cours`, chargement des étudiants inscrits et synchronisation directe avec les auto-émargements (`attendances`).
- **Déclaration d'absence enseignant :** Possibilité de signaler son absence et de notifier les étudiants concernés.
- **Notifications & Réclamations :** Réception de notifications lors de l'émargement des étudiants et traitement des recours de ses propres séances.

### C. Direction Générale (Admin)
- **Supervision & KPIs consolidés :** Taux d'assiduité institutionnel calculé sur l'ensemble des départements, étudiants en seuil critique, litiges en arbitrage.
- **Gestion du Planning :** Ajout, modification et suppression des séances.
- **Paramétrage des Règles Institutionnelles :** Modification persistante et synchronisée dans Supabase (`institution_settings`), notamment la fenêtre d'auto-émargement.
- **Audit & Arbitrage :** Consultation du journal d'audit et arbitrage final des réclamations.

---

## 4. Sécurité & Authentification
- **Réinitialisation de mot de passe :** Flux sécurisé par lien e-mail Supabase avec redirection automatique vers `ResetPasswordScreen` (Web & Deep Link Android `io.supabase.klasstrack://reset-callback/`).
- **Suppression de compte :** Option disponible dans `Mon Profil` avec confirmation.
