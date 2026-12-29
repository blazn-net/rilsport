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
--   1 à 3. Clubs, sections HorseBall et équipes (16)
--   4. Personnes : joueurs (112) et arbitres (16)
--   5 à 8. Compétitions RIL HorseBall Tour et Cup 2027 : éditions, phases, groupes, journées, inscriptions
--   9. Matchs (72), arbitres, compositions et événements


-- ============================================================
-- 0. CONFIGURATION propre à ces données (absente de sport.sql)
-- ============================================================

INSERT INTO t_sport_season (code, name, date_start, date_end, status_id) VALUES
('2027', 'Saison 2027', '2027-01-01', '2027-12-31', 1)
ON CONFLICT (code) DO NOTHING;

INSERT INTO t_sport_text_key (text_code) VALUES
('COMPETITION_TYPE_CUP'), ('COMPETITION_TYPE_TOURNAMENT')
ON CONFLICT (text_code) DO NOTHING;

INSERT INTO t_sport_text (text_code, lang_code, text_label) VALUES
('COMPETITION_TYPE_CUP',        'fr', 'Coupe'),
('COMPETITION_TYPE_CUP',        'en', 'Cup'),
('COMPETITION_TYPE_CUP',        'es', 'Copa'),
('COMPETITION_TYPE_TOURNAMENT', 'fr', 'Tournoi'),
('COMPETITION_TYPE_TOURNAMENT', 'en', 'Tournament'),
('COMPETITION_TYPE_TOURNAMENT', 'es', 'Torneo')
ON CONFLICT (text_code, lang_code) DO NOTHING;

INSERT INTO t_sport_competition_type (code, text_code) VALUES
('cup',        'COMPETITION_TYPE_CUP'),
('tournament', 'COMPETITION_TYPE_TOURNAMENT')
ON CONFLICT (code) DO NOTHING;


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

INSERT INTO t_sport_team (section_id, code, name, short_name, gender, category_id, level, status_id)
SELECT sec.id, c.code, c.name, c.acronym, 'M', (SELECT id FROM t_sport_category WHERE code = 'senior_mixed'), 'International', 1
FROM t_sport_club c
JOIN t_sport_section sec ON sec.club_id = c.id
JOIN t_sport_sport s ON s.id = sec.sport_id AND s.code = 'horseball'
WHERE c.code IN ('msq', 'fur', 'azz', 'lus', 'ddo', 'rln', 'lip', 'ork', 'pmp', 'mpm', 'cel', 'stn', 'smr', 'cdn', 'azt', 'otb')
ON CONFLICT (code) DO UPDATE SET
    section_id = EXCLUDED.section_id,
    name       = EXCLUDED.name,
    short_name = EXCLUDED.short_name;


-- ============================================================
-- 4. PERSONNES : 112 joueurs et 16 arbitres
--    Code = id_joueur / Code Arbitre du classeur en minuscules.
--    Nationalité = code pays ISO 2 lettres (converti depuis le code CIO du classeur).
--    Genre déduit du prénom (données fictives) ; NULL si prénom ambigu (Charlie, Riley, Ren, Sora, Yuki).
--    Numéro, capitaine et cheval : dans les compositions (bloc 9). Effectif et niveau d'arbitre : pas encore de table (backlog point 20).
-- ============================================================

INSERT INTO t_sport_person (code, first_name, last_name, gender, birth_date, nationality, role_code, status_id) VALUES
-- Joueurs
('msq-01' , 'Lucas'     , 'Moreau'      , 'M' , NULL, 'FR', 'player' , 1),
('msq-02' , 'Antoine'   , 'Lefèvre'     , 'M' , NULL, 'FR', 'player' , 1),
('msq-04' , 'Maxime'    , 'Bernard'     , 'M' , NULL, 'FR', 'player' , 1),
('msq-05' , 'Julien'    , 'Garnier'     , 'M' , NULL, 'FR', 'player' , 1),
('msq-06' , 'Baptiste'  , 'Girard'      , 'M' , NULL, 'FR', 'player' , 1),
('msq-07' , 'Thomas'    , 'Chevalier'   , 'M' , NULL, 'FR', 'player' , 1),
('msq-08' , 'Hugo'      , 'Laurent'     , 'M' , NULL, 'FR', 'player' , 1),
('msq-09' , 'Clément'   , 'Mercier'     , 'M' , NULL, 'FR', 'player' , 1),
('fur-01' , 'Carlos'    , 'Méndez'      , 'M' , NULL, 'ES', 'player' , 1),
('fur-03' , 'Javier'    , 'Ruiz'        , 'M' , NULL, 'ES', 'player' , 1),
('fur-04' , 'Alejandro' , 'Navarro'     , 'M' , NULL, 'ES', 'player' , 1),
('fur-05' , 'Pablo'     , 'Serrano'     , 'M' , NULL, 'ES', 'player' , 1),
('fur-06' , 'Diego'     , 'Ortega'      , 'M' , NULL, 'ES', 'player' , 1),
('fur-07' , 'Álvaro'    , 'Molina'      , 'M' , NULL, 'ES', 'player' , 1),
('fur-08' , 'Mateo'     , 'Delgado'     , 'M' , NULL, 'ES', 'player' , 1),
('fur-09' , 'Sergio'    , 'Castro'      , 'M' , NULL, 'ES', 'player' , 1),
('azz-01' , 'Lorenzo'   , 'Conti'       , 'M' , NULL, 'IT', 'player' , 1),
('azz-02' , 'Matteo'    , 'Ferri'       , 'M' , NULL, 'IT', 'player' , 1),
('azz-03' , 'Marco'     , 'Lombardi'    , 'M' , NULL, 'IT', 'player' , 1),
('azz-05' , 'Davide'    , 'Moretti'     , 'M' , NULL, 'IT', 'player' , 1),
('azz-07' , 'Alessandro', 'Greco'       , 'M' , NULL, 'IT', 'player' , 1),
('azz-08' , 'Luca'      , 'Rizzo'       , 'M' , NULL, 'IT', 'player' , 1),
('azz-09' , 'Gabriele'  , 'Esposito'    , 'M' , NULL, 'IT', 'player' , 1),
('lus-02' , 'João'      , 'Silva'       , 'M' , NULL, 'PT', 'player' , 1),
('lus-03' , 'Tiago'     , 'Santos'      , 'M' , NULL, 'PT', 'player' , 1),
('lus-04' , 'Diogo'     , 'Ferreira'    , 'M' , NULL, 'PT', 'player' , 1),
('lus-05' , 'Miguel'    , 'Costa'       , 'M' , NULL, 'PT', 'player' , 1),
('lus-06' , 'Pedro'     , 'Almeida'     , 'M' , NULL, 'PT', 'player' , 1),
('lus-08' , 'Rafael'    , 'Rodrigues'   , 'M' , NULL, 'PT', 'player' , 1),
('lus-09' , 'Duarte'    , 'Oliveira'    , 'M' , NULL, 'PT', 'player' , 1),
('ddo-01' , 'Nicolas'   , 'Peeters'     , 'M' , NULL, 'BE', 'player' , 1),
('ddo-02' , 'Thibault'  , 'Janssens'    , 'M' , NULL, 'BE', 'player' , 1),
('ddo-03' , 'Laurent'   , 'Maes'        , 'M' , NULL, 'BE', 'player' , 1),
('ddo-04' , 'Benoît'    , 'Dubois'      , 'M' , NULL, 'BE', 'player' , 1),
('ddo-06' , 'Romain'    , 'Mertens'     , 'M' , NULL, 'BE', 'player' , 1),
('ddo-07' , 'Simon'     , 'Willems'     , 'M' , NULL, 'BE', 'player' , 1),
('ddo-08' , 'Maxime'    , 'Claes'       , 'M' , NULL, 'BE', 'player' , 1),
('ddo-09' , 'Arthur'    , 'Vermeulen'   , 'M' , NULL, 'BE', 'player' , 1),
('rln-01' , 'Oliver'    , 'Bennett'     , 'M' , NULL, 'GB', 'player' , 1),
('rln-02' , 'Harry'     , 'Clarke'      , 'M' , NULL, 'GB', 'player' , 1),
('rln-04' , 'George'    , 'Wright'      , 'M' , NULL, 'GB', 'player' , 1),
('rln-05' , 'James'     , 'Turner'      , 'M' , NULL, 'GB', 'player' , 1),
('rln-06' , 'William'   , 'Hughes'      , 'M' , NULL, 'GB', 'player' , 1),
('rln-08' , 'Edward'    , 'Foster'      , 'M' , NULL, 'GB', 'player' , 1),
('rln-09' , 'Charlie'   , 'Davies'      , NULL, NULL, 'GB', 'player' , 1),
('lip-01' , 'Lukas'     , 'Gruber'      , 'M' , NULL, 'AT', 'player' , 1),
('lip-03' , 'Stefan'    , 'Huber'       , 'M' , NULL, 'AT', 'player' , 1),
('lip-04' , 'Maximilian', 'Bauer'       , 'M' , NULL, 'AT', 'player' , 1),
('lip-06' , 'Tobias'    , 'Wagner'      , 'M' , NULL, 'AT', 'player' , 1),
('lip-07' , 'Felix'     , 'Pichler'     , 'M' , NULL, 'AT', 'player' , 1),
('lip-09' , 'Jakob'     , 'Steiner'     , 'M' , NULL, 'AT', 'player' , 1),
('ork-01' , 'Daan'      , 'de Vries'    , 'M' , NULL, 'NL', 'player' , 1),
('ork-02' , 'Bram'      , 'Jansen'      , 'M' , NULL, 'NL', 'player' , 1),
('ork-03' , 'Thijs'     , 'van Dijk'    , 'M' , NULL, 'NL', 'player' , 1),
('ork-05' , 'Luuk'      , 'Bakker'      , 'M' , NULL, 'NL', 'player' , 1),
('ork-07' , 'Sander'    , 'Visser'      , 'M' , NULL, 'NL', 'player' , 1),
('ork-08' , 'Joris'     , 'Smit'        , 'M' , NULL, 'NL', 'player' , 1),
('ork-09' , 'Stijn'     , 'van der Berg', 'M' , NULL, 'NL', 'player' , 1),
('pmp-01' , 'Mateo'     , 'González'    , 'M' , NULL, 'AR', 'player' , 1),
('pmp-02' , 'Santiago'  , 'Rodríguez'   , 'M' , NULL, 'AR', 'player' , 1),
('pmp-03' , 'Bautista'  , 'Fernández'   , 'M' , NULL, 'AR', 'player' , 1),
('pmp-04' , 'Nicolás'   , 'López'       , 'M' , NULL, 'AR', 'player' , 1),
('pmp-05' , 'Tomás'     , 'Martínez'    , 'M' , NULL, 'AR', 'player' , 1),
('pmp-07' , 'Joaquín'   , 'Gómez'       , 'M' , NULL, 'AR', 'player' , 1),
('pmp-08' , 'Ignacio'   , 'Díaz'        , 'M' , NULL, 'AR', 'player' , 1),
('pmp-09' , 'Facundo'   , 'Álvarez'     , 'M' , NULL, 'AR', 'player' , 1),
('mpm-01' , 'Liam'      , 'Tremblay'    , 'M' , NULL, 'CA', 'player' , 1),
('mpm-02' , 'Noah'      , 'Gagnon'      , 'M' , NULL, 'CA', 'player' , 1),
('mpm-04' , 'Ethan'     , 'Roy'         , 'M' , NULL, 'CA', 'player' , 1),
('mpm-05' , 'Lucas'     , 'Bouchard'    , 'M' , NULL, 'CA', 'player' , 1),
('mpm-06' , 'Owen'      , 'Côté'        , 'M' , NULL, 'CA', 'player' , 1),
('mpm-07' , 'Logan'     , 'Leblanc'     , 'M' , NULL, 'CA', 'player' , 1),
('mpm-09' , 'Nathan'    , 'Pelletier'   , 'M' , NULL, 'CA', 'player' , 1),
('cel-01' , 'Federico'  , 'Silva'       , 'M' , NULL, 'UY', 'player' , 1),
('cel-02' , 'Rodrigo'   , 'Pereira'     , 'M' , NULL, 'UY', 'player' , 1),
('cel-04' , 'Martín'    , 'Bentancur'   , 'M' , NULL, 'UY', 'player' , 1),
('cel-06' , 'Ignacio'   , 'Suárez'      , 'M' , NULL, 'UY', 'player' , 1),
('cel-08' , 'Agustín'   , 'Núñez'       , 'M' , NULL, 'UY', 'player' , 1),
('cel-09' , 'Bruno'     , 'Cabrera'     , 'M' , NULL, 'UY', 'player' , 1),
('stn-02' , 'Nurlan'    , 'Toktogulov'  , 'M' , NULL, 'KG', 'player' , 1),
('stn-03' , 'Azamat'    , 'Sydykov'     , 'M' , NULL, 'KG', 'player' , 1),
('stn-05' , 'Bekzat'    , 'Imanbekov'   , 'M' , NULL, 'KG', 'player' , 1),
('stn-06' , 'Erlan'     , 'Alimov'      , 'M' , NULL, 'KG', 'player' , 1),
('stn-07' , 'Timur'     , 'Kadyrov'     , 'M' , NULL, 'KG', 'player' , 1),
('stn-09' , 'Daniyar'   , 'Osmonov'     , 'M' , NULL, 'KG', 'player' , 1),
('smr-01' , 'Kenji'     , 'Takahashi'   , 'M' , NULL, 'JP', 'player' , 1),
('smr-02' , 'Haruto'    , 'Sato'        , 'M' , NULL, 'JP', 'player' , 1),
('smr-03' , 'Ren'       , 'Suzuki'      , NULL, NULL, 'JP', 'player' , 1),
('smr-05' , 'Yuto'      , 'Tanaka'      , 'M' , NULL, 'JP', 'player' , 1),
('smr-06' , 'Kaito'     , 'Watanabe'    , 'M' , NULL, 'JP', 'player' , 1),
('smr-08' , 'Sora'      , 'Ito'         , NULL, NULL, 'JP', 'player' , 1),
('smr-09' , 'Daiki'     , 'Nakamura'    , 'M' , NULL, 'JP', 'player' , 1),
('cdn-01' , 'Matías'    , 'Rojas'       , 'M' , NULL, 'CL', 'player' , 1),
('cdn-03' , 'Benjamín'  , 'Muñoz'       , 'M' , NULL, 'CL', 'player' , 1),
('cdn-04' , 'Vicente'   , 'Soto'        , 'M' , NULL, 'CL', 'player' , 1),
('cdn-05' , 'Cristóbal' , 'Contreras'   , 'M' , NULL, 'CL', 'player' , 1),
('cdn-07' , 'Felipe'    , 'Sepúlveda'   , 'M' , NULL, 'CL', 'player' , 1),
('cdn-09' , 'Diego'     , 'Morales'     , 'M' , NULL, 'CL', 'player' , 1),
('azt-01' , 'Emiliano'  , 'Hernández'   , 'M' , NULL, 'MX', 'player' , 1),
('azt-02' , 'Sebastián' , 'García'      , 'M' , NULL, 'MX', 'player' , 1),
('azt-04' , 'Leonardo'  , 'Ramírez'     , 'M' , NULL, 'MX', 'player' , 1),
('azt-06' , 'Diego'     , 'Sánchez'     , 'M' , NULL, 'MX', 'player' , 1),
('azt-07' , 'Mateo'     , 'Cruz'        , 'M' , NULL, 'MX', 'player' , 1),
('azt-08' , 'Andrés'    , 'Mendoza'     , 'M' , NULL, 'MX', 'player' , 1),
('otb-01' , 'Jack'      , 'Mitchell'    , 'M' , NULL, 'AU', 'player' , 1),
('otb-02' , 'Oliver'    , 'Campbell'    , 'M' , NULL, 'AU', 'player' , 1),
('otb-03' , 'Charlie'   , 'Stewart'     , NULL, NULL, 'AU', 'player' , 1),
('otb-04' , 'Lachlan'   , 'Kelly'       , 'M' , NULL, 'AU', 'player' , 1),
('otb-05' , 'Archie'    , 'Ryan'        , 'M' , NULL, 'AU', 'player' , 1),
('otb-06' , 'Cooper'    , 'Byrne'       , 'M' , NULL, 'AU', 'player' , 1),
('otb-08' , 'Liam'      , 'Murphy'      , 'M' , NULL, 'AU', 'player' , 1),
('otb-09' , 'Riley'     , 'O''Connor'   , NULL, NULL, 'AU', 'player' , 1),
-- Arbitres
('arb-fra', 'Claire'    , 'Delacroix'   , 'F' , NULL, 'FR', 'referee', 1),
('arb-esp', 'Elena'     , 'Morales'     , 'F' , NULL, 'ES', 'referee', 1),
('arb-ita', 'Matteo'    , 'Bellini'     , 'M' , NULL, 'IT', 'referee', 1),
('arb-por', 'Inês'      , 'Carvalho'    , 'F' , NULL, 'PT', 'referee', 1),
('arb-bel', 'Marc'      , 'Laurent'     , 'M' , NULL, 'BE', 'referee', 1),
('arb-gbr', 'Hannah'    , 'Davies'      , 'F' , NULL, 'GB', 'referee', 1),
('arb-aut', 'Stefan'    , 'Hofer'       , 'M' , NULL, 'AT', 'referee', 1),
('arb-ned', 'Anouk'     , 'Vermeer'     , 'F' , NULL, 'NL', 'referee', 1),
('arb-arg', 'Diego'     , 'Gómez'       , 'M' , NULL, 'AR', 'referee', 1),
('arb-can', 'Sophie'    , 'Pelletier'   , 'F' , NULL, 'CA', 'referee', 1),
('arb-uru', 'Lucas'     , 'Fernández'   , 'M' , NULL, 'UY', 'referee', 1),
('arb-kgz', 'Aibek'     , 'Akmatov'     , 'M' , NULL, 'KG', 'referee', 1),
('arb-jpn', 'Yuki'      , 'Yamada'      , NULL, NULL, 'JP', 'referee', 1),
('arb-chi', 'Camila'    , 'Vargas'      , 'F' , NULL, 'CL', 'referee', 1),
('arb-mex', 'Roberto'   , 'Castillo'    , 'M' , NULL, 'MX', 'referee', 1),
('arb-aus', 'Liam'      , 'Taylor'      , 'M' , NULL, 'AU', 'referee', 1)
ON CONFLICT (code) DO UPDATE SET
    first_name  = EXCLUDED.first_name,
    last_name   = EXCLUDED.last_name,
    gender      = EXCLUDED.gender,
    nationality = EXCLUDED.nationality,
    role_code   = EXCLUDED.role_code;


-- ============================================================
-- 5. COMPÉTITIONS ET ÉDITIONS 2027
--    RIL HorseBall Tour : tournoi par groupes (4 étapes, 7 journées).
--    RIL HorseBall Cup  : étape finale à Bordeaux, tableaux de places à élimination directe.
--    Compétitions internationales : aucune zone.
-- ============================================================

INSERT INTO t_sport_competition (code, name, sport_id, type_code, description, status_id)
SELECT v.code, v.name, s.id, v.type_code, v.description, 1
FROM (VALUES
    ('ril-hb-tour', 'RIL HorseBall Tour', 'tournament', 'Circuit international de HorseBall : 16 équipes réparties en deux groupes (Europe et Monde), 7 journées sur 4 étapes.'),
    ('ril-hb-cup',  'RIL HorseBall Cup',  'cup',        'Étape finale du circuit : les 16 équipes du Tour se disputent les places 1 à 16 en tableaux à élimination directe.')
) AS v(code, name, type_code, description)
JOIN t_sport_sport s ON s.code = 'horseball'
ON CONFLICT (code) DO UPDATE SET
    name        = EXCLUDED.name,
    sport_id    = EXCLUDED.sport_id,
    type_code   = EXCLUDED.type_code,
    description = EXCLUDED.description;

INSERT INTO t_sport_competition_edition (competition_id, season_id, code, name, edition_number, is_container, date_start, date_end, status_id)
SELECT c.id, se.id, v.code, v.name, 1, FALSE, v.date_start::date, v.date_end::date, 1
FROM (VALUES
    ('ril-hb-tour', 'ril-hb-tour-2027', 'RIL HorseBall Tour 2027', '2027-10-16', '2027-12-04'),
    ('ril-hb-cup',  'ril-hb-cup-2027',  'RIL HorseBall Cup 2027',  '2027-12-18', '2027-12-19')
) AS v(competition_code, code, name, date_start, date_end)
JOIN t_sport_competition c ON c.code = v.competition_code
JOIN t_sport_season se ON se.code = '2027'
ON CONFLICT (code) DO UPDATE SET
    competition_id = EXCLUDED.competition_id,
    season_id      = EXCLUDED.season_id,
    name           = EXCLUDED.name,
    date_start     = EXCLUDED.date_start,
    date_end       = EXCLUDED.date_end;


-- ============================================================
-- 6. PHASES ET GROUPES
--    Cup : un groupe par tranche de places (le vainqueur du groupe « Places 5 à 8 » termine 5e).
-- ============================================================

INSERT INTO t_sport_competition_phase (edition_id, code, name, phase_type, phase_order, date_start, date_end, status_id)
SELECT e.id, v.code, v.name, v.phase_type, 1, e.date_start, e.date_end, 1
FROM (VALUES
    ('ril-hb-tour-2027', 'groupes', 'Phase de groupes', 'league'),
    ('ril-hb-cup-2027',  'finale',  'Étape finale',     'cup')
) AS v(edition_code, code, name, phase_type)
JOIN t_sport_competition_edition e ON e.code = v.edition_code
ON CONFLICT (edition_id, code) DO UPDATE SET
    name       = EXCLUDED.name,
    phase_type = EXCLUDED.phase_type,
    date_start = EXCLUDED.date_start,
    date_end   = EXCLUDED.date_end;

INSERT INTO t_sport_competition_group (phase_id, code, name, group_order, status_id)
SELECT ph.id, v.code, v.name, v.group_order, 1
FROM (VALUES
    ('ril-hb-tour-2027', 'groupes', 'europe', 'Groupe Europe',    1),
    ('ril-hb-tour-2027', 'groupes', 'monde',  'Groupe Monde',     2),
    ('ril-hb-cup-2027',  'finale',  'p01-04', 'Places 1 à 4',     1),
    ('ril-hb-cup-2027',  'finale',  'p05-08', 'Places 5 à 8',     2),
    ('ril-hb-cup-2027',  'finale',  'p09-12', 'Places 9 à 12',    3),
    ('ril-hb-cup-2027',  'finale',  'p13-16', 'Places 13 à 16',   4)
) AS v(edition_code, phase_code, code, name, group_order)
JOIN t_sport_competition_edition e ON e.code = v.edition_code
JOIN t_sport_competition_phase ph ON ph.edition_id = e.id AND ph.code = v.phase_code
ON CONFLICT (phase_id, code) DO UPDATE SET
    name        = EXCLUDED.name,
    group_order = EXCLUDED.group_order;


-- ============================================================
-- 7. JOURNÉES / TOURS (un par groupe : chaque groupe a son lieu)
--    Pas de contrainte d'unicité sur les tours : insertion si absent (phase, groupe, code),
--    puis mise à jour du nom, du lieu, de la date et de la première place en jeu
--    (place_from : finale = 1, match pour la 3e place = 3... ; vide si le match n'attribue pas de place).
-- ============================================================

DROP TABLE IF EXISTS tmp_hb_round;
CREATE TEMP TABLE tmp_hb_round (edition_code VARCHAR(50), phase_code VARCHAR(50), group_code VARCHAR(20), code VARCHAR(50),
    name VARCHAR(150), round_order INT, round_type VARCHAR(20), venue_name VARCHAR(150), round_date DATE, place_from SMALLINT);

INSERT INTO tmp_hb_round VALUES
    ('ril-hb-tour-2027', 'groupes', 'europe', 'j1', 'Étape 1 – J1', 1, 'regular', 'Le Mans', '2027-10-16', NULL),
    ('ril-hb-tour-2027', 'groupes', 'europe', 'j2', 'Étape 1 – J2', 2, 'regular', 'Le Mans', '2027-10-17', NULL),
    ('ril-hb-tour-2027', 'groupes', 'europe', 'j3', 'Étape 2 – J3', 3, 'regular', 'Valence', '2027-11-06', NULL),
    ('ril-hb-tour-2027', 'groupes', 'europe', 'j4', 'Étape 2 – J4', 4, 'regular', 'Valence', '2027-11-07', NULL),
    ('ril-hb-tour-2027', 'groupes', 'europe', 'j5', 'Étape 3 – J5', 5, 'regular', 'Arezzo', '2027-11-20', NULL),
    ('ril-hb-tour-2027', 'groupes', 'europe', 'j6', 'Étape 3 – J6', 6, 'regular', 'Arezzo', '2027-11-21', NULL),
    ('ril-hb-tour-2027', 'groupes', 'europe', 'j7', 'Étape 4 – J7', 7, 'regular', 'Ponte de Lima', '2027-12-04', NULL),
    ('ril-hb-tour-2027', 'groupes', 'monde', 'j1', 'Étape 1 – J1', 1, 'regular', 'Buenos Aires', '2027-10-16', NULL),
    ('ril-hb-tour-2027', 'groupes', 'monde', 'j2', 'Étape 1 – J2', 2, 'regular', 'Buenos Aires', '2027-10-17', NULL),
    ('ril-hb-tour-2027', 'groupes', 'monde', 'j3', 'Étape 2 – J3', 3, 'regular', 'Tokyo', '2027-11-06', NULL),
    ('ril-hb-tour-2027', 'groupes', 'monde', 'j4', 'Étape 2 – J4', 4, 'regular', 'Tokyo', '2027-11-07', NULL),
    ('ril-hb-tour-2027', 'groupes', 'monde', 'j5', 'Étape 3 – J5', 5, 'regular', 'Mexico', '2027-11-20', NULL),
    ('ril-hb-tour-2027', 'groupes', 'monde', 'j6', 'Étape 3 – J6', 6, 'regular', 'Mexico', '2027-11-21', NULL),
    ('ril-hb-tour-2027', 'groupes', 'monde', 'j7', 'Étape 4 – J7', 7, 'regular', 'Sydney', '2027-12-04', NULL),
    ('ril-hb-cup-2027', 'finale', 'p01-04', 'sf1', 'Demi-finale 1', 1, 'semifinal', 'Bordeaux', '2027-12-18', NULL),
    ('ril-hb-cup-2027', 'finale', 'p01-04', 'sf2', 'Demi-finale 2', 2, 'semifinal', 'Bordeaux', '2027-12-18', NULL),
    ('ril-hb-cup-2027', 'finale', 'p01-04', 'pl3', 'Match pour la 3e place', 3, 'playoff', 'Bordeaux', '2027-12-19', 3),
    ('ril-hb-cup-2027', 'finale', 'p01-04', 'fin', 'Finale', 4, 'final', 'Bordeaux', '2027-12-19', 1),
    ('ril-hb-cup-2027', 'finale', 'p05-08', 'sf1', 'Demi-finale 1', 1, 'semifinal', 'Bordeaux', '2027-12-18', NULL),
    ('ril-hb-cup-2027', 'finale', 'p05-08', 'sf2', 'Demi-finale 2', 2, 'semifinal', 'Bordeaux', '2027-12-18', NULL),
    ('ril-hb-cup-2027', 'finale', 'p05-08', 'pl3', 'Match pour la 7e place', 3, 'playoff', 'Bordeaux', '2027-12-19', 7),
    ('ril-hb-cup-2027', 'finale', 'p05-08', 'fin', 'Match pour la 5e place', 4, 'final', 'Bordeaux', '2027-12-19', 5),
    ('ril-hb-cup-2027', 'finale', 'p09-12', 'sf1', 'Demi-finale 1', 1, 'semifinal', 'Bordeaux', '2027-12-18', NULL),
    ('ril-hb-cup-2027', 'finale', 'p09-12', 'sf2', 'Demi-finale 2', 2, 'semifinal', 'Bordeaux', '2027-12-18', NULL),
    ('ril-hb-cup-2027', 'finale', 'p09-12', 'pl3', 'Match pour la 11e place', 3, 'playoff', 'Bordeaux', '2027-12-19', 11),
    ('ril-hb-cup-2027', 'finale', 'p09-12', 'fin', 'Match pour la 9e place', 4, 'final', 'Bordeaux', '2027-12-19', 9),
    ('ril-hb-cup-2027', 'finale', 'p13-16', 'sf1', 'Demi-finale 1', 1, 'semifinal', 'Bordeaux', '2027-12-18', NULL),
    ('ril-hb-cup-2027', 'finale', 'p13-16', 'sf2', 'Demi-finale 2', 2, 'semifinal', 'Bordeaux', '2027-12-18', NULL),
    ('ril-hb-cup-2027', 'finale', 'p13-16', 'pl3', 'Match pour la 15e place', 3, 'playoff', 'Bordeaux', '2027-12-19', 15),
    ('ril-hb-cup-2027', 'finale', 'p13-16', 'fin', 'Match pour la 13e place', 4, 'final', 'Bordeaux', '2027-12-19', 13);

INSERT INTO t_sport_competition_round (phase_id, group_id, code, name, round_order, round_type, venue_name, date_start, date_end, place_from, status_id)
SELECT ph.id, g.id, v.code, v.name, v.round_order, v.round_type, v.venue_name, v.round_date, v.round_date, v.place_from, 1
FROM tmp_hb_round v
JOIN t_sport_competition_edition e ON e.code = v.edition_code
JOIN t_sport_competition_phase ph ON ph.edition_id = e.id AND ph.code = v.phase_code
JOIN t_sport_competition_group g ON g.phase_id = ph.id AND g.code = v.group_code
WHERE NOT EXISTS (
    SELECT 1 FROM t_sport_competition_round r
    WHERE r.phase_id = ph.id AND r.group_id = g.id AND r.code = v.code
);

UPDATE t_sport_competition_round r
SET name = v.name, round_order = v.round_order, round_type = v.round_type,
    venue_name = v.venue_name, date_start = v.round_date, date_end = v.round_date, place_from = v.place_from
FROM tmp_hb_round v
JOIN t_sport_competition_edition e ON e.code = v.edition_code
JOIN t_sport_competition_phase ph ON ph.edition_id = e.id AND ph.code = v.phase_code
JOIN t_sport_competition_group g ON g.phase_id = ph.id AND g.code = v.group_code
WHERE r.phase_id = ph.id AND r.group_id = g.id AND r.code = v.code;

DROP TABLE IF EXISTS tmp_hb_round;


-- ============================================================
-- 8. INSCRIPTIONS (32) : chaque équipe dans son groupe du Tour et dans son groupe de la Cup
--    Ordre d'affichage = ordre de l'onglet Equipes du classeur.
-- ============================================================

INSERT INTO t_sport_competition_entry (edition_id, team_id, group_id, entry_order, status_id)
SELECT e.id, t.id, g.id, v.entry_order, 1
FROM (VALUES
    ('ril-hb-tour-2027', 'groupes', 'europe', 'msq', 1),
    ('ril-hb-tour-2027', 'groupes', 'europe', 'fur', 2),
    ('ril-hb-tour-2027', 'groupes', 'europe', 'azz', 3),
    ('ril-hb-tour-2027', 'groupes', 'europe', 'lus', 4),
    ('ril-hb-tour-2027', 'groupes', 'europe', 'ddo', 5),
    ('ril-hb-tour-2027', 'groupes', 'europe', 'rln', 6),
    ('ril-hb-tour-2027', 'groupes', 'europe', 'lip', 7),
    ('ril-hb-tour-2027', 'groupes', 'europe', 'ork', 8),
    ('ril-hb-tour-2027', 'groupes', 'monde', 'pmp', 9),
    ('ril-hb-tour-2027', 'groupes', 'monde', 'mpm', 10),
    ('ril-hb-tour-2027', 'groupes', 'monde', 'cel', 11),
    ('ril-hb-tour-2027', 'groupes', 'monde', 'stn', 12),
    ('ril-hb-tour-2027', 'groupes', 'monde', 'smr', 13),
    ('ril-hb-tour-2027', 'groupes', 'monde', 'cdn', 14),
    ('ril-hb-tour-2027', 'groupes', 'monde', 'azt', 15),
    ('ril-hb-tour-2027', 'groupes', 'monde', 'otb', 16),
    ('ril-hb-cup-2027', 'finale', 'p01-04', 'msq', 1),
    ('ril-hb-cup-2027', 'finale', 'p01-04', 'fur', 2),
    ('ril-hb-cup-2027', 'finale', 'p05-08', 'azz', 3),
    ('ril-hb-cup-2027', 'finale', 'p13-16', 'lus', 4),
    ('ril-hb-cup-2027', 'finale', 'p05-08', 'ddo', 5),
    ('ril-hb-cup-2027', 'finale', 'p09-12', 'rln', 6),
    ('ril-hb-cup-2027', 'finale', 'p13-16', 'lip', 7),
    ('ril-hb-cup-2027', 'finale', 'p09-12', 'ork', 8),
    ('ril-hb-cup-2027', 'finale', 'p01-04', 'pmp', 9),
    ('ril-hb-cup-2027', 'finale', 'p05-08', 'mpm', 10),
    ('ril-hb-cup-2027', 'finale', 'p01-04', 'cel', 11),
    ('ril-hb-cup-2027', 'finale', 'p13-16', 'stn', 12),
    ('ril-hb-cup-2027', 'finale', 'p05-08', 'smr', 13),
    ('ril-hb-cup-2027', 'finale', 'p13-16', 'cdn', 14),
    ('ril-hb-cup-2027', 'finale', 'p09-12', 'azt', 15),
    ('ril-hb-cup-2027', 'finale', 'p09-12', 'otb', 16)
) AS v(edition_code, phase_code, group_code, team_code, entry_order)
JOIN t_sport_competition_edition e ON e.code = v.edition_code
JOIN t_sport_competition_phase ph ON ph.edition_id = e.id AND ph.code = v.phase_code
JOIN t_sport_competition_group g ON g.phase_id = ph.id AND g.code = v.group_code
JOIN t_sport_team t ON t.code = v.team_code
ON CONFLICT (edition_id, team_id) DO UPDATE SET
    group_id    = EXCLUDED.group_id,
    entry_order = EXCLUDED.entry_order;


-- ============================================================
-- 9. MATCHS (72 : 56 du Tour, 16 de la Cup), arbitres, compositions et événements
--    Clé d'un match : (journée, ordre dans la journée). Heure locale du lieu.
--    Scores, buteurs et cartons : calculés par f_sport_match_recount depuis les événements.
--    Ré-exécution : compositions et événements de ces 72 matchs sont remplacés par ceux du classeur.
--    Saison purgée (t_sport_season.events_purged_at) : bloc entièrement ignoré.
-- ============================================================

DROP TABLE IF EXISTS tmp_hb_match, tmp_hb_lineup, tmp_hb_event, tmp_hb_horse;

CREATE TEMP TABLE tmp_hb_match (code VARCHAR(20) PRIMARY KEY, edition_code VARCHAR(50), phase_code VARCHAR(50),
    group_code VARCHAR(20), round_code VARCHAR(50), match_order INT, match_date TIMESTAMP, venue_name VARCHAR(150),
    home_code VARCHAR(50), away_code VARCHAR(50), chair_code VARCHAR(50), zone1_code VARCHAR(50), zone2_code VARCHAR(50),
    match_id INT);

INSERT INTO tmp_hb_match (code, edition_code, phase_code, group_code, round_code, match_order, match_date, venue_name,
    home_code, away_code, chair_code, zone1_code, zone2_code) VALUES
    ('ht-e-j1-01', 'ril-hb-tour-2027', 'groupes', 'europe', 'j1', 1, '2027-10-16 14:00', 'Le Mans', 'msq', 'ork', 'arb-arg', 'arb-can', 'arb-uru'),
    ('ht-e-j1-02', 'ril-hb-tour-2027', 'groupes', 'europe', 'j1', 2, '2027-10-16 14:40', 'Le Mans', 'fur', 'lip', 'arb-can', 'arb-uru', 'arb-kgz'),
    ('ht-e-j1-03', 'ril-hb-tour-2027', 'groupes', 'europe', 'j1', 3, '2027-10-16 15:20', 'Le Mans', 'azz', 'rln', 'arb-uru', 'arb-kgz', 'arb-jpn'),
    ('ht-e-j1-04', 'ril-hb-tour-2027', 'groupes', 'europe', 'j1', 4, '2027-10-16 16:00', 'Le Mans', 'lus', 'ddo', 'arb-kgz', 'arb-jpn', 'arb-chi'),
    ('ht-e-j2-01', 'ril-hb-tour-2027', 'groupes', 'europe', 'j2', 1, '2027-10-17 14:00', 'Le Mans', 'lip', 'msq', 'arb-jpn', 'arb-chi', 'arb-mex'),
    ('ht-e-j2-02', 'ril-hb-tour-2027', 'groupes', 'europe', 'j2', 2, '2027-10-17 14:40', 'Le Mans', 'ork', 'rln', 'arb-chi', 'arb-mex', 'arb-aus'),
    ('ht-e-j2-03', 'ril-hb-tour-2027', 'groupes', 'europe', 'j2', 3, '2027-10-17 15:20', 'Le Mans', 'fur', 'ddo', 'arb-mex', 'arb-aus', 'arb-arg'),
    ('ht-e-j2-04', 'ril-hb-tour-2027', 'groupes', 'europe', 'j2', 4, '2027-10-17 16:00', 'Le Mans', 'azz', 'lus', 'arb-aus', 'arb-arg', 'arb-can'),
    ('ht-e-j3-01', 'ril-hb-tour-2027', 'groupes', 'europe', 'j3', 1, '2027-11-06 14:00', 'Valence', 'msq', 'rln', 'arb-arg', 'arb-can', 'arb-uru'),
    ('ht-e-j3-02', 'ril-hb-tour-2027', 'groupes', 'europe', 'j3', 2, '2027-11-06 14:40', 'Valence', 'lip', 'ddo', 'arb-can', 'arb-uru', 'arb-kgz'),
    ('ht-e-j3-03', 'ril-hb-tour-2027', 'groupes', 'europe', 'j3', 3, '2027-11-06 15:20', 'Valence', 'ork', 'lus', 'arb-uru', 'arb-kgz', 'arb-jpn'),
    ('ht-e-j3-04', 'ril-hb-tour-2027', 'groupes', 'europe', 'j3', 4, '2027-11-06 16:00', 'Valence', 'fur', 'azz', 'arb-kgz', 'arb-jpn', 'arb-chi'),
    ('ht-e-j4-01', 'ril-hb-tour-2027', 'groupes', 'europe', 'j4', 1, '2027-11-07 14:00', 'Valence', 'ddo', 'msq', 'arb-jpn', 'arb-chi', 'arb-mex'),
    ('ht-e-j4-02', 'ril-hb-tour-2027', 'groupes', 'europe', 'j4', 2, '2027-11-07 14:40', 'Valence', 'rln', 'lus', 'arb-chi', 'arb-mex', 'arb-aus'),
    ('ht-e-j4-03', 'ril-hb-tour-2027', 'groupes', 'europe', 'j4', 3, '2027-11-07 15:20', 'Valence', 'lip', 'azz', 'arb-mex', 'arb-aus', 'arb-arg'),
    ('ht-e-j4-04', 'ril-hb-tour-2027', 'groupes', 'europe', 'j4', 4, '2027-11-07 16:00', 'Valence', 'ork', 'fur', 'arb-aus', 'arb-arg', 'arb-can'),
    ('ht-e-j5-01', 'ril-hb-tour-2027', 'groupes', 'europe', 'j5', 1, '2027-11-20 14:00', 'Arezzo', 'msq', 'lus', 'arb-arg', 'arb-can', 'arb-uru'),
    ('ht-e-j5-02', 'ril-hb-tour-2027', 'groupes', 'europe', 'j5', 2, '2027-11-20 14:40', 'Arezzo', 'ddo', 'azz', 'arb-can', 'arb-uru', 'arb-kgz'),
    ('ht-e-j5-03', 'ril-hb-tour-2027', 'groupes', 'europe', 'j5', 3, '2027-11-20 15:20', 'Arezzo', 'rln', 'fur', 'arb-uru', 'arb-kgz', 'arb-jpn'),
    ('ht-e-j5-04', 'ril-hb-tour-2027', 'groupes', 'europe', 'j5', 4, '2027-11-20 16:00', 'Arezzo', 'lip', 'ork', 'arb-kgz', 'arb-jpn', 'arb-chi'),
    ('ht-e-j6-01', 'ril-hb-tour-2027', 'groupes', 'europe', 'j6', 1, '2027-11-21 14:00', 'Arezzo', 'azz', 'msq', 'arb-jpn', 'arb-chi', 'arb-mex'),
    ('ht-e-j6-02', 'ril-hb-tour-2027', 'groupes', 'europe', 'j6', 2, '2027-11-21 14:40', 'Arezzo', 'lus', 'fur', 'arb-chi', 'arb-mex', 'arb-aus'),
    ('ht-e-j6-03', 'ril-hb-tour-2027', 'groupes', 'europe', 'j6', 3, '2027-11-21 15:20', 'Arezzo', 'ddo', 'ork', 'arb-mex', 'arb-aus', 'arb-arg'),
    ('ht-e-j6-04', 'ril-hb-tour-2027', 'groupes', 'europe', 'j6', 4, '2027-11-21 16:00', 'Arezzo', 'rln', 'lip', 'arb-aus', 'arb-arg', 'arb-can'),
    ('ht-e-j7-01', 'ril-hb-tour-2027', 'groupes', 'europe', 'j7', 1, '2027-12-04 14:00', 'Ponte de Lima', 'msq', 'fur', 'arb-arg', 'arb-can', 'arb-uru'),
    ('ht-e-j7-02', 'ril-hb-tour-2027', 'groupes', 'europe', 'j7', 2, '2027-12-04 14:40', 'Ponte de Lima', 'azz', 'ork', 'arb-can', 'arb-uru', 'arb-kgz'),
    ('ht-e-j7-03', 'ril-hb-tour-2027', 'groupes', 'europe', 'j7', 3, '2027-12-04 15:20', 'Ponte de Lima', 'lus', 'lip', 'arb-uru', 'arb-kgz', 'arb-jpn'),
    ('ht-e-j7-04', 'ril-hb-tour-2027', 'groupes', 'europe', 'j7', 4, '2027-12-04 16:00', 'Ponte de Lima', 'ddo', 'rln', 'arb-kgz', 'arb-jpn', 'arb-chi'),
    ('ht-m-j1-01', 'ril-hb-tour-2027', 'groupes', 'monde', 'j1', 1, '2027-10-16 14:00', 'Buenos Aires', 'pmp', 'otb', 'arb-fra', 'arb-esp', 'arb-ita'),
    ('ht-m-j1-02', 'ril-hb-tour-2027', 'groupes', 'monde', 'j1', 2, '2027-10-16 14:40', 'Buenos Aires', 'mpm', 'azt', 'arb-esp', 'arb-ita', 'arb-por'),
    ('ht-m-j1-03', 'ril-hb-tour-2027', 'groupes', 'monde', 'j1', 3, '2027-10-16 15:20', 'Buenos Aires', 'cel', 'cdn', 'arb-ita', 'arb-por', 'arb-bel'),
    ('ht-m-j1-04', 'ril-hb-tour-2027', 'groupes', 'monde', 'j1', 4, '2027-10-16 16:00', 'Buenos Aires', 'stn', 'smr', 'arb-por', 'arb-bel', 'arb-gbr'),
    ('ht-m-j2-01', 'ril-hb-tour-2027', 'groupes', 'monde', 'j2', 1, '2027-10-17 14:00', 'Buenos Aires', 'azt', 'pmp', 'arb-bel', 'arb-gbr', 'arb-aut'),
    ('ht-m-j2-02', 'ril-hb-tour-2027', 'groupes', 'monde', 'j2', 2, '2027-10-17 14:40', 'Buenos Aires', 'otb', 'cdn', 'arb-gbr', 'arb-aut', 'arb-ned'),
    ('ht-m-j2-03', 'ril-hb-tour-2027', 'groupes', 'monde', 'j2', 3, '2027-10-17 15:20', 'Buenos Aires', 'mpm', 'smr', 'arb-aut', 'arb-ned', 'arb-fra'),
    ('ht-m-j2-04', 'ril-hb-tour-2027', 'groupes', 'monde', 'j2', 4, '2027-10-17 16:00', 'Buenos Aires', 'cel', 'stn', 'arb-ned', 'arb-fra', 'arb-esp'),
    ('ht-m-j3-01', 'ril-hb-tour-2027', 'groupes', 'monde', 'j3', 1, '2027-11-06 14:00', 'Tokyo', 'pmp', 'cdn', 'arb-fra', 'arb-esp', 'arb-ita'),
    ('ht-m-j3-02', 'ril-hb-tour-2027', 'groupes', 'monde', 'j3', 2, '2027-11-06 14:40', 'Tokyo', 'azt', 'smr', 'arb-esp', 'arb-ita', 'arb-por'),
    ('ht-m-j3-03', 'ril-hb-tour-2027', 'groupes', 'monde', 'j3', 3, '2027-11-06 15:20', 'Tokyo', 'otb', 'stn', 'arb-ita', 'arb-por', 'arb-bel'),
    ('ht-m-j3-04', 'ril-hb-tour-2027', 'groupes', 'monde', 'j3', 4, '2027-11-06 16:00', 'Tokyo', 'mpm', 'cel', 'arb-por', 'arb-bel', 'arb-gbr'),
    ('ht-m-j4-01', 'ril-hb-tour-2027', 'groupes', 'monde', 'j4', 1, '2027-11-07 14:00', 'Tokyo', 'smr', 'pmp', 'arb-bel', 'arb-gbr', 'arb-aut'),
    ('ht-m-j4-02', 'ril-hb-tour-2027', 'groupes', 'monde', 'j4', 2, '2027-11-07 14:40', 'Tokyo', 'cdn', 'stn', 'arb-gbr', 'arb-aut', 'arb-ned'),
    ('ht-m-j4-03', 'ril-hb-tour-2027', 'groupes', 'monde', 'j4', 3, '2027-11-07 15:20', 'Tokyo', 'azt', 'cel', 'arb-aut', 'arb-ned', 'arb-fra'),
    ('ht-m-j4-04', 'ril-hb-tour-2027', 'groupes', 'monde', 'j4', 4, '2027-11-07 16:00', 'Tokyo', 'otb', 'mpm', 'arb-ned', 'arb-fra', 'arb-esp'),
    ('ht-m-j5-01', 'ril-hb-tour-2027', 'groupes', 'monde', 'j5', 1, '2027-11-20 14:00', 'Mexico', 'pmp', 'stn', 'arb-fra', 'arb-esp', 'arb-ita'),
    ('ht-m-j5-02', 'ril-hb-tour-2027', 'groupes', 'monde', 'j5', 2, '2027-11-20 14:40', 'Mexico', 'smr', 'cel', 'arb-esp', 'arb-ita', 'arb-por'),
    ('ht-m-j5-03', 'ril-hb-tour-2027', 'groupes', 'monde', 'j5', 3, '2027-11-20 15:20', 'Mexico', 'cdn', 'mpm', 'arb-ita', 'arb-por', 'arb-bel'),
    ('ht-m-j5-04', 'ril-hb-tour-2027', 'groupes', 'monde', 'j5', 4, '2027-11-20 16:00', 'Mexico', 'azt', 'otb', 'arb-por', 'arb-bel', 'arb-gbr'),
    ('ht-m-j6-01', 'ril-hb-tour-2027', 'groupes', 'monde', 'j6', 1, '2027-11-21 14:00', 'Mexico', 'cel', 'pmp', 'arb-bel', 'arb-gbr', 'arb-aut'),
    ('ht-m-j6-02', 'ril-hb-tour-2027', 'groupes', 'monde', 'j6', 2, '2027-11-21 14:40', 'Mexico', 'stn', 'mpm', 'arb-gbr', 'arb-aut', 'arb-ned'),
    ('ht-m-j6-03', 'ril-hb-tour-2027', 'groupes', 'monde', 'j6', 3, '2027-11-21 15:20', 'Mexico', 'smr', 'otb', 'arb-aut', 'arb-ned', 'arb-fra'),
    ('ht-m-j6-04', 'ril-hb-tour-2027', 'groupes', 'monde', 'j6', 4, '2027-11-21 16:00', 'Mexico', 'cdn', 'azt', 'arb-ned', 'arb-fra', 'arb-esp'),
    ('ht-m-j7-01', 'ril-hb-tour-2027', 'groupes', 'monde', 'j7', 1, '2027-12-04 14:00', 'Sydney', 'pmp', 'mpm', 'arb-fra', 'arb-esp', 'arb-ita'),
    ('ht-m-j7-02', 'ril-hb-tour-2027', 'groupes', 'monde', 'j7', 2, '2027-12-04 14:40', 'Sydney', 'cel', 'otb', 'arb-esp', 'arb-ita', 'arb-por'),
    ('ht-m-j7-03', 'ril-hb-tour-2027', 'groupes', 'monde', 'j7', 3, '2027-12-04 15:20', 'Sydney', 'stn', 'azt', 'arb-ita', 'arb-por', 'arb-bel'),
    ('ht-m-j7-04', 'ril-hb-tour-2027', 'groupes', 'monde', 'j7', 4, '2027-12-04 16:00', 'Sydney', 'smr', 'cdn', 'arb-por', 'arb-bel', 'arb-gbr'),
    ('hc-h1', 'ril-hb-cup-2027', 'finale', 'p01-04', 'sf1', 1, '2027-12-18 17:00', 'Bordeaux', 'msq', 'cel', 'arb-bel', 'arb-gbr', 'arb-arg'),
    ('hc-h2', 'ril-hb-cup-2027', 'finale', 'p01-04', 'sf2', 1, '2027-12-18 17:40', 'Bordeaux', 'pmp', 'fur', 'arb-fra', 'arb-ita', 'arb-por'),
    ('hc-h3', 'ril-hb-cup-2027', 'finale', 'p01-04', 'pl3', 1, '2027-12-19 17:00', 'Bordeaux', 'cel', 'fur', 'arb-fra', 'arb-bel', 'arb-arg'),
    ('hc-h4', 'ril-hb-cup-2027', 'finale', 'p01-04', 'fin', 1, '2027-12-19 17:40', 'Bordeaux', 'msq', 'pmp', 'arb-esp', 'arb-ita', 'arb-bel'),
    ('hc-h5', 'ril-hb-cup-2027', 'finale', 'p05-08', 'sf1', 1, '2027-12-18 15:40', 'Bordeaux', 'ddo', 'mpm', 'arb-fra', 'arb-esp', 'arb-ita'),
    ('hc-h6', 'ril-hb-cup-2027', 'finale', 'p05-08', 'sf2', 1, '2027-12-18 16:20', 'Bordeaux', 'smr', 'azz', 'arb-por', 'arb-bel', 'arb-gbr'),
    ('hc-h7', 'ril-hb-cup-2027', 'finale', 'p05-08', 'pl3', 1, '2027-12-19 15:40', 'Bordeaux', 'mpm', 'smr', 'arb-fra', 'arb-esp', 'arb-ned'),
    ('hc-h8', 'ril-hb-cup-2027', 'finale', 'p05-08', 'fin', 1, '2027-12-19 16:20', 'Bordeaux', 'ddo', 'azz', 'arb-fra', 'arb-esp', 'arb-por'),
    ('hc-q1', 'ril-hb-cup-2027', 'finale', 'p09-12', 'sf1', 1, '2027-12-18 14:20', 'Bordeaux', 'rln', 'otb', 'arb-fra', 'arb-esp', 'arb-ita'),
    ('hc-q2', 'ril-hb-cup-2027', 'finale', 'p09-12', 'sf2', 1, '2027-12-18 15:00', 'Bordeaux', 'azt', 'ork', 'arb-bel', 'arb-por', 'arb-arg'),
    ('hc-q3', 'ril-hb-cup-2027', 'finale', 'p09-12', 'pl3', 1, '2027-12-19 14:20', 'Bordeaux', 'otb', 'ork', 'arb-fra', 'arb-ita', 'arb-chi'),
    ('hc-q4', 'ril-hb-cup-2027', 'finale', 'p09-12', 'fin', 1, '2027-12-19 15:00', 'Bordeaux', 'rln', 'azt', 'arb-ita', 'arb-por', 'arb-bel'),
    ('hc-d1', 'ril-hb-cup-2027', 'finale', 'p13-16', 'sf1', 1, '2027-12-18 13:00', 'Bordeaux', 'lus', 'stn', 'arb-fra', 'arb-esp', 'arb-ned'),
    ('hc-d2', 'ril-hb-cup-2027', 'finale', 'p13-16', 'sf2', 1, '2027-12-18 13:40', 'Bordeaux', 'cdn', 'lip', 'arb-gbr', 'arb-bel', 'arb-jpn'),
    ('hc-p3', 'ril-hb-cup-2027', 'finale', 'p13-16', 'pl3', 1, '2027-12-19 13:00', 'Bordeaux', 'stn', 'lip', 'arb-por', 'arb-chi', 'arb-mex'),
    ('hc-f1', 'ril-hb-cup-2027', 'finale', 'p13-16', 'fin', 1, '2027-12-19 13:40', 'Bordeaux', 'lus', 'cdn', 'arb-fra', 'arb-esp', 'arb-arg');

-- Composition : numéros de maillot (code joueur = équipe + numéro) et numéro du capitaine du match
CREATE TEMP TABLE tmp_hb_lineup (match_code VARCHAR(20), team_code VARCHAR(50), jerseys INT[], captain INT);
INSERT INTO tmp_hb_lineup VALUES
    ('ht-e-j1-01', 'msq', '{1,2,4,5,8,9}', 2),
    ('ht-e-j1-01', 'ork', '{1,2,3,5,8,9}', 5),
    ('ht-e-j1-02', 'fur', '{1,3,4,5,8,9}', 1),
    ('ht-e-j1-02', 'lip', '{1,3,4,6,7,9}', 1),
    ('ht-e-j1-03', 'azz', '{1,2,3,5,7,9}', 3),
    ('ht-e-j1-03', 'rln', '{1,2,4,5,8,9}', 4),
    ('ht-e-j1-04', 'lus', '{2,3,4,5,8,9}', 5),
    ('ht-e-j1-04', 'ddo', '{1,2,3,4,8,9}', 2),
    ('ht-m-j1-01', 'pmp', '{1,2,3,4,5,8}', 2),
    ('ht-m-j1-01', 'otb', '{1,2,3,4,6,8}', 4),
    ('ht-m-j1-02', 'mpm', '{1,2,4,5,6,9}', 4),
    ('ht-m-j1-02', 'azt', '{1,2,4,6,7,8}', 2),
    ('ht-m-j1-03', 'cel', '{1,2,4,6,8,9}', 1),
    ('ht-m-j1-03', 'cdn', '{1,3,4,5,7,9}', 4),
    ('ht-m-j1-04', 'stn', '{2,3,5,6,7,9}', 6),
    ('ht-m-j1-04', 'smr', '{1,2,3,5,8,9}', 2),
    ('hc-h1', 'msq', '{1,2,4,5,6,7}', 2),
    ('hc-h1', 'cel', '{1,2,4,6,8,9}', 1),
    ('hc-h2', 'pmp', '{1,2,3,4,5,7}', 2),
    ('hc-h2', 'fur', '{1,3,4,5,6,7}', 1),
    ('hc-h3', 'cel', '{1,2,4,6,8,9}', 1),
    ('hc-h3', 'fur', '{1,3,4,5,6,7}', 1),
    ('hc-h4', 'msq', '{1,2,4,5,6,7}', 2),
    ('hc-h4', 'pmp', '{1,2,3,4,5,7}', 2),
    ('hc-h5', 'ddo', '{1,2,3,4,6,7}', 2),
    ('hc-h5', 'mpm', '{1,2,4,5,6,7}', 4),
    ('hc-h6', 'smr', '{1,2,3,5,6,8}', 2),
    ('hc-h6', 'azz', '{1,2,3,5,7,8}', 3),
    ('hc-h7', 'mpm', '{1,2,4,5,6,7}', 4),
    ('hc-h7', 'smr', '{1,2,3,5,6,8}', 2),
    ('hc-h8', 'ddo', '{1,2,3,4,6,7}', 2),
    ('hc-h8', 'azz', '{1,2,3,5,7,8}', 3),
    ('hc-q1', 'rln', '{1,2,4,5,6,8}', 4),
    ('hc-q1', 'otb', '{1,2,3,4,5,6}', 4),
    ('hc-q2', 'azt', '{1,2,4,6,7,8}', 2),
    ('hc-q2', 'ork', '{1,2,3,5,7,8}', 5),
    ('hc-q3', 'otb', '{1,2,3,4,5,6}', 4),
    ('hc-q3', 'ork', '{1,2,3,5,7,8}', 5),
    ('hc-q4', 'rln', '{1,2,4,5,6,8}', 4),
    ('hc-q4', 'azt', '{1,2,4,6,7,8}', 2),
    ('hc-d1', 'lus', '{2,3,4,5,6,8}', 5),
    ('hc-d1', 'stn', '{2,3,5,6,7,9}', 6),
    ('hc-d2', 'cdn', '{1,3,4,5,7,9}', 4),
    ('hc-d2', 'lip', '{1,3,4,6,7,9}', 1),
    ('hc-p3', 'stn', '{2,3,5,6,7,9}', 6),
    ('hc-p3', 'lip', '{1,3,4,6,7,9}', 1),
    ('hc-f1', 'lus', '{2,3,4,5,6,8}', 5),
    ('hc-f1', 'cdn', '{1,3,4,5,7,9}', 4),
    ('ht-e-j2-01', 'lip', '{1,3,4,6,7,9}', 1),
    ('ht-e-j2-01', 'msq', '{1,2,4,5,6,7}', 2),
    ('ht-e-j2-02', 'ork', '{1,2,3,5,7,8}', 5),
    ('ht-e-j2-02', 'rln', '{1,2,4,5,6,8}', 4),
    ('ht-e-j2-03', 'fur', '{1,3,4,5,6,7}', 1),
    ('ht-e-j2-03', 'ddo', '{1,2,3,4,6,7}', 2),
    ('ht-e-j2-04', 'azz', '{1,2,3,5,7,8}', 3),
    ('ht-e-j2-04', 'lus', '{2,3,4,5,6,8}', 5),
    ('ht-e-j3-01', 'msq', '{1,2,4,6,7,8}', 2),
    ('ht-e-j3-01', 'rln', '{1,2,4,5,6,9}', 4),
    ('ht-e-j3-02', 'lip', '{1,3,4,6,7,9}', 1),
    ('ht-e-j3-02', 'ddo', '{1,2,3,6,7,8}', 2),
    ('ht-e-j3-03', 'ork', '{1,2,3,5,7,9}', 5),
    ('ht-e-j3-03', 'lus', '{2,3,4,5,6,9}', 5),
    ('ht-e-j3-04', 'fur', '{1,3,4,6,7,8}', 1),
    ('ht-e-j3-04', 'azz', '{1,2,3,5,8,9}', 3),
    ('ht-e-j4-01', 'ddo', '{1,2,4,6,8,9}', 2),
    ('ht-e-j4-01', 'msq', '{1,2,5,6,8,9}', 2),
    ('ht-e-j4-02', 'rln', '{1,2,4,6,8,9}', 4),
    ('ht-e-j4-02', 'lus', '{2,3,4,6,8,9}', 2),
    ('ht-e-j4-03', 'lip', '{1,3,4,6,7,9}', 1),
    ('ht-e-j4-03', 'azz', '{1,2,3,7,8,9}', 3),
    ('ht-e-j4-04', 'ork', '{1,2,3,7,8,9}', 1),
    ('ht-e-j4-04', 'fur', '{1,3,5,6,8,9}', 1),
    ('ht-e-j5-01', 'msq', '{2,4,5,6,7,9}', 2),
    ('ht-e-j5-01', 'lus', '{2,3,5,6,8,9}', 5),
    ('ht-e-j5-02', 'ddo', '{2,3,4,6,7,9}', 2),
    ('ht-e-j5-02', 'azz', '{1,2,5,7,8,9}', 1),
    ('ht-e-j5-03', 'rln', '{1,2,5,6,8,9}', 1),
    ('ht-e-j5-03', 'fur', '{1,4,5,6,7,9}', 1),
    ('ht-e-j5-04', 'lip', '{1,3,4,6,7,9}', 1),
    ('ht-e-j5-04', 'ork', '{1,2,5,7,8,9}', 5),
    ('ht-e-j6-01', 'azz', '{1,3,5,7,8,9}', 3),
    ('ht-e-j6-01', 'msq', '{1,2,4,7,8,9}', 2),
    ('ht-e-j6-02', 'lus', '{2,4,5,6,8,9}', 5),
    ('ht-e-j6-02', 'fur', '{3,4,5,7,8,9}', 3),
    ('ht-e-j6-03', 'ddo', '{1,2,3,7,8,9}', 2),
    ('ht-e-j6-03', 'ork', '{1,3,5,7,8,9}', 5),
    ('ht-e-j6-04', 'rln', '{1,4,5,6,8,9}', 4),
    ('ht-e-j6-04', 'lip', '{1,3,4,6,7,9}', 1),
    ('ht-e-j7-01', 'msq', '{1,4,5,6,7,8}', 1),
    ('ht-e-j7-01', 'fur', '{1,3,4,5,8,9}', 1),
    ('ht-e-j7-02', 'azz', '{2,3,5,7,8,9}', 3),
    ('ht-e-j7-02', 'ork', '{2,3,5,7,8,9}', 5),
    ('ht-e-j7-03', 'lus', '{3,4,5,6,8,9}', 5),
    ('ht-e-j7-03', 'lip', '{1,3,4,6,7,9}', 1),
    ('ht-e-j7-04', 'ddo', '{1,3,4,6,7,8}', 1),
    ('ht-e-j7-04', 'rln', '{2,4,5,6,8,9}', 4),
    ('ht-m-j2-01', 'azt', '{1,2,4,6,7,8}', 2),
    ('ht-m-j2-01', 'pmp', '{1,2,3,4,5,7}', 2),
    ('ht-m-j2-02', 'otb', '{1,2,3,4,5,6}', 4),
    ('ht-m-j2-02', 'cdn', '{1,3,4,5,7,9}', 4),
    ('ht-m-j2-03', 'mpm', '{1,2,4,5,6,7}', 4),
    ('ht-m-j2-03', 'smr', '{1,2,3,5,6,8}', 2),
    ('ht-m-j2-04', 'cel', '{1,2,4,6,8,9}', 1),
    ('ht-m-j2-04', 'stn', '{2,3,5,6,7,9}', 6),
    ('ht-m-j3-01', 'pmp', '{1,2,3,5,7,8}', 2),
    ('ht-m-j3-01', 'cdn', '{1,3,4,5,7,9}', 4),
    ('ht-m-j3-02', 'azt', '{1,2,4,6,7,8}', 2),
    ('ht-m-j3-02', 'smr', '{1,2,3,5,6,9}', 2),
    ('ht-m-j3-03', 'otb', '{1,2,3,5,6,8}', 1),
    ('ht-m-j3-03', 'stn', '{2,3,5,6,7,9}', 6),
    ('ht-m-j3-04', 'mpm', '{1,2,4,5,6,9}', 4),
    ('ht-m-j3-04', 'cel', '{1,2,4,6,8,9}', 1),
    ('ht-m-j4-01', 'smr', '{1,2,3,6,8,9}', 2),
    ('ht-m-j4-01', 'pmp', '{1,2,4,5,8,9}', 2),
    ('ht-m-j4-02', 'cdn', '{1,3,4,5,7,9}', 4),
    ('ht-m-j4-02', 'stn', '{2,3,5,6,7,9}', 6),
    ('ht-m-j4-03', 'azt', '{1,2,4,6,7,8}', 2),
    ('ht-m-j4-03', 'cel', '{1,2,4,6,8,9}', 1),
    ('ht-m-j4-04', 'otb', '{1,2,4,5,8,9}', 4),
    ('ht-m-j4-04', 'mpm', '{1,2,4,6,7,9}', 4),
    ('ht-m-j5-01', 'pmp', '{2,3,4,5,7,9}', 2),
    ('ht-m-j5-01', 'stn', '{2,3,5,6,7,9}', 6),
    ('ht-m-j5-02', 'smr', '{1,2,5,6,8,9}', 2),
    ('ht-m-j5-02', 'cel', '{1,2,4,6,8,9}', 1),
    ('ht-m-j5-03', 'cdn', '{1,3,4,5,7,9}', 4),
    ('ht-m-j5-03', 'mpm', '{1,2,5,6,7,9}', 1),
    ('ht-m-j5-04', 'azt', '{1,2,4,6,7,8}', 2),
    ('ht-m-j5-04', 'otb', '{2,3,4,5,6,9}', 4),
    ('ht-m-j6-01', 'cel', '{1,2,4,6,8,9}', 1),
    ('ht-m-j6-01', 'pmp', '{1,2,3,7,8,9}', 2),
    ('ht-m-j6-02', 'stn', '{2,3,5,6,7,9}', 6),
    ('ht-m-j6-02', 'mpm', '{1,4,5,6,7,9}', 4),
    ('ht-m-j6-03', 'smr', '{1,3,5,6,8,9}', 1),
    ('ht-m-j6-03', 'otb', '{1,2,3,6,8,9}', 1),
    ('ht-m-j6-04', 'cdn', '{1,3,4,5,7,9}', 4),
    ('ht-m-j6-04', 'azt', '{1,2,4,6,7,8}', 2),
    ('ht-m-j7-01', 'pmp', '{1,3,4,5,7,8}', 1),
    ('ht-m-j7-01', 'mpm', '{2,4,5,6,7,9}', 4),
    ('ht-m-j7-02', 'cel', '{1,2,4,6,8,9}', 1),
    ('ht-m-j7-02', 'otb', '{1,3,4,5,6,8}', 4),
    ('ht-m-j7-03', 'stn', '{2,3,5,6,7,9}', 6),
    ('ht-m-j7-03', 'azt', '{1,2,4,6,7,8}', 2),
    ('ht-m-j7-04', 'smr', '{2,3,5,6,8,9}', 2),
    ('ht-m-j7-04', 'cdn', '{1,3,4,5,7,9}', 4);

-- Cheval habituel de chaque joueur
CREATE TEMP TABLE tmp_hb_horse (player_code VARCHAR(50), horse_name VARCHAR(100));
INSERT INTO tmp_hb_horse VALUES
    ('msq-01', 'D''Artagnan'), ('msq-02', 'Mousquetaire'), ('msq-04', 'Tourbillon'), ('msq-05', 'Éclair de Loire'),
    ('msq-06', 'Vif-Argent'), ('msq-07', 'Gavroche'), ('msq-08', 'Panache'), ('msq-09', 'Brocéliande'),
    ('fur-01', 'Furia'), ('fur-03', 'Relámpago'), ('fur-04', 'Tormenta'), ('fur-05', 'Sol y Sombra'),
    ('fur-06', 'Alhambra'), ('fur-07', 'Valiente'), ('fur-08', 'Duende'), ('fur-09', 'Flamenco'),
    ('azz-01', 'Tempesta'), ('azz-02', 'Fulmine'), ('azz-03', 'Vento d''Oro'), ('azz-05', 'Cesare'),
    ('azz-07', 'Stella Azzurra'), ('azz-08', 'Gladiator'), ('azz-09', 'Vesuvio'), ('lus-02', 'Lusitano'),
    ('lus-03', 'Tejo'), ('lus-04', 'Atlântico'), ('lus-05', 'Douro'), ('lus-06', 'Fado'),
    ('lus-08', 'Bruma'), ('lus-09', 'Sintra'), ('ddo-01', 'Orage'), ('ddo-02', 'Atomium'),
    ('ddo-03', 'Foudre'), ('ddo-04', 'Lion d''Or'), ('ddo-06', 'Mistral'), ('ddo-07', 'Rafale'),
    ('ddo-08', 'Brabant'), ('ddo-09', 'Éclair Belge'), ('rln-01', 'Lancer'), ('rln-02', 'Sovereign'),
    ('rln-04', 'Albion'), ('rln-05', 'Tempest'), ('rln-06', 'Crown Jewel'), ('rln-08', 'Thames'),
    ('rln-09', 'Windsor'), ('lip-01', 'Neapolitano'), ('lip-03', 'Pluto'), ('lip-04', 'Conversano'),
    ('lip-06', 'Maestoso'), ('lip-07', 'Favory'), ('lip-09', 'Siglavy'), ('ork-01', 'Oranje'),
    ('ork-02', 'Tulpe'), ('ork-03', 'Storm'), ('ork-05', 'Rembrandt'), ('ork-07', 'Polder'),
    ('ork-08', 'Windmolen'), ('ork-09', 'Amstel'), ('pmp-01', 'Pampa'), ('pmp-02', 'Pampero'),
    ('pmp-03', 'Gaucho'), ('pmp-04', 'Zorzal'), ('pmp-05', 'Lucero'), ('pmp-07', 'Quebracho'),
    ('pmp-08', 'Hornero'), ('pmp-09', 'Cimarrón'), ('mpm-01', 'Maple'), ('mpm-02', 'Chinook'),
    ('mpm-04', 'Borealis'), ('mpm-05', 'Yukon'), ('mpm-06', 'Tundra'), ('mpm-07', 'Rocky'),
    ('mpm-09', 'Laurentide'), ('cel-01', 'Celeste'), ('cel-02', 'Charrúa'), ('cel-04', 'Río'),
    ('cel-06', 'Cimarron'), ('cel-08', 'Pampasol'), ('cel-09', 'Brisa'), ('stn-02', 'Steppe'),
    ('stn-03', 'Khan'), ('stn-05', 'Akhal'), ('stn-06', 'Tien Shan'), ('stn-07', 'Nomad'),
    ('stn-09', 'Berkut'), ('smr-01', 'Katana'), ('smr-02', 'Sakura'), ('smr-03', 'Shogun'),
    ('smr-05', 'Fujisan'), ('smr-06', 'Arashi'), ('smr-08', 'Hikari'), ('smr-09', 'Hayabusa'),
    ('cdn-01', 'Cóndor'), ('cdn-03', 'Andes'), ('cdn-04', 'Mistral del Sur'), ('cdn-05', 'Patagonia'),
    ('cdn-07', 'Araucano'), ('cdn-09', 'Atacama'), ('azt-01', 'Azteca'), ('azt-02', 'Quetzal'),
    ('azt-04', 'Jaguar'), ('azt-06', 'Sol Azteca'), ('azt-07', 'Mezcal'), ('azt-08', 'Sierra'),
    ('otb-01', 'Brumby'), ('otb-02', 'Outback'), ('otb-03', 'Uluru'), ('otb-04', 'Cyclone'),
    ('otb-05', 'Matilda'), ('otb-06', 'Tasman'), ('otb-08', 'Brolga'), ('otb-09', 'Kookaburra');

-- Événements : match, période (P = prolongation), secondes depuis le début de la période, type, joueur
CREATE TEMP TABLE tmp_hb_event (match_code VARCHAR(20), period VARCHAR(5), event_seconds INT, stat_code VARCHAR(50), player_code VARCHAR(50));
INSERT INTO tmp_hb_event VALUES
    ('hc-h1', '1', 52, 'goal', 'msq-01'), ('hc-h1', '1', 108, 'goal', 'cel-01'), ('hc-h1', '1', 155, 'goal', 'msq-02'),
    ('hc-h1', '1', 222, 'goal_penalty1', 'msq-04'), ('hc-h1', '1', 290, 'goal', 'cel-02'), ('hc-h1', '1', 355, 'goal', 'msq-05'),
    ('hc-h1', '1', 438, 'goal', 'cel-04'), ('hc-h1', '1', 520, 'goal', 'msq-02'), ('hc-h1', '2', 45, 'goal', 'msq-06'),
    ('hc-h1', '2', 118, 'goal', 'cel-06'), ('hc-h1', '2', 190, 'goal', 'msq-01'), ('hc-h1', '2', 262, 'goal_penalty2', 'cel-01'),
    ('hc-h1', '2', 315, 'yellow_card', 'cel-08'), ('hc-h1', '2', 365, 'goal', 'msq-07'), ('hc-h1', '2', 432, 'goal', 'cel-02'),
    ('hc-h1', '2', 485, 'goal_penalty1', 'msq-04'), ('hc-h1', '2', 535, 'goal', 'cel-09'), ('hc-h1', '2', 580, 'goal', 'msq-02'),
    ('hc-h2', '1', 72, 'goal', 'pmp-01'), ('hc-h2', '1', 150, 'goal', 'fur-01'), ('hc-h2', '1', 235, 'goal_penalty1', 'pmp-02'),
    ('hc-h2', '1', 320, 'goal', 'fur-03'), ('hc-h2', '1', 400, 'goal', 'pmp-03'), ('hc-h2', '1', 470, 'goal', 'fur-04'),
    ('hc-h2', '1', 525, 'goal', 'pmp-04'), ('hc-h2', '1', 575, 'goal', 'fur-05'), ('hc-h2', '2', 68, 'goal', 'pmp-05'),
    ('hc-h2', '2', 135, 'goal_penalty2', 'fur-01'), ('hc-h2', '2', 210, 'goal', 'pmp-01'), ('hc-h2', '2', 285, 'goal', 'fur-03'),
    ('hc-h2', '2', 350, 'yellow_card', 'fur-06'), ('hc-h2', '2', 395, 'goal', 'pmp-02'), ('hc-h2', '2', 445, 'goal', 'fur-07'),
    ('hc-h2', '2', 495, 'goal', 'pmp-07'), ('hc-h2', '2', 545, 'goal', 'fur-04'), ('hc-h2', '2', 588, 'goal', 'pmp-01'),
    ('hc-h3', '1', 75, 'goal', 'cel-01'), ('hc-h3', '1', 160, 'goal', 'fur-01'), ('hc-h3', '1', 245, 'goal_penalty1', 'cel-02'),
    ('hc-h3', '1', 330, 'goal', 'fur-03'), ('hc-h3', '1', 415, 'goal', 'cel-04'), ('hc-h3', '1', 490, 'goal', 'fur-04'),
    ('hc-h3', '1', 565, 'goal', 'fur-05'), ('hc-h3', '2', 65, 'goal', 'cel-06'), ('hc-h3', '2', 140, 'goal_penalty2', 'fur-06'),
    ('hc-h3', '2', 215, 'goal', 'cel-01'), ('hc-h3', '2', 290, 'goal', 'fur-01'), ('hc-h3', '2', 365, 'goal', 'cel-08'),
    ('hc-h3', '2', 435, 'goal', 'fur-03'), ('hc-h3', '2', 500, 'goal', 'cel-02'), ('hc-h3', '2', 550, 'goal', 'fur-07'),
    ('hc-h3', '2', 585, 'goal', 'fur-01'), ('hc-h4', '1', 58, 'goal', 'msq-01'), ('hc-h4', '1', 135, 'goal', 'pmp-01'),
    ('hc-h4', '1', 220, 'goal_penalty1', 'msq-02'), ('hc-h4', '1', 305, 'goal', 'pmp-02'), ('hc-h4', '1', 380, 'goal', 'msq-04'),
    ('hc-h4', '1', 455, 'goal', 'pmp-03'), ('hc-h4', '1', 530, 'goal', 'msq-05'), ('hc-h4', '1', 580, 'goal', 'pmp-04'),
    ('hc-h4', '2', 70, 'goal_penalty2', 'pmp-07'), ('hc-h4', '2', 155, 'goal', 'msq-06'), ('hc-h4', '2', 235, 'goal', 'pmp-01'),
    ('hc-h4', '2', 310, 'yellow_card', 'pmp-05'), ('hc-h4', '2', 355, 'goal', 'msq-01'), ('hc-h4', '2', 425, 'goal', 'pmp-02'),
    ('hc-h4', '2', 495, 'goal', 'msq-07'), ('hc-h4', '2', 545, 'goal', 'pmp-03'), ('hc-h4', '2', 585, 'goal', 'msq-02'),
    ('hc-h4', 'P', 134, 'goal', 'msq-02'), ('hc-h5', '1', 48, 'goal', 'ddo-01'), ('hc-h5', '1', 130, 'goal', 'mpm-01'),
    ('hc-h5', '1', 210, 'goal_penalty1', 'ddo-02'), ('hc-h5', '1', 295, 'goal', 'mpm-02'), ('hc-h5', '1', 380, 'goal', 'ddo-03'),
    ('hc-h5', '1', 465, 'goal', 'mpm-04'), ('hc-h5', '1', 550, 'goal', 'ddo-04'), ('hc-h5', '2', 65, 'goal', 'ddo-06'),
    ('hc-h5', '2', 150, 'goal_penalty2', 'mpm-05'), ('hc-h5', '2', 235, 'goal', 'ddo-01'), ('hc-h5', '2', 320, 'goal', 'mpm-01'),
    ('hc-h5', '2', 390, 'yellow_card', 'mpm-06'), ('hc-h5', '2', 435, 'goal', 'ddo-02'), ('hc-h5', '2', 515, 'goal', 'mpm-04'),
    ('hc-h5', '2', 570, 'goal', 'ddo-07'), ('hc-h6', '1', 80, 'goal', 'smr-01'), ('hc-h6', '1', 165, 'goal', 'azz-01'),
    ('hc-h6', '1', 250, 'goal_penalty1', 'azz-02'), ('hc-h6', '1', 335, 'goal', 'smr-02'), ('hc-h6', '1', 420, 'goal', 'azz-03'),
    ('hc-h6', '1', 505, 'goal', 'smr-03'), ('hc-h6', '1', 570, 'goal', 'azz-05'), ('hc-h6', '2', 65, 'goal', 'azz-07'),
    ('hc-h6', '2', 140, 'goal_penalty2', 'smr-05'), ('hc-h6', '2', 225, 'goal', 'azz-01'), ('hc-h6', '2', 290, 'yellow_card', 'smr-06'),
    ('hc-h6', '2', 330, 'goal', 'smr-01'), ('hc-h6', '2', 405, 'goal', 'azz-02'), ('hc-h6', '2', 470, 'goal', 'smr-02'),
    ('hc-h6', '2', 520, 'goal', 'azz-08'), ('hc-h6', '2', 555, 'goal', 'smr-08'), ('hc-h6', '2', 585, 'goal', 'azz-03'),
    ('hc-h7', '1', 65, 'goal', 'mpm-01'), ('hc-h7', '1', 148, 'goal', 'smr-01'), ('hc-h7', '1', 230, 'goal_penalty1', 'mpm-02'),
    ('hc-h7', '1', 315, 'goal', 'smr-02'), ('hc-h7', '1', 405, 'goal', 'mpm-04'), ('hc-h7', '1', 490, 'goal', 'smr-03'),
    ('hc-h7', '1', 560, 'goal', 'mpm-05'), ('hc-h7', '2', 55, 'goal', 'smr-05'), ('hc-h7', '2', 140, 'goal_penalty2', 'mpm-06'),
    ('hc-h7', '2', 225, 'goal', 'smr-01'), ('hc-h7', '2', 310, 'goal', 'mpm-01'), ('hc-h7', '2', 395, 'goal', 'smr-06'),
    ('hc-h7', '2', 480, 'goal', 'mpm-04'), ('hc-h7', '2', 560, 'goal', 'smr-02'), ('hc-h7', 'P', 108, 'goal', 'mpm-04'),
    ('hc-h8', '1', 70, 'goal', 'ddo-01'), ('hc-h8', '1', 155, 'goal', 'azz-01'), ('hc-h8', '1', 235, 'goal_penalty1', 'ddo-02'),
    ('hc-h8', '1', 315, 'goal', 'azz-02'), ('hc-h8', '1', 400, 'goal', 'ddo-03'), ('hc-h8', '1', 485, 'goal', 'azz-03'),
    ('hc-h8', '1', 565, 'goal', 'ddo-04'), ('hc-h8', '2', 62, 'goal', 'ddo-06'), ('hc-h8', '2', 145, 'goal_penalty2', 'azz-05'),
    ('hc-h8', '2', 230, 'goal', 'ddo-01'), ('hc-h8', '2', 310, 'goal', 'azz-01'), ('hc-h8', '2', 380, 'yellow_card', 'azz-07'),
    ('hc-h8', '2', 425, 'goal', 'ddo-02'), ('hc-h8', '2', 475, 'goal', 'azz-08'), ('hc-h8', '2', 520, 'goal', 'ddo-07'),
    ('hc-h8', '2', 555, 'goal', 'azz-02'), ('hc-h8', '2', 585, 'goal', 'ddo-01'), ('hc-q1', '1', 55, 'goal', 'rln-01'),
    ('hc-q1', '1', 130, 'goal', 'otb-01'), ('hc-q1', '1', 210, 'goal_penalty1', 'rln-02'), ('hc-q1', '1', 290, 'goal', 'otb-02'),
    ('hc-q1', '1', 375, 'goal', 'rln-04'), ('hc-q1', '1', 460, 'goal', 'otb-03'), ('hc-q1', '1', 540, 'goal', 'rln-05'),
    ('hc-q1', '2', 50, 'goal', 'otb-04'), ('hc-q1', '2', 125, 'goal_penalty2', 'rln-06'), ('hc-q1', '2', 205, 'goal', 'otb-01'),
    ('hc-q1', '2', 285, 'goal', 'rln-01'), ('hc-q1', '2', 360, 'yellow_card', 'otb-05'), ('hc-q1', '2', 430, 'goal', 'rln-04'),
    ('hc-q1', '2', 505, 'goal', 'otb-06'), ('hc-q1', '2', 580, 'goal', 'rln-08'), ('hc-q2', '1', 62, 'goal', 'azt-01'),
    ('hc-q2', '1', 145, 'goal', 'ork-01'), ('hc-q2', '1', 245, 'goal_penalty1', 'azt-02'), ('hc-q2', '1', 350, 'goal', 'ork-02'),
    ('hc-q2', '1', 450, 'goal', 'azt-04'), ('hc-q2', '2', 70, 'goal', 'azt-06'), ('hc-q2', '2', 155, 'goal_penalty2', 'ork-03'),
    ('hc-q2', '2', 240, 'goal', 'azt-01'), ('hc-q2', '2', 325, 'goal', 'ork-05'), ('hc-q2', '2', 410, 'goal', 'azt-07'),
    ('hc-q2', '2', 495, 'goal', 'ork-01'), ('hc-q2', '2', 570, 'goal', 'azt-02'), ('hc-q3', '1', 75, 'goal', 'otb-01'),
    ('hc-q3', '1', 160, 'goal', 'ork-01'), ('hc-q3', '1', 245, 'goal_penalty1', 'otb-02'), ('hc-q3', '1', 335, 'goal', 'ork-02'),
    ('hc-q3', '1', 430, 'goal', 'otb-03'), ('hc-q3', '1', 525, 'goal', 'ork-03'), ('hc-q3', '1', 575, 'goal', 'ork-05'),
    ('hc-q3', '2', 60, 'goal', 'otb-04'), ('hc-q3', '2', 150, 'goal_penalty2', 'ork-08'), ('hc-q3', '2', 240, 'goal', 'otb-01'),
    ('hc-q3', '2', 325, 'goal', 'ork-01'), ('hc-q3', '2', 400, 'yellow_card', 'ork-07'), ('hc-q3', '2', 450, 'goal', 'ork-05'),
    ('hc-q3', '2', 515, 'goal', 'otb-06'), ('hc-q3', '2', 580, 'goal', 'ork-02'), ('hc-q4', '1', 58, 'goal', 'rln-01'),
    ('hc-q4', '1', 135, 'goal', 'azt-01'), ('hc-q4', '1', 215, 'goal_penalty1', 'rln-02'), ('hc-q4', '1', 295, 'goal', 'azt-02'),
    ('hc-q4', '1', 380, 'goal', 'rln-04'), ('hc-q4', '1', 465, 'goal', 'azt-04'), ('hc-q4', '1', 545, 'goal', 'rln-05'),
    ('hc-q4', '2', 60, 'goal', 'rln-06'), ('hc-q4', '2', 135, 'goal_penalty2', 'azt-06'), ('hc-q4', '2', 210, 'goal', 'rln-01'),
    ('hc-q4', '2', 285, 'goal', 'azt-01'), ('hc-q4', '2', 360, 'goal', 'rln-02'), ('hc-q4', '2', 435, 'goal', 'azt-07'),
    ('hc-q4', '2', 490, 'goal', 'rln-08'), ('hc-q4', '2', 535, 'goal', 'azt-02'), ('hc-q4', '2', 580, 'goal', 'rln-04'),
    ('hc-d1', '1', 65, 'goal', 'lus-02'), ('hc-d1', '1', 150, 'goal', 'stn-02'), ('hc-d1', '1', 240, 'goal_penalty1', 'lus-03'),
    ('hc-d1', '1', 330, 'goal', 'lus-04'), ('hc-d1', '1', 425, 'goal', 'stn-03'), ('hc-d1', '1', 520, 'goal', 'lus-05'),
    ('hc-d1', '2', 65, 'goal', 'stn-05'), ('hc-d1', '2', 150, 'goal_penalty2', 'lus-06'), ('hc-d1', '2', 245, 'goal', 'stn-06'),
    ('hc-d1', '2', 340, 'goal', 'lus-02'), ('hc-d1', '2', 430, 'goal', 'stn-02'), ('hc-d1', '2', 510, 'goal', 'lus-05'),
    ('hc-d1', '2', 575, 'goal', 'lus-08'), ('hc-d2', '1', 70, 'goal', 'cdn-01'), ('hc-d2', '1', 155, 'goal', 'lip-01'),
    ('hc-d2', '1', 240, 'goal_penalty1', 'cdn-03'), ('hc-d2', '1', 330, 'goal', 'lip-03'), ('hc-d2', '1', 425, 'goal', 'cdn-04'),
    ('hc-d2', '1', 520, 'goal', 'lip-04'), ('hc-d2', '2', 65, 'goal', 'cdn-05'), ('hc-d2', '2', 150, 'goal_penalty2', 'lip-06'),
    ('hc-d2', '2', 245, 'goal', 'cdn-01'), ('hc-d2', '2', 340, 'goal', 'lip-01'), ('hc-d2', '2', 430, 'goal', 'cdn-07'),
    ('hc-d2', '2', 510, 'goal', 'lip-03'), ('hc-d2', '2', 575, 'goal', 'cdn-04'), ('hc-p3', '1', 68, 'goal', 'lip-01'),
    ('hc-p3', '1', 150, 'goal', 'stn-02'), ('hc-p3', '1', 235, 'goal_penalty1', 'lip-03'), ('hc-p3', '1', 320, 'goal', 'lip-04'),
    ('hc-p3', '1', 410, 'goal', 'stn-03'), ('hc-p3', '1', 505, 'goal', 'lip-06'), ('hc-p3', '2', 60, 'goal', 'stn-05'),
    ('hc-p3', '2', 145, 'goal_penalty2', 'lip-07'), ('hc-p3', '2', 235, 'goal', 'stn-06'), ('hc-p3', '2', 320, 'goal', 'lip-01'),
    ('hc-p3', '2', 410, 'goal', 'stn-09'), ('hc-p3', '2', 495, 'goal', 'lip-03'), ('hc-p3', '2', 570, 'goal', 'lip-09'),
    ('hc-f1', '1', 62, 'goal', 'lus-02'), ('hc-f1', '1', 138, 'goal', 'cdn-01'), ('hc-f1', '1', 214, 'goal_penalty1', 'lus-03'),
    ('hc-f1', '1', 288, 'goal', 'cdn-03'), ('hc-f1', '1', 365, 'goal', 'lus-04'), ('hc-f1', '1', 450, 'goal', 'cdn-04'),
    ('hc-f1', '1', 535, 'goal', 'lus-05'), ('hc-f1', '2', 55, 'goal', 'lus-06'), ('hc-f1', '2', 132, 'goal_penalty2', 'cdn-05'),
    ('hc-f1', '2', 210, 'goal', 'lus-02'), ('hc-f1', '2', 290, 'goal', 'cdn-01'), ('hc-f1', '2', 375, 'yellow_card', 'cdn-09'),
    ('hc-f1', '2', 425, 'goal', 'lus-05'), ('hc-f1', '2', 500, 'goal', 'cdn-07'), ('hc-f1', '2', 575, 'goal', 'lus-08'),
    ('ht-e-j1-01', '1', 50, 'goal', 'msq-01'), ('ht-e-j1-01', '1', 125, 'goal', 'ork-01'), ('ht-e-j1-01', '1', 200, 'goal_penalty1', 'msq-02'),
    ('ht-e-j1-01', '1', 280, 'goal', 'ork-05'), ('ht-e-j1-01', '1', 375, 'yellow_card', 'ork-08'), ('ht-e-j1-01', '1', 410, 'goal', 'msq-04'),
    ('ht-e-j1-01', '1', 490, 'goal', 'ork-02'), ('ht-e-j1-01', '1', 565, 'goal', 'msq-02'), ('ht-e-j1-01', '2', 65, 'goal', 'msq-01'),
    ('ht-e-j1-01', '2', 145, 'goal_penalty2', 'ork-03'), ('ht-e-j1-01', '2', 230, 'goal', 'msq-05'), ('ht-e-j1-01', '2', 315, 'goal', 'ork-01'),
    ('ht-e-j1-01', '2', 400, 'goal', 'msq-04'), ('ht-e-j1-01', '2', 475, 'goal', 'ork-05'), ('ht-e-j1-01', '2', 530, 'goal', 'msq-01'),
    ('ht-e-j1-01', '2', 580, 'goal', 'msq-02'), ('ht-e-j1-02', '1', 72, 'goal', 'fur-01'), ('ht-e-j1-02', '1', 155, 'goal', 'lip-01'),
    ('ht-e-j1-02', '1', 240, 'goal_penalty1', 'fur-03'), ('ht-e-j1-02', '1', 330, 'goal', 'lip-03'), ('ht-e-j1-02', '1', 425, 'goal', 'fur-04'),
    ('ht-e-j1-02', '1', 520, 'goal', 'fur-01'), ('ht-e-j1-02', '2', 65, 'goal', 'lip-04'), ('ht-e-j1-02', '2', 150, 'goal_penalty2', 'fur-05'),
    ('ht-e-j1-02', '2', 245, 'goal', 'lip-01'), ('ht-e-j1-02', '2', 340, 'goal', 'fur-03'), ('ht-e-j1-02', '2', 430, 'goal', 'lip-03'),
    ('ht-e-j1-02', '2', 470, 'yellow_card', 'lip-07'), ('ht-e-j1-02', '2', 515, 'goal', 'fur-04'), ('ht-e-j1-02', '2', 570, 'goal', 'fur-01'),
    ('ht-e-j1-03', '1', 60, 'goal', 'azz-01'), ('ht-e-j1-03', '1', 140, 'goal', 'rln-01'), ('ht-e-j1-03', '1', 225, 'goal_penalty1', 'azz-02'),
    ('ht-e-j1-03', '1', 310, 'goal', 'rln-02'), ('ht-e-j1-03', '1', 395, 'goal', 'azz-03'), ('ht-e-j1-03', '1', 480, 'goal', 'rln-04'),
    ('ht-e-j1-03', '1', 560, 'goal', 'azz-01'), ('ht-e-j1-03', '2', 70, 'goal', 'rln-02'), ('ht-e-j1-03', '2', 155, 'goal_penalty2', 'azz-02'),
    ('ht-e-j1-03', '2', 240, 'goal', 'rln-01'), ('ht-e-j1-03', '2', 325, 'goal', 'azz-05'), ('ht-e-j1-03', '2', 410, 'goal', 'rln-05'),
    ('ht-e-j1-03', '2', 492, 'yellow_card', 'rln-08'), ('ht-e-j1-03', '2', 535, 'goal', 'azz-03'), ('ht-e-j1-03', '2', 585, 'goal', 'rln-04'),
    ('ht-e-j1-04', '1', 65, 'goal', 'ddo-01'), ('ht-e-j1-04', '1', 145, 'goal', 'lus-02'), ('ht-e-j1-04', '1', 230, 'goal_penalty1', 'ddo-02'),
    ('ht-e-j1-04', '1', 315, 'goal', 'lus-05'), ('ht-e-j1-04', '1', 400, 'goal', 'ddo-03'), ('ht-e-j1-04', '1', 485, 'goal', 'lus-03'),
    ('ht-e-j1-04', '1', 560, 'goal', 'ddo-02'), ('ht-e-j1-04', '2', 70, 'goal', 'lus-04'), ('ht-e-j1-04', '2', 155, 'goal_penalty2', 'ddo-01'),
    ('ht-e-j1-04', '2', 240, 'goal', 'lus-02'), ('ht-e-j1-04', '2', 325, 'goal', 'ddo-04'), ('ht-e-j1-04', '2', 410, 'goal', 'ddo-03'),
    ('ht-e-j1-04', '2', 495, 'goal', 'lus-05'), ('ht-e-j1-04', '2', 555, 'red_card', 'lus-08'), ('ht-e-j1-04', '2', 580, 'goal', 'ddo-02'),
    ('ht-m-j1-01', '1', 55, 'goal', 'pmp-01'), ('ht-m-j1-01', '1', 132, 'goal', 'otb-01'), ('ht-m-j1-01', '1', 210, 'goal_penalty1', 'pmp-02'),
    ('ht-m-j1-01', '1', 290, 'goal', 'otb-04'), ('ht-m-j1-01', '1', 370, 'goal', 'pmp-03'), ('ht-m-j1-01', '1', 425, 'yellow_card', 'otb-06'),
    ('ht-m-j1-01', '1', 470, 'goal', 'pmp-01'), ('ht-m-j1-01', '1', 555, 'goal', 'otb-02'), ('ht-m-j1-01', '2', 65, 'goal', 'pmp-04'),
    ('ht-m-j1-01', '2', 145, 'goal_penalty2', 'otb-03'), ('ht-m-j1-01', '2', 230, 'goal', 'pmp-02'), ('ht-m-j1-01', '2', 315, 'goal', 'otb-01'),
    ('ht-m-j1-01', '2', 400, 'goal', 'pmp-05'), ('ht-m-j1-01', '2', 485, 'goal', 'otb-04'), ('ht-m-j1-01', '2', 540, 'goal', 'pmp-03'),
    ('ht-m-j1-01', '2', 582, 'goal', 'pmp-01'), ('ht-m-j1-02', '1', 68, 'goal', 'mpm-01'), ('ht-m-j1-02', '1', 145, 'goal', 'azt-01'),
    ('ht-m-j1-02', '1', 225, 'goal_penalty1', 'mpm-04'), ('ht-m-j1-02', '1', 310, 'goal', 'azt-02'), ('ht-m-j1-02', '1', 395, 'goal', 'mpm-02'),
    ('ht-m-j1-02', '1', 480, 'goal', 'azt-04'), ('ht-m-j1-02', '1', 560, 'goal', 'mpm-04'), ('ht-m-j1-02', '2', 75, 'goal', 'mpm-01'),
    ('ht-m-j1-02', '2', 160, 'goal_penalty2', 'azt-01'), ('ht-m-j1-02', '2', 270, 'yellow_card', 'azt-06'), ('ht-m-j1-02', '2', 320, 'goal', 'mpm-05'),
    ('ht-m-j1-02', '2', 405, 'goal', 'azt-08'), ('ht-m-j1-02', '2', 490, 'goal', 'mpm-02'), ('ht-m-j1-02', '2', 545, 'goal', 'azt-02'),
    ('ht-m-j1-02', '2', 585, 'goal', 'mpm-04'), ('ht-m-j1-03', '1', 75, 'goal', 'cel-01'), ('ht-m-j1-03', '1', 165, 'goal', 'cdn-01'),
    ('ht-m-j1-03', '1', 255, 'goal_penalty1', 'cel-02'), ('ht-m-j1-03', '1', 350, 'goal', 'cdn-04'), ('ht-m-j1-03', '1', 440, 'goal', 'cel-04'),
    ('ht-m-j1-03', '1', 525, 'yellow_card', 'cdn-07'), ('ht-m-j1-03', '2', 70, 'goal', 'cel-01'), ('ht-m-j1-03', '2', 160, 'goal_penalty2', 'cdn-03'),
    ('ht-m-j1-03', '2', 250, 'goal', 'cel-02'), ('ht-m-j1-03', '2', 345, 'goal', 'cdn-01'), ('ht-m-j1-03', '2', 435, 'goal', 'cel-06'),
    ('ht-m-j1-03', '2', 510, 'goal', 'cdn-04'), ('ht-m-j1-03', '2', 575, 'goal', 'cel-01'), ('ht-m-j1-04', '1', 70, 'goal', 'smr-01'),
    ('ht-m-j1-04', '1', 155, 'goal', 'stn-03'), ('ht-m-j1-04', '1', 240, 'goal_penalty1', 'smr-02'), ('ht-m-j1-04', '1', 325, 'goal', 'stn-02'),
    ('ht-m-j1-04', '1', 410, 'goal', 'smr-03'), ('ht-m-j1-04', '1', 500, 'goal', 'smr-02'), ('ht-m-j1-04', '2', 65, 'goal', 'stn-05'),
    ('ht-m-j1-04', '2', 150, 'goal_penalty2', 'smr-01'), ('ht-m-j1-04', '2', 245, 'goal', 'stn-06'), ('ht-m-j1-04', '2', 330, 'goal', 'smr-03'),
    ('ht-m-j1-04', '2', 360, 'yellow_card', 'stn-09'), ('ht-m-j1-04', '2', 435, 'goal', 'stn-03'), ('ht-m-j1-04', '2', 510, 'goal', 'smr-08'),
    ('ht-m-j1-04', '2', 575, 'goal', 'smr-02'), ('ht-e-j1-03', 'P', 105, 'goal', 'azz-01'), ('ht-e-j2-01', '1', 65, 'goal', 'msq-01'),
    ('ht-e-j2-01', '1', 135, 'goal', 'lip-01'), ('ht-e-j2-01', '1', 210, 'goal', 'msq-02'), ('ht-e-j2-01', '1', 285, 'goal', 'msq-04'),
    ('ht-e-j2-01', '1', 370, 'goal', 'lip-03'), ('ht-e-j2-01', '1', 455, 'goal', 'msq-05'), ('ht-e-j2-01', '1', 545, 'goal', 'msq-06'),
    ('ht-e-j2-01', '2', 75, 'goal', 'msq-07'), ('ht-e-j2-01', '2', 150, 'goal', 'lip-04'), ('ht-e-j2-01', '2', 240, 'goal', 'msq-01'),
    ('ht-e-j2-01', '2', 325, 'goal', 'msq-02'), ('ht-e-j2-01', '2', 410, 'goal', 'lip-06'), ('ht-e-j2-01', '2', 495, 'goal', 'msq-04'),
    ('ht-e-j2-01', '2', 570, 'goal', 'msq-05'), ('ht-e-j2-02', '1', 70, 'goal', 'ork-01'), ('ht-e-j2-02', '1', 155, 'goal', 'rln-01'),
    ('ht-e-j2-02', '1', 235, 'goal', 'ork-02'), ('ht-e-j2-02', '1', 320, 'goal', 'rln-02'), ('ht-e-j2-02', '1', 405, 'goal', 'ork-03'),
    ('ht-e-j2-02', '1', 490, 'goal', 'rln-04'), ('ht-e-j2-02', '1', 565, 'goal', 'ork-05'), ('ht-e-j2-02', '2', 65, 'goal', 'rln-05'),
    ('ht-e-j2-02', '2', 160, 'goal', 'ork-07'), ('ht-e-j2-02', '2', 255, 'goal', 'rln-06'), ('ht-e-j2-02', '2', 350, 'goal', 'ork-08'),
    ('ht-e-j2-02', '2', 445, 'goal', 'rln-08'), ('ht-e-j2-02', '2', 550, 'goal', 'ork-01'), ('ht-e-j2-03', '1', 55, 'goal', 'fur-01'),
    ('ht-e-j2-03', '1', 130, 'goal', 'ddo-01'), ('ht-e-j2-03', '1', 205, 'goal', 'fur-03'), ('ht-e-j2-03', '1', 280, 'goal', 'ddo-02'),
    ('ht-e-j2-03', '1', 365, 'goal', 'fur-04'), ('ht-e-j2-03', '1', 450, 'goal', 'ddo-03'), ('ht-e-j2-03', '1', 540, 'goal', 'fur-05'),
    ('ht-e-j2-03', '2', 50, 'goal', 'ddo-04'), ('ht-e-j2-03', '2', 125, 'goal', 'fur-06'), ('ht-e-j2-03', '2', 200, 'goal', 'ddo-06'),
    ('ht-e-j2-03', '2', 275, 'goal', 'fur-07'), ('ht-e-j2-03', '2', 350, 'goal', 'ddo-07'), ('ht-e-j2-03', '2', 430, 'goal', 'fur-01'),
    ('ht-e-j2-03', '2', 495, 'goal', 'ddo-01'), ('ht-e-j2-03', '2', 545, 'goal', 'fur-03'), ('ht-e-j2-03', '2', 585, 'goal', 'fur-04'),
    ('ht-e-j2-04', '1', 72, 'goal', 'azz-01'), ('ht-e-j2-04', '1', 160, 'goal', 'lus-02'), ('ht-e-j2-04', '1', 245, 'goal', 'azz-02'),
    ('ht-e-j2-04', '1', 330, 'goal', 'azz-03'), ('ht-e-j2-04', '1', 420, 'goal', 'lus-03'), ('ht-e-j2-04', '1', 520, 'goal', 'azz-05'),
    ('ht-e-j2-04', '2', 65, 'goal', 'lus-04'), ('ht-e-j2-04', '2', 150, 'goal', 'azz-07'), ('ht-e-j2-04', '2', 240, 'goal', 'lus-05'),
    ('ht-e-j2-04', '2', 325, 'goal', 'azz-08'), ('ht-e-j2-04', '2', 410, 'goal', 'lus-06'), ('ht-e-j2-04', '2', 495, 'goal', 'azz-01'),
    ('ht-e-j2-04', '2', 570, 'goal', 'azz-02'), ('ht-e-j3-01', '1', 50, 'goal', 'msq-01'), ('ht-e-j3-01', '1', 120, 'goal', 'rln-01'),
    ('ht-e-j3-01', '1', 195, 'goal', 'msq-02'), ('ht-e-j3-01', '1', 270, 'goal', 'rln-02'), ('ht-e-j3-01', '1', 345, 'goal', 'msq-04'),
    ('ht-e-j3-01', '1', 420, 'goal', 'msq-06'), ('ht-e-j3-01', '1', 495, 'goal', 'rln-04'), ('ht-e-j3-01', '1', 560, 'goal', 'msq-07'),
    ('ht-e-j3-01', '2', 45, 'goal', 'msq-08'), ('ht-e-j3-01', '2', 115, 'goal', 'rln-05'), ('ht-e-j3-01', '2', 190, 'goal', 'msq-01'),
    ('ht-e-j3-01', '2', 260, 'goal', 'rln-06'), ('ht-e-j3-01', '2', 335, 'goal', 'msq-02'), ('ht-e-j3-01', '2', 405, 'goal', 'msq-04'),
    ('ht-e-j3-01', '2', 475, 'goal', 'rln-09'), ('ht-e-j3-01', '2', 530, 'goal', 'msq-06'), ('ht-e-j3-01', '2', 580, 'goal', 'msq-07'),
    ('ht-e-j3-02', '1', 70, 'goal', 'ddo-01'), ('ht-e-j3-02', '1', 155, 'goal', 'lip-01'), ('ht-e-j3-02', '1', 240, 'goal', 'ddo-02'),
    ('ht-e-j3-02', '1', 325, 'goal', 'lip-03'), ('ht-e-j3-02', '1', 410, 'goal', 'ddo-03'), ('ht-e-j3-02', '1', 510, 'goal', 'ddo-06'),
    ('ht-e-j3-02', '2', 65, 'goal', 'lip-04'), ('ht-e-j3-02', '2', 145, 'goal', 'ddo-07'), ('ht-e-j3-02', '2', 230, 'goal', 'lip-06'),
    ('ht-e-j3-02', '2', 315, 'goal', 'ddo-08'), ('ht-e-j3-02', '2', 400, 'goal', 'lip-07'), ('ht-e-j3-02', '2', 485, 'goal', 'ddo-01'),
    ('ht-e-j3-02', '2', 560, 'goal', 'ddo-02'), ('ht-e-j3-03', '1', 75, 'goal', 'ork-01'), ('ht-e-j3-03', '1', 165, 'goal', 'lus-02'),
    ('ht-e-j3-03', '1', 255, 'goal', 'ork-02'), ('ht-e-j3-03', '1', 345, 'goal', 'lus-03'), ('ht-e-j3-03', '1', 435, 'goal', 'ork-03'),
    ('ht-e-j3-03', '1', 530, 'goal', 'lus-04'), ('ht-e-j3-03', '2', 70, 'goal', 'lus-05'), ('ht-e-j3-03', '2', 160, 'goal', 'ork-05'),
    ('ht-e-j3-03', '2', 250, 'goal', 'lus-06'), ('ht-e-j3-03', '2', 340, 'goal', 'ork-07'), ('ht-e-j3-03', '2', 430, 'goal', 'lus-09'),
    ('ht-e-j3-03', '2', 525, 'goal', 'ork-09'), ('ht-e-j3-03', 'P', 112, 'goal', 'ork-01'), ('ht-e-j3-04', '1', 60, 'goal', 'fur-01'),
    ('ht-e-j3-04', '1', 140, 'goal', 'azz-01'), ('ht-e-j3-04', '1', 220, 'goal', 'fur-03'), ('ht-e-j3-04', '1', 300, 'goal', 'azz-02'),
    ('ht-e-j3-04', '1', 385, 'goal', 'fur-04'), ('ht-e-j3-04', '1', 470, 'goal', 'azz-03'), ('ht-e-j3-04', '1', 550, 'goal', 'fur-06'),
    ('ht-e-j3-04', '2', 65, 'goal', 'azz-05'), ('ht-e-j3-04', '2', 145, 'goal', 'fur-07'), ('ht-e-j3-04', '2', 225, 'goal', 'azz-08'),
    ('ht-e-j3-04', '2', 305, 'goal', 'fur-08'), ('ht-e-j3-04', '2', 385, 'goal', 'azz-09'), ('ht-e-j3-04', '2', 465, 'goal', 'fur-01'),
    ('ht-e-j3-04', '2', 525, 'goal', 'azz-01'), ('ht-e-j3-04', '2', 575, 'goal', 'fur-03'), ('ht-e-j4-01', '1', 55, 'goal', 'msq-01'),
    ('ht-e-j4-01', '1', 130, 'goal', 'ddo-01'), ('ht-e-j4-01', '1', 205, 'goal', 'msq-02'), ('ht-e-j4-01', '1', 280, 'goal', 'ddo-02'),
    ('ht-e-j4-01', '1', 360, 'goal', 'msq-05'), ('ht-e-j4-01', '1', 440, 'goal', 'ddo-04'), ('ht-e-j4-01', '1', 530, 'goal', 'msq-06'),
    ('ht-e-j4-01', '2', 50, 'goal', 'ddo-06'), ('ht-e-j4-01', '2', 125, 'goal', 'msq-08'), ('ht-e-j4-01', '2', 200, 'goal', 'ddo-08'),
    ('ht-e-j4-01', '2', 275, 'goal', 'msq-09'), ('ht-e-j4-01', '2', 350, 'goal', 'ddo-09'), ('ht-e-j4-01', '2', 425, 'goal', 'msq-01'),
    ('ht-e-j4-01', '2', 490, 'goal', 'ddo-01'), ('ht-e-j4-01', '2', 535, 'goal', 'msq-02'), ('ht-e-j4-01', '2', 580, 'goal', 'msq-05'),
    ('ht-e-j4-02', '1', 80, 'goal', 'rln-01'), ('ht-e-j4-02', '1', 185, 'goal', 'lus-02'), ('ht-e-j4-02', '1', 290, 'goal', 'rln-02'),
    ('ht-e-j4-02', '1', 395, 'goal', 'lus-03'), ('ht-e-j4-02', '1', 500, 'goal', 'rln-04'), ('ht-e-j4-02', '2', 75, 'goal', 'lus-04'),
    ('ht-e-j4-02', '2', 170, 'goal', 'rln-06'), ('ht-e-j4-02', '2', 265, 'goal', 'lus-06'), ('ht-e-j4-02', '2', 360, 'goal', 'rln-08'),
    ('ht-e-j4-02', '2', 455, 'goal', 'lus-08'), ('ht-e-j4-02', '2', 555, 'goal', 'rln-09'), ('ht-e-j4-03', '1', 70, 'goal', 'azz-01'),
    ('ht-e-j4-03', '1', 155, 'goal', 'lip-01'), ('ht-e-j4-03', '1', 240, 'goal', 'azz-02'), ('ht-e-j4-03', '1', 330, 'goal', 'lip-03'),
    ('ht-e-j4-03', '1', 425, 'goal', 'azz-03'), ('ht-e-j4-03', '1', 525, 'goal', 'azz-07'), ('ht-e-j4-03', '2', 65, 'goal', 'azz-08'),
    ('ht-e-j4-03', '2', 150, 'goal', 'lip-04'), ('ht-e-j4-03', '2', 240, 'goal', 'azz-09'), ('ht-e-j4-03', '2', 325, 'goal', 'lip-06'),
    ('ht-e-j4-03', '2', 415, 'goal', 'azz-01'), ('ht-e-j4-03', '2', 500, 'goal', 'azz-02'), ('ht-e-j4-03', '2', 570, 'goal', 'azz-03'),
    ('ht-e-j4-04', '1', 70, 'goal', 'fur-01'), ('ht-e-j4-04', '1', 155, 'goal', 'ork-01'), ('ht-e-j4-04', '1', 240, 'goal', 'fur-03'),
    ('ht-e-j4-04', '1', 330, 'goal', 'ork-02'), ('ht-e-j4-04', '1', 425, 'goal', 'fur-05'), ('ht-e-j4-04', '1', 525, 'goal', 'fur-06'),
    ('ht-e-j4-04', '2', 65, 'goal', 'ork-03'), ('ht-e-j4-04', '2', 150, 'goal', 'fur-08'), ('ht-e-j4-04', '2', 240, 'goal', 'ork-07'),
    ('ht-e-j4-04', '2', 325, 'goal', 'fur-09'), ('ht-e-j4-04', '2', 415, 'goal', 'ork-08'), ('ht-e-j4-04', '2', 500, 'goal', 'fur-01'),
    ('ht-e-j4-04', '2', 570, 'goal', 'fur-03'), ('ht-e-j5-01', '1', 60, 'goal', 'msq-02'), ('ht-e-j5-01', '1', 140, 'goal', 'lus-02'),
    ('ht-e-j5-01', '1', 225, 'goal', 'msq-04'), ('ht-e-j5-01', '1', 310, 'goal', 'msq-05'), ('ht-e-j5-01', '1', 395, 'goal', 'lus-03'),
    ('ht-e-j5-01', '1', 480, 'goal', 'msq-06'), ('ht-e-j5-01', '1', 560, 'goal', 'msq-07'), ('ht-e-j5-01', '2', 55, 'goal', 'msq-09'),
    ('ht-e-j5-01', '2', 135, 'goal', 'lus-05'), ('ht-e-j5-01', '2', 215, 'goal', 'msq-02'), ('ht-e-j5-01', '2', 295, 'goal', 'lus-06'),
    ('ht-e-j5-01', '2', 375, 'goal', 'msq-04'), ('ht-e-j5-01', '2', 455, 'goal', 'lus-08'), ('ht-e-j5-01', '2', 520, 'goal', 'msq-05'),
    ('ht-e-j5-01', '2', 575, 'goal', 'msq-06'), ('ht-e-j5-02', '1', 50, 'goal', 'ddo-02'), ('ht-e-j5-02', '1', 120, 'goal', 'azz-01'),
    ('ht-e-j5-02', '1', 195, 'goal', 'ddo-03'), ('ht-e-j5-02', '1', 270, 'goal', 'azz-02'), ('ht-e-j5-02', '1', 345, 'goal', 'ddo-04'),
    ('ht-e-j5-02', '1', 420, 'goal', 'azz-05'), ('ht-e-j5-02', '1', 495, 'goal', 'ddo-06'), ('ht-e-j5-02', '1', 560, 'goal', 'azz-07'),
    ('ht-e-j5-02', '2', 55, 'goal', 'azz-08'), ('ht-e-j5-02', '2', 130, 'goal', 'ddo-07'), ('ht-e-j5-02', '2', 205, 'goal', 'azz-09'),
    ('ht-e-j5-02', '2', 280, 'goal', 'ddo-09'), ('ht-e-j5-02', '2', 355, 'goal', 'azz-01'), ('ht-e-j5-02', '2', 430, 'goal', 'ddo-02'),
    ('ht-e-j5-02', '2', 505, 'goal', 'azz-02'), ('ht-e-j5-02', '2', 575, 'goal', 'ddo-03'), ('ht-e-j5-02', 'P', 125, 'goal', 'ddo-02'),
    ('ht-e-j5-03', '1', 70, 'goal', 'fur-01'), ('ht-e-j5-03', '1', 150, 'goal', 'rln-01'), ('ht-e-j5-03', '1', 230, 'goal', 'fur-04'),
    ('ht-e-j5-03', '1', 315, 'goal', 'rln-02'), ('ht-e-j5-03', '1', 400, 'goal', 'fur-05'), ('ht-e-j5-03', '1', 500, 'goal', 'fur-06'),
    ('ht-e-j5-03', '2', 55, 'goal', 'rln-05'), ('ht-e-j5-03', '2', 135, 'goal', 'fur-07'), ('ht-e-j5-03', '2', 215, 'goal', 'rln-06'),
    ('ht-e-j5-03', '2', 295, 'goal', 'fur-09'), ('ht-e-j5-03', '2', 375, 'goal', 'rln-08'), ('ht-e-j5-03', '2', 455, 'goal', 'fur-01'),
    ('ht-e-j5-03', '2', 520, 'goal', 'fur-04'), ('ht-e-j5-03', '2', 575, 'goal', 'fur-05'), ('ht-e-j5-04', '1', 75, 'goal', 'ork-01'),
    ('ht-e-j5-04', '1', 165, 'goal', 'lip-01'), ('ht-e-j5-04', '1', 255, 'goal', 'ork-02'), ('ht-e-j5-04', '1', 345, 'goal', 'lip-03'),
    ('ht-e-j5-04', '1', 435, 'goal', 'ork-05'), ('ht-e-j5-04', '1', 530, 'goal', 'lip-04'), ('ht-e-j5-04', '2', 65, 'goal', 'lip-06'),
    ('ht-e-j5-04', '2', 150, 'goal', 'ork-07'), ('ht-e-j5-04', '2', 235, 'goal', 'lip-07'), ('ht-e-j5-04', '2', 320, 'goal', 'ork-08'),
    ('ht-e-j5-04', '2', 405, 'goal', 'lip-09'), ('ht-e-j5-04', '2', 490, 'goal', 'ork-09'), ('ht-e-j5-04', '2', 570, 'goal', 'ork-01'),
    ('ht-e-j6-01', '1', 60, 'goal', 'msq-01'), ('ht-e-j6-01', '1', 140, 'goal', 'azz-01'), ('ht-e-j6-01', '1', 220, 'goal', 'msq-02'),
    ('ht-e-j6-01', '1', 300, 'goal', 'azz-03'), ('ht-e-j6-01', '1', 385, 'goal', 'msq-04'), ('ht-e-j6-01', '1', 470, 'goal', 'azz-05'),
    ('ht-e-j6-01', '1', 550, 'goal', 'msq-07'), ('ht-e-j6-01', '2', 55, 'goal', 'azz-07'), ('ht-e-j6-01', '2', 135, 'goal', 'msq-08'),
    ('ht-e-j6-01', '2', 215, 'goal', 'azz-08'), ('ht-e-j6-01', '2', 295, 'goal', 'msq-09'), ('ht-e-j6-01', '2', 375, 'goal', 'azz-09'),
    ('ht-e-j6-01', '2', 455, 'goal', 'msq-01'), ('ht-e-j6-01', '2', 520, 'goal', 'msq-02'), ('ht-e-j6-01', '2', 575, 'goal', 'msq-04'),
    ('ht-e-j6-02', '1', 75, 'goal', 'fur-03'), ('ht-e-j6-02', '1', 170, 'goal', 'lus-02'), ('ht-e-j6-02', '1', 265, 'goal', 'fur-04'),
    ('ht-e-j6-02', '1', 360, 'goal', 'lus-04'), ('ht-e-j6-02', '1', 465, 'goal', 'fur-05'), ('ht-e-j6-02', '2', 70, 'goal', 'lus-05'),
    ('ht-e-j6-02', '2', 155, 'goal', 'fur-07'), ('ht-e-j6-02', '2', 240, 'goal', 'lus-06'), ('ht-e-j6-02', '2', 325, 'goal', 'fur-08'),
    ('ht-e-j6-02', '2', 410, 'goal', 'lus-08'), ('ht-e-j6-02', '2', 495, 'goal', 'fur-09'), ('ht-e-j6-02', '2', 565, 'goal', 'fur-03'),
    ('ht-e-j6-03', '1', 60, 'goal', 'ddo-01'), ('ht-e-j6-03', '1', 140, 'goal', 'ork-01'), ('ht-e-j6-03', '1', 220, 'goal', 'ddo-02'),
    ('ht-e-j6-03', '1', 300, 'goal', 'ork-03'), ('ht-e-j6-03', '1', 385, 'goal', 'ddo-03'), ('ht-e-j6-03', '1', 470, 'goal', 'ork-05'),
    ('ht-e-j6-03', '1', 550, 'goal', 'ddo-07'), ('ht-e-j6-03', '2', 55, 'goal', 'ddo-08'), ('ht-e-j6-03', '2', 135, 'goal', 'ork-07'),
    ('ht-e-j6-03', '2', 215, 'goal', 'ddo-09'), ('ht-e-j6-03', '2', 295, 'goal', 'ork-08'), ('ht-e-j6-03', '2', 375, 'goal', 'ddo-01'),
    ('ht-e-j6-03', '2', 455, 'goal', 'ork-09'), ('ht-e-j6-03', '2', 520, 'goal', 'ddo-02'), ('ht-e-j6-03', '2', 575, 'goal', 'ddo-03'),
    ('ht-e-j6-04', '1', 75, 'goal', 'rln-01'), ('ht-e-j6-04', '1', 170, 'goal', 'lip-01'), ('ht-e-j6-04', '1', 265, 'goal', 'rln-04'),
    ('ht-e-j6-04', '1', 360, 'goal', 'rln-05'), ('ht-e-j6-04', '1', 455, 'goal', 'lip-03'), ('ht-e-j6-04', '1', 545, 'goal', 'rln-06'),
    ('ht-e-j6-04', '2', 70, 'goal', 'lip-04'), ('ht-e-j6-04', '2', 165, 'goal', 'rln-08'), ('ht-e-j6-04', '2', 260, 'goal', 'rln-09'),
    ('ht-e-j6-04', '2', 355, 'goal', 'lip-06'), ('ht-e-j6-04', '2', 450, 'goal', 'rln-01'), ('ht-e-j6-04', '2', 545, 'goal', 'rln-04'),
    ('ht-e-j7-01', '1', 55, 'goal', 'msq-01'), ('ht-e-j7-01', '1', 125, 'goal', 'fur-01'), ('ht-e-j7-01', '1', 195, 'goal', 'msq-04'),
    ('ht-e-j7-01', '1', 265, 'goal', 'fur-03'), ('ht-e-j7-01', '1', 340, 'goal', 'msq-05'), ('ht-e-j7-01', '1', 415, 'goal', 'fur-04'),
    ('ht-e-j7-01', '1', 490, 'goal', 'msq-06'), ('ht-e-j7-01', '1', 560, 'goal', 'fur-05'), ('ht-e-j7-01', '2', 50, 'goal', 'msq-07'),
    ('ht-e-j7-01', '2', 120, 'goal', 'fur-08'), ('ht-e-j7-01', '2', 190, 'goal', 'msq-08'), ('ht-e-j7-01', '2', 260, 'goal', 'fur-09'),
    ('ht-e-j7-01', '2', 335, 'goal', 'msq-01'), ('ht-e-j7-01', '2', 405, 'goal', 'fur-01'), ('ht-e-j7-01', '2', 475, 'goal', 'msq-04'),
    ('ht-e-j7-01', '2', 530, 'goal', 'fur-03'), ('ht-e-j7-01', '2', 580, 'goal', 'msq-05'), ('ht-e-j7-02', '1', 55, 'goal', 'azz-02'),
    ('ht-e-j7-02', '1', 130, 'goal', 'ork-02'), ('ht-e-j7-02', '1', 205, 'goal', 'azz-03'), ('ht-e-j7-02', '1', 280, 'goal', 'ork-03'),
    ('ht-e-j7-02', '1', 355, 'goal', 'azz-05'), ('ht-e-j7-02', '1', 430, 'goal', 'azz-07'), ('ht-e-j7-02', '1', 500, 'goal', 'ork-05'),
    ('ht-e-j7-02', '1', 565, 'goal', 'azz-08'), ('ht-e-j7-02', '2', 60, 'goal', 'azz-09'), ('ht-e-j7-02', '2', 135, 'goal', 'ork-07'),
    ('ht-e-j7-02', '2', 210, 'goal', 'azz-02'), ('ht-e-j7-02', '2', 285, 'goal', 'ork-08'), ('ht-e-j7-02', '2', 360, 'goal', 'azz-03'),
    ('ht-e-j7-02', '2', 435, 'goal', 'ork-09'), ('ht-e-j7-02', '2', 510, 'goal', 'azz-05'), ('ht-e-j7-02', '2', 575, 'goal', 'azz-07'),
    ('ht-e-j7-03', '1', 75, 'goal', 'lus-03'), ('ht-e-j7-03', '1', 170, 'goal', 'lip-01'), ('ht-e-j7-03', '1', 265, 'goal', 'lus-04'),
    ('ht-e-j7-03', '1', 370, 'goal', 'lip-03'), ('ht-e-j7-03', '1', 495, 'goal', 'lus-05'), ('ht-e-j7-03', '2', 65, 'goal', 'lip-04'),
    ('ht-e-j7-03', '2', 150, 'goal', 'lus-06'), ('ht-e-j7-03', '2', 235, 'goal', 'lip-06'), ('ht-e-j7-03', '2', 320, 'goal', 'lus-08'),
    ('ht-e-j7-03', '2', 405, 'goal', 'lip-07'), ('ht-e-j7-03', '2', 490, 'goal', 'lus-09'), ('ht-e-j7-03', '2', 570, 'goal', 'lus-03'),
    ('ht-e-j7-04', '1', 65, 'goal', 'ddo-01'), ('ht-e-j7-04', '1', 145, 'goal', 'rln-02'), ('ht-e-j7-04', '1', 225, 'goal', 'ddo-03'),
    ('ht-e-j7-04', '1', 305, 'goal', 'rln-04'), ('ht-e-j7-04', '1', 385, 'goal', 'ddo-04'), ('ht-e-j7-04', '1', 465, 'goal', 'rln-05'),
    ('ht-e-j7-04', '1', 550, 'goal', 'ddo-06'), ('ht-e-j7-04', '2', 60, 'goal', 'rln-06'), ('ht-e-j7-04', '2', 140, 'goal', 'ddo-07'),
    ('ht-e-j7-04', '2', 220, 'goal', 'rln-08'), ('ht-e-j7-04', '2', 300, 'goal', 'ddo-08'), ('ht-e-j7-04', '2', 385, 'goal', 'rln-09'),
    ('ht-e-j7-04', '2', 475, 'goal', 'ddo-01'), ('ht-e-j7-04', '2', 560, 'goal', 'ddo-03'), ('ht-m-j2-01', '1', 60, 'goal', 'pmp-01'),
    ('ht-m-j2-01', '1', 135, 'goal', 'azt-01'), ('ht-m-j2-01', '1', 215, 'goal', 'pmp-02'), ('ht-m-j2-01', '1', 295, 'goal', 'azt-02'),
    ('ht-m-j2-01', '1', 375, 'goal', 'pmp-03'), ('ht-m-j2-01', '1', 460, 'goal', 'azt-04'), ('ht-m-j2-01', '1', 545, 'goal', 'pmp-04'),
    ('ht-m-j2-01', '2', 65, 'goal', 'pmp-05'), ('ht-m-j2-01', '2', 140, 'goal', 'azt-06'), ('ht-m-j2-01', '2', 220, 'goal', 'pmp-07'),
    ('ht-m-j2-01', '2', 300, 'goal', 'azt-07'), ('ht-m-j2-01', '2', 380, 'goal', 'pmp-01'), ('ht-m-j2-01', '2', 460, 'goal', 'azt-08'),
    ('ht-m-j2-01', '2', 525, 'goal', 'pmp-02'), ('ht-m-j2-01', '2', 575, 'goal', 'pmp-03'), ('ht-m-j2-02', '1', 60, 'goal', 'otb-01'),
    ('ht-m-j2-02', '1', 135, 'goal', 'cdn-01'), ('ht-m-j2-02', '1', 215, 'goal', 'otb-02'), ('ht-m-j2-02', '1', 295, 'goal', 'cdn-03'),
    ('ht-m-j2-02', '1', 375, 'goal', 'otb-03'), ('ht-m-j2-02', '1', 460, 'goal', 'cdn-04'), ('ht-m-j2-02', '1', 545, 'goal', 'otb-04'),
    ('ht-m-j2-02', '2', 65, 'goal', 'cdn-05'), ('ht-m-j2-02', '2', 140, 'goal', 'otb-05'), ('ht-m-j2-02', '2', 220, 'goal', 'cdn-07'),
    ('ht-m-j2-02', '2', 300, 'goal', 'otb-06'), ('ht-m-j2-02', '2', 380, 'goal', 'cdn-09'), ('ht-m-j2-02', '2', 460, 'goal', 'otb-01'),
    ('ht-m-j2-02', '2', 525, 'goal', 'cdn-01'), ('ht-m-j2-02', '2', 575, 'goal', 'otb-02'), ('ht-m-j2-03', '1', 60, 'goal', 'mpm-01'),
    ('ht-m-j2-03', '1', 140, 'goal', 'smr-01'), ('ht-m-j2-03', '1', 220, 'goal', 'mpm-02'), ('ht-m-j2-03', '1', 300, 'goal', 'smr-02'),
    ('ht-m-j2-03', '1', 385, 'goal', 'mpm-04'), ('ht-m-j2-03', '1', 470, 'goal', 'smr-03'), ('ht-m-j2-03', '1', 550, 'goal', 'mpm-05'),
    ('ht-m-j2-03', '2', 65, 'goal', 'smr-05'), ('ht-m-j2-03', '2', 145, 'goal', 'mpm-06'), ('ht-m-j2-03', '2', 225, 'goal', 'smr-06'),
    ('ht-m-j2-03', '2', 310, 'goal', 'mpm-07'), ('ht-m-j2-03', '2', 395, 'goal', 'smr-08'), ('ht-m-j2-03', '2', 480, 'goal', 'mpm-01'),
    ('ht-m-j2-03', '2', 560, 'goal', 'smr-01'), ('ht-m-j2-03', 'P', 115, 'goal', 'mpm-04'), ('ht-m-j2-04', '1', 70, 'goal', 'cel-01'),
    ('ht-m-j2-04', '1', 155, 'goal', 'stn-02'), ('ht-m-j2-04', '1', 240, 'goal', 'cel-02'), ('ht-m-j2-04', '1', 330, 'goal', 'stn-03'),
    ('ht-m-j2-04', '1', 425, 'goal', 'cel-04'), ('ht-m-j2-04', '1', 525, 'goal', 'cel-06'), ('ht-m-j2-04', '2', 65, 'goal', 'cel-08'),
    ('ht-m-j2-04', '2', 150, 'goal', 'stn-05'), ('ht-m-j2-04', '2', 240, 'goal', 'cel-09'), ('ht-m-j2-04', '2', 325, 'goal', 'stn-06'),
    ('ht-m-j2-04', '2', 415, 'goal', 'cel-01'), ('ht-m-j2-04', '2', 500, 'goal', 'cel-02'), ('ht-m-j2-04', '2', 570, 'goal', 'cel-04'),
    ('ht-m-j3-01', '1', 60, 'goal', 'pmp-01'), ('ht-m-j3-01', '1', 135, 'goal', 'cdn-01'), ('ht-m-j3-01', '1', 215, 'goal', 'pmp-02'),
    ('ht-m-j3-01', '1', 295, 'goal', 'pmp-03'), ('ht-m-j3-01', '1', 375, 'goal', 'cdn-03'), ('ht-m-j3-01', '1', 460, 'goal', 'pmp-05'),
    ('ht-m-j3-01', '1', 545, 'goal', 'pmp-07'), ('ht-m-j3-01', '2', 65, 'goal', 'pmp-08'), ('ht-m-j3-01', '2', 140, 'goal', 'cdn-04'),
    ('ht-m-j3-01', '2', 220, 'goal', 'pmp-01'), ('ht-m-j3-01', '2', 300, 'goal', 'cdn-05'), ('ht-m-j3-01', '2', 380, 'goal', 'pmp-02'),
    ('ht-m-j3-01', '2', 460, 'goal', 'cdn-07'), ('ht-m-j3-01', '2', 525, 'goal', 'pmp-03'), ('ht-m-j3-01', '2', 575, 'goal', 'pmp-05'),
    ('ht-m-j3-02', '1', 65, 'goal', 'smr-01'), ('ht-m-j3-02', '1', 145, 'goal', 'azt-01'), ('ht-m-j3-02', '1', 225, 'goal', 'smr-02'),
    ('ht-m-j3-02', '1', 305, 'goal', 'azt-02'), ('ht-m-j3-02', '1', 385, 'goal', 'smr-03'), ('ht-m-j3-02', '1', 465, 'goal', 'azt-04'),
    ('ht-m-j3-02', '1', 550, 'goal', 'smr-05'), ('ht-m-j3-02', '2', 60, 'goal', 'azt-06'), ('ht-m-j3-02', '2', 140, 'goal', 'smr-06'),
    ('ht-m-j3-02', '2', 220, 'goal', 'azt-07'), ('ht-m-j3-02', '2', 300, 'goal', 'smr-09'), ('ht-m-j3-02', '2', 385, 'goal', 'azt-08'),
    ('ht-m-j3-02', '2', 475, 'goal', 'smr-01'), ('ht-m-j3-02', '2', 560, 'goal', 'smr-02'), ('ht-m-j3-03', '1', 65, 'goal', 'otb-01'),
    ('ht-m-j3-03', '1', 145, 'goal', 'stn-02'), ('ht-m-j3-03', '1', 225, 'goal', 'otb-02'), ('ht-m-j3-03', '1', 305, 'goal', 'stn-03'),
    ('ht-m-j3-03', '1', 385, 'goal', 'otb-03'), ('ht-m-j3-03', '1', 485, 'goal', 'otb-05'), ('ht-m-j3-03', '2', 60, 'goal', 'stn-05'),
    ('ht-m-j3-03', '2', 140, 'goal', 'otb-06'), ('ht-m-j3-03', '2', 220, 'goal', 'stn-06'), ('ht-m-j3-03', '2', 300, 'goal', 'otb-08'),
    ('ht-m-j3-03', '2', 385, 'goal', 'stn-07'), ('ht-m-j3-03', '2', 465, 'goal', 'otb-01'), ('ht-m-j3-03', '2', 525, 'goal', 'otb-02'),
    ('ht-m-j3-03', '2', 575, 'goal', 'otb-03'), ('ht-m-j3-04', '1', 60, 'goal', 'cel-01'), ('ht-m-j3-04', '1', 135, 'goal', 'mpm-01'),
    ('ht-m-j3-04', '1', 215, 'goal', 'cel-02'), ('ht-m-j3-04', '1', 295, 'goal', 'mpm-02'), ('ht-m-j3-04', '1', 375, 'goal', 'cel-04'),
    ('ht-m-j3-04', '1', 460, 'goal', 'mpm-04'), ('ht-m-j3-04', '1', 545, 'goal', 'cel-06'), ('ht-m-j3-04', '2', 65, 'goal', 'mpm-05'),
    ('ht-m-j3-04', '2', 140, 'goal', 'cel-08'), ('ht-m-j3-04', '2', 220, 'goal', 'mpm-06'), ('ht-m-j3-04', '2', 300, 'goal', 'cel-09'),
    ('ht-m-j3-04', '2', 380, 'goal', 'mpm-09'), ('ht-m-j3-04', '2', 460, 'goal', 'cel-01'), ('ht-m-j3-04', '2', 525, 'goal', 'mpm-01'),
    ('ht-m-j3-04', '2', 575, 'goal', 'cel-02'), ('ht-m-j4-01', '1', 60, 'goal', 'pmp-01'), ('ht-m-j4-01', '1', 135, 'goal', 'smr-01'),
    ('ht-m-j4-01', '1', 215, 'goal', 'pmp-02'), ('ht-m-j4-01', '1', 295, 'goal', 'smr-02'), ('ht-m-j4-01', '1', 375, 'goal', 'pmp-04'),
    ('ht-m-j4-01', '1', 460, 'goal', 'smr-03'), ('ht-m-j4-01', '1', 545, 'goal', 'pmp-05'), ('ht-m-j4-01', '2', 65, 'goal', 'pmp-08'),
    ('ht-m-j4-01', '2', 140, 'goal', 'smr-06'), ('ht-m-j4-01', '2', 220, 'goal', 'pmp-09'), ('ht-m-j4-01', '2', 300, 'goal', 'smr-08'),
    ('ht-m-j4-01', '2', 380, 'goal', 'pmp-01'), ('ht-m-j4-01', '2', 460, 'goal', 'smr-09'), ('ht-m-j4-01', '2', 525, 'goal', 'pmp-02'),
    ('ht-m-j4-01', '2', 575, 'goal', 'pmp-04'), ('ht-m-j4-02', '1', 70, 'goal', 'cdn-01'), ('ht-m-j4-02', '1', 155, 'goal', 'stn-02'),
    ('ht-m-j4-02', '1', 240, 'goal', 'cdn-03'), ('ht-m-j4-02', '1', 330, 'goal', 'stn-03'), ('ht-m-j4-02', '1', 425, 'goal', 'cdn-04'),
    ('ht-m-j4-02', '1', 525, 'goal', 'cdn-05'), ('ht-m-j4-02', '2', 65, 'goal', 'stn-05'), ('ht-m-j4-02', '2', 150, 'goal', 'cdn-07'),
    ('ht-m-j4-02', '2', 240, 'goal', 'stn-06'), ('ht-m-j4-02', '2', 325, 'goal', 'cdn-09'), ('ht-m-j4-02', '2', 415, 'goal', 'stn-07'),
    ('ht-m-j4-02', '2', 500, 'goal', 'cdn-01'), ('ht-m-j4-02', '2', 570, 'goal', 'cdn-03'), ('ht-m-j4-03', '1', 70, 'goal', 'cel-01'),
    ('ht-m-j4-03', '1', 155, 'goal', 'azt-01'), ('ht-m-j4-03', '1', 240, 'goal', 'cel-02'), ('ht-m-j4-03', '1', 330, 'goal', 'azt-02'),
    ('ht-m-j4-03', '1', 425, 'goal', 'cel-04'), ('ht-m-j4-03', '1', 525, 'goal', 'azt-04'), ('ht-m-j4-03', '2', 65, 'goal', 'azt-06'),
    ('ht-m-j4-03', '2', 150, 'goal', 'cel-06'), ('ht-m-j4-03', '2', 240, 'goal', 'azt-07'), ('ht-m-j4-03', '2', 325, 'goal', 'cel-08'),
    ('ht-m-j4-03', '2', 415, 'goal', 'azt-08'), ('ht-m-j4-03', '2', 500, 'goal', 'cel-09'), ('ht-m-j4-03', '2', 570, 'goal', 'cel-01'),
    ('ht-m-j4-04', '1', 70, 'goal', 'mpm-01'), ('ht-m-j4-04', '1', 155, 'goal', 'otb-01'), ('ht-m-j4-04', '1', 240, 'goal', 'mpm-02'),
    ('ht-m-j4-04', '1', 330, 'goal', 'otb-02'), ('ht-m-j4-04', '1', 425, 'goal', 'mpm-04'), ('ht-m-j4-04', '1', 525, 'goal', 'mpm-06'),
    ('ht-m-j4-04', '2', 65, 'goal', 'otb-04'), ('ht-m-j4-04', '2', 150, 'goal', 'mpm-07'), ('ht-m-j4-04', '2', 240, 'goal', 'otb-05'),
    ('ht-m-j4-04', '2', 325, 'goal', 'mpm-09'), ('ht-m-j4-04', '2', 415, 'goal', 'otb-08'), ('ht-m-j4-04', '2', 500, 'goal', 'mpm-01'),
    ('ht-m-j4-04', '2', 570, 'goal', 'mpm-02'), ('ht-m-j5-01', '1', 60, 'goal', 'pmp-02'), ('ht-m-j5-01', '1', 135, 'goal', 'stn-02'),
    ('ht-m-j5-01', '1', 215, 'goal', 'pmp-03'), ('ht-m-j5-01', '1', 295, 'goal', 'pmp-04'), ('ht-m-j5-01', '1', 375, 'goal', 'stn-03'),
    ('ht-m-j5-01', '1', 460, 'goal', 'pmp-05'), ('ht-m-j5-01', '1', 545, 'goal', 'pmp-07'), ('ht-m-j5-01', '2', 65, 'goal', 'pmp-09'),
    ('ht-m-j5-01', '2', 140, 'goal', 'stn-05'), ('ht-m-j5-01', '2', 220, 'goal', 'pmp-02'), ('ht-m-j5-01', '2', 300, 'goal', 'pmp-03'),
    ('ht-m-j5-01', '2', 380, 'goal', 'stn-06'), ('ht-m-j5-01', '2', 460, 'goal', 'pmp-04'), ('ht-m-j5-01', '2', 525, 'goal', 'pmp-05'),
    ('ht-m-j5-01', '2', 575, 'goal', 'pmp-07'), ('ht-m-j5-02', '1', 60, 'goal', 'smr-01'), ('ht-m-j5-02', '1', 140, 'goal', 'cel-01'),
    ('ht-m-j5-02', '1', 220, 'goal', 'smr-02'), ('ht-m-j5-02', '1', 300, 'goal', 'cel-02'), ('ht-m-j5-02', '1', 385, 'goal', 'smr-05'),
    ('ht-m-j5-02', '1', 470, 'goal', 'cel-04'), ('ht-m-j5-02', '1', 550, 'goal', 'smr-06'), ('ht-m-j5-02', '2', 65, 'goal', 'cel-06'),
    ('ht-m-j5-02', '2', 145, 'goal', 'smr-08'), ('ht-m-j5-02', '2', 225, 'goal', 'cel-08'), ('ht-m-j5-02', '2', 310, 'goal', 'smr-09'),
    ('ht-m-j5-02', '2', 395, 'goal', 'cel-09'), ('ht-m-j5-02', '2', 480, 'goal', 'smr-01'), ('ht-m-j5-02', '2', 560, 'goal', 'cel-01'),
    ('ht-m-j5-02', 'P', 130, 'goal', 'smr-02'), ('ht-m-j5-03', '1', 70, 'goal', 'mpm-01'), ('ht-m-j5-03', '1', 155, 'goal', 'cdn-01'),
    ('ht-m-j5-03', '1', 240, 'goal', 'mpm-02'), ('ht-m-j5-03', '1', 330, 'goal', 'cdn-03'), ('ht-m-j5-03', '1', 425, 'goal', 'mpm-05'),
    ('ht-m-j5-03', '1', 525, 'goal', 'mpm-06'), ('ht-m-j5-03', '2', 65, 'goal', 'cdn-04'), ('ht-m-j5-03', '2', 150, 'goal', 'mpm-07'),
    ('ht-m-j5-03', '2', 240, 'goal', 'cdn-05'), ('ht-m-j5-03', '2', 325, 'goal', 'mpm-09'), ('ht-m-j5-03', '2', 415, 'goal', 'cdn-07'),
    ('ht-m-j5-03', '2', 500, 'goal', 'mpm-01'), ('ht-m-j5-03', '2', 570, 'goal', 'mpm-02'), ('ht-m-j5-04', '1', 70, 'goal', 'azt-01'),
    ('ht-m-j5-04', '1', 155, 'goal', 'otb-02'), ('ht-m-j5-04', '1', 240, 'goal', 'azt-02'), ('ht-m-j5-04', '1', 330, 'goal', 'otb-03'),
    ('ht-m-j5-04', '1', 425, 'goal', 'azt-04'), ('ht-m-j5-04', '1', 525, 'goal', 'otb-04'), ('ht-m-j5-04', '2', 65, 'goal', 'otb-05'),
    ('ht-m-j5-04', '2', 150, 'goal', 'azt-06'), ('ht-m-j5-04', '2', 240, 'goal', 'otb-06'), ('ht-m-j5-04', '2', 325, 'goal', 'azt-07'),
    ('ht-m-j5-04', '2', 415, 'goal', 'otb-09'), ('ht-m-j5-04', '2', 500, 'goal', 'azt-08'), ('ht-m-j5-04', '2', 570, 'goal', 'azt-01'),
    ('ht-m-j6-01', '1', 65, 'goal', 'pmp-01'), ('ht-m-j6-01', '1', 145, 'goal', 'cel-01'), ('ht-m-j6-01', '1', 225, 'goal', 'pmp-02'),
    ('ht-m-j6-01', '1', 305, 'goal', 'cel-02'), ('ht-m-j6-01', '1', 385, 'goal', 'pmp-03'), ('ht-m-j6-01', '1', 465, 'goal', 'cel-04'),
    ('ht-m-j6-01', '1', 550, 'goal', 'pmp-07'), ('ht-m-j6-01', '2', 60, 'goal', 'cel-06'), ('ht-m-j6-01', '2', 140, 'goal', 'pmp-08'),
    ('ht-m-j6-01', '2', 220, 'goal', 'cel-08'), ('ht-m-j6-01', '2', 300, 'goal', 'pmp-09'), ('ht-m-j6-01', '2', 385, 'goal', 'cel-09'),
    ('ht-m-j6-01', '2', 475, 'goal', 'pmp-01'), ('ht-m-j6-01', '2', 560, 'goal', 'pmp-02'), ('ht-m-j6-02', '1', 70, 'goal', 'mpm-01'),
    ('ht-m-j6-02', '1', 155, 'goal', 'stn-02'), ('ht-m-j6-02', '1', 240, 'goal', 'mpm-04'), ('ht-m-j6-02', '1', 330, 'goal', 'stn-03'),
    ('ht-m-j6-02', '1', 425, 'goal', 'mpm-05'), ('ht-m-j6-02', '1', 525, 'goal', 'mpm-06'), ('ht-m-j6-02', '2', 65, 'goal', 'stn-05'),
    ('ht-m-j6-02', '2', 150, 'goal', 'mpm-07'), ('ht-m-j6-02', '2', 240, 'goal', 'stn-06'), ('ht-m-j6-02', '2', 325, 'goal', 'mpm-09'),
    ('ht-m-j6-02', '2', 415, 'goal', 'mpm-01'), ('ht-m-j6-02', '2', 500, 'goal', 'mpm-04'), ('ht-m-j6-02', '2', 570, 'goal', 'mpm-05'),
    ('ht-m-j6-03', '1', 65, 'goal', 'smr-01'), ('ht-m-j6-03', '1', 145, 'goal', 'otb-01'), ('ht-m-j6-03', '1', 225, 'goal', 'smr-03'),
    ('ht-m-j6-03', '1', 305, 'goal', 'otb-02'), ('ht-m-j6-03', '1', 385, 'goal', 'smr-05'), ('ht-m-j6-03', '1', 465, 'goal', 'otb-03'),
    ('ht-m-j6-03', '1', 550, 'goal', 'smr-06'), ('ht-m-j6-03', '2', 60, 'goal', 'otb-06'), ('ht-m-j6-03', '2', 140, 'goal', 'smr-08'),
    ('ht-m-j6-03', '2', 220, 'goal', 'otb-08'), ('ht-m-j6-03', '2', 300, 'goal', 'smr-09'), ('ht-m-j6-03', '2', 385, 'goal', 'otb-09'),
    ('ht-m-j6-03', '2', 475, 'goal', 'smr-01'), ('ht-m-j6-03', '2', 560, 'goal', 'smr-03'), ('ht-m-j6-04', '1', 70, 'goal', 'azt-01'),
    ('ht-m-j6-04', '1', 155, 'goal', 'cdn-01'), ('ht-m-j6-04', '1', 240, 'goal', 'azt-02'), ('ht-m-j6-04', '1', 330, 'goal', 'cdn-03'),
    ('ht-m-j6-04', '1', 425, 'goal', 'azt-04'), ('ht-m-j6-04', '1', 525, 'goal', 'cdn-04'), ('ht-m-j6-04', '2', 65, 'goal', 'cdn-05'),
    ('ht-m-j6-04', '2', 150, 'goal', 'azt-06'), ('ht-m-j6-04', '2', 240, 'goal', 'cdn-07'), ('ht-m-j6-04', '2', 325, 'goal', 'azt-07'),
    ('ht-m-j6-04', '2', 415, 'goal', 'cdn-09'), ('ht-m-j6-04', '2', 500, 'goal', 'azt-08'), ('ht-m-j6-04', '2', 570, 'goal', 'azt-01'),
    ('ht-m-j7-01', '1', 55, 'goal', 'pmp-01'), ('ht-m-j7-01', '1', 130, 'goal', 'mpm-02'), ('ht-m-j7-01', '1', 205, 'goal', 'pmp-03'),
    ('ht-m-j7-01', '1', 280, 'goal', 'mpm-04'), ('ht-m-j7-01', '1', 360, 'goal', 'pmp-04'), ('ht-m-j7-01', '1', 440, 'goal', 'mpm-05'),
    ('ht-m-j7-01', '1', 530, 'goal', 'pmp-05'), ('ht-m-j7-01', '2', 50, 'goal', 'mpm-06'), ('ht-m-j7-01', '2', 125, 'goal', 'pmp-07'),
    ('ht-m-j7-01', '2', 200, 'goal', 'mpm-07'), ('ht-m-j7-01', '2', 275, 'goal', 'pmp-08'), ('ht-m-j7-01', '2', 350, 'goal', 'mpm-09'),
    ('ht-m-j7-01', '2', 425, 'goal', 'pmp-01'), ('ht-m-j7-01', '2', 490, 'goal', 'mpm-02'), ('ht-m-j7-01', '2', 535, 'goal', 'pmp-03'),
    ('ht-m-j7-01', '2', 580, 'goal', 'pmp-04'), ('ht-m-j7-02', '1', 70, 'goal', 'cel-01'), ('ht-m-j7-02', '1', 155, 'goal', 'otb-01'),
    ('ht-m-j7-02', '1', 240, 'goal', 'cel-02'), ('ht-m-j7-02', '1', 330, 'goal', 'otb-03'), ('ht-m-j7-02', '1', 425, 'goal', 'cel-04'),
    ('ht-m-j7-02', '1', 525, 'goal', 'cel-06'), ('ht-m-j7-02', '2', 65, 'goal', 'otb-04'), ('ht-m-j7-02', '2', 150, 'goal', 'cel-08'),
    ('ht-m-j7-02', '2', 240, 'goal', 'otb-05'), ('ht-m-j7-02', '2', 325, 'goal', 'cel-09'), ('ht-m-j7-02', '2', 415, 'goal', 'otb-06'),
    ('ht-m-j7-02', '2', 500, 'goal', 'cel-01'), ('ht-m-j7-02', '2', 570, 'goal', 'cel-02'), ('ht-m-j7-03', '1', 75, 'goal', 'azt-01'),
    ('ht-m-j7-03', '1', 170, 'goal', 'stn-02'), ('ht-m-j7-03', '1', 265, 'goal', 'azt-02'), ('ht-m-j7-03', '1', 360, 'goal', 'stn-03'),
    ('ht-m-j7-03', '1', 465, 'goal', 'azt-04'), ('ht-m-j7-03', '2', 70, 'goal', 'stn-05'), ('ht-m-j7-03', '2', 155, 'goal', 'azt-06'),
    ('ht-m-j7-03', '2', 240, 'goal', 'stn-06'), ('ht-m-j7-03', '2', 325, 'goal', 'azt-07'), ('ht-m-j7-03', '2', 410, 'goal', 'stn-07'),
    ('ht-m-j7-03', '2', 495, 'goal', 'azt-08'), ('ht-m-j7-03', '2', 565, 'goal', 'azt-01'), ('ht-m-j7-04', '1', 60, 'goal', 'smr-02'),
    ('ht-m-j7-04', '1', 135, 'goal', 'cdn-01'), ('ht-m-j7-04', '1', 215, 'goal', 'smr-03'), ('ht-m-j7-04', '1', 295, 'goal', 'cdn-03'),
    ('ht-m-j7-04', '1', 375, 'goal', 'smr-05'), ('ht-m-j7-04', '1', 460, 'goal', 'cdn-04'), ('ht-m-j7-04', '1', 545, 'goal', 'smr-06'),
    ('ht-m-j7-04', '2', 65, 'goal', 'cdn-05'), ('ht-m-j7-04', '2', 140, 'goal', 'smr-08'), ('ht-m-j7-04', '2', 220, 'goal', 'cdn-07'),
    ('ht-m-j7-04', '2', 300, 'goal', 'smr-09'), ('ht-m-j7-04', '2', 380, 'goal', 'cdn-09'), ('ht-m-j7-04', '2', 460, 'goal', 'smr-02'),
    ('ht-m-j7-04', '2', 525, 'goal', 'smr-03'), ('ht-m-j7-04', '2', 575, 'goal', 'smr-05');

DELETE FROM tmp_hb_match v
USING t_sport_competition_edition e, t_sport_season se
WHERE e.code = v.edition_code AND se.id = f_sport_edition_season_id(e.id) AND se.events_purged_at IS NOT NULL;

INSERT INTO t_sport_match (round_id, match_order, status_id)
SELECT r.id, v.match_order, 1
FROM tmp_hb_match v
JOIN t_sport_competition_edition e ON e.code = v.edition_code
JOIN t_sport_competition_phase ph ON ph.edition_id = e.id AND ph.code = v.phase_code
JOIN t_sport_competition_group g ON g.phase_id = ph.id AND g.code = v.group_code
JOIN t_sport_competition_round r ON r.phase_id = ph.id AND r.group_id = g.id AND r.code = v.round_code
WHERE NOT EXISTS (SELECT 1 FROM t_sport_match m WHERE m.round_id = r.id AND m.match_order = v.match_order);

UPDATE tmp_hb_match v
SET match_id = (
    SELECT MIN(m.id)
    FROM t_sport_competition_edition e
    JOIN t_sport_competition_phase ph ON ph.edition_id = e.id AND ph.code = v.phase_code
    JOIN t_sport_competition_group g ON g.phase_id = ph.id AND g.code = v.group_code
    JOIN t_sport_competition_round r ON r.phase_id = ph.id AND r.group_id = g.id AND r.code = v.round_code
    JOIN t_sport_match m ON m.round_id = r.id AND m.match_order = v.match_order
    WHERE e.code = v.edition_code
);

UPDATE t_sport_match m
SET match_date = v.match_date, venue_name = v.venue_name, note = NULL
FROM tmp_hb_match v
WHERE m.id = v.match_id;

-- Équipes : lignes recréées (composition, événements et compteurs suivent par ON DELETE CASCADE)
DELETE FROM t_sport_match_team WHERE match_id IN (SELECT match_id FROM tmp_hb_match);

INSERT INTO t_sport_match_team (match_id, team_id, team_order)
SELECT v.match_id, t.id, o.team_order
FROM tmp_hb_match v
CROSS JOIN (VALUES (1), (2)) AS o(team_order)
JOIN t_sport_team t ON t.code = CASE o.team_order WHEN 1 THEN v.home_code ELSE v.away_code END;

DELETE FROM t_sport_match_referee WHERE match_id IN (SELECT match_id FROM tmp_hb_match);

INSERT INTO t_sport_match_referee (match_id, person_id, role_code)
SELECT v.match_id, p.id, o.role_code
FROM tmp_hb_match v
CROSS JOIN (VALUES (1, 'referee_chair'), (2, 'referee_zone'), (3, 'referee_zone')) AS o(slot, role_code)
JOIN t_sport_person p ON p.code = CASE o.slot WHEN 1 THEN v.chair_code WHEN 2 THEN v.zone1_code ELSE v.zone2_code END;

INSERT INTO t_sport_match_player (match_team_id, person_id, role_code, jersey_number, horse_name)
SELECT mt.id, p.id, CASE WHEN n.jersey = l.captain THEN 'captain' ELSE 'player' END, n.jersey, h.horse_name
FROM tmp_hb_lineup l
JOIN tmp_hb_match v ON v.code = l.match_code
JOIN t_sport_team t ON t.code = l.team_code
JOIN t_sport_match_team mt ON mt.match_id = v.match_id AND mt.team_id = t.id
CROSS JOIN LATERAL unnest(l.jerseys) AS n(jersey)
JOIN t_sport_person p ON p.code = l.team_code || '-' || lpad(n.jersey::text, 2, '0')
LEFT JOIN tmp_hb_horse h ON h.player_code = p.code;

INSERT INTO t_sport_match_event (match_team_id, period, event_seconds, stat_type_id, match_player_id)
SELECT mp.match_team_id, ev.period, ev.event_seconds, st.id, mp.id
FROM tmp_hb_event ev
JOIN tmp_hb_match v ON v.code = ev.match_code
JOIN t_sport_person p ON p.code = ev.player_code
JOIN t_sport_match_team mt ON mt.match_id = v.match_id
JOIN t_sport_match_player mp ON mp.match_team_id = mt.id AND mp.person_id = p.id
JOIN t_sport_sport s ON s.code = 'horseball'
-- Les buts sur pénalité du classeur (goal_penalty1 / 2) sont enregistrés comme des buts.
JOIN t_sport_stat_type st ON st.sport_id = s.id
    AND st.code = CASE WHEN ev.stat_code LIKE 'goal%' THEN 'goal' ELSE ev.stat_code END
ORDER BY v.match_id, ev.period, ev.event_seconds;

SELECT COUNT(f_sport_match_init_periods(match_id)::text) FROM tmp_hb_match;
SELECT COUNT(f_sport_match_recount(match_id)::text) FROM tmp_hb_match;

DROP TABLE IF EXISTS tmp_hb_match, tmp_hb_lineup, tmp_hb_event, tmp_hb_horse;
