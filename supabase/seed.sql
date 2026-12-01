-- ====================================================================
-- KLASSTRACK - SEED DATASET COMPLET (SUPABASE POSTGRESQL)
-- ====================================================================
-- Insère les données de test initiales :
-- - Filière & Classe (DSI 31 - Informatique)
-- - Profils des 3 Acteurs (Directeur, Enseignants, Étudiants)
-- - Matières & Séances d'emploi du temps
-- - Feuilles d'assiduité, réclamations litigieuses et audit logs
-- ====================================================================

DO $$
DECLARE
    dept_info_id UUID := '11111111-1111-1111-1111-111111111111';
    class_dsi31_id UUID := '22222222-2222-2222-2222-222222222222';
    
    dir_id UUID := 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
    prof_martin_id UUID := 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';
    prof_benali_id UUID := 'cccccccc-cccc-cccc-cccc-cccccccccccc';
    
    std_hajer_id UUID := 'dddddddd-dddd-dddd-dddd-dddddddddddd';
    std_karim_id UUID := 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee';
    std_sarah_id UUID := 'ffffffff-ffff-ffff-ffff-ffffffffffff';
    std_thomas_id UUID := '00000000-0000-0000-0000-000000000001';
    
    course_flutter_id UUID := '33333333-3333-3333-3333-333333333333';
    course_bdd_id UUID := '44444444-4444-4444-4444-444444444444';
    course_devops_id UUID := '55555555-5555-5555-5555-555555555555';
    
    sess_1_id UUID := '66666666-6666-6666-6666-666666666666';
    sess_2_id UUID := '77777777-7777-7777-7777-777777777777';
    sess_3_id UUID := '88888888-8888-8888-8888-888888888888';
    sess_4_id UUID := '99999999-9999-9999-9999-999999999999';

    att_hajer_bdd_id UUID := 'aaaaaaaa-1111-2222-3333-444444444444';
    att_karim_devops_id UUID := 'bbbbbbbb-1111-2222-3333-444444444444';
BEGIN
    -- 1. Paramètres institutionnels
    INSERT INTO public.institution_settings (warning_threshold, elimination_threshold, claim_deadline_hours, checkin_window_minutes)
    VALUES (3, 5, 72, 15)
    ON CONFLICT DO NOTHING;

    -- 2. Département & Classe
    INSERT INTO public.departments (id, code, name)
    VALUES (dept_info_id, 'INFO', 'Génie Informatique & Technologies du Numérique')
    ON CONFLICT (id) DO NOTHING;

    INSERT INTO public.class_groups (id, code, name, department_id, academic_year)
    VALUES (class_dsi31_id, 'DSI-31', 'DSI 3ème Année - Ingénierie des Systèmes', dept_info_id, '2026-2027')
    ON CONFLICT (id) DO NOTHING;

    -- 3. Profils (Simulation si auth.users n'est pas encore peuplé)
    INSERT INTO public.profiles (id, email, full_name, role, avatar_url, phone, department, class_group_id)
    VALUES 
        (dir_id, 'directeur@institut.edu', 'Dr. Philippe Dubois', 'director', 'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=150', '+33 1 40 00 00 01', 'Direction Générale', NULL),
        (prof_martin_id, 'prof.martin@institut.edu', 'Prof. Alexandre Martin', 'teacher', 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150', '+33 1 40 00 00 02', 'Génie Informatique', NULL),
        (prof_benali_id, 'prof.benali@institut.edu', 'Dr. Amina Ben Ali', 'teacher', 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=150', '+33 1 40 00 00 03', 'Génie Informatique', NULL),
        (std_hajer_id, 'hajer.bahri@etudiant.edu', 'Hajer Bahri', 'student', 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150', '+33 6 12 34 56 78', 'Génie Informatique', class_dsi31_id),
        (std_karim_id, 'karim.mansour@etudiant.edu', 'Karim Mansour', 'student', 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150', '+33 6 23 45 67 89', 'Génie Informatique', class_dsi31_id),
        (std_sarah_id, 'sarah.lefevre@etudiant.edu', 'Sarah Lefevre', 'student', 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150', '+33 6 34 56 78 90', 'Génie Informatique', class_dsi31_id),
        (std_thomas_id, 'thomas.dubois@etudiant.edu', 'Thomas Dubois', 'student', 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150', '+33 6 45 67 89 01', 'Génie Informatique', class_dsi31_id)
    ON CONFLICT (id) DO UPDATE SET full_name = EXCLUDED.full_name;

    -- 4. Matières
    INSERT INTO public.courses (id, code, name, department_id, default_teacher_id, color_hex, credits)
    VALUES 
        (course_flutter_id, 'DEV-FLUTTER', 'Développement Mobile Flutter & Dart', dept_info_id, prof_martin_id, '#3A86FF', 4),
        (course_bdd_id, 'BDD-POSTGRES', 'Bases de Données & Architectures SQL/RLS', dept_info_id, prof_benali_id, '#10B981', 3),
        (course_devops_id, 'CLOUD-DEVOPS', 'Cloud Computing & DevOps CI/CD', dept_info_id, prof_martin_id, '#8B5CF6', 3)
    ON CONFLICT (id) DO NOTHING;

    -- 5. Séances d'Emploi du Temps (Semaine courante)
    INSERT INTO public.timetable_sessions (id, course_id, teacher_id, class_group_id, room, day_of_week, start_time, end_time, session_date, status, is_validated, session_code)
    VALUES 
        (sess_1_id, course_flutter_id, prof_martin_id, class_dsi31_id, 'Lab Mobile A-102', 1, '08:30:00', '10:00:00', CURRENT_DATE - INTERVAL '1 day', 'COMPLETED', true, 'CODE-FLUTTER'),
        (sess_2_id, course_bdd_id, prof_benali_id, class_dsi31_id, 'Amphithéâtre Turing', 1, '10:15:00', '11:45:00', CURRENT_DATE - INTERVAL '1 day', 'COMPLETED', true, 'CODE-BDD'),
        (sess_3_id, course_devops_id, prof_martin_id, class_dsi31_id, 'Salle Serveurs 02', 2, '08:30:00', '10:00:00', CURRENT_DATE, 'IN_PROGRESS', false, 'CODE-DEVOPS'),
        (sess_4_id, course_flutter_id, prof_martin_id, class_dsi31_id, 'Lab Mobile A-102', 4, '14:00:00', '15:30:00', CURRENT_DATE + INTERVAL '2 days', 'SCHEDULED', false, 'CODE-NEXT')
    ON CONFLICT (id) DO NOTHING;

    -- 6. Feuilles de Présence
    -- Séance 1 (Flutter - Validée)
    INSERT INTO public.attendance_records (session_id, student_id, status, declared_by, teacher_validated, validated_at, validated_by_teacher_id)
    VALUES 
        (sess_1_id, std_hajer_id, 'PRESENT', 'TEACHER', true, now(), prof_martin_id),
        (sess_1_id, std_karim_id, 'LATE', 'TEACHER', true, now(), prof_martin_id),
        (sess_1_id, std_sarah_id, 'PRESENT', 'TEACHER', true, now(), prof_martin_id),
        (sess_1_id, std_thomas_id, 'PRESENT', 'TEACHER', true, now(), prof_martin_id)
    ON CONFLICT (session_id, student_id) DO NOTHING;

    -- Séance 2 (BDD - Validée avec Absence Hajer contestée)
    INSERT INTO public.attendance_records (id, session_id, student_id, status, declared_by, teacher_validated, validated_at, validated_by_teacher_id, notes)
    VALUES 
        (att_hajer_bdd_id, sess_2_id, std_hajer_id, 'ABSENT', 'TEACHER', true, now(), prof_benali_id, 'Non vue lors du passage au tableau'),
        (gen_random_uuid(), sess_2_id, std_karim_id, 'ABSENT', 'TEACHER', true, now(), prof_benali_id, 'Absence non annoncée'),
        (gen_random_uuid(), sess_2_id, std_sarah_id, 'PRESENT', 'TEACHER', true, now(), prof_benali_id, ''),
        (gen_random_uuid(), sess_2_id, std_thomas_id, 'PRESENT', 'TEACHER', true, now(), prof_benali_id, '')
    ON CONFLICT (session_id, student_id) DO NOTHING;

    -- 7. Réclamations (RF-14, RF-15, RF-25, RF-31, RF-32)
    -- Réclamation 1 : Hajer conteste l'absence en BDD (Niveau Enseignant)
    INSERT INTO public.absence_claims (attendance_id, student_id, session_id, reason, proof_document_url, status, teacher_comment)
    VALUES (
        att_hajer_bdd_id, std_hajer_id, sess_2_id,
        'Présente au 2ème rang, travail de groupe rendu sur GitHub à 11h35. Sarah et Karim peuvent témoigner.',
        'https://storage.institut.edu/justifs/rendu_github_hajer.pdf',
        'PENDING_TEACHER',
        'En cours de contre-vérification avec l''historique des commits GitHub'
    ) ON CONFLICT (attendance_id) DO NOTHING;

    -- 8. Journal d'Audit initial (RF-45)
    INSERT INTO public.audit_logs (user_id, user_name, user_role, action, target_type, target_id, details)
    VALUES 
        (dir_id, 'Dr. Philippe Dubois', 'director', 'INSTITUTION_POLICY_CONFIG', 'POLICY', 'SYSTEM', 'Configuration des seuils 2026-2027 : 3 absences = alerte, 5 absences = élimination'),
        (prof_martin_id, 'Prof. Alexandre Martin', 'teacher', 'ROLL_CALL_VALIDATED', 'SESSION', sess_1_id::text, 'Validation officielle de l''appel Flutter (3 Présents, 1 Retard)'),
        (prof_benali_id, 'Dr. Amina Ben Ali', 'teacher', 'ROLL_CALL_VALIDATED', 'SESSION', sess_2_id::text, 'Clôture de la séance BDD Avancées'),
        (std_hajer_id, 'Hajer Bahri', 'student', 'CLAIM_SUBMITTED', 'CLAIM', att_hajer_bdd_id::text, 'Dépôt d''une contestation motivée pour la séance BDD');

    -- 9. Notifications initiales
    INSERT INTO public.notifications (user_id, title, message, type)
    VALUES 
        (std_hajer_id, 'Absence notifiée', 'Une absence a été enregistrée pour le cours de BDD Avancées.', 'ABSENCE_RECORDED'),
        (prof_benali_id, 'Nouvelle réclamation', 'Hajer Bahri a déposé une contestation pour le cours de BDD.', 'CLAIM_UPDATE'),
        (dir_id, 'Seuil d''alerte assiduité', 'L''étudiant Karim Mansour approche du seuil critique d''élimination.', 'THRESHOLD_ALERT');

END $$;
