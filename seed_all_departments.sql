-- Script SQL à exécuter dans Supabase SQL Editor
-- Ajoute des classes, séances et présences réelles pour GE, GM, GC et SEG

-- 1. Classes pour GE, GM, GC, SEG (en utilisant les IDs existants de sectors)
INSERT INTO classes (id, name, level, sector_id, year)
SELECT 'b2000000-0000-0000-0000-000000000001', 'GE21', 'Licence 2 - GE', id, '2026-2027' FROM sectors WHERE code = 'GE' LIMIT 1
ON CONFLICT DO NOTHING;

INSERT INTO classes (id, name, level, sector_id, year)
SELECT 'b3000000-0000-0000-0000-000000000001', 'GM21', 'Licence 2 - GM', id, '2026-2027' FROM sectors WHERE code = 'GM' LIMIT 1
ON CONFLICT DO NOTHING;

INSERT INTO classes (id, name, level, sector_id, year)
SELECT 'b4000000-0000-0000-0000-000000000001', 'GC21', 'Licence 2 - GC', id, '2026-2027' FROM sectors WHERE code = 'GC' LIMIT 1
ON CONFLICT DO NOTHING;

INSERT INTO classes (id, name, level, sector_id, year)
SELECT 'b5000000-0000-0000-0000-000000000001', 'SEG21', 'Licence 2 - SEG', id, '2026-2027' FROM sectors WHERE code = 'SEG' LIMIT 1
ON CONFLICT DO NOTHING;
