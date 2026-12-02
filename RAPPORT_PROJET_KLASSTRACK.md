# Rapport Technique & Fonctionnel — KlassTrack

**Établissement :** ISET Nabeul  
**Plateforme :** KlassTrack (Gestion & Traçabilité Intelligente des Absences)  
**Technologies :** Flutter (Android, Web, Desktop), Dart, Supabase (PostgreSQL, Auth), Google ML Kit, Local Auth  

---

## 1. Présentation du Projet
**KlassTrack** est une application multiplateforme (Mobile Android & Web) conçue pour digitaliser, sécuriser et tracer la gestion des présences, absences, retards et recours au sein de l'ISET Nabeul, à travers les 5 départements officiels :
* **TI** (Technologies de l'Informatique)
* **GE** (Génie Électrique)
* **GM** (Génie Mécanique)
* **GC** (Génie Civil)
* **SEG** (Sciences Économiques et de Gestion)

---

## 2. Architecture & Organisation du Code (`frontend/lib/`)
* **`core/supabase_config.dart`** : Initialisation du client Supabase (`https://fmzzagwkwdcrrbsbhska.supabase.co`).
* **`models/`** : Modèles de données (`UserModel`, `SessionModel`, `AttendanceHistoryItem`, `ClaimModel`, `NotificationModel`, `DirectorStatsModel`, `AuditLogItem`).
* **`services/`** :
  * `supabase_service.dart` : Authentification, emploi du temps, feuilles d'appel, auto-émargement, recours, KPIs, notifications et logs d'audit.
  * `biometric_service.dart` : Authentification par empreinte digitale (`local_auth`).
  * `face_recognition_service.dart` : Reconnaissance faciale On-Device avec détection du vivant (*Liveness*) via `google_mlkit_face_detection`.
  * `api_service.dart` : Client HTTP REST.
* **`screens/`** : Interfaces dédiées par rôle (`auth/`, `student/`, `teacher/`, `director/`).
* **`widgets/`** : Composants réutilisables (`InteractiveTimetable`, `KlassHeader`, `KlassStatusBadge`, `KlassNotificationsSheet`).
* **`utils/`** : Exportation multiplateforme de rapports CSV (`csv_downloader`).

---

## 3. Fonctionnalités Clés Implémentées
1. **Authentification & Gestion des Comptes :**
   * Connexion, inscription avec choix du département, de la classe et du sous-groupe TP/TD (`Grp A` / `Grp B`).
   * Réinitialisation de mot de passe par lien sécurisé (`ResetPasswordScreen`) et suppression de compte (`Mon Profil`).
2. **Espace Étudiant :**
   * Emploi du temps filtré par classe et sous-groupe, avec fenêtres temporelles dynamiques (pré-séance et séance en cours).
   * Auto-émargement biométrique (Empreinte digitale, Reconnaissance faciale IA, ou Code séance) avec blocage du double émargement simultané.
   * Déclaration d'absence ou de retard avec pièce justificative (PDF / Image via `file_picker`).
   * Historique filtrable (`Toutes`, `Absences`, `Présences`, `Justifiées`, `Retards`) et dépôt de recours.
3. **Espace Enseignant :**
   * KPIs temps réel de la semaine active (`Séances Assignées`, `Appels Clôturés`, `En Attente d'Appel`, `Recours à Traiter`).
   * Feuille d'émargement synchronisée avec `attendances` et `student_classes` de Supabase, clôture officielle de l'appel, déclaration d'absence enseignant avec notification aux étudiants, et traitement des recours.
4. **Espace Directeur (Administration) :**
   * Supervision globale, taux d'assiduité consolidé sur l'ensemble des départements, arbitrage des litiges, gestion du planning (Ajouter / Modifier / Supprimer), journal d'audit et paramétrage des règles institutionnelles synchronisées via `institution_settings`.
