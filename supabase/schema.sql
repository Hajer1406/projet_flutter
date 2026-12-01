-- ====================================================================
-- KLASSTRACK - PLATEFORME DE GESTION DES ABSENCES (SUPABASE POSTGRESQL SCHEMA)
-- ====================================================================
-- Ce script configure l'intégralité du schéma PostgreSQL, les types ENUM,
-- les tables avec contraintes relationnelles, le Row Level Security (RLS),
-- les politiques d'accès strictes, les fonctions PL/pgSQL et les déclencheurs (triggers).
-- ====================================================================

-- 1. EXTENSIONS
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 2. TABLES FONDAMENTALES

-- A. Départements / Filières
CREATE TABLE IF NOT EXISTS public.departments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code TEXT UNIQUE NOT NULL,
    name TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- B. Classes & Groupes (ex: DSI 31, DSI 21)
CREATE TABLE IF NOT EXISTS public.class_groups (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code TEXT UNIQUE NOT NULL,
    name TEXT NOT NULL,
    department_id UUID REFERENCES public.departments(id) ON DELETE SET NULL,
    academic_year TEXT NOT NULL DEFAULT '2026-2027',
    created_at TIMESTAMPTZ DEFAULT now()
);

-- C. Profils Utilisateurs (Lié à auth.users de Supabase)
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT UNIQUE NOT NULL,
    full_name TEXT NOT NULL,
    role TEXT NOT NULL CHECK (role IN ('student', 'teacher', 'director')),
    avatar_url TEXT,
    phone TEXT,
    department TEXT DEFAULT 'Informatique',
    class_group_id UUID REFERENCES public.class_groups(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now()
);

-- D. Matières / Modules de Cours
CREATE TABLE IF NOT EXISTS public.courses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code TEXT UNIQUE NOT NULL,
    name TEXT NOT NULL,
    department_id UUID REFERENCES public.departments(id) ON DELETE SET NULL,
    default_teacher_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    color_hex TEXT DEFAULT '#2563EB',
    credits INT DEFAULT 3,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- E. Emploi du Temps / Séances de Cours
CREATE TABLE IF NOT EXISTS public.timetable_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    course_id UUID NOT NULL REFERENCES public.courses(id) ON DELETE CASCADE,
    teacher_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    class_group_id UUID NOT NULL REFERENCES public.class_groups(id) ON DELETE CASCADE,
    room TEXT NOT NULL,
    day_of_week INT NOT NULL CHECK (day_of_week BETWEEN 1 AND 7), -- 1: Lundi, 5: Vendredi
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    session_date DATE NOT NULL,
    status TEXT NOT NULL DEFAULT 'SCHEDULED' CHECK (status IN ('SCHEDULED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED')),
    is_validated BOOLEAN DEFAULT false,
    session_code TEXT,
    checkin_window_minutes INT DEFAULT 15,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- F. Enregistrements d'Assiduité (Feuille d'Appel)
CREATE TABLE IF NOT EXISTS public.attendance_records (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    session_id UUID NOT NULL REFERENCES public.timetable_sessions(id) ON DELETE CASCADE,
    student_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    status TEXT NOT NULL DEFAULT 'PRESENT' CHECK (status IN ('PRESENT', 'ABSENT', 'LATE', 'EXCUSED')),
    declared_by TEXT NOT NULL DEFAULT 'NONE' CHECK (declared_by IN ('NONE', 'STUDENT', 'TEACHER', 'DIRECTOR')),
    self_declared_at TIMESTAMPTZ,
    teacher_validated BOOLEAN DEFAULT false,
    validated_at TIMESTAMPTZ,
    validated_by_teacher_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    correction_reason TEXT,
    notes TEXT,
    is_deleted BOOLEAN DEFAULT false, -- RG-46: suppression logique uniquement
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now(),
    UNIQUE (session_id, student_id)
);

-- G. Réclamations & Contestations d'Absence
CREATE TABLE IF NOT EXISTS public.absence_claims (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    attendance_id UUID NOT NULL REFERENCES public.attendance_records(id) ON DELETE CASCADE,
    student_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    session_id UUID NOT NULL REFERENCES public.timetable_sessions(id) ON DELETE CASCADE,
    reason TEXT NOT NULL,
    proof_document_url TEXT,
    status TEXT NOT NULL DEFAULT 'PENDING_TEACHER' CHECK (status IN ('PENDING_TEACHER', 'PENDING_DIRECTOR', 'APPROVED', 'REJECTED')),
    teacher_comment TEXT,
    teacher_decision_at TIMESTAMPTZ,
    director_comment TEXT,
    director_decision_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now(),
    UNIQUE (attendance_id) -- RG-05: une seule réclamation active par absence
);

-- H. Notifications Temps Réel (Supabase Realtime)
CREATE TABLE IF NOT EXISTS public.notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    type TEXT NOT NULL, -- 'ABSENCE_RECORDED', 'CLAIM_UPDATE', 'ESCALATION', 'THRESHOLD_ALERT'
    read BOOLEAN DEFAULT false,
    data JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- I. Journal d'Audit Immuable (Audit Trail RG-08, RF-45, RF-46)
CREATE TABLE IF NOT EXISTS public.audit_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    user_name TEXT NOT NULL,
    user_role TEXT NOT NULL,
    action TEXT NOT NULL,
    target_type TEXT NOT NULL,
    target_id TEXT,
    old_values JSONB,
    new_values JSONB,
    details TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- J. Paramètres Institutionnels (RG-07, RF-33)
CREATE TABLE IF NOT EXISTS public.institution_settings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    warning_threshold INT NOT NULL DEFAULT 3,
    elimination_threshold INT NOT NULL DEFAULT 5,
    claim_deadline_hours INT NOT NULL DEFAULT 72,
    checkin_window_minutes INT NOT NULL DEFAULT 15,
    updated_at TIMESTAMPTZ DEFAULT now()
);

-- ====================================================================
-- 3. INDEX DE PERFORMANCE (chargement emploi du temps < 2s)
-- ====================================================================
CREATE INDEX IF NOT EXISTS idx_sessions_date ON public.timetable_sessions(session_date);
CREATE INDEX IF NOT EXISTS idx_sessions_teacher ON public.timetable_sessions(teacher_id);
CREATE INDEX IF NOT EXISTS idx_sessions_class ON public.timetable_sessions(class_group_id);
CREATE INDEX IF NOT EXISTS idx_att_student ON public.attendance_records(student_id);
CREATE INDEX IF NOT EXISTS idx_att_session ON public.attendance_records(session_id);
CREATE INDEX IF NOT EXISTS idx_claims_student ON public.absence_claims(student_id);
CREATE INDEX IF NOT EXISTS idx_claims_status ON public.absence_claims(status);
CREATE INDEX IF NOT EXISTS idx_notif_user ON public.notifications(user_id, read);
CREATE INDEX IF NOT EXISTS idx_audit_time ON public.audit_logs(created_at DESC);

-- ====================================================================
-- 4. ROW LEVEL SECURITY (RLS) - RF-05, RG-01, RG-02
-- ====================================================================
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.departments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.class_groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.courses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.timetable_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attendance_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.absence_claims ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.institution_settings ENABLE ROW LEVEL SECURITY;

-- Helper function pour récupérer le rôle de l'utilisateur connecté
CREATE OR REPLACE FUNCTION public.current_user_role()
RETURNS TEXT AS $$
    SELECT role FROM public.profiles WHERE id = auth.uid();
$$ LANGUAGE sql STABLE SECURITY DEFINER;

-- Politiques Profiles
CREATE POLICY "Les utilisateurs peuvent voir leur profil et collègues"
ON public.profiles FOR SELECT TO authenticated
USING (true);

CREATE POLICY "Les utilisateurs modifient leur propre profil"
ON public.profiles FOR UPDATE TO authenticated
USING (auth.uid() = id);

-- Politiques Emploi du Temps
CREATE POLICY "Lecture des séances selon appartenance ou rôle"
ON public.timetable_sessions FOR SELECT TO authenticated
USING (
    public.current_user_role() = 'director'
    OR teacher_id = auth.uid()
    OR class_group_id = (SELECT class_group_id FROM public.profiles WHERE id = auth.uid())
);

CREATE POLICY "Enseignants et Directeurs gèrent les séances"
ON public.timetable_sessions FOR UPDATE TO authenticated
USING (
    public.current_user_role() = 'director'
    OR (public.current_user_role() = 'teacher' AND teacher_id = auth.uid())
);

-- Politiques Attendance Records
CREATE POLICY "Étudiants voient leur assiduité, Profs et Dir voient tout pertinent"
ON public.attendance_records FOR SELECT TO authenticated
USING (
    student_id = auth.uid()
    OR public.current_user_role() = 'director'
    OR (
        public.current_user_role() = 'teacher'
        AND session_id IN (SELECT id FROM public.timetable_sessions WHERE teacher_id = auth.uid())
    )
);

CREATE POLICY "Étudiant auto-émargement sur sa propre fiche"
ON public.attendance_records FOR UPDATE TO authenticated
USING (student_id = auth.uid() AND declared_by = 'STUDENT')
WITH CHECK (student_id = auth.uid());

CREATE POLICY "Enseignant contrôle et valide l'appel de ses séances"
ON public.attendance_records FOR ALL TO authenticated
USING (
    public.current_user_role() = 'director'
    OR (
        public.current_user_role() = 'teacher'
        AND session_id IN (SELECT id FROM public.timetable_sessions WHERE teacher_id = auth.uid())
    )
);

-- Politiques Réclamations
CREATE POLICY "Étudiant gère ses réclamations"
ON public.absence_claims FOR SELECT TO authenticated
USING (
    student_id = auth.uid()
    OR public.current_user_role() = 'director'
    OR (
        public.current_user_role() = 'teacher'
        AND session_id IN (SELECT id FROM public.timetable_sessions WHERE teacher_id = auth.uid())
    )
);

CREATE POLICY "Étudiant soumet une réclamation"
ON public.absence_claims FOR INSERT TO authenticated
WITH CHECK (student_id = auth.uid());

CREATE POLICY "Enseignant et Directeur statuent sur les réclamations"
ON public.absence_claims FOR UPDATE TO authenticated
USING (
    public.current_user_role() = 'director'
    OR (
        public.current_user_role() = 'teacher'
        AND session_id IN (SELECT id FROM public.timetable_sessions WHERE teacher_id = auth.uid())
    )
);

-- Politiques Notifications
CREATE POLICY "Utilisateur accède uniquement à ses notifications"
ON public.notifications FOR ALL TO authenticated
USING (user_id = auth.uid());

-- Politiques Audit Logs
CREATE POLICY "Seul le Directeur consulte le journal d'audit"
ON public.audit_logs FOR SELECT TO authenticated
USING (public.current_user_role() = 'director');

CREATE POLICY "Insertion autorisée pour la traçabilité"
ON public.audit_logs FOR INSERT TO authenticated
WITH CHECK (true);

-- Politiques Institution Settings
CREATE POLICY "Lecture des réglages pour tous les connectés"
ON public.institution_settings FOR SELECT TO authenticated
USING (true);

CREATE POLICY "Modification des réglages réservée à la Direction"
ON public.institution_settings FOR ALL TO authenticated
USING (public.current_user_role() = 'director');

-- ====================================================================
-- 5. FONCTIONS AUTOMATIQUES & DÉCLENCHEURS (TRIGGERS)
-- ====================================================================

-- Trigger de création automatique de profil lors du Signup Supabase Auth
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, email, full_name, role, avatar_url)
    VALUES (
        new.id,
        new.email,
        COALESCE(new.raw_user_meta_data->>'full_name', split_part(new.email, '@', 1)),
        COALESCE(new.raw_user_meta_data->>'role', 'student'),
        new.raw_user_meta_data->>'avatar_url'
    );
    RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Trigger automatique d'Audit lors de la validation ou correction d'appel
CREATE OR REPLACE FUNCTION public.audit_attendance_changes()
RETURNS TRIGGER AS $$
DECLARE
    v_user_name TEXT := 'Système';
    v_user_role TEXT := 'system';
BEGIN
    IF auth.uid() IS NOT NULL THEN
        SELECT full_name, role INTO v_user_name, v_user_role
        FROM public.profiles WHERE id = auth.uid();
    END IF;

    IF (TG_OP = 'UPDATE') THEN
        IF (OLD.status <> NEW.status) OR (OLD.teacher_validated <> NEW.teacher_validated) THEN
            INSERT INTO public.audit_logs (
                user_id, user_name, user_role, action, target_type, target_id,
                old_values, new_values, details
            ) VALUES (
                auth.uid(), COALESCE(v_user_name, 'Utilisateur'), COALESCE(v_user_role, 'teacher'),
                CASE WHEN NEW.teacher_validated AND NOT OLD.teacher_validated THEN 'VALIDATE_ROLL_CALL' ELSE 'UPDATE_ATTENDANCE' END,
                'ATTENDANCE', NEW.id::text,
                jsonb_build_object('status', OLD.status, 'validated', OLD.teacher_validated),
                jsonb_build_object('status', NEW.status, 'validated', NEW.teacher_validated, 'reason', NEW.correction_reason),
                format('Statut d''assiduité modifié de %s à %s pour l''enregistrement %s', OLD.status, NEW.status, NEW.id)
            );
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trg_audit_attendance ON public.attendance_records;
CREATE TRIGGER trg_audit_attendance
    AFTER UPDATE ON public.attendance_records
    FOR EACH ROW EXECUTE FUNCTION public.audit_attendance_changes();
