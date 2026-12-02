# Résumé de Session IA — KlassTrack

**Modèle IA utilisé :** Gemini 4 Hydrogen (Low)  
**Projet :** KlassTrack (`c:\Users\user\Desktop\projet_flutter`)  
**Dépôt GitHub :** https://github.com/Hajer1406/projet_flutter.git  

---

## Résumé des travaux réalisés
1. **Authentification & Profils :**
   * Réinitialisation de mot de passe via lien sécurisé redirigeant vers `ResetPasswordScreen` (`main.dart`, `supabase_service.dart`).
   * Inscription avec confirmation de mot de passe, sélection du département, de la classe et du sous-groupe (`Grp A` / `Grp B`).
   * Option de suppression de compte dans `Mon Profil` (`klass_header.dart`).
2. **Emploi du temps & Émargement :**
   * Intégration des 5 départements officiels de l'ISET Nabeul (`TI`, `GE`, `GM`, `GC`, `SEG`).
   * Filtrage des séances étudiant par classe et sous-groupe (`Grp A` / `Grp B`) et affichage de la date sur chaque séance.
   * Blocage du double émargement simultané sur un même créneau.
   * Déclaration d'absence ou de retard avec justificatif PDF/Image (`file_picker`).
   * Synchronisation des présences dans la table `attendances` de Supabase et mise à jour des KPIs et de l'historique.
3. **Espace Enseignant & Directeur :**
   * KPIs enseignants calculés sur la semaine active, bouton `Faire l'Appel` actif uniquement pendant la séance `En cours`.
   * Notifications temps réel pour l'enseignant lors des émargements étudiants et possibilité pour l'enseignant de déclarer son absence.
   * Gestion du planning Directeur (Ajouter / Modifier / Supprimer) et synchronisation des règles institutionnelles (`institution_settings`).
4. **Livrable :**
   * Compilation de l'application Android `KlassTrack.apk` et mise à jour du dépôt GitHub.
