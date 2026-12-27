-- ============================================================
-- DONNÉES DE TEST : HorseBall Tour et HorseBall Cup (saison 2027)
-- ============================================================
-- Source : classeur « Horseball Tour & Horseball Cup » (données fictives).
-- À exécuter après lang.sql, system.sql, user.sql, zone.sql et sport.sql.
-- Ré-exécutable : ON CONFLICT sur les codes, aucun doublon ; le statut
-- n'est pas réécrit lors d'une ré-exécution (choix de l'admin conservé).
-- Toutes les données sont créées en statut valide (1).
--
-- Contenu (complété objet par objet) :
--   1. Clubs, sections HorseBall et équipes (16)


-- ============================================================
-- 1. CLUBS (un club par équipe du classeur)
--    Code = code équipe du classeur en minuscules ; pays converti en ISO 2 lettres.
-- ============================================================

INSERT INTO t_sport_club (code, name, acronym, country_code, city_name, status_id) VALUES
('msq', 'Les Mousquetaires', 'MSQ', 'FR', 'Paris', 1),
('fur', 'Furia Roja HB', 'FUR', 'ES', 'Madrid', 1),
('azz', 'Azzurri Cavalleria', 'AZZ', 'IT', 'Roma', 1),
('lus', 'Lusitano HB', 'LUS', 'PT', 'Lisboa', 1),
('ddo', 'Diables d''Or HB', 'DDO', 'BE', 'Bruxelles', 1),
('rln', 'Royal Lancers', 'RLN', 'GB', 'London', 1),
('lip', 'Lipizzaner Wien', 'LIP', 'AT', 'Wien', 1),
('ork', 'Oranje Knights', 'ORK', 'NL', 'Amsterdam', 1),
('pmp', 'Pampa Riders', 'PMP', 'AR', 'Buenos Aires', 1),
('mpm', 'Maple Mustangs', 'MPM', 'CA', 'Toronto', 1),
('cel', 'Celeste Gauchos', 'CEL', 'UY', 'Montevideo', 1),
('stn', 'Steppe Nomads', 'STN', 'KG', 'Bishkek', 1),
('smr', 'Samurai Riders', 'SMR', 'JP', 'Tokyo', 1),
('cdn', 'Cóndores Andinos', 'CDN', 'CL', 'Santiago', 1),
('azt', 'Azteca Charros', 'AZT', 'MX', 'Ciudad de México', 1),
('otb', 'Outback Brumbies', 'OTB', 'AU', 'Sydney', 1)
ON CONFLICT (code) DO UPDATE SET
    name         = EXCLUDED.name,
    acronym      = EXCLUDED.acronym,
    country_code = EXCLUDED.country_code,
    city_name    = EXCLUDED.city_name;


-- ============================================================
-- 2. SECTIONS (lien club ↔ sport HorseBall)
--    Même règle que l'application : code = <club>-<sport>, nom = <club> <sport>.
-- ============================================================

INSERT INTO t_sport_section (club_id, sport_id, code, name, status_id)
SELECT c.id, s.id, c.code || '-' || s.code, c.name || ' ' || s.name, 1
FROM t_sport_club c
JOIN t_sport_sport s ON s.code = 'horseball'
WHERE c.code IN ('msq', 'fur', 'azz', 'lus', 'ddo', 'rln', 'lip', 'ork', 'pmp', 'mpm', 'cel', 'stn', 'smr', 'cdn', 'azt', 'otb')
ON CONFLICT (club_id, sport_id) DO UPDATE SET name = EXCLUDED.name;


-- ============================================================
-- 3. ÉQUIPES (une équipe par section, inscrite ensuite aux compétitions)
--    Code et nom identiques au club.
-- ============================================================

INSERT INTO t_sport_team (section_id, code, name, short_name, gender, category, level, status_id)
SELECT sec.id, c.code, c.name, c.acronym, 'M', 'Senior', 'International', 1
FROM t_sport_club c
JOIN t_sport_section sec ON sec.club_id = c.id
JOIN t_sport_sport s ON s.id = sec.sport_id AND s.code = 'horseball'
WHERE c.code IN ('msq', 'fur', 'azz', 'lus', 'ddo', 'rln', 'lip', 'ork', 'pmp', 'mpm', 'cel', 'stn', 'smr', 'cdn', 'azt', 'otb')
ON CONFLICT (code) DO UPDATE SET
    section_id = EXCLUDED.section_id,
    name       = EXCLUDED.name,
    short_name = EXCLUDED.short_name;
