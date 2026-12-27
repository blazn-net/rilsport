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


-- ============================================================
-- 4. PERSONNES : 112 joueurs et 16 arbitres
--    Code = id_joueur / Code Arbitre du classeur en minuscules.
--    Nationalité = code pays ISO 2 lettres (converti depuis le code CIO du classeur).
--    Genre déduit du prénom (données fictives) ; NULL si prénom ambigu (Charlie, Riley, Ren, Sora, Yuki).
--    Équipe, numéro, capitaine, cheval, niveau d'arbitre : pas encore de table (backlog point 20).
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
