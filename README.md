# 📱 KlassTrack - Plateforme Mobile Intelligente de Gestion & Traçabilité des Absences

**KlassTrack** est une application mobile & web conçue pour digitaliser, fluidifier et sécuriser l'assiduité scolaire et universitaire.

---

## ⚡ Stack Technologique Moderne

* **Frontend** : **Flutter 3 (Dart)** avec architecture modulaire et design system mobile de niveau expert (inspiré de Linear, Revolut et Apple Health).
* **Backend BaaS & Base de données** : **Supabase**
  * **PostgreSQL Relationnel** : Schéma complet avec intégrité référentielle stricte (`departments`, `class_groups`, `profiles`, `courses`, `timetable_sessions`, `attendance_records`, `absence_claims`, `notifications`, `audit_logs`, `institution_settings`).
  * **Row Level Security (RLS)** : Sécurisation granulaire par rôle (RG-01, RG-02, RG-03, RG-05, RG-06).
  * **Storage** : Bucket Supabase dédié pour les pièces justificatives et certificats médicaux (RF-12).
  * **Realtime** : Notifications in-app instantanées et actualisation d'état (RF-42).
  * **Audit Trail** : Déclencheurs (triggers) PL/pgSQL pour la traçabilité immuable (RF-45, RF-46).

---

## 🎯 Les 3 Acteurs & Fonctionnalités (sans l'administrateur)

### 👨‍🎓 1. Module Étudiant (Hajer Bahri - DSI 31)
* **Jauge d'Assiduité Dynamique** : Visualisation du taux global (%) et alerte automatique de seuil critique (RF-09, RF-10).
* **Auto-émargement Numérique** : Pointage instantané en un clic ou déclaration d'absence préventive (RF-11, RF-13).
* **Historique Filtrable** : Filtres par statut (*Présent / Absent / Retard / Justifié*) et par période (RF-07, RF-08).
* **Recours & Pièce Justificative** : Soumission d'une contestation motivée avec justificatif PDF (Supabase Storage) (RF-12, RF-14, RF-17).
* **Suivi en Temps Réel** : Stepper chronologique traçant l'instruction de la réclamation (RF-15, RF-16, RF-48).

### 👨‍🏫 2. Module Enseignant (Prof. Alexandre Martin)
* **Emploi du Temps des Cours** : Vue directe de ses séances et classes assignées (RF-18).
* **Appel Express « Tous Présents »** : Pointage rapide de toute la classe en un clic avec gestion intuitive des exceptions (RF-20).
* **Validation & Verrouillage d'Appel** : Clôture officielle avec génération automatique d'une entrée au Journal d'Audit (RF-22).
* **Correction avec Motif Obligatoire** : Toute modification après clôture requiert une justification écrite tracée (RF-21, RF-23, RG-04).
* **Examen Niveau 1 des Recours** : Accepter (convertit l'absence en justifiée), Refuser, ou Escalader au Directeur pour décision administrative (RF-24, RF-25, RF-26).
* **Export de la Liste** : Téléchargement du rapport d'appel au format PDF/CSV (RF-28).

### 🏛️ 3. Module Direction (Dr. Philippe Dubois)
* **Supervision Globale** : Taux d'absentéisme par classe, promotion et période (RF-29).
* **Détection des Étudiants à Risque** : Identification immédiate des étudiants en dépassement de seuil d'absences injustifiées (RF-30).
* **Arbitrage en Dernier Ressort** : Statuer définitivement sur les litiges complexes avec motivation administrative non contestable (RF-31, RF-32, RG-06).
* **Journal d'Audit Inviolable (Audit Trail)** : Consultation de l'historique complet horodaté de toutes les actions sensibles (RF-45, RF-46, RF-47).
* **Paramétrage des Règles** : Seuils d'avertissement (3 absences), seuil d'élimination (5 absences), délai de réclamation (72h) (RF-33, RG-07).

### 📅 4. Point de Convergence : Emploi du Temps Interactif
* Vue hebdomadaire et journalière avec code couleur distinctif par matière.
* Statuts dynamiques de chaque séance : *À venir, En cours, Clôturée*.
* Accès en 1 clic direct à la feuille d'appel ou à l'auto-émargement (RF-36, RF-37, RF-38, RF-39).

---

## 📂 Structure du Projet

```
projet_flutter/
├── supabase/
│   ├── schema.sql            # Schéma PostgreSQL complet avec tables, RLS et Triggers
│   └── seed.sql              # Jeu de données complet pour initialiser Supabase
├── frontend/
│   ├── lib/
│   │   ├── core/
│   │   │   └── supabase_config.dart     # Configuration Supabase Auth & DB
│   │   ├── theme/
│   │   │   └── app_theme.dart           # Design System Mobile Expert (Indigo / Emerald / Slate)
│   │   ├── models/                      # Modèles typés (User, Session, Attendance, Claim, Notif, Audit)
│   │   ├── services/
│   │   │   └── supabase_service.dart    # Service unifié Supabase (Auth, DB, Realtime, Fallback)
│   │   ├── widgets/
│   │   │   ├── klass_header.dart        # Barre d'en-tête mobile avec avatar et cloche notif
│   │   │   ├── klass_status_badge.dart  # Badges de statut tactiles
│   │   │   ├── klass_notifications_sheet.dart # Centre de notifications temps réel
│   │   │   └── interactive_timetable.dart # Emploi du temps interactif
│   │   ├── screens/
│   │   │   ├── auth/login_screen.dart   # Authentification & Accès Rapide Démo 1-Clic
│   │   │   ├── student/student_home_screen.dart # Dashboard étudiant & recours
│   │   │   ├── teacher/teacher_home_screen.dart # Dashboard enseignant & réclamations
│   │   │   ├── teacher/teacher_attendance_sheet_screen.dart # Feuille d'émargement rapide
│   │   │   └── director/director_home_screen.dart # Supervision, arbitrage et audit
│   │   └── main.dart                    # Point d'entrée de l'application
│   └── pubspec.yaml                     # Dépendances (supabase_flutter, http, intl...)
└── lancer_frontend.bat                  # Script de démarrage rapide 1-clic
```

---

## 🚀 Lancement & Test Rapide

Double-cliquez sur `lancer_frontend.bat` ou lancez en ligne de commande :
```bash
cd frontend
flutter run -d chrome --web-port 5000
```
L'application est immédiatement accessible sur **http://localhost:5000**.
Des boutons d'accès rapide 1-clic permettent de tester instantanément l'interface **Étudiante**, **Enseignant** et **Direction** sans mot de passe requis.
