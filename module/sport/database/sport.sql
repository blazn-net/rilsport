-- ============================================================
-- Module : sport
-- ============================================================
-- Ordre d'exécution :
--   1. Enregistrement module dans t_system_module
--   2. Schéma : t_sport_sport, t_sport_season, t_sport_person_role, t_sport_person
--   3. Schéma : t_sport_text_key, t_sport_text
--   4. Schéma : Métadonnées du module sport
--   5. Données : Sports, Saisons & Personnes par défaut
--   6. Données : traductions UI fixes (SPORT_)
--
-- Dépendances : lang.sql, system.sql, user.sql
-- ============================================================

-- Synchroniser les séquences si nécessaire
SELECT setval('t_system_module_id_seq', COALESCE((SELECT MAX(id) FROM t_system_module), 1));

-- ============================================================
-- ENREGISTREMENT MODULE DANS SYSTEM
-- ============================================================

INSERT INTO t_system_module (code, is_active, is_system) VALUES
('sport', TRUE, FALSE)
ON CONFLICT (code) DO UPDATE SET
    is_active = EXCLUDED.is_active,
    is_system = EXCLUDED.is_system;

INSERT INTO t_system_module_i18n (module_id, lang_code, name, description)
SELECT id, 'fr', 'Sport', 'Gestion des disciplines et activités sportives' FROM t_system_module WHERE code = 'sport'
ON CONFLICT (module_id, lang_code) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description;

INSERT INTO t_system_module_i18n (module_id, lang_code, name, description)
SELECT id, 'en', 'Sport', 'Sports and athletic activities management' FROM t_system_module WHERE code = 'sport'
ON CONFLICT (module_id, lang_code) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description;

INSERT INTO t_system_module_i18n (module_id, lang_code, name, description)
SELECT id, 'es', 'Deporte', 'Gestión de deportes y actividades deportivas' FROM t_system_module WHERE code = 'sport'
ON CONFLICT (module_id, lang_code) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description;


-- ============================================================
-- SCHÉMA : t_sport_sport (Sports / Disciplines)
-- ============================================================

CREATE TABLE IF NOT EXISTS t_sport_sport (
    id          SERIAL       PRIMARY KEY,
    code        VARCHAR(50)  NOT NULL UNIQUE,
    name        VARCHAR(100) NOT NULL,
    description TEXT         DEFAULT NULL,
    icon        VARCHAR(50)  DEFAULT 'mif-trophy',
    status_id   INT          NOT NULL DEFAULT 0,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    created_by  INT          DEFAULT NULL,
    modified_at TIMESTAMP    DEFAULT NULL,
    modified_by INT          DEFAULT NULL,
    CONSTRAINT fk_sport_sport_status FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT,
    FOREIGN KEY (created_by)  REFERENCES t_user_user(id) ON DELETE SET NULL,
    FOREIGN KEY (modified_by) REFERENCES t_user_user(id) ON DELETE SET NULL
);


-- ============================================================
-- SCHÉMA : t_sport_season (Saisons sportives)
-- ============================================================

CREATE TABLE IF NOT EXISTS t_sport_season (
    id          SERIAL       PRIMARY KEY,
    code        VARCHAR(50)  NOT NULL UNIQUE,
    name        VARCHAR(100) NOT NULL,
    date_start  DATE         NOT NULL,
    date_end    DATE         NOT NULL,
    status_id   INT          NOT NULL DEFAULT 0,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    created_by  INT          DEFAULT NULL,
    modified_at TIMESTAMP    DEFAULT NULL,
    modified_by INT          DEFAULT NULL,
    CONSTRAINT fk_sport_season_status FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT,
    FOREIGN KEY (created_by)  REFERENCES t_user_user(id) ON DELETE SET NULL,
    FOREIGN KEY (modified_by) REFERENCES t_user_user(id) ON DELETE SET NULL
);


-- ============================================================
-- SCHÉMA : t_sport_person_role & t_sport_person (Acteurs / Personnes)
-- ============================================================

CREATE TABLE IF NOT EXISTS t_sport_person_role (
    code      VARCHAR(50)  PRIMARY KEY,
    name      VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS t_sport_person (
    id          SERIAL       PRIMARY KEY,
    code        VARCHAR(50)  NOT NULL UNIQUE,
    first_name  VARCHAR(100) NOT NULL,
    last_name   VARCHAR(100) NOT NULL,
    gender      VARCHAR(10)  DEFAULT NULL,    -- 'M', 'F' ou NULL (non renseigné)
    birth_date  DATE         DEFAULT NULL,
    nationality VARCHAR(50)  DEFAULT NULL,    -- code pays ISO 3166-1 alpha-2 (t_zone_zone.country_code)
    role_code   VARCHAR(50)  NOT NULL DEFAULT 'player',
    status_id   INT          NOT NULL DEFAULT 0,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    created_by  INT          DEFAULT NULL,
    modified_at TIMESTAMP    DEFAULT NULL,
    modified_by INT          DEFAULT NULL,
    FOREIGN KEY (role_code)   REFERENCES t_sport_person_role(code) ON DELETE RESTRICT,
    CONSTRAINT fk_sport_person_status FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT,
    FOREIGN KEY (created_by)  REFERENCES t_user_user(id) ON DELETE SET NULL,
    FOREIGN KEY (modified_by) REFERENCES t_user_user(id) ON DELETE SET NULL
);


-- ============================================================
-- MIGRATION : statut commun 0 / 1 (t_system_status, module system)
-- ============================================================

-- t_sport_sport : conversion vers 0 / 1 (1 reste valide, toute autre valeur devient brouillon)
-- et clé étrangère vers t_system_status. Exécuté une seule fois : ignoré dès que fk_sport_sport_status existe.
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_sport_sport_status') THEN
        UPDATE t_sport_sport SET status_id = CASE WHEN status_id = 1 THEN 1 ELSE 0 END;
        ALTER TABLE t_sport_sport ALTER COLUMN status_id SET DEFAULT 0;
        ALTER TABLE t_sport_sport ADD CONSTRAINT fk_sport_sport_status
            FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT;
    END IF;
END $$;

-- t_sport_season : conversion vers 0 / 1 (1 reste valide, toute autre valeur devient brouillon)
-- et clé étrangère vers t_system_status. Exécuté une seule fois : ignoré dès que fk_sport_season_status existe.
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_sport_season_status') THEN
        UPDATE t_sport_season SET status_id = CASE WHEN status_id = 1 THEN 1 ELSE 0 END;
        ALTER TABLE t_sport_season ALTER COLUMN status_id SET DEFAULT 0;
        ALTER TABLE t_sport_season ADD CONSTRAINT fk_sport_season_status
            FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT;
    END IF;
END $$;

-- t_sport_person : conversion vers 0 / 1 (1 reste valide, toute autre valeur devient brouillon)
-- et clé étrangère vers t_system_status. Exécuté une seule fois : ignoré dès que fk_sport_person_status existe.
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_sport_person_status') THEN
        UPDATE t_sport_person SET status_id = CASE WHEN status_id = 1 THEN 1 ELSE 0 END;
        ALTER TABLE t_sport_person ALTER COLUMN status_id SET DEFAULT 0;
        ALTER TABLE t_sport_person ADD CONSTRAINT fk_sport_person_status
            FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT;
    END IF;
END $$;

-- t_sport_person : genre non renseigné par défaut (NULL) au lieu de 'M'. Ré-exécutable.
ALTER TABLE t_sport_person ALTER COLUMN gender SET DEFAULT NULL;
-- t_sport_person : nationalité stockée en code pays (ancienne valeur texte des exemples).
UPDATE t_sport_person SET nationality = 'FR' WHERE nationality = 'Française';


-- ============================================================
-- SCHÉMA : t_sport_club (Clubs sportifs)
-- ============================================================

CREATE TABLE IF NOT EXISTS t_sport_club (
    id              SERIAL       PRIMARY KEY,
    code            VARCHAR(50)  NOT NULL UNIQUE,
    name            VARCHAR(150) NOT NULL,
    short_name      VARCHAR(50)  DEFAULT NULL,
    acronym         VARCHAR(20)  DEFAULT NULL,
    foundation_year INT          DEFAULT NULL,
    logo            VARCHAR(255) DEFAULT NULL,
    primary_color   VARCHAR(20)  DEFAULT NULL,
    secondary_color VARCHAR(20)  DEFAULT NULL,
    country_code    VARCHAR(2)   NOT NULL,
    city_name       VARCHAR(150) NOT NULL,
    city_id         INT          DEFAULT NULL,
    postal_code     VARCHAR(20)  DEFAULT NULL,
    address         TEXT         DEFAULT NULL,
    website         VARCHAR(255) DEFAULT NULL,
    email           VARCHAR(100) DEFAULT NULL,
    phone           VARCHAR(30)  DEFAULT NULL,
    description     TEXT         DEFAULT NULL,
    status_id       INT          NOT NULL DEFAULT 0,
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    created_by      INT          DEFAULT NULL,
    modified_at     TIMESTAMP    DEFAULT NULL,
    modified_by     INT          DEFAULT NULL,
    CONSTRAINT fk_sport_club_status FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT,
    FOREIGN KEY (created_by)  REFERENCES t_user_user(id)        ON DELETE SET NULL,
    FOREIGN KEY (modified_by) REFERENCES t_user_user(id)        ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS idx_sport_club_country ON t_sport_club(country_code);
CREATE INDEX IF NOT EXISTS idx_sport_club_status  ON t_sport_club(status_id);


-- ============================================================
-- SCHÉMA : t_sport_section (Sections sportives par discipline)
-- ============================================================

CREATE TABLE IF NOT EXISTS t_sport_section (
    id            SERIAL       PRIMARY KEY,
    club_id       INT          NOT NULL,
    sport_id      INT          NOT NULL,
    code          VARCHAR(50)  NOT NULL UNIQUE,
    name          VARCHAR(150) NOT NULL,
    logo          VARCHAR(255) DEFAULT NULL,
    creation_year INT          DEFAULT NULL,
    status_id     INT          NOT NULL DEFAULT 0,
    created_at    TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    created_by    INT          DEFAULT NULL,
    modified_at   TIMESTAMP    DEFAULT NULL,
    modified_by   INT          DEFAULT NULL,
    FOREIGN KEY (club_id)     REFERENCES t_sport_club(id)        ON DELETE CASCADE,
    FOREIGN KEY (sport_id)    REFERENCES t_sport_sport(id)       ON DELETE RESTRICT,
    CONSTRAINT fk_sport_section_status FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT,
    FOREIGN KEY (created_by)  REFERENCES t_user_user(id)        ON DELETE SET NULL,
    FOREIGN KEY (modified_by) REFERENCES t_user_user(id)        ON DELETE SET NULL,
    CONSTRAINT uk_sport_section_club_sport UNIQUE (club_id, sport_id)
);

CREATE INDEX IF NOT EXISTS idx_sport_section_club  ON t_sport_section(club_id);
CREATE INDEX IF NOT EXISTS idx_sport_section_sport ON t_sport_section(sport_id);


-- ============================================================
-- SCHÉMA : t_sport_team (Équipes sportives)
-- ============================================================

CREATE TABLE IF NOT EXISTS t_sport_team (
    id          SERIAL       PRIMARY KEY,
    section_id  INT          NOT NULL,
    code        VARCHAR(50)  NOT NULL UNIQUE,
    name        VARCHAR(150) NOT NULL,
    short_name  VARCHAR(50)  DEFAULT NULL,
    gender      VARCHAR(10)  DEFAULT 'M',
    level       VARCHAR(50)  DEFAULT 'National',
    status_id   INT          NOT NULL DEFAULT 0,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    created_by  INT          DEFAULT NULL,
    modified_at TIMESTAMP    DEFAULT NULL,
    modified_by INT          DEFAULT NULL,
    FOREIGN KEY (section_id)  REFERENCES t_sport_section(id)     ON DELETE CASCADE,
    CONSTRAINT fk_sport_team_status FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT,
    FOREIGN KEY (created_by)  REFERENCES t_user_user(id)         ON DELETE SET NULL,
    FOREIGN KEY (modified_by) REFERENCES t_user_user(id)         ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS idx_sport_team_section ON t_sport_team(section_id);
CREATE INDEX IF NOT EXISTS idx_sport_team_status  ON t_sport_team(status_id);


-- ============================================================
-- SCHÉMA : traductions UI du module sport
-- ============================================================

CREATE TABLE IF NOT EXISTS t_sport_text_key (
    text_code VARCHAR(100) PRIMARY KEY
);

CREATE TABLE IF NOT EXISTS t_sport_text (
    text_code  VARCHAR(100) NOT NULL,
    lang_code  VARCHAR(5)   NOT NULL,
    text_label TEXT         NOT NULL,
    PRIMARY KEY (text_code, lang_code),
    FOREIGN KEY (text_code) REFERENCES t_sport_text_key(text_code) ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code)      ON DELETE CASCADE
);


-- ============================================================
-- SCHÉMA : t_sport_category (Catégories : seniors et jeunes)
-- ============================================================
-- family : 'senior' ou 'youth'.
-- standing_scale : barème de classement du règlement FFE Horse-Ball 2027, chapitre V
-- (A : seniors, B : jeunes).

CREATE TABLE IF NOT EXISTS t_sport_category (
    id             SERIAL       PRIMARY KEY,
    code           VARCHAR(50)  NOT NULL UNIQUE,
    text_code      VARCHAR(100) NOT NULL,
    family         VARCHAR(20)  NOT NULL,
    standing_scale CHAR(1)      NOT NULL,
    category_order SMALLINT     NOT NULL DEFAULT 1,
    status_id      INT          NOT NULL DEFAULT 0,
    created_at     TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    created_by     INT          DEFAULT NULL,
    modified_at    TIMESTAMP    DEFAULT NULL,
    modified_by    INT          DEFAULT NULL,
    FOREIGN KEY (text_code)   REFERENCES t_sport_text_key(text_code) ON DELETE RESTRICT,
    CONSTRAINT fk_sport_category_status FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT,
    FOREIGN KEY (created_by)  REFERENCES t_user_user(id)             ON DELETE SET NULL,
    FOREIGN KEY (modified_by) REFERENCES t_user_user(id)             ON DELETE SET NULL,
    CONSTRAINT ck_sport_category_family CHECK (family IN ('senior', 'youth')),
    CONSTRAINT ck_sport_category_scale  CHECK (standing_scale IN ('A', 'B'))
);

-- Catégorie d'une équipe (remplace l'ancien texte libre t_sport_team.category, converti plus bas)
ALTER TABLE t_sport_team ADD COLUMN IF NOT EXISTS category_id INT DEFAULT NULL
    CONSTRAINT fk_sport_team_category REFERENCES t_sport_category(id) ON DELETE RESTRICT;
CREATE INDEX IF NOT EXISTS idx_sport_team_category ON t_sport_team(category_id);


-- ============================================================
-- SCHÉMA : métadonnées du module sport
-- ============================================================

CREATE TABLE IF NOT EXISTS t_sport_object (
    id          SERIAL       PRIMARY KEY,
    module_id   INT          NOT NULL,
    code        VARCHAR(50)  NOT NULL,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (module_id) REFERENCES t_system_module(id) ON DELETE CASCADE,
    CONSTRAINT uk_sport_object_module_code UNIQUE (module_id, code)
);

CREATE TABLE IF NOT EXISTS t_sport_object_i18n (
    object_id   INT          NOT NULL,
    lang_code   VARCHAR(5)   NOT NULL,
    name        VARCHAR(100) NOT NULL,
    description TEXT         DEFAULT NULL,
    PRIMARY KEY (object_id, lang_code),
    FOREIGN KEY (object_id) REFERENCES t_sport_object(id)  ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS t_sport_page (
    id          SERIAL       PRIMARY KEY,
    module_id   INT          NOT NULL,
    object_id   INT          DEFAULT NULL,
    code        VARCHAR(50)  NOT NULL,
    page_type   VARCHAR(20)  NOT NULL DEFAULT 'list',
    url_path    VARCHAR(255) NOT NULL,
    is_active   BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (module_id) REFERENCES t_system_module(id) ON DELETE CASCADE,
    FOREIGN KEY (object_id) REFERENCES t_sport_object(id)  ON DELETE SET NULL,
    CONSTRAINT uk_sport_page_module_code UNIQUE (module_id, code)
);

CREATE TABLE IF NOT EXISTS t_sport_page_i18n (
    page_id     INT          NOT NULL,
    lang_code   VARCHAR(5)   NOT NULL,
    title       VARCHAR(100) NOT NULL,
    description TEXT         DEFAULT NULL,
    PRIMARY KEY (page_id, lang_code),
    FOREIGN KEY (page_id)   REFERENCES t_sport_page(id)   ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS t_sport_table (
    id          SERIAL       PRIMARY KEY,
    module_id   INT          NOT NULL,
    object_id   INT          DEFAULT NULL,
    table_name  VARCHAR(100) NOT NULL UNIQUE,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (module_id) REFERENCES t_system_module(id) ON DELETE CASCADE,
    FOREIGN KEY (object_id) REFERENCES t_sport_object(id)  ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS t_sport_table_i18n (
    table_id    INT          NOT NULL,
    lang_code   VARCHAR(5)   NOT NULL,
    description TEXT         NOT NULL,
    PRIMARY KEY (table_id, lang_code),
    FOREIGN KEY (table_id)  REFERENCES t_sport_table(id)  ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS t_sport_column (
    id               SERIAL       PRIMARY KEY,
    table_id         INT          NOT NULL,
    column_name      VARCHAR(100) NOT NULL,
    data_type        VARCHAR(50)  NOT NULL,
    is_nullable      BOOLEAN      NOT NULL DEFAULT TRUE,
    is_primary_key   BOOLEAN      NOT NULL DEFAULT FALSE,
    is_foreign_key   BOOLEAN      NOT NULL DEFAULT FALSE,
    fk_target_table  VARCHAR(100) DEFAULT NULL,
    fk_target_column VARCHAR(100) DEFAULT NULL,
    FOREIGN KEY (table_id) REFERENCES t_sport_table(id) ON DELETE CASCADE,
    CONSTRAINT uk_sport_column_table_col UNIQUE (table_id, column_name)
);

CREATE TABLE IF NOT EXISTS t_sport_column_i18n (
    column_id   INT          NOT NULL,
    lang_code   VARCHAR(5)   NOT NULL,
    label       VARCHAR(100) NOT NULL,
    description TEXT         DEFAULT NULL,
    PRIMARY KEY (column_id, lang_code),
    FOREIGN KEY (column_id) REFERENCES t_sport_column(id) ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code) ON DELETE CASCADE
);


-- ============================================================
-- DONNÉES : Métadonnées et Objets
-- ============================================================

INSERT INTO t_sport_object (module_id, code)
SELECT id, 'sport' FROM t_system_module WHERE code = 'sport'
ON CONFLICT (module_id, code) DO NOTHING;

INSERT INTO t_sport_object (module_id, code)
SELECT id, 'season' FROM t_system_module WHERE code = 'sport'
ON CONFLICT (module_id, code) DO NOTHING;

INSERT INTO t_sport_object (module_id, code)
SELECT id, 'person' FROM t_system_module WHERE code = 'sport'
ON CONFLICT (module_id, code) DO NOTHING;

INSERT INTO t_sport_object_i18n (object_id, lang_code, name)
SELECT o.id, 'fr', 'Sport' FROM t_sport_object o JOIN t_system_module m ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'sport'
ON CONFLICT (object_id, lang_code) DO UPDATE SET name = EXCLUDED.name;

INSERT INTO t_sport_object_i18n (object_id, lang_code, name)
SELECT o.id, 'fr', 'Saison' FROM t_sport_object o JOIN t_system_module m ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'season'
ON CONFLICT (object_id, lang_code) DO UPDATE SET name = EXCLUDED.name;

INSERT INTO t_sport_object_i18n (object_id, lang_code, name)
SELECT o.id, 'fr', 'Personne / Acteur' FROM t_sport_object o JOIN t_system_module m ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'person'
ON CONFLICT (object_id, lang_code) DO UPDATE SET name = EXCLUDED.name;

-- Pages / Routes
INSERT INTO t_sport_page (module_id, object_id, code, page_type, url_path)
SELECT m.id, o.id, 'sports', 'list', '/sport/sports' FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'sport'
ON CONFLICT (module_id, code) DO UPDATE SET page_type = EXCLUDED.page_type, url_path = EXCLUDED.url_path;

INSERT INTO t_sport_page (module_id, object_id, code, page_type, url_path)
SELECT m.id, o.id, 'sport', 'form', '/sport/sport' FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'sport'
ON CONFLICT (module_id, code) DO UPDATE SET page_type = EXCLUDED.page_type, url_path = EXCLUDED.url_path;

INSERT INTO t_sport_page (module_id, object_id, code, page_type, url_path)
SELECT m.id, o.id, 'seasons', 'list', '/sport/seasons' FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'season'
ON CONFLICT (module_id, code) DO UPDATE SET page_type = EXCLUDED.page_type, url_path = EXCLUDED.url_path;

INSERT INTO t_sport_page (module_id, object_id, code, page_type, url_path)
SELECT m.id, o.id, 'season', 'form', '/sport/season' FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'season'
ON CONFLICT (module_id, code) DO UPDATE SET page_type = EXCLUDED.page_type, url_path = EXCLUDED.url_path;

INSERT INTO t_sport_page (module_id, object_id, code, page_type, url_path)
SELECT m.id, o.id, 'persons', 'list', '/sport/persons' FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'person'
ON CONFLICT (module_id, code) DO UPDATE SET page_type = EXCLUDED.page_type, url_path = EXCLUDED.url_path;

INSERT INTO t_sport_page (module_id, object_id, code, page_type, url_path)
SELECT m.id, o.id, 'person', 'form', '/sport/person' FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'person'
ON CONFLICT (module_id, code) DO UPDATE SET page_type = EXCLUDED.page_type, url_path = EXCLUDED.url_path;

INSERT INTO t_sport_table (module_id, object_id, table_name)
SELECT m.id, o.id, 't_sport_sport' FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'sport'
ON CONFLICT (table_name) DO UPDATE SET module_id = EXCLUDED.module_id;

INSERT INTO t_sport_table (module_id, object_id, table_name)
SELECT m.id, o.id, 't_sport_season' FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'season'
ON CONFLICT (table_name) DO UPDATE SET module_id = EXCLUDED.module_id;

INSERT INTO t_sport_table (module_id, object_id, table_name)
SELECT m.id, o.id, 't_sport_person' FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'person'
ON CONFLICT (table_name) DO UPDATE SET module_id = EXCLUDED.module_id;

INSERT INTO t_sport_object (module_id, code)
SELECT id, 'club' FROM t_system_module WHERE code = 'sport'
ON CONFLICT (module_id, code) DO NOTHING;

INSERT INTO t_sport_object (module_id, code)
SELECT id, 'section' FROM t_system_module WHERE code = 'sport'
ON CONFLICT (module_id, code) DO NOTHING;

INSERT INTO t_sport_object_i18n (object_id, lang_code, name)
SELECT o.id, 'fr', 'Club' FROM t_sport_object o JOIN t_system_module m ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'club'
ON CONFLICT (object_id, lang_code) DO UPDATE SET name = EXCLUDED.name;

INSERT INTO t_sport_object_i18n (object_id, lang_code, name)
SELECT o.id, 'fr', 'Section' FROM t_sport_object o JOIN t_system_module m ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'section'
ON CONFLICT (object_id, lang_code) DO UPDATE SET name = EXCLUDED.name;

INSERT INTO t_sport_page (module_id, object_id, code, page_type, url_path)
SELECT m.id, o.id, 'clubs', 'list', '/sport/clubs' FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'club'
ON CONFLICT (module_id, code) DO UPDATE SET page_type = EXCLUDED.page_type, url_path = EXCLUDED.url_path;

INSERT INTO t_sport_page (module_id, object_id, code, page_type, url_path)
SELECT m.id, o.id, 'club', 'form', '/sport/club' FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'club'
ON CONFLICT (module_id, code) DO UPDATE SET page_type = EXCLUDED.page_type, url_path = EXCLUDED.url_path;

INSERT INTO t_sport_table (module_id, object_id, table_name)
SELECT m.id, o.id, 't_sport_club' FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'club'
ON CONFLICT (table_name) DO UPDATE SET module_id = EXCLUDED.module_id;

INSERT INTO t_sport_table (module_id, object_id, table_name)
SELECT m.id, o.id, 't_sport_section' FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'section'
ON CONFLICT (table_name) DO UPDATE SET module_id = EXCLUDED.module_id;

INSERT INTO t_sport_object (module_id, code)
SELECT id, 'team' FROM t_system_module WHERE code = 'sport'
ON CONFLICT (module_id, code) DO NOTHING;

INSERT INTO t_sport_object_i18n (object_id, lang_code, name)
SELECT o.id, 'fr', 'Équipe' FROM t_sport_object o JOIN t_system_module m ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'team'
ON CONFLICT (object_id, lang_code) DO UPDATE SET name = EXCLUDED.name;

INSERT INTO t_sport_page (module_id, object_id, code, page_type, url_path)
SELECT m.id, o.id, 'teams', 'list', '/sport/teams' FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'team'
ON CONFLICT (module_id, code) DO UPDATE SET page_type = EXCLUDED.page_type, url_path = EXCLUDED.url_path;

INSERT INTO t_sport_page (module_id, object_id, code, page_type, url_path)
SELECT m.id, o.id, 'team', 'form', '/sport/team' FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'team'
ON CONFLICT (module_id, code) DO UPDATE SET page_type = EXCLUDED.page_type, url_path = EXCLUDED.url_path;

INSERT INTO t_sport_table (module_id, object_id, table_name)
SELECT m.id, o.id, 't_sport_category' FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'team'
ON CONFLICT (table_name) DO UPDATE SET module_id = EXCLUDED.module_id;

INSERT INTO t_sport_table (module_id, object_id, table_name)
SELECT m.id, o.id, 't_sport_team' FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id WHERE m.code = 'sport' AND o.code = 'team'
ON CONFLICT (table_name) DO UPDATE SET module_id = EXCLUDED.module_id;


-- ============================================================
-- DONNÉES : Rôles des personnes
-- ============================================================

INSERT INTO t_sport_person_role (code, name) VALUES
('player',   'Joueur / Joueuse'),
('coach',    'Entraîneur / Coach'),
('referee',  'Arbitre / Juge')
ON CONFLICT (code) DO UPDATE SET name = EXCLUDED.name;


-- ============================================================
-- DONNÉES : Sports par défaut
-- ============================================================

INSERT INTO t_sport_sport (code, name, description, icon, status_id) VALUES
('horseball',  'HorseBall',  'Sport collectif équestre opposant deux équipes de quatre cavaliers qui se disputent un ballon muni d''anses pour le lancer dans un panier.', 'mif-trophy', 1)
ON CONFLICT (code) DO UPDATE SET
    name        = EXCLUDED.name,
    description = EXCLUDED.description,
    icon        = EXCLUDED.icon;


-- ============================================================
-- DONNÉES : Saisons par défaut
-- ============================================================

INSERT INTO t_sport_season (code, name, date_start, date_end, status_id) VALUES
('2026-2027', 'Saison 2026-2027', '2026-08-01', '2027-07-31', 1)
ON CONFLICT (code) DO UPDATE SET
    name       = EXCLUDED.name,
    date_start = EXCLUDED.date_start,
    date_end   = EXCLUDED.date_end;


-- ============================================================
-- DONNÉES : clés de traduction UI (SPORT_)
-- ============================================================

INSERT INTO t_sport_text_key (text_code) VALUES
('SPORT_SPORTS_MGT'),
('SPORT_SEASONS_MGT'),
('SPORT_PERSONS_MGT'),
('SPORT_CLUBS_MGT'),
('SPORT_TEAMS_MGT'),
('SPORT_ADD_SPORT_BTN'),
('SPORT_ADD_SEASON_BTN'),
('SPORT_ADD_PERSON_BTN'),
('SPORT_ADD_CLUB_BTN'),
('SPORT_ADD_TEAM_BTN'),
('SPORT_EDIT_SPORT_TITLE'),
('SPORT_ADD_SPORT_TITLE'),
('SPORT_EDIT_SEASON_TITLE'),
('SPORT_ADD_SEASON_TITLE'),
('SPORT_EDIT_PERSON_TITLE'),
('SPORT_ADD_PERSON_TITLE'),
('SPORT_EDIT_CLUB_TITLE'),
('SPORT_ADD_CLUB_TITLE'),
('SPORT_VIEW_CLUB_TITLE'),
('SPORT_EDIT_TEAM_TITLE'),
('SPORT_ADD_TEAM_TITLE'),
('SPORT_VIEW_TEAM_TITLE'),
('SPORT_NAV_SPORT'),
('SPORT_NAV_CLUBS'),
('SPORT_NAV_TEAMS'),
('TEAM_CODE'),
('TEAM_NAME'),
('TEAM_SHORT_NAME'),
('TEAM_SECTION'),
('TEAM_CLUB'),
('TEAM_SPORT'),
('TEAM_GENDER'),
('TEAM_GENDER_M'),
('TEAM_GENDER_F'),
('TEAM_GENDER_MIXED'),
('TEAM_CATEGORY'),
('CATEGORY_FAMILY_SENIOR'),
('CATEGORY_FAMILY_YOUTH'),
('CATEGORY_SENIOR_MIXED'),
('CATEGORY_SENIOR_FEMALE'),
('CATEGORY_CADET'),
('CATEGORY_MINIME'),
('CATEGORY_BENJAMIN'),
('CATEGORY_POUSSIN'),
('CATEGORY_LBL_NONE'),
('TEAM_LEVEL'),
('TEAM_STATUS'),
('TEAM_MSG_ADDED'),
('TEAM_MSG_UPDATED'),
('TEAM_MSG_DELETED'),
('TEAM_ERR_MISSING_FIELDS'),
('TEAM_ERR_CODE_EXISTS'),
('TEAM_DELETE_CONFIRM'),
('SPORT_EDIT_SEASON_TITLE'),
('SPORT_ADD_SEASON_TITLE'),
('SPORT_EDIT_PERSON_TITLE'),
('SPORT_ADD_PERSON_TITLE'),
('SPORT_EDIT_CLUB_TITLE'),
('SPORT_ADD_CLUB_TITLE'),
('SPORT_VIEW_CLUB_TITLE'),
('SPORT_NAV_CLUBS'),
('CLUB_CODE'),
('CLUB_NAME'),
('CLUB_TABLE_NAME'),
('CLUB_SHORT_NAME'),
('CLUB_ACRONYM'),
('CLUB_FOUNDATION'),
('CLUB_LOGO'),
('CLUB_TABLE_LOGO'),
('CLUB_COLORS'),
('CLUB_COUNTRY'),
('CLUB_CITY'),
('CLUB_TABLE_LOCATION'),
('CLUB_POSTAL_CODE'),
('CLUB_ADDRESS'),
('CLUB_CONTACT'),
('CLUB_WEBSITE'),
('CLUB_EMAIL'),
('CLUB_PHONE'),
('CLUB_DESCRIPTION'),
('CLUB_STATUS'),
('CLUB_SECTIONS'),
('CLUB_FILTER_SPORT'),
('CLUB_PRIMARY_COLOR'),
('CLUB_SECONDARY_COLOR'),
('CLUB_MSG_ADDED'),
('CLUB_MSG_UPDATED'),
('CLUB_MSG_DELETED'),
('CLUB_ERR_MISSING_FIELDS'),
('CLUB_ERR_CODE_EXISTS'),
('CLUB_ERR_FILE_TOO_LARGE'),
('CLUB_ERR_INVALID_IMAGE'),
('CLUB_DELETE_CONFIRM'),
('SECTION_LBL_SPORT'),
('SECTION_LBL_NAME'),
('SECTION_LBL_CREATION_YEAR'),
('SECTION_BTN_ADD'),
('SECTION_BTN_DELETE'),
('SECTION_CONFIRM_DELETE'),
('SPORT_CODE'),
('SPORT_NAME'),
('SPORT_DESCRIPTION'),
('SPORT_ICON'),
('SPORT_STATUS'),
('SPORT_CODE_LABEL'),
('SPORT_NAME_LABEL'),
('SPORT_DESCRIPTION_LABEL'),
('SPORT_ICON_LABEL'),
('SPORT_STATUS_LABEL'),
('SPORT_CODE_HELP'),
('SPORT_ICON_HELP'),
('SPORT_SEASON_DATE_START'),
('SPORT_SEASON_DATE_END'),
('SPORT_SEASON_CODE_LABEL'),
('SPORT_SEASON_NAME_LABEL'),
('SPORT_SEASON_START_LABEL'),
('SPORT_SEASON_END_LABEL'),
('SPORT_SEASON_CODE_HELP'),
('SPORT_PERSON_CODE'),
('SPORT_PERSON_FIRSTNAME'),
('SPORT_PERSON_LASTNAME'),
('SPORT_PERSON_FULLNAME'),
('SPORT_PERSON_GENDER'),
('SPORT_PERSON_BIRTHDATE'),
('SPORT_PERSON_NATIONALITY'),
('SPORT_PERSON_ROLE'),
('SPORT_PERSON_SPORT'),
('SPORT_PERSON_CODE_LABEL'),
('SPORT_PERSON_FIRSTNAME_LABEL'),
('SPORT_PERSON_LASTNAME_LABEL'),
('SPORT_PERSON_GENDER_LABEL'),
('SPORT_PERSON_GENDER_M'),
('SPORT_PERSON_GENDER_F'),
('SPORT_NOT_SPECIFIED'),
('SPORT_PERSON_BIRTHDATE_LABEL'),
('SPORT_PERSON_NATIONALITY_LABEL'),
('SPORT_PERSON_ROLE_LABEL'),
('SPORT_PERSON_SPORT_LABEL'),
('SPORT_PERSON_ALL_SPORTS'),
('SPORT_PERSON_ROLE_PLAYER'),
('SPORT_PERSON_ROLE_COACH'),
('SPORT_PERSON_ROLE_REFEREE'),
('SPORT_PERSON_ROLE_OFFICIAL'),
('SPORT_PERSON_ROLE_STAFF'),
('SPORT_MSG_SPORT_ADDED'),
('SPORT_MSG_SPORT_UPDATED'),
('SPORT_MSG_SPORT_DELETED'),
('SPORT_MSG_SEASON_ADDED'),
('SPORT_MSG_SEASON_UPDATED'),
('SPORT_MSG_SEASON_DELETED'),
('SPORT_MSG_PERSON_ADDED'),
('SPORT_MSG_PERSON_UPDATED'),
('SPORT_MSG_PERSON_DELETED'),
('SPORT_ERR_MISSING_FIELDS'),
('SPORT_ERR_CODE_EXISTS'),
('SPORT_ERR_SEASON_MISSING_FIELDS'),
('SPORT_ERR_SEASON_CODE_EXISTS'),
('SPORT_ERR_PERSON_MISSING_FIELDS'),
('SPORT_ERR_PERSON_CODE_EXISTS'),
('SPORT_ERR_DATES_INVALID'),
('SPORT_DELETE_SPORT_CONFIRM'),
('SPORT_DELETE_SEASON_CONFIRM'),
('SPORT_DELETE_PERSON_CONFIRM'),
('SPORT_FORCE_DELETE_CONFIRM')
ON CONFLICT (text_code) DO NOTHING;


-- ============================================================
-- DONNÉES : traductions UI (fr / en / es)
-- ============================================================

INSERT INTO t_sport_text (text_code, lang_code, text_label) VALUES
('SPORT_SPORTS_MGT',          'fr', 'Sports'),
('SPORT_SPORTS_MGT',          'en', 'Sports'),
('SPORT_SPORTS_MGT',          'es', 'Deportes'),

('SPORT_SEASONS_MGT',         'fr', 'Saisons'),
('SPORT_SEASONS_MGT',         'en', 'Seasons'),
('SPORT_SEASONS_MGT',         'es', 'Temporadas'),

('SPORT_PERSONS_MGT',         'fr', 'Effectif'),
('SPORT_PERSONS_MGT',         'en', 'Roster'),
('SPORT_PERSONS_MGT',         'es', 'Plantilla'),

('SPORT_ADD_SPORT_BTN',       'fr', 'Ajouter un sport'),
('SPORT_ADD_SPORT_BTN',       'en', 'Add Sport'),
('SPORT_ADD_SPORT_BTN',       'es', 'Añadir deporte'),

('SPORT_ADD_SEASON_BTN',      'fr', 'Ajouter une saison'),
('SPORT_ADD_SEASON_BTN',      'en', 'Add Season'),
('SPORT_ADD_SEASON_BTN',      'es', 'Añadir temporada'),

('SPORT_ADD_PERSON_BTN',      'fr', 'Ajouter une personne'),
('SPORT_ADD_PERSON_BTN',      'en', 'Add Person'),
('SPORT_ADD_PERSON_BTN',      'es', 'Añadir persona'),

('SPORT_EDIT_SPORT_TITLE',    'fr', 'Modifier le sport'),
('SPORT_EDIT_SPORT_TITLE',    'en', 'Edit Sport'),
('SPORT_EDIT_SPORT_TITLE',    'es', 'Editar deporte'),

('SPORT_ADD_SPORT_TITLE',     'fr', 'Ajouter un sport'),
('SPORT_ADD_SPORT_TITLE',     'en', 'Add Sport'),
('SPORT_ADD_SPORT_TITLE',     'es', 'Añadir deporte'),

('SPORT_EDIT_SEASON_TITLE',   'fr', 'Modifier la saison'),
('SPORT_EDIT_SEASON_TITLE',   'en', 'Edit Season'),
('SPORT_EDIT_SEASON_TITLE',   'es', 'Editar temporada'),

('SPORT_ADD_SEASON_TITLE',    'fr', 'Ajouter une saison'),
('SPORT_ADD_SEASON_TITLE',    'en', 'Add Season'),
('SPORT_ADD_SEASON_TITLE',    'es', 'Añadir temporada'),

('SPORT_EDIT_PERSON_TITLE',   'fr', 'Modifier la personne'),
('SPORT_EDIT_PERSON_TITLE',   'en', 'Edit Person'),
('SPORT_EDIT_PERSON_TITLE',   'es', 'Editar persona'),

('SPORT_ADD_PERSON_TITLE',    'fr', 'Ajouter une personne'),
('SPORT_ADD_PERSON_TITLE',    'en', 'Add Person'),
('SPORT_ADD_PERSON_TITLE',    'es', 'Añadir persona'),

('SPORT_CODE',                'fr', 'Code'),
('SPORT_CODE',                'en', 'Code'),
('SPORT_CODE',                'es', 'Código'),

('SPORT_NAME',                'fr', 'Nom'),
('SPORT_NAME',                'en', 'Name'),
('SPORT_NAME',                'es', 'Nombre'),

('SPORT_DESCRIPTION',         'fr', 'Description'),
('SPORT_DESCRIPTION',         'en', 'Description'),
('SPORT_DESCRIPTION',         'es', 'Descripción'),

('SPORT_ICON',                'fr', 'Icône'),
('SPORT_ICON',                'en', 'Icon'),
('SPORT_ICON',                'es', 'Icono'),

('SPORT_STATUS',              'fr', 'Statut'),
('SPORT_STATUS',              'en', 'Status'),
('SPORT_STATUS',              'es', 'Estado'),

('SPORT_SEASON_DATE_START',    'fr', 'Début'),
('SPORT_SEASON_DATE_START',    'en', 'Start'),
('SPORT_SEASON_DATE_START',    'es', 'Inicio'),

('SPORT_SEASON_DATE_END',      'fr', 'Fin'),
('SPORT_SEASON_DATE_END',      'en', 'End'),
('SPORT_SEASON_DATE_END',      'es', 'Fin'),

('SPORT_SEASON_START_LABEL',   'fr', 'Début'),
('SPORT_SEASON_START_LABEL',   'en', 'Start date'),
('SPORT_SEASON_START_LABEL',   'es', 'Fecha de inicio'),

('SPORT_SEASON_END_LABEL',     'fr', 'Fin'),
('SPORT_SEASON_END_LABEL',     'en', 'End date'),
('SPORT_SEASON_END_LABEL',     'es', 'Fecha de fin'),

('SPORT_PERSON_CODE',         'fr', 'Code personne'),
('SPORT_PERSON_CODE',         'en', 'Person code'),
('SPORT_PERSON_CODE',         'es', 'Código de persona'),

('SPORT_PERSON_FIRSTNAME',    'fr', 'Prénom'),
('SPORT_PERSON_FIRSTNAME',    'en', 'First name'),
('SPORT_PERSON_FIRSTNAME',    'es', 'Nombre'),

('SPORT_PERSON_LASTNAME',     'fr', 'Nom'),
('SPORT_PERSON_LASTNAME',     'en', 'Last name'),
('SPORT_PERSON_LASTNAME',     'es', 'Apellido'),

('SPORT_PERSON_FULLNAME',     'fr', 'Nom complet'),
('SPORT_PERSON_FULLNAME',     'en', 'Full name'),
('SPORT_PERSON_FULLNAME',     'es', 'Nombre completo'),

('SPORT_PERSON_GENDER',       'fr', 'Genre'),
('SPORT_PERSON_GENDER',       'en', 'Gender'),
('SPORT_PERSON_GENDER',       'es', 'Género'),

('SPORT_PERSON_BIRTHDATE',    'fr', 'Date de naissance'),
('SPORT_PERSON_BIRTHDATE',    'en', 'Birth date'),
('SPORT_PERSON_BIRTHDATE',    'es', 'Fecha de nacimiento'),

('SPORT_PERSON_NATIONALITY',  'fr', 'Nationalité'),
('SPORT_PERSON_NATIONALITY',  'en', 'Nationality'),
('SPORT_PERSON_NATIONALITY',  'es', 'Nacionalidad'),

('SPORT_PERSON_ROLE',         'fr', 'Rôle / Fonction'),
('SPORT_PERSON_ROLE',         'en', 'Role / Function'),
('SPORT_PERSON_ROLE',         'es', 'Rol / Función'),

('SPORT_PERSON_SPORT',        'fr', 'Sport principal'),
('SPORT_PERSON_SPORT',        'en', 'Primary sport'),
('SPORT_PERSON_SPORT',        'es', 'Deporte principal'),

('SPORT_PERSON_CODE_LABEL',   'fr', 'Code unique (ex: p-mbappe)'),
('SPORT_PERSON_CODE_LABEL',   'en', 'Unique code (e.g. p-mbappe)'),
('SPORT_PERSON_CODE_LABEL',   'es', 'Código único (ej: p-mbappe)'),

('SPORT_PERSON_FIRSTNAME_LABEL', 'fr', 'Prénom'),
('SPORT_PERSON_FIRSTNAME_LABEL', 'en', 'First name'),
('SPORT_PERSON_FIRSTNAME_LABEL', 'es', 'Nombre'),

('SPORT_PERSON_LASTNAME_LABEL',  'fr', 'Nom de famille'),
('SPORT_PERSON_LASTNAME_LABEL',  'en', 'Last name'),
('SPORT_PERSON_LASTNAME_LABEL',  'es', 'Apellido'),

('SPORT_PERSON_GENDER_LABEL',    'fr', 'Genre'),
('SPORT_PERSON_GENDER_LABEL',    'en', 'Gender'),
('SPORT_PERSON_GENDER_LABEL',    'es', 'Género'),
('SPORT_PERSON_GENDER_M',        'fr', 'Masculin (M)'),
('SPORT_PERSON_GENDER_M',        'en', 'Male (M)'),
('SPORT_PERSON_GENDER_M',        'es', 'Masculino (M)'),
('SPORT_PERSON_GENDER_F',        'fr', 'Féminin (F)'),
('SPORT_PERSON_GENDER_F',        'en', 'Female (F)'),
('SPORT_PERSON_GENDER_F',        'es', 'Femenino (F)'),
('SPORT_NOT_SPECIFIED',          'fr', '— Non renseigné —'),
('SPORT_NOT_SPECIFIED',          'en', '— Not specified —'),
('SPORT_NOT_SPECIFIED',          'es', '— No indicado —'),

('SPORT_PERSON_BIRTHDATE_LABEL', 'fr', 'Date de naissance'),
('SPORT_PERSON_BIRTHDATE_LABEL', 'en', 'Birth date'),
('SPORT_PERSON_BIRTHDATE_LABEL', 'es', 'Fecha de nacimiento'),

('SPORT_PERSON_NATIONALITY_LABEL','fr', 'Nationalité'),
('SPORT_PERSON_NATIONALITY_LABEL','en', 'Nationality'),
('SPORT_PERSON_NATIONALITY_LABEL','es', 'Nacionalidad'),

('SPORT_PERSON_ROLE_LABEL',    'fr', 'Rôle principal'),
('SPORT_PERSON_ROLE_LABEL',    'en', 'Primary role'),
('SPORT_PERSON_ROLE_LABEL',    'es', 'Rol principal'),

('SPORT_PERSON_SPORT_LABEL',   'fr', 'Sport principal rattaché'),
('SPORT_PERSON_SPORT_LABEL',   'en', 'Associated primary sport'),
('SPORT_PERSON_SPORT_LABEL',   'es', 'Deporte principal asociado'),

('SPORT_PERSON_ALL_SPORTS',    'fr', 'Tous les sports / Aucun'),
('SPORT_PERSON_ALL_SPORTS',    'en', 'All sports / None'),
('SPORT_PERSON_ALL_SPORTS',    'es', 'Todos los deportes / Ninguno'),

('SPORT_PERSON_ROLE_PLAYER',   'fr', 'Joueur / Joueuse'),
('SPORT_PERSON_ROLE_PLAYER',   'en', 'Player'),
('SPORT_PERSON_ROLE_PLAYER',   'es', 'Jugador / Jugadora'),

('SPORT_PERSON_ROLE_COACH',    'fr', 'Entraîneur / Coach'),
('SPORT_PERSON_ROLE_COACH',    'en', 'Coach'),
('SPORT_PERSON_ROLE_COACH',    'es', 'Entrenador / Coach'),

('SPORT_PERSON_ROLE_REFEREE',  'fr', 'Arbitre / Juge'),
('SPORT_PERSON_ROLE_REFEREE',  'en', 'Referee / Judge'),
('SPORT_PERSON_ROLE_REFEREE',  'es', 'Árbitro / Juez'),

('SPORT_PERSON_ROLE_OFFICIAL', 'fr', 'Officiel / Délégué'),
('SPORT_PERSON_ROLE_OFFICIAL', 'en', 'Official'),
('SPORT_PERSON_ROLE_OFFICIAL', 'es', 'Oficial / Delegado'),

('SPORT_PERSON_ROLE_STAFF',    'fr', 'Staff médical / Technique'),
('SPORT_PERSON_ROLE_STAFF',    'en', 'Medical / Tech Staff'),
('SPORT_PERSON_ROLE_STAFF',    'es', 'Personal médico / Técnico'),

('SPORT_MSG_PERSON_ADDED',     'fr', 'Personne ajoutée avec succès.'),
('SPORT_MSG_PERSON_ADDED',     'en', 'Person added successfully.'),
('SPORT_MSG_PERSON_ADDED',     'es', 'Persona añadida con éxito.'),

('SPORT_MSG_PERSON_UPDATED',   'fr', 'Personne mise à jour avec succès.'),
('SPORT_MSG_PERSON_UPDATED',   'en', 'Person updated successfully.'),
('SPORT_MSG_PERSON_UPDATED',   'es', 'Persona actualizada con éxito.'),


('SPORT_MSG_PERSON_DELETED',   'fr', 'Personne supprimée.'),
('SPORT_MSG_PERSON_DELETED',   'en', 'Person deleted.'),
('SPORT_MSG_PERSON_DELETED',   'es', 'Persona eliminada.'),

('SPORT_ERR_PERSON_MISSING_FIELDS', 'fr', 'Veuillez remplir tous les champs obligatoires (Code, Prénom, Nom).'),
('SPORT_ERR_PERSON_MISSING_FIELDS', 'en', 'Please fill in all required fields (Code, First name, Last name).'),
('SPORT_ERR_PERSON_MISSING_FIELDS', 'es', 'Por favor complete todos los campos obligatorios (Código, Nombre, Apellido).'),

('SPORT_ERR_PERSON_CODE_EXISTS', 'fr', 'Une personne avec ce code existe déjà.'),
('SPORT_ERR_PERSON_CODE_EXISTS', 'en', 'A person with this code already exists.'),
('SPORT_ERR_PERSON_CODE_EXISTS', 'es', 'Ya existe una persona con este código.'),

('SPORT_DELETE_PERSON_CONFIRM','fr', 'Remettre cette personne en brouillon ? Seul l''administrateur la verra.'),
('SPORT_DELETE_PERSON_CONFIRM','en', 'Set this person back to draft? Only the administrator will see them.'),
('SPORT_DELETE_PERSON_CONFIRM','es', '¿Volver a poner esta persona en borrador? Solo el administrador la verá.'),

-- Traductions Clubs & Sections
('SPORT_CLUBS_MGT',            'fr', 'Clubs'),
('SPORT_CLUBS_MGT',            'en', 'Clubs'),
('SPORT_CLUBS_MGT',            'es', 'Clubes'),

('SPORT_NAV_SPORT',            'fr', 'Sport'),
('SPORT_NAV_SPORT',            'en', 'Sport'),
('SPORT_NAV_SPORT',            'es', 'Deporte'),

('SPORT_NAV_CLUBS',            'fr', 'Clubs'),
('SPORT_NAV_CLUBS',            'en', 'Clubs'),
('SPORT_NAV_CLUBS',            'es', 'Clubes'),

('SPORT_ADD_CLUB_BTN',         'fr', 'Nouveau club'),
('SPORT_ADD_CLUB_BTN',         'en', 'New Club'),
('SPORT_ADD_CLUB_BTN',         'es', 'Nuevo Club'),

('SPORT_EDIT_CLUB_TITLE',      'fr', 'Modifier le club'),
('SPORT_EDIT_CLUB_TITLE',      'en', 'Edit Club'),
('SPORT_EDIT_CLUB_TITLE',      'es', 'Editar Club'),

('SPORT_ADD_CLUB_TITLE',       'fr', 'Créer un club'),
('SPORT_ADD_CLUB_TITLE',       'en', 'Create Club'),
('SPORT_ADD_CLUB_TITLE',       'es', 'Crear Club'),

('SPORT_VIEW_CLUB_TITLE',      'fr', 'Fiche du club'),
('SPORT_VIEW_CLUB_TITLE',      'en', 'Club details'),
('SPORT_VIEW_CLUB_TITLE',      'es', 'Ficha del club'),

('CLUB_CODE',                  'fr', 'Code'),
('CLUB_CODE',                  'en', 'Code'),
('CLUB_CODE',                  'es', 'Código'),

('CLUB_NAME',                  'fr', 'Nom officiel'),
('CLUB_NAME',                  'en', 'Official Name'),
('CLUB_NAME',                  'es', 'Nombre oficial'),

('CLUB_TABLE_NAME',            'fr', 'Nom'),
('CLUB_TABLE_NAME',            'en', 'Name'),
('CLUB_TABLE_NAME',            'es', 'Nombre'),

('CLUB_SHORT_NAME',            'fr', 'Nom court'),
('CLUB_SHORT_NAME',            'en', 'Short Name'),
('CLUB_SHORT_NAME',            'es', 'Nombre corto'),

('CLUB_ACRONYM',               'fr', 'Sigle'),
('CLUB_ACRONYM',               'en', 'Acronym'),
('CLUB_ACRONYM',               'es', 'Sigla'),

('CLUB_FOUNDATION',            'fr', 'Année de fondation'),
('CLUB_FOUNDATION',            'en', 'Foundation Year'),
('CLUB_FOUNDATION',            'es', 'Año de fundación'),

('CLUB_LOGO',                  'fr', 'Logo'),
('CLUB_LOGO',                  'en', 'Logo'),
('CLUB_LOGO',                  'es', 'Logo'),

('CLUB_TABLE_LOGO',            'fr', 'Logo'),
('CLUB_TABLE_LOGO',            'en', 'Logo'),
('CLUB_TABLE_LOGO',            'es', 'Logo'),

('CLUB_COLORS',                'fr', 'Couleurs du club'),
('CLUB_COLORS',                'en', 'Club Colors'),
('CLUB_COLORS',                'es', 'Colores del club'),

('CLUB_PRIMARY_COLOR',         'fr', 'Couleur principale'),
('CLUB_PRIMARY_COLOR',         'en', 'Primary Color'),
('CLUB_PRIMARY_COLOR',         'es', 'Color principal'),

('CLUB_SECONDARY_COLOR',       'fr', 'Couleur secondaire'),
('CLUB_SECONDARY_COLOR',       'en', 'Secondary Color'),
('CLUB_SECONDARY_COLOR',       'es', 'Color secundario'),

('CLUB_COUNTRY',               'fr', 'Pays'),
('CLUB_COUNTRY',               'en', 'Country'),
('CLUB_COUNTRY',               'es', 'País'),

('CLUB_CITY',                  'fr', 'Ville'),
('CLUB_CITY',                  'en', 'City'),
('CLUB_CITY',                  'es', 'Ciudad'),

('CLUB_TABLE_LOCATION',        'fr', 'Localisation'),
('CLUB_TABLE_LOCATION',        'en', 'Location'),
('CLUB_TABLE_LOCATION',        'es', 'Ubicación'),

('CLUB_POSTAL_CODE',           'fr', 'Code postal'),
('CLUB_POSTAL_CODE',           'en', 'Postal Code'),
('CLUB_POSTAL_CODE',           'es', 'Código postal'),

('CLUB_ADDRESS',               'fr', 'Adresse'),
('CLUB_ADDRESS',               'en', 'Address'),
('CLUB_ADDRESS',               'es', 'Dirección'),

('CLUB_CONTACT',               'fr', 'Contact & Liens'),
('CLUB_CONTACT',               'en', 'Contact & Links'),
('CLUB_CONTACT',               'es', 'Contacto y Enlaces'),

('CLUB_WEBSITE',               'fr', 'Site Web'),
('CLUB_WEBSITE',               'en', 'Website'),
('CLUB_WEBSITE',               'es', 'Sitio Web'),

('CLUB_EMAIL',                 'fr', 'Email'),
('CLUB_EMAIL',                 'en', 'Email'),
('CLUB_EMAIL',                 'es', 'Correo electrónico'),

('CLUB_PHONE',                 'fr', 'Téléphone'),
('CLUB_PHONE',                 'en', 'Phone'),
('CLUB_PHONE',                 'es', 'Teléfono'),

('CLUB_DESCRIPTION',           'fr', 'Description / Histoire'),
('CLUB_DESCRIPTION',           'en', 'Description / History'),
('CLUB_DESCRIPTION',           'es', 'Descripción / Historia'),

('CLUB_STATUS',                'fr', 'Statut'),
('CLUB_STATUS',                'en', 'Status'),
('CLUB_STATUS',                'es', 'Estado'),





('CLUB_SECTIONS',              'fr', 'Sport'),
('CLUB_SECTIONS',              'en', 'Sport'),
('CLUB_SECTIONS',              'es', 'Deporte'),

('CLUB_FILTER_SPORT',         'fr', 'Sport'),
('CLUB_FILTER_SPORT',         'en', 'Sport'),
('CLUB_FILTER_SPORT',         'es', 'Deporte'),

('CLUB_MSG_ADDED',             'fr', 'Le club a été créé avec succès.'),
('CLUB_MSG_ADDED',             'en', 'Club created successfully.'),
('CLUB_MSG_ADDED',             'es', 'Club creado con éxito.'),

('CLUB_MSG_UPDATED',           'fr', 'Le club a été mis à jour avec succès.'),
('CLUB_MSG_UPDATED',           'en', 'Club updated successfully.'),
('CLUB_MSG_UPDATED',           'es', 'Club actualizado con éxito.'),


('CLUB_MSG_DELETED',           'fr', 'Le club a été supprimé.'),
('CLUB_MSG_DELETED',           'en', 'Club deleted.'),
('CLUB_MSG_DELETED',           'es', 'Club eliminado.'),

('CLUB_ERR_MISSING_FIELDS',    'fr', 'Veuillez remplir les champs obligatoires (Code, Nom, Pays, Ville).'),
('CLUB_ERR_MISSING_FIELDS',    'en', 'Please fill in all required fields (Code, Name, Country, City).'),
('CLUB_ERR_MISSING_FIELDS',    'es', 'Por favor complete los campos obligatorios (Código, Nombre, País, Ciudad).'),

('CLUB_ERR_CODE_EXISTS',       'fr', 'Un club avec cet identifiant/code existe déjà.'),
('CLUB_ERR_CODE_EXISTS',       'en', 'A club with this code already exists.'),
('CLUB_ERR_CODE_EXISTS',       'es', 'Ya existe un club con este código.'),

('CLUB_ERR_FILE_TOO_LARGE',    'fr', 'Le fichier est trop volumineux. La taille maximale autorisée est de 2 Mo.'),
('CLUB_ERR_FILE_TOO_LARGE',    'en', 'The file is too large. Maximum allowed size is 2 MB.'),
('CLUB_ERR_FILE_TOO_LARGE',    'es', 'El archivo es demasiado grande. El tamaño máximo permitido es de 2 MB.'),

('CLUB_ERR_INVALID_IMAGE',     'fr', 'Format d''image non valide (formats acceptés : PNG, JPG, JPEG, WEBP, SVG).'),
('CLUB_ERR_INVALID_IMAGE',     'en', 'Invalid image format (accepted formats: PNG, JPG, JPEG, WEBP, SVG).'),
('CLUB_ERR_INVALID_IMAGE',     'es', 'Formato de imagen no válido (formatos acceptados: PNG, JPG, JPEG, WEBP, SVG).'),

('CLUB_DELETE_CONFIRM',        'fr', 'Remettre ce club en brouillon ? Seul l''administrateur le verra.'),
('CLUB_DELETE_CONFIRM',        'en', 'Set this club back to draft? Only the administrator will see it.'),
('CLUB_DELETE_CONFIRM',        'es', '¿Volver a poner este club en borrador? Solo el administrador lo verá.'),

('SECTION_LBL_SPORT',          'fr', 'Sport'),
('SECTION_LBL_SPORT',          'en', 'Sport'),
('SECTION_LBL_SPORT',          'es', 'Deporte'),

('SECTION_LBL_NAME',           'fr', 'Nom de la section'),
('SECTION_LBL_NAME',           'en', 'Section Name'),
('SECTION_LBL_NAME',           'es', 'Nombre de la sección'),

('SECTION_LBL_CREATION_YEAR',  'fr', 'Année de création de la section'),
('SECTION_LBL_CREATION_YEAR',  'en', 'Section creation year'),
('SECTION_LBL_CREATION_YEAR',  'es', 'Año de creación de la sección'),

('SECTION_BTN_ADD',            'fr', 'Ajouter une section'),
('SECTION_BTN_ADD',            'en', 'Add Section'),
('SECTION_BTN_ADD',            'es', 'Añadir sección'),

('SECTION_BTN_DELETE',         'fr', 'Supprimer'),
('SECTION_BTN_DELETE',         'en', 'Delete'),
('SECTION_BTN_DELETE',         'es', 'Eliminar'),

('SECTION_CONFIRM_DELETE',     'fr', 'Voulez-vous vraiment retirer cette section ?'),
('SECTION_CONFIRM_DELETE',     'en', 'Are you sure you want to remove this section?'),
('SECTION_CONFIRM_DELETE',     'es', '¿Está seguro de que desea eliminar esta sección?'),

-- Traductions Équipes
('SPORT_TEAMS_MGT',            'fr', 'Équipes'),
('SPORT_TEAMS_MGT',            'en', 'Teams'),
('SPORT_TEAMS_MGT',            'es', 'Equipos'),

('SPORT_NAV_TEAMS',            'fr', 'Équipes'),
('SPORT_NAV_TEAMS',            'en', 'Teams'),
('SPORT_NAV_TEAMS',            'es', 'Equipos'),

('SPORT_ADD_TEAM_BTN',         'fr', 'Nouvelle équipe'),
('SPORT_ADD_TEAM_BTN',         'en', 'New Team'),
('SPORT_ADD_TEAM_BTN',         'es', 'Nuevo Equipo'),

('SPORT_EDIT_TEAM_TITLE',      'fr', 'Modifier l''équipe'),
('SPORT_EDIT_TEAM_TITLE',      'en', 'Edit Team'),
('SPORT_EDIT_TEAM_TITLE',      'es', 'Editar Equipo'),

('SPORT_ADD_TEAM_TITLE',       'fr', 'Créer une équipe'),
('SPORT_ADD_TEAM_TITLE',       'en', 'Create Team'),
('SPORT_ADD_TEAM_TITLE',       'es', 'Crear Equipo'),

('SPORT_VIEW_TEAM_TITLE',      'fr', 'Fiche de l''équipe'),
('SPORT_VIEW_TEAM_TITLE',      'en', 'Team Details'),
('SPORT_VIEW_TEAM_TITLE',      'es', 'Ficha del Equipo'),

('TEAM_CODE',                  'fr', 'Code'),
('TEAM_CODE',                  'en', 'Code'),
('TEAM_CODE',                  'es', 'Código'),

('TEAM_NAME',                  'fr', 'Nom de l''équipe'),
('TEAM_NAME',                  'en', 'Team Name'),
('TEAM_NAME',                  'es', 'Nombre del equipo'),

('TEAM_SHORT_NAME',            'fr', 'Nom court'),
('TEAM_SHORT_NAME',            'en', 'Short Name'),
('TEAM_SHORT_NAME',            'es', 'Nombre corto'),

('TEAM_SECTION',               'fr', 'Section rattachée'),
('TEAM_SECTION',               'en', 'Associated Section'),
('TEAM_SECTION',               'es', 'Sección asociada'),

('TEAM_CLUB',                  'fr', 'Club'),
('TEAM_CLUB',                  'en', 'Club'),
('TEAM_CLUB',                  'es', 'Club'),

('TEAM_SPORT',                 'fr', 'Discipline / Sport'),
('TEAM_SPORT',                 'en', 'Sport'),
('TEAM_SPORT',                 'es', 'Deporte'),

('TEAM_GENDER',                'fr', 'Genre'),
('TEAM_GENDER',                'en', 'Gender'),
('TEAM_GENDER',                'es', 'Género'),

('TEAM_GENDER_M',              'fr', 'Masculin'),
('TEAM_GENDER_M',              'en', 'Male'),
('TEAM_GENDER_M',              'es', 'Masculino'),

('TEAM_GENDER_F',              'fr', 'Féminin'),
('TEAM_GENDER_F',              'en', 'Female'),
('TEAM_GENDER_F',              'es', 'Femenino'),

('TEAM_GENDER_MIXED',          'fr', 'Mixte'),
('TEAM_GENDER_MIXED',          'en', 'Mixed'),
('TEAM_GENDER_MIXED',          'es', 'Mixto'),

('TEAM_CATEGORY',              'fr', 'Catégorie'),
('TEAM_CATEGORY',              'en', 'Category'),
('TEAM_CATEGORY',              'es', 'Categoría'),

('CATEGORY_FAMILY_SENIOR', 'fr', 'Seniors'),
('CATEGORY_FAMILY_SENIOR', 'en', 'Seniors'),
('CATEGORY_FAMILY_SENIOR', 'es', 'Séniors'),

('CATEGORY_FAMILY_YOUTH', 'fr', 'Jeunes'),
('CATEGORY_FAMILY_YOUTH', 'en', 'Youth'),
('CATEGORY_FAMILY_YOUTH', 'es', 'Jóvenes'),

('CATEGORY_SENIOR_MIXED', 'fr', 'Mixte'),
('CATEGORY_SENIOR_MIXED', 'en', 'Mixed'),
('CATEGORY_SENIOR_MIXED', 'es', 'Mixto'),

('CATEGORY_SENIOR_FEMALE', 'fr', 'Féminine'),
('CATEGORY_SENIOR_FEMALE', 'en', 'Women'),
('CATEGORY_SENIOR_FEMALE', 'es', 'Femenino'),

('CATEGORY_CADET', 'fr', 'Cadets'),
('CATEGORY_CADET', 'en', 'Cadets'),
('CATEGORY_CADET', 'es', 'Cadetes'),

('CATEGORY_MINIME', 'fr', 'Minimes'),
('CATEGORY_MINIME', 'en', 'Minimes'),
('CATEGORY_MINIME', 'es', 'Minimes'),

('CATEGORY_BENJAMIN', 'fr', 'Benjamins'),
('CATEGORY_BENJAMIN', 'en', 'Benjamins'),
('CATEGORY_BENJAMIN', 'es', 'Benjamines'),

('CATEGORY_POUSSIN', 'fr', 'Poussins'),
('CATEGORY_POUSSIN', 'en', 'Poussins'),
('CATEGORY_POUSSIN', 'es', 'Poussins'),

('CATEGORY_LBL_NONE', 'fr', 'Choisir une catégorie'),
('CATEGORY_LBL_NONE', 'en', 'Choose a category'),
('CATEGORY_LBL_NONE', 'es', 'Elegir una categoría'),

('TEAM_LEVEL',                 'fr', 'Niveau / Rang'),
('TEAM_LEVEL',                 'en', 'Level / Rank'),
('TEAM_LEVEL',                 'es', 'Nivel / Rango'),

('TEAM_STATUS',                'fr', 'Statut'),
('TEAM_STATUS',                'en', 'Status'),
('TEAM_STATUS',                'es', 'Estado'),




('TEAM_MSG_ADDED',             'fr', 'L''équipe a été créée avec succès.'),
('TEAM_MSG_ADDED',             'en', 'Team created successfully.'),
('TEAM_MSG_ADDED',             'es', 'Equipo creado con éxito.'),

('TEAM_MSG_UPDATED',           'fr', 'L''équipe a été mise à jour avec succès.'),
('TEAM_MSG_UPDATED',           'en', 'Team updated successfully.'),
('TEAM_MSG_UPDATED',           'es', 'Equipo actualizado con éxito.'),


('TEAM_MSG_DELETED',           'fr', 'L''équipe a été supprimée.'),
('TEAM_MSG_DELETED',           'en', 'Team deleted.'),
('TEAM_MSG_DELETED',           'es', 'Equipo eliminado.'),

('TEAM_ERR_MISSING_FIELDS',    'fr', 'Veuillez remplir tous les champs obligatoires (Section, Code, Nom, Catégorie).'),
('TEAM_ERR_MISSING_FIELDS',    'en', 'Please fill in all required fields (Section, Code, Name, Category).'),
('TEAM_ERR_MISSING_FIELDS',    'es', 'Por favor complete todos los campos obligatorios (Sección, Código, Nombre, Categoría).'),

('TEAM_ERR_CODE_EXISTS',       'fr', 'Une équipe avec cet identifiant/code existe déjà.'),
('TEAM_ERR_CODE_EXISTS',       'en', 'A team with this code already exists.'),
('TEAM_ERR_CODE_EXISTS',       'es', 'Ya existe un equipo con este código.'),

('TEAM_DELETE_CONFIRM',        'fr', 'Remettre cette équipe en brouillon ? Seul l''administrateur la verra.'),
('TEAM_DELETE_CONFIRM',        'en', 'Set this team back to draft? Only the administrator will see it.'),
('TEAM_DELETE_CONFIRM',        'es', '¿Volver a poner este equipo en borrador? Solo el administrador lo verá.')

ON CONFLICT (text_code, lang_code) DO UPDATE
    SET text_label = EXCLUDED.text_label;


-- ============================================================
-- SCHÉMA : t_sport_competition_type (Types de compétitions)
-- ============================================================

CREATE TABLE IF NOT EXISTS t_sport_competition_type (
    code       VARCHAR(20)  PRIMARY KEY,
    text_code  VARCHAR(100) UNIQUE NOT NULL,
    FOREIGN KEY (text_code) REFERENCES t_sport_text_key(text_code) ON DELETE RESTRICT
);


-- ============================================================
-- SCHÉMA : t_sport_competition (Compétition intemporelle)
-- ============================================================

CREATE TABLE IF NOT EXISTS t_sport_competition (
    id           SERIAL       PRIMARY KEY,
    code         VARCHAR(50)  NOT NULL UNIQUE,
    name         VARCHAR(150) NOT NULL,
    short_name   VARCHAR(50)  DEFAULT NULL,
    acronym      VARCHAR(20)  DEFAULT NULL,
    sport_id     INT          NOT NULL,
    type_code    VARCHAR(20)  NOT NULL,
    logo         VARCHAR(255) DEFAULT NULL,
    description  TEXT         DEFAULT NULL,
    status_id    INT          NOT NULL DEFAULT 0,
    created_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    created_by   INT          DEFAULT NULL,
    modified_at  TIMESTAMP    DEFAULT NULL,
    modified_by  INT          DEFAULT NULL,
    FOREIGN KEY (sport_id)    REFERENCES t_sport_sport(id)              ON DELETE RESTRICT,
    FOREIGN KEY (type_code)   REFERENCES t_sport_competition_type(code) ON DELETE RESTRICT,
    CONSTRAINT fk_sport_competition_status FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT,
    FOREIGN KEY (created_by)  REFERENCES t_user_user(id)                ON DELETE SET NULL,
    FOREIGN KEY (modified_by) REFERENCES t_user_user(id)                ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS idx_sport_competition_sport    ON t_sport_competition(sport_id);
CREATE INDEX IF NOT EXISTS idx_sport_competition_type     ON t_sport_competition(type_code);
CREATE INDEX IF NOT EXISTS idx_sport_competition_status   ON t_sport_competition(status_id);


-- ============================================================
-- SCHÉMA : t_sport_competition_zone (Zones d'une compétition)
-- ============================================================
-- Zones de tout niveau (pays, région, département...), une ou plusieurs ; aucune = internationale.

CREATE TABLE IF NOT EXISTS t_sport_competition_zone (
    competition_id INT NOT NULL,
    zone_id        INT NOT NULL,
    PRIMARY KEY (competition_id, zone_id),
    FOREIGN KEY (competition_id) REFERENCES t_sport_competition(id) ON DELETE CASCADE,
    FOREIGN KEY (zone_id)        REFERENCES t_zone_zone(id)         ON DELETE RESTRICT
);

CREATE INDEX IF NOT EXISTS idx_sport_competition_zone_zone ON t_sport_competition_zone(zone_id);

-- Ancienne base : le pays de la compétition devient une zone. Exécuté une seule fois : la colonne est ensuite supprimée.
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_name = 't_sport_competition' AND column_name = 'country_code'
    ) THEN
        EXECUTE $q$
            INSERT INTO t_sport_competition_zone (competition_id, zone_id)
            SELECT c.id, z.id
            FROM t_sport_competition c
            JOIN t_zone_zone z ON z.country_code = c.country_code AND z.type_code = 'country'
            ON CONFLICT DO NOTHING
        $q$;
        ALTER TABLE t_sport_competition DROP COLUMN country_code;
    END IF;
END $$;


-- ============================================================
-- SCHÉMA : t_sport_competition_i18n (Traductions des noms)
-- ============================================================

CREATE TABLE IF NOT EXISTS t_sport_competition_i18n (
    competition_id INT          NOT NULL,
    lang_code      VARCHAR(5)   NOT NULL,
    name           VARCHAR(150) NOT NULL,
    description    TEXT         DEFAULT NULL,
    PRIMARY KEY (competition_id, lang_code),
    FOREIGN KEY (competition_id) REFERENCES t_sport_competition(id) ON DELETE CASCADE,
    FOREIGN KEY (lang_code)      REFERENCES t_lang_lang(lang_code)  ON DELETE CASCADE
);


-- ============================================================
-- SCHÉMA : t_sport_competition_edition (Édition / Saison)
-- ============================================================

CREATE TABLE IF NOT EXISTS t_sport_competition_edition (
    id                SERIAL       PRIMARY KEY,
    competition_id    INT          NOT NULL,
    parent_edition_id INT          DEFAULT NULL,
    season_id         INT          DEFAULT NULL,
    code              VARCHAR(50)  NOT NULL UNIQUE,
    name              VARCHAR(150) NOT NULL,
    edition_number    INT          DEFAULT NULL,
    is_container      BOOLEAN      NOT NULL DEFAULT FALSE,
    date_start        DATE         DEFAULT NULL,
    date_end          DATE         DEFAULT NULL,
    status_id         INT          NOT NULL DEFAULT 0,
    created_at        TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    created_by        INT          DEFAULT NULL,
    modified_at       TIMESTAMP    DEFAULT NULL,
    modified_by       INT          DEFAULT NULL,
    FOREIGN KEY (competition_id)    REFERENCES t_sport_competition(id)         ON DELETE RESTRICT,
    FOREIGN KEY (parent_edition_id) REFERENCES t_sport_competition_edition(id) ON DELETE SET NULL,
    FOREIGN KEY (season_id)         REFERENCES t_sport_season(id)              ON DELETE SET NULL,
    CONSTRAINT fk_sport_competition_edition_status FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT,
    FOREIGN KEY (created_by)        REFERENCES t_user_user(id)                 ON DELETE SET NULL,
    FOREIGN KEY (modified_by)       REFERENCES t_user_user(id)                 ON DELETE SET NULL
);

-- Migration ré-entrante : ajouter is_container si absent
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_name = 't_sport_competition_edition' AND column_name = 'is_container'
    ) THEN
        ALTER TABLE t_sport_competition_edition ADD COLUMN is_container BOOLEAN NOT NULL DEFAULT FALSE;
    END IF;
END $$;

-- Catégorie d'une édition (vide pour une édition conteneur : une sous-édition par catégorie)
ALTER TABLE t_sport_competition_edition ADD COLUMN IF NOT EXISTS category_id INT DEFAULT NULL
    CONSTRAINT fk_sport_competition_edition_category REFERENCES t_sport_category(id) ON DELETE RESTRICT;
CREATE INDEX IF NOT EXISTS idx_sport_competition_edition_category    ON t_sport_competition_edition(category_id);

CREATE INDEX IF NOT EXISTS idx_sport_competition_edition_competition ON t_sport_competition_edition(competition_id);
CREATE INDEX IF NOT EXISTS idx_sport_competition_edition_parent      ON t_sport_competition_edition(parent_edition_id);
CREATE INDEX IF NOT EXISTS idx_sport_competition_edition_season      ON t_sport_competition_edition(season_id);
CREATE INDEX IF NOT EXISTS idx_sport_competition_edition_status      ON t_sport_competition_edition(status_id);


-- ============================================================
-- SCHÉMA : t_sport_competition_phase (Phases d'une édition)
-- ============================================================

CREATE TABLE IF NOT EXISTS t_sport_competition_phase (
    id           SERIAL       PRIMARY KEY,
    edition_id   INT          NOT NULL,
    code         VARCHAR(50)  NOT NULL,
    name         VARCHAR(150) NOT NULL,
    phase_type   VARCHAR(20)  NOT NULL DEFAULT 'league',
    phase_order  INT          NOT NULL DEFAULT 1,
    date_start   DATE         DEFAULT NULL,
    date_end     DATE         DEFAULT NULL,
    status_id    INT          NOT NULL DEFAULT 0,
    created_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    created_by   INT          DEFAULT NULL,
    modified_at  TIMESTAMP    DEFAULT NULL,
    modified_by  INT          DEFAULT NULL,
    FOREIGN KEY (edition_id)  REFERENCES t_sport_competition_edition(id) ON DELETE CASCADE,
    CONSTRAINT fk_sport_competition_phase_status FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT,
    FOREIGN KEY (created_by)  REFERENCES t_user_user(id)                 ON DELETE SET NULL,
    FOREIGN KEY (modified_by) REFERENCES t_user_user(id)                 ON DELETE SET NULL,
    CONSTRAINT uk_sport_competition_phase_edition_code UNIQUE (edition_id, code)
);

CREATE INDEX IF NOT EXISTS idx_sport_competition_phase_edition ON t_sport_competition_phase(edition_id);


-- ============================================================
-- SCHÉMA : t_sport_competition_group (Groupes / Poules / Conférences)
-- ============================================================

CREATE TABLE IF NOT EXISTS t_sport_competition_group (
    id              SERIAL       PRIMARY KEY,
    phase_id        INT          NOT NULL,
    parent_group_id INT          DEFAULT NULL,
    code            VARCHAR(20)  NOT NULL,
    name            VARCHAR(100) NOT NULL,
    group_order     INT          NOT NULL DEFAULT 1,
    status_id       INT          NOT NULL DEFAULT 0,
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    created_by      INT          DEFAULT NULL,
    modified_at     TIMESTAMP    DEFAULT NULL,
    modified_by     INT          DEFAULT NULL,
    FOREIGN KEY (phase_id)        REFERENCES t_sport_competition_phase(id)  ON DELETE CASCADE,
    FOREIGN KEY (parent_group_id) REFERENCES t_sport_competition_group(id)  ON DELETE SET NULL,
    CONSTRAINT fk_sport_competition_group_status FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT,
    FOREIGN KEY (created_by)      REFERENCES t_user_user(id)                ON DELETE SET NULL,
    FOREIGN KEY (modified_by)     REFERENCES t_user_user(id)                ON DELETE SET NULL,
    CONSTRAINT uk_sport_competition_group_phase_code UNIQUE (phase_id, code)
);

CREATE INDEX IF NOT EXISTS idx_sport_competition_group_phase  ON t_sport_competition_group(phase_id);
CREATE INDEX IF NOT EXISTS idx_sport_competition_group_parent ON t_sport_competition_group(parent_group_id);


-- ============================================================
-- SCHÉMA : t_sport_competition_round (Journées / Tours / Étapes)
-- ============================================================

CREATE TABLE IF NOT EXISTS t_sport_competition_round (
    id          SERIAL       PRIMARY KEY,
    phase_id    INT          NOT NULL,
    group_id    INT          DEFAULT NULL,
    code        VARCHAR(50)  NOT NULL,
    name        VARCHAR(150) NOT NULL,
    round_order INT          NOT NULL DEFAULT 1,
    round_type  VARCHAR(20)  NOT NULL DEFAULT 'regular',
    venue_name  VARCHAR(150) DEFAULT NULL,
    venue_id    INT          DEFAULT NULL,
    date_start  DATE         DEFAULT NULL,
    date_end    DATE         DEFAULT NULL,
    status_id   INT          NOT NULL DEFAULT 0,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    created_by  INT          DEFAULT NULL,
    modified_at TIMESTAMP    DEFAULT NULL,
    modified_by INT          DEFAULT NULL,
    FOREIGN KEY (phase_id)    REFERENCES t_sport_competition_phase(id)  ON DELETE CASCADE,
    FOREIGN KEY (group_id)    REFERENCES t_sport_competition_group(id)  ON DELETE SET NULL,
    CONSTRAINT fk_sport_competition_round_status FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT,
    FOREIGN KEY (created_by)  REFERENCES t_user_user(id)                ON DELETE SET NULL,
    FOREIGN KEY (modified_by) REFERENCES t_user_user(id)                ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS idx_sport_competition_round_phase ON t_sport_competition_round(phase_id);
CREATE INDEX IF NOT EXISTS idx_sport_competition_round_group ON t_sport_competition_round(group_id);


-- ============================================================
-- SCHÉMA : t_sport_competition_entry (Inscriptions des équipes)
-- ============================================================

CREATE TABLE IF NOT EXISTS t_sport_competition_entry (
    id          SERIAL    PRIMARY KEY,
    edition_id  INT       NOT NULL,
    group_id    INT       DEFAULT NULL,
    team_id     INT       NOT NULL,
    entry_order INT       DEFAULT NULL,
    status_id   INT       NOT NULL DEFAULT 0,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by  INT       DEFAULT NULL,
    modified_at TIMESTAMP DEFAULT NULL,
    modified_by INT       DEFAULT NULL,
    FOREIGN KEY (edition_id)  REFERENCES t_sport_competition_edition(id) ON DELETE CASCADE,
    FOREIGN KEY (group_id)    REFERENCES t_sport_competition_group(id)   ON DELETE SET NULL,
    FOREIGN KEY (team_id)     REFERENCES t_sport_team(id)                ON DELETE RESTRICT,
    CONSTRAINT fk_sport_competition_entry_status FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT,
    FOREIGN KEY (created_by)  REFERENCES t_user_user(id)                 ON DELETE SET NULL,
    FOREIGN KEY (modified_by) REFERENCES t_user_user(id)                 ON DELETE SET NULL,
    CONSTRAINT uk_sport_competition_entry_edition_team UNIQUE (edition_id, team_id)
);

CREATE INDEX IF NOT EXISTS idx_sport_competition_entry_edition ON t_sport_competition_entry(edition_id);
CREATE INDEX IF NOT EXISTS idx_sport_competition_entry_group   ON t_sport_competition_entry(group_id);
CREATE INDEX IF NOT EXISTS idx_sport_competition_entry_team    ON t_sport_competition_entry(team_id);


-- ============================================================
-- MIGRATION : statut commun 0 / 1 (clubs, sections, équipes, compétitions)
-- ============================================================

-- Conversion vers t_system_status (module system). Chaque bloc est exécuté une seule fois :
-- il est ignoré dès que la clé étrangère nommée existe. L'ancienne clé étrangère est retrouvée
-- par la table qu'elle vise (son nom a été généré par PostgreSQL).

-- t_sport_club : actif et dissous (1, 4) deviennent valide (1), toute autre valeur devient brouillon (0).
DO $$
DECLARE
    c RECORD;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_sport_club_status') THEN
        FOR c IN
            SELECT conname FROM pg_constraint
            WHERE conrelid = 't_sport_club'::regclass AND contype = 'f'
              AND confrelid = to_regclass('t_sport_club_status')
        LOOP
            EXECUTE format('ALTER TABLE t_sport_club DROP CONSTRAINT %I', c.conname);
        END LOOP;
        UPDATE t_sport_club SET status_id = CASE WHEN status_id IN (1, 4) THEN 1 ELSE 0 END;
        ALTER TABLE t_sport_club ALTER COLUMN status_id SET DEFAULT 0;
        ALTER TABLE t_sport_club ADD CONSTRAINT fk_sport_club_status
            FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT;
    END IF;
END $$;

-- t_sport_section : actif et dissous (1, 4) deviennent valide (1), toute autre valeur devient brouillon (0).
DO $$
DECLARE
    c RECORD;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_sport_section_status') THEN
        FOR c IN
            SELECT conname FROM pg_constraint
            WHERE conrelid = 't_sport_section'::regclass AND contype = 'f'
              AND confrelid = to_regclass('t_sport_club_status')
        LOOP
            EXECUTE format('ALTER TABLE t_sport_section DROP CONSTRAINT %I', c.conname);
        END LOOP;
        UPDATE t_sport_section SET status_id = CASE WHEN status_id IN (1, 4) THEN 1 ELSE 0 END;
        ALTER TABLE t_sport_section ALTER COLUMN status_id SET DEFAULT 0;
        ALTER TABLE t_sport_section ADD CONSTRAINT fk_sport_section_status
            FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT;
    END IF;
END $$;

-- t_sport_team : active et dissoute (1, 3) deviennent valide (1), toute autre valeur devient brouillon (0).
DO $$
DECLARE
    c RECORD;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_sport_team_status') THEN
        FOR c IN
            SELECT conname FROM pg_constraint
            WHERE conrelid = 't_sport_team'::regclass AND contype = 'f'
              AND confrelid = to_regclass('t_sport_team_status')
        LOOP
            EXECUTE format('ALTER TABLE t_sport_team DROP CONSTRAINT %I', c.conname);
        END LOOP;
        UPDATE t_sport_team SET status_id = CASE WHEN status_id IN (1, 3) THEN 1 ELSE 0 END;
        ALTER TABLE t_sport_team ALTER COLUMN status_id SET DEFAULT 0;
        ALTER TABLE t_sport_team ADD CONSTRAINT fk_sport_team_status
            FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT;
    END IF;
END $$;

-- t_sport_competition : active et archivée (1, 3) deviennent valide (1), toute autre valeur devient brouillon (0).
DO $$
DECLARE
    c RECORD;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_sport_competition_status') THEN
        FOR c IN
            SELECT conname FROM pg_constraint
            WHERE conrelid = 't_sport_competition'::regclass AND contype = 'f'
              AND confrelid = to_regclass('t_sport_competition_status')
        LOOP
            EXECUTE format('ALTER TABLE t_sport_competition DROP CONSTRAINT %I', c.conname);
        END LOOP;
        UPDATE t_sport_competition SET status_id = CASE WHEN status_id IN (1, 3) THEN 1 ELSE 0 END;
        ALTER TABLE t_sport_competition ALTER COLUMN status_id SET DEFAULT 0;
        ALTER TABLE t_sport_competition ADD CONSTRAINT fk_sport_competition_status
            FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT;
    END IF;
END $$;

-- t_sport_competition_edition : active et archivée (1, 3) deviennent valide (1), toute autre valeur devient brouillon (0).
DO $$
DECLARE
    c RECORD;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_sport_competition_edition_status') THEN
        FOR c IN
            SELECT conname FROM pg_constraint
            WHERE conrelid = 't_sport_competition_edition'::regclass AND contype = 'f'
              AND confrelid = to_regclass('t_sport_competition_status')
        LOOP
            EXECUTE format('ALTER TABLE t_sport_competition_edition DROP CONSTRAINT %I', c.conname);
        END LOOP;
        UPDATE t_sport_competition_edition SET status_id = CASE WHEN status_id IN (1, 3) THEN 1 ELSE 0 END;
        ALTER TABLE t_sport_competition_edition ALTER COLUMN status_id SET DEFAULT 0;
        ALTER TABLE t_sport_competition_edition ADD CONSTRAINT fk_sport_competition_edition_status
            FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT;
    END IF;
END $$;

-- t_sport_competition_phase : active et archivée (1, 3) deviennent valide (1), toute autre valeur devient brouillon (0).
DO $$
DECLARE
    c RECORD;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_sport_competition_phase_status') THEN
        FOR c IN
            SELECT conname FROM pg_constraint
            WHERE conrelid = 't_sport_competition_phase'::regclass AND contype = 'f'
              AND confrelid = to_regclass('t_sport_competition_status')
        LOOP
            EXECUTE format('ALTER TABLE t_sport_competition_phase DROP CONSTRAINT %I', c.conname);
        END LOOP;
        UPDATE t_sport_competition_phase SET status_id = CASE WHEN status_id IN (1, 3) THEN 1 ELSE 0 END;
        ALTER TABLE t_sport_competition_phase ALTER COLUMN status_id SET DEFAULT 0;
        ALTER TABLE t_sport_competition_phase ADD CONSTRAINT fk_sport_competition_phase_status
            FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT;
    END IF;
END $$;

-- t_sport_competition_group : active et archivée (1, 3) deviennent valide (1), toute autre valeur devient brouillon (0).
DO $$
DECLARE
    c RECORD;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_sport_competition_group_status') THEN
        FOR c IN
            SELECT conname FROM pg_constraint
            WHERE conrelid = 't_sport_competition_group'::regclass AND contype = 'f'
              AND confrelid = to_regclass('t_sport_competition_status')
        LOOP
            EXECUTE format('ALTER TABLE t_sport_competition_group DROP CONSTRAINT %I', c.conname);
        END LOOP;
        UPDATE t_sport_competition_group SET status_id = CASE WHEN status_id IN (1, 3) THEN 1 ELSE 0 END;
        ALTER TABLE t_sport_competition_group ALTER COLUMN status_id SET DEFAULT 0;
        ALTER TABLE t_sport_competition_group ADD CONSTRAINT fk_sport_competition_group_status
            FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT;
    END IF;
END $$;

-- t_sport_competition_round : active et archivée (1, 3) deviennent valide (1), toute autre valeur devient brouillon (0).
DO $$
DECLARE
    c RECORD;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_sport_competition_round_status') THEN
        FOR c IN
            SELECT conname FROM pg_constraint
            WHERE conrelid = 't_sport_competition_round'::regclass AND contype = 'f'
              AND confrelid = to_regclass('t_sport_competition_status')
        LOOP
            EXECUTE format('ALTER TABLE t_sport_competition_round DROP CONSTRAINT %I', c.conname);
        END LOOP;
        UPDATE t_sport_competition_round SET status_id = CASE WHEN status_id IN (1, 3) THEN 1 ELSE 0 END;
        ALTER TABLE t_sport_competition_round ALTER COLUMN status_id SET DEFAULT 0;
        ALTER TABLE t_sport_competition_round ADD CONSTRAINT fk_sport_competition_round_status
            FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT;
    END IF;
END $$;

-- t_sport_competition_entry : active et archivée (1, 3) deviennent valide (1), toute autre valeur devient brouillon (0).
DO $$
DECLARE
    c RECORD;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_sport_competition_entry_status') THEN
        FOR c IN
            SELECT conname FROM pg_constraint
            WHERE conrelid = 't_sport_competition_entry'::regclass AND contype = 'f'
              AND confrelid = to_regclass('t_sport_competition_status')
        LOOP
            EXECUTE format('ALTER TABLE t_sport_competition_entry DROP CONSTRAINT %I', c.conname);
        END LOOP;
        UPDATE t_sport_competition_entry SET status_id = CASE WHEN status_id IN (1, 3) THEN 1 ELSE 0 END;
        ALTER TABLE t_sport_competition_entry ALTER COLUMN status_id SET DEFAULT 0;
        ALTER TABLE t_sport_competition_entry ADD CONSTRAINT fk_sport_competition_entry_status
            FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT;
    END IF;
END $$;

-- Anciennes tables de statuts : plus aucune clé étrangère ne pointe vers elles.
DROP TABLE IF EXISTS t_sport_club_status, t_sport_team_status, t_sport_competition_status;
DELETE FROM t_sport_table WHERE table_name IN ('t_sport_club_status', 't_sport_team_status', 't_sport_competition_status');


-- ============================================================
-- DONNÉES : Types de compétitions
-- (les text_code doivent être insérés dans t_sport_text_key avant)
-- ============================================================

INSERT INTO t_sport_text_key (text_code) VALUES
('COMPETITION_TYPE_LEAGUE'),
('COMPETITION_COMPETITIONS_MGT'),
('COMPETITION_EDITIONS_MGT'),
('COMPETITION_NAV_COMPETITIONS'),
('COMPETITION_NAV_EDITIONS'),
('COMPETITION_ADD_BTN'),
('COMPETITION_ADD_EDITION_BTN'),
('COMPETITION_EDIT_TITLE'),
('COMPETITION_ADD_TITLE'),
('COMPETITION_VIEW_TITLE'),
('COMPETITION_EDITION_EDIT_TITLE'),
('COMPETITION_EDITION_ADD_TITLE'),
('COMPETITION_EDITION_VIEW_TITLE'),
('COMPETITION_CODE'),
('COMPETITION_NAME'),
('COMPETITION_TABLE_NAME'),
('COMPETITION_SHORT_NAME'),
('COMPETITION_ACRONYM'),
('COMPETITION_SPORT'),
('COMPETITION_TYPE'),
('COMPETITION_LOGO'),
('COMPETITION_LBL_ZONES'),
('COMPETITION_LBL_ORDER'),
('COMPETITION_LBL_GROUPS'),
('COMPETITION_LBL_ROUNDS'),
('COMPETITION_LBL_PARENT_GROUP'),
('COMPETITION_PHASE_TYPE_TOURNAMENT'),
('COMPETITION_MSG_ZONES_HELP'),
('COMPETITION_DESCRIPTION'),
('COMPETITION_STATUS'),
('COMPETITION_EDITION_CODE'),
('COMPETITION_EDITION_NAME'),
('COMPETITION_EDITION_TABLE_NAME'),
('COMPETITION_EDITION_COMPETITION'),
('COMPETITION_EDITION_SEASON'),
('COMPETITION_EDITION_SEASON_PARENT'),
('COMPETITION_EDITION_PARENT'),
('COMPETITION_EDITION_NUMBER'),
('COMPETITION_EDITION_DATE_START'),
('COMPETITION_EDITION_DATE_END'),
('COMPETITION_EDITION_DATES_PLANNED'),
('COMPETITION_EDITION_DATES_MATCHES'),
('COMPETITION_EDITION_STATUS'),
('COMPETITION_EDITION_PHASES'),
('COMPETITION_EDITION_ENTRIES'),
('COMPETITION_PHASE_NAME'),
('COMPETITION_PHASE_TYPE'),
('COMPETITION_PHASE_TYPE_LEAGUE'),
('COMPETITION_PHASE_TYPE_KNOCKOUT'),
('COMPETITION_PHASE_TYPE_RANKING'),
('COMPETITION_GROUP_CODE'),
('COMPETITION_GROUP_NAME'),
('COMPETITION_ROUND_NAME'),
('COMPETITION_ROUND_TYPE'),
('COMPETITION_ROUND_TYPE_REGULAR'),
('COMPETITION_ROUND_TYPE_FINAL'),
('COMPETITION_ROUND_TYPE_SEMIFINAL'),
('COMPETITION_ROUND_TYPE_QUARTERFINAL'),
('COMPETITION_ROUND_TYPE_PLAYOFF'),
('COMPETITION_ENTRY_TEAM'),
('COMPETITION_ENTRY_GROUP'),
('COMPETITION_MSG_ADDED'),
('COMPETITION_MSG_UPDATED'),
('COMPETITION_MSG_DELETED'),
('COMPETITION_ERR_MISSING_FIELDS'),
('COMPETITION_ERR_CODE_EXISTS'),
('COMPETITION_DELETE_CONFIRM'),
('COMPETITION_EDITION_MSG_ADDED'),
('COMPETITION_EDITION_MSG_UPDATED'),
('COMPETITION_EDITION_MSG_DELETED'),
('COMPETITION_EDITION_ERR_MISSING_FIELDS'),
('COMPETITION_EDITION_ERR_CODE_EXISTS'),
('COMPETITION_EDITION_DELETE_CONFIRM'),
('COMPETITION_EDITION_TYPE'),
('COMPETITION_EDITION_TYPE_SINGLE'),
('COMPETITION_EDITION_TYPE_CONTAINER'),
('COMPETITION_EDITION_SUB_TOURNAMENTS'),
('COMPETITION_EDITION_TOURNAMENTS_HELP'),
('COMPETITION_EDITION_TOURNAMENTS_ALL_USED'),
('COMPETITION_EDITION_TOURNAMENTS_EXISTING'),
('COMPETITION_EDITION_TOURNAMENTS_OTHER'),
('COMPETITION_EDITION_MSG_TOURNAMENTS_ADDED'),
('COMPETITION_EDITION_ERR_NO_CATEGORY'),
('COMPETITION_EDITION_NEW_SUB_TOURNAMENT'),
('COMPETITION_EDITION_MULTI_TOURNAMENTS')
ON CONFLICT (text_code) DO NOTHING;


-- ============================================================
-- DONNÉES : Types de compétitions
-- ============================================================

INSERT INTO t_sport_competition_type (code, text_code) VALUES
('league', 'COMPETITION_TYPE_LEAGUE')
ON CONFLICT (code) DO UPDATE SET text_code = EXCLUDED.text_code;


-- ============================================================
-- DONNÉES : Métadonnées objets / pages / tables compétitions
-- ============================================================

INSERT INTO t_sport_object (module_id, code)
SELECT id, 'competition' FROM t_system_module WHERE code = 'sport'
ON CONFLICT (module_id, code) DO NOTHING;

INSERT INTO t_sport_object (module_id, code)
SELECT id, 'competition_edition' FROM t_system_module WHERE code = 'sport'
ON CONFLICT (module_id, code) DO NOTHING;

INSERT INTO t_sport_object_i18n (object_id, lang_code, name)
SELECT o.id, 'fr', 'Compétition'
FROM t_sport_object o JOIN t_system_module m ON o.module_id = m.id
WHERE m.code = 'sport' AND o.code = 'competition'
ON CONFLICT (object_id, lang_code) DO UPDATE SET name = EXCLUDED.name;

INSERT INTO t_sport_object_i18n (object_id, lang_code, name)
SELECT o.id, 'en', 'Competition'
FROM t_sport_object o JOIN t_system_module m ON o.module_id = m.id
WHERE m.code = 'sport' AND o.code = 'competition'
ON CONFLICT (object_id, lang_code) DO UPDATE SET name = EXCLUDED.name;

INSERT INTO t_sport_object_i18n (object_id, lang_code, name)
SELECT o.id, 'es', 'Competición'
FROM t_sport_object o JOIN t_system_module m ON o.module_id = m.id
WHERE m.code = 'sport' AND o.code = 'competition'
ON CONFLICT (object_id, lang_code) DO UPDATE SET name = EXCLUDED.name;

INSERT INTO t_sport_object_i18n (object_id, lang_code, name)
SELECT o.id, 'fr', 'Édition de compétition'
FROM t_sport_object o JOIN t_system_module m ON o.module_id = m.id
WHERE m.code = 'sport' AND o.code = 'competition_edition'
ON CONFLICT (object_id, lang_code) DO UPDATE SET name = EXCLUDED.name;

INSERT INTO t_sport_object_i18n (object_id, lang_code, name)
SELECT o.id, 'en', 'Competition Edition'
FROM t_sport_object o JOIN t_system_module m ON o.module_id = m.id
WHERE m.code = 'sport' AND o.code = 'competition_edition'
ON CONFLICT (object_id, lang_code) DO UPDATE SET name = EXCLUDED.name;

INSERT INTO t_sport_object_i18n (object_id, lang_code, name)
SELECT o.id, 'es', 'Edición de competición'
FROM t_sport_object o JOIN t_system_module m ON o.module_id = m.id
WHERE m.code = 'sport' AND o.code = 'competition_edition'
ON CONFLICT (object_id, lang_code) DO UPDATE SET name = EXCLUDED.name;

-- Pages competition
INSERT INTO t_sport_page (module_id, object_id, code, page_type, url_path)
SELECT m.id, o.id, 'competitions', 'list', '/sport/competitions'
FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id
WHERE m.code = 'sport' AND o.code = 'competition'
ON CONFLICT (module_id, code) DO UPDATE SET page_type = EXCLUDED.page_type, url_path = EXCLUDED.url_path;

INSERT INTO t_sport_page (module_id, object_id, code, page_type, url_path)
SELECT m.id, o.id, 'competition', 'form', '/sport/competition'
FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id
WHERE m.code = 'sport' AND o.code = 'competition'
ON CONFLICT (module_id, code) DO UPDATE SET page_type = EXCLUDED.page_type, url_path = EXCLUDED.url_path;

-- Pages competition-edition
INSERT INTO t_sport_page (module_id, object_id, code, page_type, url_path)
SELECT m.id, o.id, 'competition-editions', 'list', '/sport/competition-editions'
FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id
WHERE m.code = 'sport' AND o.code = 'competition_edition'
ON CONFLICT (module_id, code) DO UPDATE SET page_type = EXCLUDED.page_type, url_path = EXCLUDED.url_path;

INSERT INTO t_sport_page (module_id, object_id, code, page_type, url_path)
SELECT m.id, o.id, 'competition-edition', 'form', '/sport/competition-edition'
FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id
WHERE m.code = 'sport' AND o.code = 'competition_edition'
ON CONFLICT (module_id, code) DO UPDATE SET page_type = EXCLUDED.page_type, url_path = EXCLUDED.url_path;

-- Tables
INSERT INTO t_sport_table (module_id, object_id, table_name)
SELECT m.id, o.id, 't_sport_competition_type'
FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id
WHERE m.code = 'sport' AND o.code = 'competition'
ON CONFLICT (table_name) DO UPDATE SET module_id = EXCLUDED.module_id;

INSERT INTO t_sport_table (module_id, object_id, table_name)
SELECT m.id, o.id, 't_sport_competition'
FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id
WHERE m.code = 'sport' AND o.code = 'competition'
ON CONFLICT (table_name) DO UPDATE SET module_id = EXCLUDED.module_id;

INSERT INTO t_sport_table (module_id, object_id, table_name)
SELECT m.id, o.id, 't_sport_competition_zone'
FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id
WHERE m.code = 'sport' AND o.code = 'competition'
ON CONFLICT (table_name) DO UPDATE SET module_id = EXCLUDED.module_id;

INSERT INTO t_sport_table (module_id, object_id, table_name)
SELECT m.id, o.id, 't_sport_competition_i18n'
FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id
WHERE m.code = 'sport' AND o.code = 'competition'
ON CONFLICT (table_name) DO UPDATE SET module_id = EXCLUDED.module_id;

INSERT INTO t_sport_table (module_id, object_id, table_name)
SELECT m.id, o.id, 't_sport_competition_edition'
FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id
WHERE m.code = 'sport' AND o.code = 'competition_edition'
ON CONFLICT (table_name) DO UPDATE SET module_id = EXCLUDED.module_id;

INSERT INTO t_sport_table (module_id, object_id, table_name)
SELECT m.id, o.id, 't_sport_competition_phase'
FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id
WHERE m.code = 'sport' AND o.code = 'competition_edition'
ON CONFLICT (table_name) DO UPDATE SET module_id = EXCLUDED.module_id;

INSERT INTO t_sport_table (module_id, object_id, table_name)
SELECT m.id, o.id, 't_sport_competition_group'
FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id
WHERE m.code = 'sport' AND o.code = 'competition_edition'
ON CONFLICT (table_name) DO UPDATE SET module_id = EXCLUDED.module_id;

INSERT INTO t_sport_table (module_id, object_id, table_name)
SELECT m.id, o.id, 't_sport_competition_round'
FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id
WHERE m.code = 'sport' AND o.code = 'competition_edition'
ON CONFLICT (table_name) DO UPDATE SET module_id = EXCLUDED.module_id;

INSERT INTO t_sport_table (module_id, object_id, table_name)
SELECT m.id, o.id, 't_sport_competition_entry'
FROM t_system_module m JOIN t_sport_object o ON o.module_id = m.id
WHERE m.code = 'sport' AND o.code = 'competition_edition'
ON CONFLICT (table_name) DO UPDATE SET module_id = EXCLUDED.module_id;


-- ============================================================
-- DONNÉES : Traductions UI compétitions (fr / en / es)
-- ============================================================

INSERT INTO t_sport_text (text_code, lang_code, text_label) VALUES

('COMPETITION_TYPE_LEAGUE',     'fr', 'Championnat'),
('COMPETITION_TYPE_LEAGUE',     'en', 'League'),
('COMPETITION_TYPE_LEAGUE',     'es', 'Liga'),




('COMPETITION_COMPETITIONS_MGT','fr', 'Compétitions'),
('COMPETITION_COMPETITIONS_MGT','en', 'Competitions'),
('COMPETITION_COMPETITIONS_MGT','es', 'Competiciones'),

('COMPETITION_EDITIONS_MGT',    'fr', 'Éditions'),
('COMPETITION_EDITIONS_MGT',    'en', 'Editions'),
('COMPETITION_EDITIONS_MGT',    'es', 'Ediciones'),

('COMPETITION_NAV_COMPETITIONS','fr', 'Compétitions'),
('COMPETITION_NAV_COMPETITIONS','en', 'Competitions'),
('COMPETITION_NAV_COMPETITIONS','es', 'Competiciones'),

('COMPETITION_NAV_EDITIONS',    'fr', 'Éditions'),
('COMPETITION_NAV_EDITIONS',    'en', 'Editions'),
('COMPETITION_NAV_EDITIONS',    'es', 'Ediciones'),

('COMPETITION_ADD_BTN',         'fr', 'Nouvelle compétition'),
('COMPETITION_ADD_BTN',         'en', 'New Competition'),
('COMPETITION_ADD_BTN',         'es', 'Nueva competición'),

('COMPETITION_ADD_EDITION_BTN', 'fr', 'Nouvelle édition'),
('COMPETITION_ADD_EDITION_BTN', 'en', 'New Edition'),
('COMPETITION_ADD_EDITION_BTN', 'es', 'Nueva edición'),

('COMPETITION_EDIT_TITLE',      'fr', 'Modifier la compétition'),
('COMPETITION_EDIT_TITLE',      'en', 'Edit Competition'),
('COMPETITION_EDIT_TITLE',      'es', 'Editar competición'),

('COMPETITION_ADD_TITLE',       'fr', 'Créer une compétition'),
('COMPETITION_ADD_TITLE',       'en', 'Create Competition'),
('COMPETITION_ADD_TITLE',       'es', 'Crear competición'),

('COMPETITION_VIEW_TITLE',      'fr', 'Fiche compétition'),
('COMPETITION_VIEW_TITLE',      'en', 'Competition details'),
('COMPETITION_VIEW_TITLE',      'es', 'Ficha de competición'),

('COMPETITION_EDITION_EDIT_TITLE','fr', 'Modifier l''édition'),
('COMPETITION_EDITION_EDIT_TITLE','en', 'Edit Edition'),
('COMPETITION_EDITION_EDIT_TITLE','es', 'Editar edición'),

('COMPETITION_EDITION_ADD_TITLE', 'fr', 'Créer une édition'),
('COMPETITION_EDITION_ADD_TITLE', 'en', 'Create Edition'),
('COMPETITION_EDITION_ADD_TITLE', 'es', 'Crear edición'),

('COMPETITION_EDITION_VIEW_TITLE','fr', 'Fiche édition'),
('COMPETITION_EDITION_VIEW_TITLE','en', 'Edition details'),
('COMPETITION_EDITION_VIEW_TITLE','es', 'Ficha de edición'),

('COMPETITION_CODE',             'fr', 'Code'),
('COMPETITION_CODE',             'en', 'Code'),
('COMPETITION_CODE',             'es', 'Código'),

('COMPETITION_NAME',             'fr', 'Nom officiel'),
('COMPETITION_NAME',             'en', 'Official Name'),
('COMPETITION_NAME',             'es', 'Nombre oficial'),

('COMPETITION_TABLE_NAME',       'fr', 'Nom'),
('COMPETITION_TABLE_NAME',       'en', 'Name'),
('COMPETITION_TABLE_NAME',       'es', 'Nombre'),

('COMPETITION_SHORT_NAME',       'fr', 'Nom abrégé'),
('COMPETITION_SHORT_NAME',       'en', 'Short name'),
('COMPETITION_SHORT_NAME',       'es', 'Nombre abreviado'),

('COMPETITION_ACRONYM',          'fr', 'Sigle'),
('COMPETITION_ACRONYM',          'en', 'Acronym'),
('COMPETITION_ACRONYM',          'es', 'Sigla'),

('COMPETITION_SPORT',            'fr', 'Sport'),
('COMPETITION_SPORT',            'en', 'Sport'),
('COMPETITION_SPORT',            'es', 'Deporte'),

('COMPETITION_TYPE',             'fr', 'Type'),
('COMPETITION_TYPE',             'en', 'Type'),
('COMPETITION_TYPE',             'es', 'Tipo'),

('COMPETITION_LOGO',             'fr', 'Logo'),
('COMPETITION_LOGO',             'en', 'Logo'),
('COMPETITION_LOGO',             'es', 'Logo'),

('COMPETITION_LBL_ZONES',        'fr', 'Zones'),
('COMPETITION_LBL_ZONES',        'en', 'Areas'),
('COMPETITION_LBL_ZONES',        'es', 'Zonas'),

('COMPETITION_LBL_ORDER', 'fr', 'Ordre'),
('COMPETITION_LBL_ORDER', 'en', 'Order'),
('COMPETITION_LBL_ORDER', 'es', 'Orden'),

('COMPETITION_LBL_GROUPS', 'fr', 'Groupes'),
('COMPETITION_LBL_GROUPS', 'en', 'Groups'),
('COMPETITION_LBL_GROUPS', 'es', 'Grupos'),

('COMPETITION_LBL_ROUNDS', 'fr', 'Journées'),
('COMPETITION_LBL_ROUNDS', 'en', 'Rounds'),
('COMPETITION_LBL_ROUNDS', 'es', 'Jornadas'),

('COMPETITION_LBL_PARENT_GROUP', 'fr', 'Groupe parent'),
('COMPETITION_LBL_PARENT_GROUP', 'en', 'Parent group'),
('COMPETITION_LBL_PARENT_GROUP', 'es', 'Grupo principal'),

('COMPETITION_PHASE_TYPE_TOURNAMENT', 'fr', 'Tournoi'),
('COMPETITION_PHASE_TYPE_TOURNAMENT', 'en', 'Tournament'),
('COMPETITION_PHASE_TYPE_TOURNAMENT', 'es', 'Torneo'),

('COMPETITION_MSG_ZONES_HELP',   'fr', 'Une ou plusieurs zones : départements, régions, pays... Aucune = compétition internationale.'),
('COMPETITION_MSG_ZONES_HELP',   'en', 'One or more areas: districts, regions, countries... None = international competition.'),
('COMPETITION_MSG_ZONES_HELP',   'es', 'Una o varias zonas: departamentos, regiones, países... Ninguna = competición internacional.'),

('COMPETITION_DESCRIPTION',      'fr', 'Description'),
('COMPETITION_DESCRIPTION',      'en', 'Description'),
('COMPETITION_DESCRIPTION',      'es', 'Descripción'),

('COMPETITION_STATUS',           'fr', 'Statut'),
('COMPETITION_STATUS',           'en', 'Status'),
('COMPETITION_STATUS',           'es', 'Estado'),

('COMPETITION_EDITION_CODE',     'fr', 'Code'),
('COMPETITION_EDITION_CODE',     'en', 'Code'),
('COMPETITION_EDITION_CODE',     'es', 'Código'),

('COMPETITION_EDITION_NAME',     'fr', 'Nom de l''édition'),
('COMPETITION_EDITION_NAME',     'en', 'Edition name'),
('COMPETITION_EDITION_NAME',     'es', 'Nombre de la edición'),

('COMPETITION_EDITION_TABLE_NAME','fr', 'Édition'),
('COMPETITION_EDITION_TABLE_NAME','en', 'Edition'),
('COMPETITION_EDITION_TABLE_NAME','es', 'Edición'),

('COMPETITION_EDITION_COMPETITION','fr', 'Compétition'),
('COMPETITION_EDITION_COMPETITION','en', 'Competition'),
('COMPETITION_EDITION_COMPETITION','es', 'Competición'),

('COMPETITION_EDITION_SEASON_PARENT', 'fr', 'Saison de l''édition parente.'),
('COMPETITION_EDITION_SEASON_PARENT', 'en', 'Season of the parent edition.'),
('COMPETITION_EDITION_SEASON_PARENT', 'es', 'Temporada de la edición principal.'),
('COMPETITION_EDITION_SEASON',   'fr', 'Saison'),
('COMPETITION_EDITION_SEASON',   'en', 'Season'),
('COMPETITION_EDITION_SEASON',   'es', 'Temporada'),

('COMPETITION_EDITION_PARENT',   'fr', 'Édition parente'),
('COMPETITION_EDITION_PARENT',   'en', 'Parent edition'),
('COMPETITION_EDITION_PARENT',   'es', 'Edición principal'),

('COMPETITION_EDITION_NUMBER',   'fr', 'Numéro d''édition'),
('COMPETITION_EDITION_NUMBER',   'en', 'Edition number'),
('COMPETITION_EDITION_NUMBER',   'es', 'Número de edición'),

('COMPETITION_EDITION_DATE_START','fr', 'Début'),
('COMPETITION_EDITION_DATE_START','en', 'Start date'),
('COMPETITION_EDITION_DATE_START','es', 'Fecha de inicio'),

('COMPETITION_EDITION_DATES_PLANNED', 'fr', 'Dates prévues, affichées tant qu''aucun match n''a de date. Ensuite, ce sont les dates du premier et du dernier match.'),
('COMPETITION_EDITION_DATES_PLANNED', 'en', 'Planned dates, shown until a match has a date. After that, the dates of the first and last match are used.'),
('COMPETITION_EDITION_DATES_PLANNED', 'es', 'Fechas previstas, visibles mientras ningún partido tenga fecha. Después, se usan las fechas del primer y del último partido.'),
('COMPETITION_EDITION_DATES_MATCHES', 'fr', 'Dates du premier et du dernier match, calculées automatiquement.'),
('COMPETITION_EDITION_DATES_MATCHES', 'en', 'Dates of the first and last match, calculated automatically.'),
('COMPETITION_EDITION_DATES_MATCHES', 'es', 'Fechas del primer y del último partido, calculadas automáticamente.'),
('COMPETITION_EDITION_DATE_END', 'fr', 'Fin'),
('COMPETITION_EDITION_DATE_END', 'en', 'End date'),
('COMPETITION_EDITION_DATE_END', 'es', 'Fecha de fin'),

('COMPETITION_EDITION_STATUS',   'fr', 'Statut'),
('COMPETITION_EDITION_STATUS',   'en', 'Status'),
('COMPETITION_EDITION_STATUS',   'es', 'Estado'),

('COMPETITION_EDITION_PHASES',   'fr', 'Phases'),
('COMPETITION_EDITION_PHASES',   'en', 'Phases'),
('COMPETITION_EDITION_PHASES',   'es', 'Fases'),

('COMPETITION_EDITION_ENTRIES',  'fr', 'Équipes inscrites'),
('COMPETITION_EDITION_ENTRIES',  'en', 'Registered teams'),
('COMPETITION_EDITION_ENTRIES',  'es', 'Equipos inscritos'),

('COMPETITION_PHASE_NAME',       'fr', 'Phase'),
('COMPETITION_PHASE_NAME',       'en', 'Phase'),
('COMPETITION_PHASE_NAME',       'es', 'Fase'),

('COMPETITION_PHASE_TYPE',       'fr', 'Type de phase'),
('COMPETITION_PHASE_TYPE',       'en', 'Phase type'),
('COMPETITION_PHASE_TYPE',       'es', 'Tipo de fase'),

('COMPETITION_PHASE_TYPE_LEAGUE',   'fr', 'Championnat (points)'),
('COMPETITION_PHASE_TYPE_LEAGUE',   'en', 'League (points)'),
('COMPETITION_PHASE_TYPE_LEAGUE',   'es', 'Liga (puntos)'),

('COMPETITION_PHASE_TYPE_KNOCKOUT', 'fr', 'Élimination directe'),
('COMPETITION_PHASE_TYPE_KNOCKOUT', 'en', 'Knockout'),
('COMPETITION_PHASE_TYPE_KNOCKOUT', 'es', 'Eliminación directa'),

('COMPETITION_PHASE_TYPE_RANKING',  'fr', 'Classement'),
('COMPETITION_PHASE_TYPE_RANKING',  'en', 'Ranking'),
('COMPETITION_PHASE_TYPE_RANKING',  'es', 'Clasificación'),

('COMPETITION_GROUP_CODE',       'fr', 'Code groupe'),
('COMPETITION_GROUP_CODE',       'en', 'Group code'),
('COMPETITION_GROUP_CODE',       'es', 'Código de grupo'),

('COMPETITION_GROUP_NAME',       'fr', 'Groupe'),
('COMPETITION_GROUP_NAME',       'en', 'Group'),
('COMPETITION_GROUP_NAME',       'es', 'Grupo'),

('COMPETITION_ROUND_NAME',       'fr', 'Journée / Tour'),
('COMPETITION_ROUND_NAME',       'en', 'Round / Stage'),
('COMPETITION_ROUND_NAME',       'es', 'Jornada / Ronda'),

('COMPETITION_ROUND_TYPE',               'fr', 'Type de tour'),
('COMPETITION_ROUND_TYPE',               'en', 'Round type'),
('COMPETITION_ROUND_TYPE',               'es', 'Tipo de ronda'),

('COMPETITION_ROUND_TYPE_REGULAR',       'fr', 'Journée ordinaire'),
('COMPETITION_ROUND_TYPE_REGULAR',       'en', 'Regular matchday'),
('COMPETITION_ROUND_TYPE_REGULAR',       'es', 'Jornada ordinaria'),

('COMPETITION_ROUND_TYPE_FINAL',         'fr', 'Finale'),
('COMPETITION_ROUND_TYPE_FINAL',         'en', 'Final'),
('COMPETITION_ROUND_TYPE_FINAL',         'es', 'Final'),

('COMPETITION_ROUND_TYPE_SEMIFINAL',     'fr', 'Demi-finale'),
('COMPETITION_ROUND_TYPE_SEMIFINAL',     'en', 'Semifinal'),
('COMPETITION_ROUND_TYPE_SEMIFINAL',     'es', 'Semifinal'),

('COMPETITION_ROUND_TYPE_QUARTERFINAL',  'fr', 'Quart de finale'),
('COMPETITION_ROUND_TYPE_QUARTERFINAL',  'en', 'Quarterfinal'),
('COMPETITION_ROUND_TYPE_QUARTERFINAL',  'es', 'Cuarto de final'),

('COMPETITION_ROUND_TYPE_PLAYOFF',       'fr', 'Barrage'),
('COMPETITION_ROUND_TYPE_PLAYOFF',       'en', 'Playoff'),
('COMPETITION_ROUND_TYPE_PLAYOFF',       'es', 'Playoff'),

('COMPETITION_ENTRY_TEAM',       'fr', 'Équipe'),
('COMPETITION_ENTRY_TEAM',       'en', 'Team'),
('COMPETITION_ENTRY_TEAM',       'es', 'Equipo'),

('COMPETITION_ENTRY_GROUP',      'fr', 'Groupe / Poule'),
('COMPETITION_ENTRY_GROUP',      'en', 'Group / Pool'),
('COMPETITION_ENTRY_GROUP',      'es', 'Grupo / Grupo'),

('COMPETITION_MSG_ADDED',        'fr', 'Compétition créée avec succès.'),
('COMPETITION_MSG_ADDED',        'en', 'Competition created successfully.'),
('COMPETITION_MSG_ADDED',        'es', 'Competición creada con éxito.'),

('COMPETITION_MSG_UPDATED',      'fr', 'Compétition mise à jour avec succès.'),
('COMPETITION_MSG_UPDATED',      'en', 'Competition updated successfully.'),
('COMPETITION_MSG_UPDATED',      'es', 'Competición actualizada con éxito.'),


('COMPETITION_MSG_DELETED',      'fr', 'Compétition supprimée.'),
('COMPETITION_MSG_DELETED',      'en', 'Competition deleted.'),
('COMPETITION_MSG_DELETED',      'es', 'Competición eliminada.'),

('COMPETITION_ERR_MISSING_FIELDS','fr', 'Veuillez remplir tous les champs obligatoires (Code, Nom, Sport, Type).'),
('COMPETITION_ERR_MISSING_FIELDS','en', 'Please fill in all required fields (Code, Name, Sport, Type).'),
('COMPETITION_ERR_MISSING_FIELDS','es', 'Complete todos los campos obligatorios (Código, Nombre, Deporte, Tipo).'),

('COMPETITION_ERR_CODE_EXISTS',  'fr', 'Une compétition avec ce code existe déjà.'),
('COMPETITION_ERR_CODE_EXISTS',  'en', 'A competition with this code already exists.'),
('COMPETITION_ERR_CODE_EXISTS',  'es', 'Ya existe una competición con este código.'),

('COMPETITION_DELETE_CONFIRM',   'fr', 'Remettre cette compétition en brouillon ? Seul l''administrateur la verra.'),
('COMPETITION_DELETE_CONFIRM',   'en', 'Set this competition back to draft? Only the administrator will see it.'),
('COMPETITION_DELETE_CONFIRM',   'es', '¿Volver a poner esta competición en borrador? Solo el administrador la verá.'),

('COMPETITION_EDITION_MSG_ADDED',       'fr', 'Édition créée avec succès.'),
('COMPETITION_EDITION_MSG_ADDED',       'en', 'Edition created successfully.'),
('COMPETITION_EDITION_MSG_ADDED',       'es', 'Edición creada con éxito.'),

('COMPETITION_EDITION_MSG_UPDATED',     'fr', 'Édition mise à jour avec succès.'),
('COMPETITION_EDITION_MSG_UPDATED',     'en', 'Edition updated successfully.'),
('COMPETITION_EDITION_MSG_UPDATED',     'es', 'Edición actualizada con éxito.'),


('COMPETITION_EDITION_MSG_DELETED',     'fr', 'Édition supprimée.'),
('COMPETITION_EDITION_MSG_DELETED',     'en', 'Edition deleted.'),
('COMPETITION_EDITION_MSG_DELETED',     'es', 'Edición eliminada.'),

('COMPETITION_EDITION_ERR_MISSING_FIELDS','fr', 'Veuillez remplir tous les champs obligatoires (Compétition, Code, Nom).'),
('COMPETITION_EDITION_ERR_MISSING_FIELDS','en', 'Please fill in all required fields (Competition, Code, Name).'),
('COMPETITION_EDITION_ERR_MISSING_FIELDS','es', 'Complete todos los campos obligatorios (Competición, Código, Nombre).'),

('COMPETITION_EDITION_ERR_CODE_EXISTS', 'fr', 'Une édition avec ce code existe déjà.'),
('COMPETITION_EDITION_ERR_CODE_EXISTS', 'en', 'An edition with this code already exists.'),
('COMPETITION_EDITION_ERR_CODE_EXISTS', 'es', 'Ya existe una edición con este código.'),

('COMPETITION_EDITION_DELETE_CONFIRM',  'fr', 'Remettre cette édition en brouillon ? Seul l''administrateur la verra.'),
('COMPETITION_EDITION_DELETE_CONFIRM',  'en', 'Set this edition back to draft? Only the administrator will see it.'),
('COMPETITION_EDITION_DELETE_CONFIRM',  'es', '¿Volver a poner esta edición en borrador? Solo el administrador la verá.'),

('COMPETITION_EDITION_TYPE',            'fr', 'Type d''édition'),
('COMPETITION_EDITION_TYPE',            'en', 'Edition type'),
('COMPETITION_EDITION_TYPE',            'es', 'Tipo de edición'),

('COMPETITION_EDITION_TYPE_SINGLE',     'fr', 'Édition simple'),
('COMPETITION_EDITION_TYPE_SINGLE',     'en', 'Single edition'),
('COMPETITION_EDITION_TYPE_SINGLE',     'es', 'Edición simple'),

('COMPETITION_EDITION_TYPE_CONTAINER',  'fr', 'Événement multi-tournois'),
('COMPETITION_EDITION_TYPE_CONTAINER',  'en', 'Multi-tournament event'),
('COMPETITION_EDITION_TYPE_CONTAINER',  'es', 'Evento multi-torneo'),

('COMPETITION_EDITION_TOURNAMENTS_HELP', 'fr', 'Cochez les catégories à créer. Le code, la saison et le statut viennent de l''édition parente ; le nom proposé est modifiable.'),
('COMPETITION_EDITION_TOURNAMENTS_HELP', 'en', 'Tick the categories to create. The code, season and status come from the parent edition; the suggested name can be changed.'),
('COMPETITION_EDITION_TOURNAMENTS_HELP', 'es', 'Marque las categorías que desea crear. El código, la temporada y el estado vienen de la edición principal; el nombre propuesto se puede cambiar.'),
('COMPETITION_EDITION_TOURNAMENTS_ALL_USED', 'fr', 'Toutes les catégories ont déjà un tournoi. Vous pouvez en ajouter d''autres.'),
('COMPETITION_EDITION_TOURNAMENTS_EXISTING', 'fr', 'tournois existants : %d'),
('COMPETITION_EDITION_TOURNAMENTS_ALL_USED', 'en', 'Every category already has a tournament. You can add more.'),
('COMPETITION_EDITION_TOURNAMENTS_EXISTING', 'en', 'existing tournaments: %d'),
('COMPETITION_EDITION_TOURNAMENTS_ALL_USED', 'es', 'Todas las categorías ya tienen un torneo. Puede añadir más.'),
('COMPETITION_EDITION_TOURNAMENTS_EXISTING', 'es', 'torneos existentes: %d'),
('COMPETITION_EDITION_TOURNAMENTS_OTHER', 'fr', 'Créer un tournoi avec le formulaire complet'),
('COMPETITION_EDITION_TOURNAMENTS_OTHER', 'en', 'Create a tournament with the full form'),
('COMPETITION_EDITION_TOURNAMENTS_OTHER', 'es', 'Crear un torneo con el formulario completo'),
('COMPETITION_EDITION_MSG_TOURNAMENTS_ADDED', 'fr', 'Tournois créés : %d'),
('COMPETITION_EDITION_MSG_TOURNAMENTS_ADDED', 'en', 'Tournaments created: %d'),
('COMPETITION_EDITION_MSG_TOURNAMENTS_ADDED', 'es', 'Torneos creados: %d'),
('COMPETITION_EDITION_ERR_NO_CATEGORY', 'fr', 'Cochez au moins une catégorie.'),
('COMPETITION_EDITION_ERR_NO_CATEGORY', 'en', 'Tick at least one category.'),
('COMPETITION_EDITION_ERR_NO_CATEGORY', 'es', 'Marque al menos una categoría.'),
('COMPETITION_EDITION_SUB_TOURNAMENTS', 'fr', 'Tournois'),
('COMPETITION_EDITION_SUB_TOURNAMENTS', 'en', 'Tournaments'),
('COMPETITION_EDITION_SUB_TOURNAMENTS', 'es', 'Torneos'),

('COMPETITION_EDITION_NEW_SUB_TOURNAMENT','fr', 'Nouveau tournoi'),
('COMPETITION_EDITION_NEW_SUB_TOURNAMENT','en', 'New tournament'),
('COMPETITION_EDITION_NEW_SUB_TOURNAMENT','es', 'Nuevo torneo'),

('COMPETITION_EDITION_MULTI_TOURNAMENTS','fr', 'Multi-tournois'),
('COMPETITION_EDITION_MULTI_TOURNAMENTS','en', 'Multi-tournaments'),
('COMPETITION_EDITION_MULTI_TOURNAMENTS','es', 'Multi-torneos')

ON CONFLICT (text_code, lang_code) DO UPDATE
    SET text_label = EXCLUDED.text_label;



-- ============================================================
-- SCHÉMA : modèle des matchs
-- ============================================================
-- t_sport_match            : la rencontre (journée, date, lieu)
--   t_sport_match_team     : équipes de la rencontre (2, ou 3 pour une triangulaire) et leur résultat
--     t_sport_match_player : composition (joueurs, capitaine, entraîneurs, staff)
--     t_sport_match_event  : détail des buts, cartons... (purgé, voir f_sport_season_purge_events)
--     t_sport_match_team_period, t_sport_match_team_stat, t_sport_match_player_stat : compteurs
--   t_sport_match_referee  : arbitres
--
-- Règles :
--   - joué = résultat renseigné (t_sport_match_team.result) ; status_id ne dit que brouillon / valide ;
--   - avec des événements : score = somme des points des événements (valeur x points du type) ;
--     sans événement : score saisi directement dans t_sport_match_team.points_for ;
--   - prolongation = période 'P' ;
--   - les affichages lisent les compteurs, jamais les événements ;
--   - après toute écriture sur un match : SELECT f_sport_match_recount(id).
-- Les tables filles suivent le statut et l'audit du match : pas de status_id ni de colonnes d'audit.
-- ============================================================

-- Purge du détail des matchs : une saison purgée est en lecture seule pour ses matchs.
ALTER TABLE t_sport_season ADD COLUMN IF NOT EXISTS closed_at        TIMESTAMP DEFAULT NULL;
ALTER TABLE t_sport_season ADD COLUMN IF NOT EXISTS events_purged_at TIMESTAMP DEFAULT NULL;

-- Première place en jeu dans la journée (finale : 1, match pour la 3e place : 3), vide sinon.
-- Place finale d'une équipe = place_from + rang dans le match - 1.
ALTER TABLE t_sport_competition_round ADD COLUMN IF NOT EXISTS place_from SMALLINT DEFAULT NULL;

CREATE TABLE IF NOT EXISTS t_sport_match (
    id              SERIAL       PRIMARY KEY,
    round_id        INT          NOT NULL,
    match_order     INT          NOT NULL DEFAULT 1,
    match_date      TIMESTAMP    DEFAULT NULL,    -- heure locale du lieu
    venue_name      VARCHAR(150) DEFAULT NULL,
    venue_id        INT          DEFAULT NULL,
    note            TEXT         DEFAULT NULL,
    status_id       INT          NOT NULL DEFAULT 0,
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    created_by      INT          DEFAULT NULL,
    modified_at     TIMESTAMP    DEFAULT NULL,
    modified_by     INT          DEFAULT NULL,
    FOREIGN KEY (round_id)      REFERENCES t_sport_competition_round(id) ON DELETE CASCADE,
    CONSTRAINT fk_sport_match_status FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT,
    FOREIGN KEY (created_by)    REFERENCES t_user_user(id)               ON DELETE SET NULL,
    FOREIGN KEY (modified_by)   REFERENCES t_user_user(id)               ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS idx_sport_match_round     ON t_sport_match(round_id);
CREATE INDEX IF NOT EXISTS idx_sport_match_status    ON t_sport_match(status_id);
CREATE INDEX IF NOT EXISTS idx_sport_match_date      ON t_sport_match(match_date);

-- Équipes d'un match. team_id vide : équipe pas encore connue (phase finale).
-- team_order : 1 = domicile, 2 = extérieur, 3 = troisième équipe d'une triangulaire.
-- standing_points : points de classement, calculés avec le barème (vide tant qu'il n'est pas appliqué).
-- is_forced : résultat imposé (forfait...), jamais recalculé ; vaut pour toutes les équipes du match.
CREATE TABLE IF NOT EXISTS t_sport_match_team (
    id              SERIAL       PRIMARY KEY,
    match_id        INT          NOT NULL,
    team_id         INT          DEFAULT NULL,
    team_order      SMALLINT     NOT NULL,
    points_for      SMALLINT     DEFAULT NULL,
    points_against  SMALLINT     DEFAULT NULL,
    result          CHAR(1)      DEFAULT NULL,
    rank            SMALLINT     DEFAULT NULL,
    standing_points SMALLINT     DEFAULT NULL,
    is_forced       BOOLEAN      NOT NULL DEFAULT FALSE,
    forced_reason   VARCHAR(255) DEFAULT NULL,
    FOREIGN KEY (match_id) REFERENCES t_sport_match(id) ON DELETE CASCADE,
    FOREIGN KEY (team_id)  REFERENCES t_sport_team(id)  ON DELETE SET NULL,
    CONSTRAINT uk_sport_match_team_order UNIQUE (match_id, team_order),
    CONSTRAINT uk_sport_match_team_team  UNIQUE (match_id, team_id),
    CONSTRAINT ck_sport_match_team_result CHECK (result IN ('W', 'D', 'L'))
);

CREATE INDEX IF NOT EXISTS idx_sport_match_team_team ON t_sport_match_team(team_id);

-- Rôles dans un match : category 'team' (composition) ou 'referee' (arbitres).
CREATE TABLE IF NOT EXISTS t_sport_match_role (
    code       VARCHAR(50)  PRIMARY KEY,
    category   VARCHAR(20)  NOT NULL,
    text_code  VARCHAR(100) NOT NULL,
    role_order SMALLINT     NOT NULL DEFAULT 1,
    FOREIGN KEY (text_code) REFERENCES t_sport_text_key(text_code) ON DELETE RESTRICT,
    CONSTRAINT ck_sport_match_role_category CHECK (category IN ('team', 'referee'))
);

-- Composition : une ligne par personne, valable pour toutes les périodes.
CREATE TABLE IF NOT EXISTS t_sport_match_player (
    id            SERIAL       PRIMARY KEY,
    match_team_id INT          NOT NULL,
    person_id     INT          NOT NULL,
    role_code     VARCHAR(50)  NOT NULL DEFAULT 'player',
    jersey_number SMALLINT     DEFAULT NULL,
    horse_name    VARCHAR(100) DEFAULT NULL,
    FOREIGN KEY (match_team_id) REFERENCES t_sport_match_team(id)   ON DELETE CASCADE,
    FOREIGN KEY (person_id)     REFERENCES t_sport_person(id)       ON DELETE RESTRICT,
    FOREIGN KEY (role_code)     REFERENCES t_sport_match_role(code) ON DELETE RESTRICT,
    CONSTRAINT uk_sport_match_player_person UNIQUE (match_team_id, person_id),
    CONSTRAINT uk_sport_match_player_team   UNIQUE (id, match_team_id)
);

CREATE INDEX IF NOT EXISTS idx_sport_match_player_person ON t_sport_match_player(person_id);

CREATE TABLE IF NOT EXISTS t_sport_match_referee (
    id        SERIAL      PRIMARY KEY,
    match_id  INT         NOT NULL,
    person_id INT         NOT NULL,
    role_code VARCHAR(50) NOT NULL,
    FOREIGN KEY (match_id)  REFERENCES t_sport_match(id)        ON DELETE CASCADE,
    FOREIGN KEY (person_id) REFERENCES t_sport_person(id)       ON DELETE RESTRICT,
    FOREIGN KEY (role_code) REFERENCES t_sport_match_role(code) ON DELETE RESTRICT,
    CONSTRAINT uk_sport_match_referee_person UNIQUE (match_id, person_id)
);

CREATE INDEX IF NOT EXISTS idx_sport_match_referee_person ON t_sport_match_referee(person_id);

-- Types de statistique par sport. points : valeur au score (but 1, essai 5, panier à 3 points 3 ; carton 0).
CREATE TABLE IF NOT EXISTS t_sport_stat_type (
    id          SERIAL       PRIMARY KEY,
    sport_id    INT          NOT NULL,
    code        VARCHAR(50)  NOT NULL,
    text_code   VARCHAR(100) NOT NULL,
    category    VARCHAR(20)  NOT NULL DEFAULT 'score',
    points      SMALLINT     NOT NULL DEFAULT 0,
    type_order  SMALLINT     NOT NULL DEFAULT 1,
    status_id   INT          NOT NULL DEFAULT 0,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    created_by  INT          DEFAULT NULL,
    modified_at TIMESTAMP    DEFAULT NULL,
    modified_by INT          DEFAULT NULL,
    FOREIGN KEY (sport_id)    REFERENCES t_sport_sport(id)            ON DELETE CASCADE,
    FOREIGN KEY (text_code)   REFERENCES t_sport_text_key(text_code)  ON DELETE RESTRICT,
    CONSTRAINT fk_sport_stat_type_status FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT,
    FOREIGN KEY (created_by)  REFERENCES t_user_user(id)              ON DELETE SET NULL,
    FOREIGN KEY (modified_by) REFERENCES t_user_user(id)              ON DELETE SET NULL,
    CONSTRAINT uk_sport_stat_type_sport_code UNIQUE (sport_id, code),
    CONSTRAINT ck_sport_stat_type_category CHECK (category IN ('score', 'card', 'other'))
);

-- Événements : une ligne par but, carton... match_player_id vide si l'auteur est inconnu.
-- Le détail se complète en modifiant la ligne, jamais en en ajoutant une autre.
-- event_seconds : temps depuis le début de la période. Clé étrangère composée : le joueur
-- appartient forcément à l'équipe de l'événement.
CREATE TABLE IF NOT EXISTS t_sport_match_event (
    id              SERIAL     PRIMARY KEY,
    match_team_id   INT        NOT NULL,
    period          VARCHAR(5) NOT NULL,
    event_seconds   INT        DEFAULT NULL,
    stat_type_id    INT        NOT NULL,
    value           SMALLINT   NOT NULL DEFAULT 1,
    match_player_id INT        DEFAULT NULL,
    FOREIGN KEY (match_team_id) REFERENCES t_sport_match_team(id) ON DELETE CASCADE,
    FOREIGN KEY (stat_type_id)  REFERENCES t_sport_stat_type(id)  ON DELETE RESTRICT,
    CONSTRAINT fk_sport_match_event_player FOREIGN KEY (match_player_id, match_team_id)
        REFERENCES t_sport_match_player(id, match_team_id)
);

CREATE INDEX IF NOT EXISTS idx_sport_match_event_team   ON t_sport_match_event(match_team_id);
CREATE INDEX IF NOT EXISTS idx_sport_match_event_player ON t_sport_match_event(match_player_id);

-- Compteurs (écrits uniquement par f_sport_match_recount et f_sport_match_init_periods).
CREATE TABLE IF NOT EXISTS t_sport_match_player_stat (
    match_player_id INT      NOT NULL,
    stat_type_id    INT      NOT NULL,
    value           SMALLINT NOT NULL,
    PRIMARY KEY (match_player_id, stat_type_id),
    FOREIGN KEY (match_player_id) REFERENCES t_sport_match_player(id) ON DELETE CASCADE,
    FOREIGN KEY (stat_type_id)    REFERENCES t_sport_stat_type(id)    ON DELETE RESTRICT
);

-- Présence d'une équipe dans une période (qui joue contre qui) ; score vide tant que rien n'est calculé.
CREATE TABLE IF NOT EXISTS t_sport_match_team_period (
    match_team_id INT        NOT NULL,
    period        VARCHAR(5) NOT NULL,
    score         SMALLINT   DEFAULT NULL,
    PRIMARY KEY (match_team_id, period),
    FOREIGN KEY (match_team_id) REFERENCES t_sport_match_team(id) ON DELETE CASCADE
);

-- Totaux d'équipe, y compris les événements sans joueur connu.
CREATE TABLE IF NOT EXISTS t_sport_match_team_stat (
    match_team_id INT        NOT NULL,
    period        VARCHAR(5) NOT NULL,
    stat_type_id  INT        NOT NULL,
    value         SMALLINT   NOT NULL,
    PRIMARY KEY (match_team_id, period, stat_type_id),
    FOREIGN KEY (match_team_id) REFERENCES t_sport_match_team(id) ON DELETE CASCADE,
    FOREIGN KEY (stat_type_id)  REFERENCES t_sport_stat_type(id)  ON DELETE RESTRICT
);


-- ============================================================
-- FONCTIONS : compteurs, contrôle et purge des matchs
-- ============================================================

-- La saison d'un tournoi est celle de son édition parente : aligne les tournois déjà créés.
UPDATE t_sport_competition_edition ed
SET season_id = parent.season_id
FROM t_sport_competition_edition parent
WHERE parent.id = ed.parent_edition_id
  AND parent.season_id IS NOT NULL
  AND ed.season_id IS DISTINCT FROM parent.season_id;

-- Saison d'une édition (à défaut, celle de l'édition parente).
CREATE OR REPLACE FUNCTION f_sport_edition_season_id(p_edition_id INT) RETURNS INT
LANGUAGE sql STABLE AS $$
    SELECT COALESCE(ed.season_id, parent.season_id)
    FROM t_sport_competition_edition ed
    LEFT JOIN t_sport_competition_edition parent ON parent.id = ed.parent_edition_id
    WHERE ed.id = p_edition_id
$$;

-- Dates du premier et du dernier match d'une édition (tournois compris pour un événement multi-tournois).
-- Vides tant qu'aucun match n'a de date.
CREATE OR REPLACE FUNCTION f_sport_edition_match_dates(p_edition_id INT)
RETURNS TABLE (first_match_date DATE, last_match_date DATE)
LANGUAGE sql STABLE AS $$
    SELECT MIN(m.match_date)::date, MAX(m.match_date)::date
    FROM t_sport_competition_edition ed
    JOIN t_sport_competition_phase ph ON ph.edition_id = ed.id
    JOIN t_sport_competition_round r  ON r.phase_id = ph.id
    JOIN t_sport_match m              ON m.round_id = r.id
    WHERE ed.id = p_edition_id OR ed.parent_edition_id = p_edition_id
$$;

-- Dates du premier et du dernier match d'une phase. Vides tant qu'aucun match n'a de date.
CREATE OR REPLACE FUNCTION f_sport_phase_match_dates(p_phase_id INT)
RETURNS TABLE (first_match_date DATE, last_match_date DATE)
LANGUAGE sql STABLE AS $$
    SELECT MIN(m.match_date)::date, MAX(m.match_date)::date
    FROM t_sport_competition_round r
    JOIN t_sport_match m ON m.round_id = r.id
    WHERE r.phase_id = p_phase_id
$$;

-- Journée en lecture seule : le détail des matchs de sa saison a été purgé.
CREATE OR REPLACE FUNCTION f_sport_round_is_locked(p_round_id INT) RETURNS BOOLEAN
LANGUAGE sql STABLE AS $$
    SELECT EXISTS (
        SELECT 1
        FROM t_sport_competition_round r
        JOIN t_sport_competition_phase ph ON ph.id = r.phase_id
        JOIN t_sport_season se ON se.id = f_sport_edition_season_id(ph.edition_id)
        WHERE r.id = p_round_id AND se.events_purged_at IS NOT NULL
    )
$$;

-- Crée les périodes d'un match qui n'a encore aucun score par période.
-- 2 équipes : périodes 1 et 2. Triangulaire : 1 = équipes 1 et 2, 2 = équipes 2 et 3, 3 = équipes 1 et 3.
-- Les périodes suivantes (quart-temps, prolongation 'P') sont ajoutées au fil des événements.
CREATE OR REPLACE FUNCTION f_sport_match_init_periods(p_match_id INT) RETURNS VOID
LANGUAGE plpgsql AS $$
DECLARE
    v_teams INT;
BEGIN
    IF EXISTS (
        SELECT 1 FROM t_sport_match_team_period mp
        JOIN t_sport_match_team mt ON mt.id = mp.match_team_id
        WHERE mt.match_id = p_match_id AND mp.score IS NOT NULL
    ) THEN
        RETURN;
    END IF;

    SELECT COUNT(*) INTO v_teams FROM t_sport_match_team WHERE match_id = p_match_id;

    DELETE FROM t_sport_match_team_period mp
    USING t_sport_match_team mt
    WHERE mt.id = mp.match_team_id AND mt.match_id = p_match_id AND mp.period <> 'P';

    INSERT INTO t_sport_match_team_period (match_team_id, period)
    SELECT mt.id, v.period
    FROM (VALUES
        (2, '1', 1), (2, '1', 2), (2, '2', 1), (2, '2', 2),
        (3, '1', 1), (3, '1', 2), (3, '2', 2), (3, '2', 3), (3, '3', 1), (3, '3', 3)
    ) AS v(team_count, period, team_order)
    JOIN t_sport_match_team mt ON mt.match_id = p_match_id AND mt.team_order = v.team_order
    WHERE v.team_count = v_teams;
END $$;

-- Recalcule tous les compteurs et le résultat d'un match.
CREATE OR REPLACE FUNCTION f_sport_match_recount(p_match_id INT) RETURNS VOID
LANGUAGE plpgsql AS $$
DECLARE
    v_has_events BOOLEAN;
    v_had_events BOOLEAN;
    v_teams      INT;
BEGIN
    IF (SELECT f_sport_round_is_locked(round_id) FROM t_sport_match WHERE id = p_match_id) THEN
        RAISE EXCEPTION 'Match % : saison purgée, compteurs en lecture seule', p_match_id;
    END IF;

    SELECT COUNT(*) INTO v_teams FROM t_sport_match_team WHERE match_id = p_match_id;

    v_has_events := EXISTS (
        SELECT 1 FROM t_sport_match_event e
        JOIN t_sport_match_team mt ON mt.id = e.match_team_id WHERE mt.match_id = p_match_id);
    v_had_events := EXISTS (
        SELECT 1 FROM t_sport_match_team_stat s
        JOIN t_sport_match_team mt ON mt.id = s.match_team_id WHERE mt.match_id = p_match_id);

    -- 1. Totaux par joueur et par équipe
    DELETE FROM t_sport_match_player_stat s
    USING t_sport_match_player p, t_sport_match_team mt
    WHERE p.id = s.match_player_id AND mt.id = p.match_team_id AND mt.match_id = p_match_id;

    DELETE FROM t_sport_match_team_stat s
    USING t_sport_match_team mt
    WHERE mt.id = s.match_team_id AND mt.match_id = p_match_id;

    INSERT INTO t_sport_match_player_stat (match_player_id, stat_type_id, value)
    SELECT e.match_player_id, e.stat_type_id, SUM(e.value)
    FROM t_sport_match_event e
    JOIN t_sport_match_team mt ON mt.id = e.match_team_id
    WHERE mt.match_id = p_match_id AND e.match_player_id IS NOT NULL
    GROUP BY e.match_player_id, e.stat_type_id;

    INSERT INTO t_sport_match_team_stat (match_team_id, period, stat_type_id, value)
    SELECT e.match_team_id, e.period, e.stat_type_id, SUM(e.value)
    FROM t_sport_match_event e
    JOIN t_sport_match_team mt ON mt.id = e.match_team_id
    WHERE mt.match_id = p_match_id
    GROUP BY e.match_team_id, e.period, e.stat_type_id;

    -- 2. Scores par période, puis score du match
    IF v_has_events THEN
        -- Période absente de la programmation (prolongation...) : à 2 équipes, les deux sont présentes.
        INSERT INTO t_sport_match_team_period (match_team_id, period)
        SELECT DISTINCT mt.id, s.period
        FROM t_sport_match_team_stat s
        JOIN t_sport_match_team src ON src.id = s.match_team_id
        JOIN t_sport_match_team mt ON mt.match_id = src.match_id AND (v_teams = 2 OR mt.id = src.id)
        WHERE src.match_id = p_match_id
        ON CONFLICT (match_team_id, period) DO NOTHING;

        UPDATE t_sport_match_team_period mp
        SET score = COALESCE((
            SELECT SUM(s.value * st.points)
            FROM t_sport_match_team_stat s
            JOIN t_sport_stat_type st ON st.id = s.stat_type_id
            WHERE s.match_team_id = mp.match_team_id AND s.period = mp.period
        ), 0)
        FROM t_sport_match_team mt
        WHERE mt.id = mp.match_team_id AND mt.match_id = p_match_id;

        UPDATE t_sport_match_team mt
        SET points_for = (SELECT COALESCE(SUM(mp.score), 0) FROM t_sport_match_team_period mp WHERE mp.match_team_id = mt.id)
        WHERE mt.match_id = p_match_id AND NOT mt.is_forced;
    ELSIF v_had_events THEN
        -- Dernier événement supprimé : le score calculé n'a plus de source, le match redevient non joué.
        UPDATE t_sport_match_team_period mp SET score = NULL
        FROM t_sport_match_team mt
        WHERE mt.id = mp.match_team_id AND mt.match_id = p_match_id;

        UPDATE t_sport_match_team SET points_for = NULL
        WHERE match_id = p_match_id AND NOT is_forced;
    END IF;

    -- 3. Résultat, sauf s'il est imposé
    IF EXISTS (SELECT 1 FROM t_sport_match_team WHERE match_id = p_match_id AND is_forced) THEN
        RETURN;
    END IF;

    UPDATE t_sport_match_team
    SET points_against = NULL, result = NULL, rank = NULL, standing_points = NULL
    WHERE match_id = p_match_id;

    IF v_teams < 2 OR EXISTS (SELECT 1 FROM t_sport_match_team WHERE match_id = p_match_id AND points_for IS NULL) THEN
        RETURN;
    END IF;

    -- Encaissés : score de l'adversaire ; triangulaire : adversaires rencontrés dans chaque période.
    UPDATE t_sport_match_team mt
    SET points_against = CASE WHEN v_teams = 2 THEN (
            SELECT o.points_for FROM t_sport_match_team o WHERE o.match_id = mt.match_id AND o.id <> mt.id
        ) ELSE (
            SELECT SUM(op.score)
            FROM t_sport_match_team_period mp
            JOIN t_sport_match_team o ON o.match_id = mt.match_id AND o.id <> mt.id
            JOIN t_sport_match_team_period op ON op.match_team_id = o.id AND op.period = mp.period
            WHERE mp.match_team_id = mt.id
        ) END
    WHERE mt.match_id = p_match_id;

    -- Rang : différence de points, puis points marqués ; les ex aequo partagent le rang.
    WITH ranked AS (
        SELECT id, RANK() OVER (ORDER BY COALESCE(points_for - points_against, 0) DESC, points_for DESC) AS rk
        FROM t_sport_match_team WHERE match_id = p_match_id
    )
    UPDATE t_sport_match_team mt
    SET rank   = r.rk,
        result = CASE WHEN r.rk > 1 THEN 'L'
                      WHEN (SELECT COUNT(*) FROM ranked x WHERE x.rk = 1) > 1 THEN 'D'
                      ELSE 'W' END
    FROM ranked r
    WHERE r.id = mt.id;
END $$;

-- Contrôle événements / compteurs d'une saison : une ligne par écart (aucune ligne = cohérent).
CREATE OR REPLACE FUNCTION f_sport_season_check_events(p_season_id INT)
RETURNS TABLE (match_id INT, counter_name TEXT)
LANGUAGE sql STABLE AS $$
    WITH mt AS (
        SELECT t.id, t.match_id, t.points_for, t.is_forced
        FROM t_sport_match_team t
        JOIN t_sport_match m ON m.id = t.match_id
        JOIN t_sport_competition_round r ON r.id = m.round_id
        JOIN t_sport_competition_phase ph ON ph.id = r.phase_id
        WHERE f_sport_edition_season_id(ph.edition_id) = p_season_id
    ), ev AS (
        SELECT e.*, st.points FROM t_sport_match_event e
        JOIN mt ON mt.id = e.match_team_id
        JOIN t_sport_stat_type st ON st.id = e.stat_type_id
    ), player_diff AS (
        SELECT COALESCE(a.pid, b.pid) AS pid
        FROM (SELECT match_player_id AS pid, stat_type_id AS sid, SUM(value) AS v FROM ev
              WHERE match_player_id IS NOT NULL GROUP BY 1, 2) a
        FULL JOIN (SELECT s.match_player_id AS pid, s.stat_type_id AS sid, s.value AS v
              FROM t_sport_match_player_stat s
              JOIN t_sport_match_player p ON p.id = s.match_player_id
              JOIN mt ON mt.id = p.match_team_id) b ON b.pid = a.pid AND b.sid = a.sid
        WHERE a.v IS DISTINCT FROM b.v
    ), team_diff AS (
        SELECT COALESCE(a.tid, b.tid) AS tid
        FROM (SELECT match_team_id AS tid, period AS per, stat_type_id AS sid, SUM(value) AS v FROM ev GROUP BY 1, 2, 3) a
        FULL JOIN (SELECT s.match_team_id AS tid, s.period AS per, s.stat_type_id AS sid, s.value AS v
              FROM t_sport_match_team_stat s JOIN mt ON mt.id = s.match_team_id) b
              ON b.tid = a.tid AND b.per = a.per AND b.sid = a.sid
        WHERE a.v IS DISTINCT FROM b.v
    ), with_events AS (
        SELECT DISTINCT mt.match_id FROM ev JOIN mt ON mt.id = ev.match_team_id
    )
    SELECT DISTINCT mt.match_id, 'player_stat' FROM player_diff d
        JOIN t_sport_match_player p ON p.id = d.pid JOIN mt ON mt.id = p.match_team_id
    UNION
    SELECT DISTINCT mt.match_id, 'team_stat' FROM team_diff d JOIN mt ON mt.id = d.tid
    UNION
    SELECT DISTINCT mt.match_id, 'team_period'
    FROM mt
    JOIN with_events w ON w.match_id = mt.match_id
    JOIN t_sport_match_team_period mp ON mp.match_team_id = mt.id
    WHERE mp.score IS DISTINCT FROM (
        SELECT COALESCE(SUM(ev.value * ev.points), 0) FROM ev WHERE ev.match_team_id = mt.id AND ev.period = mp.period)
    UNION
    SELECT DISTINCT mt.match_id, 'points_for'
    FROM mt
    JOIN with_events w ON w.match_id = mt.match_id
    WHERE NOT mt.is_forced AND mt.points_for IS DISTINCT FROM (
        SELECT COALESCE(SUM(ev.value * ev.points), 0) FROM ev WHERE ev.match_team_id = mt.id)
$$;

-- Supprime le détail (événements) des matchs d'une saison et passe ses matchs en lecture seule.
-- Refuse si un compteur ne correspond pas aux événements. Retourne le nombre d'événements supprimés.
-- Perdu définitivement : la minute et l'ordre des buts. Conservé : scores, buteurs, cartons.
CREATE OR REPLACE FUNCTION f_sport_season_purge_events(p_season_id INT, p_user_id INT DEFAULT NULL) RETURNS INT
LANGUAGE plpgsql AS $$
DECLARE
    v_deleted INT;
BEGIN
    IF EXISTS (SELECT 1 FROM t_sport_season WHERE id = p_season_id AND events_purged_at IS NOT NULL) THEN
        RETURN 0;
    END IF;
    IF EXISTS (SELECT 1 FROM f_sport_season_check_events(p_season_id)) THEN
        RAISE EXCEPTION 'Saison % : événements et compteurs incohérents, purge refusée', p_season_id;
    END IF;

    DELETE FROM t_sport_match_event e
    USING t_sport_match_team mt, t_sport_match m, t_sport_competition_round r, t_sport_competition_phase ph
    WHERE mt.id = e.match_team_id AND m.id = mt.match_id AND r.id = m.round_id AND ph.id = r.phase_id
      AND f_sport_edition_season_id(ph.edition_id) = p_season_id;
    GET DIAGNOSTICS v_deleted = ROW_COUNT;

    UPDATE t_sport_season
    SET events_purged_at = CURRENT_TIMESTAMP, modified_at = CURRENT_TIMESTAMP, modified_by = p_user_id
    WHERE id = p_season_id;

    RETURN v_deleted;
END $$;


-- ============================================================
-- MIGRATION : ancien t_sport_match (domicile / extérieur, statuts propres aux matchs)
-- ============================================================
-- Exécutée une seule fois : ignorée dès que la colonne home_team_id n'existe plus.
-- Annulé (5) devient brouillon (0), tout autre statut devient valide (1).
-- Forfait (6) devient un résultat imposé si le score est renseigné.
DO $$
DECLARE
    c RECORD;
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.columns
               WHERE table_schema = current_schema() AND table_name = 't_sport_match' AND column_name = 'home_team_id') THEN

        INSERT INTO t_sport_match_team (match_id, team_id, team_order, points_for)
        SELECT id, home_team_id, 1, score_home FROM t_sport_match
        UNION ALL
        SELECT id, CASE WHEN away_team_id = home_team_id THEN NULL ELSE away_team_id END, 2, score_away FROM t_sport_match;

        INSERT INTO t_sport_match_team_period (match_team_id, period)
        SELECT mt.id, 'P' FROM t_sport_match_team mt
        JOIN t_sport_match m ON m.id = mt.match_id
        WHERE m.score_detail ->> 'overtime' = 'true';

        PERFORM f_sport_match_init_periods(id), f_sport_match_recount(id) FROM t_sport_match;

        UPDATE t_sport_match_team mt SET is_forced = TRUE, forced_reason = 'Forfait'
        FROM t_sport_match m
        WHERE m.id = mt.match_id AND m.status_id = 6 AND mt.result IS NOT NULL;

        FOR c IN
            SELECT conname FROM pg_constraint
            WHERE conrelid = 't_sport_match'::regclass AND contype = 'f'
              AND confrelid = to_regclass('t_sport_match_status')
        LOOP
            EXECUTE format('ALTER TABLE t_sport_match DROP CONSTRAINT %I', c.conname);
        END LOOP;
        UPDATE t_sport_match SET status_id = CASE WHEN status_id = 5 THEN 0 ELSE 1 END;
        ALTER TABLE t_sport_match ALTER COLUMN status_id SET DEFAULT 0;
        ALTER TABLE t_sport_match ADD CONSTRAINT fk_sport_match_status
            FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT;

        ALTER TABLE t_sport_match
            DROP COLUMN home_team_id, DROP COLUMN away_team_id,
            DROP COLUMN score_home, DROP COLUMN score_away, DROP COLUMN score_detail;
    END IF;
END $$;

DROP TABLE IF EXISTS t_sport_match_status;


-- ============================================================
-- SCHÉMA : t_sport_standing_rule (Règles de calcul du classement)
-- ============================================================
-- Une règle est définie par édition (ou phase si compétition multi-phase).
-- Permet de paramétrer les points par résultat et les critères de tri.
-- tri_criteria : JSONB, ex: ["points","goal_diff","goals_for","head_to_head"]
-- ============================================================

CREATE TABLE IF NOT EXISTS t_sport_standing_rule (
    id                SERIAL    PRIMARY KEY,
    edition_id        INT       NOT NULL,
    phase_id          INT       DEFAULT NULL,
    pts_win           SMALLINT  NOT NULL DEFAULT 3,
    pts_draw          SMALLINT  NOT NULL DEFAULT 1,
    pts_loss          SMALLINT  NOT NULL DEFAULT 0,
    pts_win_ot        SMALLINT  DEFAULT NULL,
    pts_loss_ot       SMALLINT  DEFAULT NULL,
    count_goals       BOOLEAN   NOT NULL DEFAULT TRUE,
    tri_criteria      JSONB     NOT NULL DEFAULT '["points","goal_diff","goals_for"]',
    created_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by        INT       DEFAULT NULL,
    modified_at       TIMESTAMP DEFAULT NULL,
    modified_by       INT       DEFAULT NULL,
    FOREIGN KEY (edition_id)  REFERENCES t_sport_competition_edition(id) ON DELETE CASCADE,
    FOREIGN KEY (phase_id)    REFERENCES t_sport_competition_phase(id)   ON DELETE CASCADE,
    FOREIGN KEY (created_by)  REFERENCES t_user_user(id)                 ON DELETE SET NULL,
    FOREIGN KEY (modified_by) REFERENCES t_user_user(id)                 ON DELETE SET NULL,
    CONSTRAINT uk_sport_standing_rule_edition_phase UNIQUE (edition_id, phase_id)
);

CREATE INDEX IF NOT EXISTS idx_sport_standing_rule_edition ON t_sport_standing_rule(edition_id);


-- ============================================================
-- SCHÉMA : t_sport_standing (Classement)
-- ============================================================
-- Calculé automatiquement depuis les matchs valides et joués (résultat renseigné).
-- is_manual=TRUE : la ligne a été corrigée manuellement par un admin.
-- La colonne rank est calculée et stockée pour l'affichage rapide.
-- ============================================================

CREATE TABLE IF NOT EXISTS t_sport_standing (
    id              SERIAL    PRIMARY KEY,
    group_id        INT       NOT NULL,
    team_id         INT       NOT NULL,
    rank            SMALLINT  DEFAULT NULL,
    played          SMALLINT  NOT NULL DEFAULT 0,
    won             SMALLINT  NOT NULL DEFAULT 0,
    drawn           SMALLINT  NOT NULL DEFAULT 0,
    lost            SMALLINT  NOT NULL DEFAULT 0,
    goals_for       SMALLINT  NOT NULL DEFAULT 0,
    goals_against   SMALLINT  NOT NULL DEFAULT 0,
    goal_diff       SMALLINT  NOT NULL DEFAULT 0,
    points          SMALLINT  NOT NULL DEFAULT 0,
    is_manual       BOOLEAN   NOT NULL DEFAULT FALSE,
    note            TEXT      DEFAULT NULL,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by      INT       DEFAULT NULL,
    modified_at     TIMESTAMP DEFAULT NULL,
    modified_by     INT       DEFAULT NULL,
    FOREIGN KEY (group_id)   REFERENCES t_sport_competition_group(id) ON DELETE CASCADE,
    FOREIGN KEY (team_id)    REFERENCES t_sport_team(id)              ON DELETE RESTRICT,
    FOREIGN KEY (created_by) REFERENCES t_user_user(id)               ON DELETE SET NULL,
    FOREIGN KEY (modified_by)REFERENCES t_user_user(id)               ON DELETE SET NULL,
    CONSTRAINT uk_sport_standing_group_team UNIQUE (group_id, team_id)
);

CREATE INDEX IF NOT EXISTS idx_sport_standing_group ON t_sport_standing(group_id);
CREATE INDEX IF NOT EXISTS idx_sport_standing_team  ON t_sport_standing(team_id);
CREATE INDEX IF NOT EXISTS idx_sport_standing_rank  ON t_sport_standing(group_id, rank);


-- ============================================================
-- DONNÉES : Libellés des matchs et des classements
-- ============================================================

INSERT INTO t_sport_text_key (text_code) VALUES
('MATCH_LBL_MATCHES'),
('MATCH_LBL_MATCH'),
('MATCH_LBL_HOME_TEAM'),
('MATCH_LBL_AWAY_TEAM'),
('MATCH_LBL_DATE'),
('MATCH_LBL_VENUE'),
('MATCH_LBL_SCORE'),
('MATCH_LBL_ROUND'),
('MATCH_LBL_NOTE'),
('MATCH_LBL_STATUS'),
('MATCH_BTN_ADD'),
('MATCH_BTN_ENTER_SCORE'),
('MATCH_TITLE_LIST'),
('MATCH_TITLE_VIEW'),
('MATCH_TITLE_ADD'),
('MATCH_TITLE_EDIT'),
('MATCH_MSG_ADDED'),
('MATCH_MSG_UPDATED'),
('MATCH_MSG_DELETED'),
('MATCH_ERR_MISSING_FIELDS'),
('MATCH_ERR_SAME_TEAMS'),
('MATCH_ROLE_PLAYER'),
('MATCH_ROLE_CAPTAIN'),
('MATCH_ROLE_COACH'),
('MATCH_ROLE_REFEREE_CHAIR'),
('MATCH_ROLE_REFEREE_ZONE'),
('STAT_TYPE_GOAL'),
('STAT_TYPE_YELLOW_CARD'),
('STAT_TYPE_RED_CARD'),
('STAT_TYPE_WHITE_CARD'),
('MATCH_LBL_THIRD_TEAM'),
('MATCH_LBL_ENCOUNTER'),
('MATCH_LBL_TBD'),
('MATCH_LBL_NONE'),
('MATCH_LBL_OVERTIME'),
('MATCH_LBL_OVERTIME_SHORT'),
('MATCH_LBL_FORCED'),
('MATCH_LBL_FORCED_WINNER'),
('MATCH_LBL_FORCED_NONE'),
('MATCH_LBL_FORCED_REASON'),
('MATCH_BTN_SAVE_SCORE'),
('MATCH_MSG_SCORE_FROM_EVENTS'),
('MATCH_ERR_TEAM_LOCKED'),
('MATCH_ERR_SEASON_LOCKED'),
('MATCH_ERR_SCORE_INCOMPLETE'),
('MATCH_ERR_FORCED_WINNER'),
('MATCH_LBL_PERIOD_SCORES'),
('MATCH_LBL_PERIOD'),
('MATCH_LBL_PERIOD_OVERTIME'),
('MATCH_LBL_TOTAL'),
('MATCH_LBL_EVENTS'),
('MATCH_LBL_EVENT_TYPE'),
('MATCH_LBL_TIME'),
('MATCH_LBL_STATS'),
('MATCH_LBL_LINEUPS'),
('MATCH_LBL_NUMBER'),
('MATCH_LBL_PLAYER'),
('MATCH_LBL_UNKNOWN_PLAYER'),
('MATCH_LBL_HORSE'),
('MATCH_LBL_ROLE'),
('MATCH_LBL_REFEREES'),
('SPORT_SEASON_LBL_DETAIL'),
('SPORT_SEASON_LBL_EVENTS'),
('SPORT_SEASON_LBL_CLOSED_AT'),
('SPORT_SEASON_LBL_PURGED_AT'),
('SPORT_SEASON_BTN_CLOSE'),
('SPORT_SEASON_BTN_PURGE'),
('SPORT_SEASON_CONFIRM_CLOSE'),
('SPORT_SEASON_CONFIRM_PURGE'),
('SPORT_SEASON_MSG_CLOSED'),
('SPORT_SEASON_MSG_PURGED'),
('SPORT_SEASON_ERR_INCONSISTENT'),
('STANDING_LBL_STANDINGS'),
('STANDING_LBL_RANK'),
('STANDING_LBL_TEAM'),
('STANDING_LBL_PLAYED'),
('STANDING_LBL_WON'),
('STANDING_LBL_DRAWN'),
('STANDING_LBL_LOST'),
('STANDING_LBL_GF'),
('STANDING_LBL_GA'),
('STANDING_LBL_GD'),
('STANDING_LBL_PTS'),
('STANDING_LBL_FORM'),
('STANDING_BTN_RECALCULATE'),
('STANDING_BTN_EDIT'),
('COMPETITION_GROUP_MSG_NO_ROUND'),
('MATCH_MSG_NONE_IN_ROUND'),
('STANDING_MSG_EMPTY'),
('STANDING_BTN_FIRST_CALC'),
('STANDING_BTN_ADJUST'),
('STANDING_BTN_RESET'),
('STANDING_CONFIRM_RESET'),
('STANDING_LBL_MANUAL'),
('STANDING_TIP_MANUAL'),
('STANDING_TIP_PLAYED'),
('STANDING_TIP_WON'),
('STANDING_TIP_DRAWN'),
('STANDING_TIP_LOST'),
('STANDING_TIP_GF'),
('STANDING_TIP_GA'),
('STANDING_TIP_GD'),
('STANDING_MSG_RECALCULATED'),
('STANDING_MSG_UPDATED')
ON CONFLICT (text_code) DO NOTHING;

-- Traductions des libellés
INSERT INTO t_sport_text (text_code, lang_code, text_label) VALUES

('MATCH_LBL_MATCHES',        'fr', 'Matchs'),
('MATCH_LBL_MATCHES',        'en', 'Matches'),
('MATCH_LBL_MATCHES',        'es', 'Partidos'),

('MATCH_LBL_MATCH',          'fr', 'Match'),
('MATCH_LBL_MATCH',          'en', 'Match'),
('MATCH_LBL_MATCH',          'es', 'Partido'),

('MATCH_LBL_HOME_TEAM',      'fr', 'Équipe domicile'),
('MATCH_LBL_HOME_TEAM',      'en', 'Home team'),
('MATCH_LBL_HOME_TEAM',      'es', 'Equipo local'),

('MATCH_LBL_AWAY_TEAM',      'fr', 'Équipe extérieur'),
('MATCH_LBL_AWAY_TEAM',      'en', 'Away team'),
('MATCH_LBL_AWAY_TEAM',      'es', 'Equipo visitante'),

('MATCH_LBL_DATE',           'fr', 'Date'),
('MATCH_LBL_DATE',           'en', 'Date'),
('MATCH_LBL_DATE',           'es', 'Fecha'),

('MATCH_LBL_VENUE',          'fr', 'Lieu'),
('MATCH_LBL_VENUE',          'en', 'Venue'),
('MATCH_LBL_VENUE',          'es', 'Lugar'),

('MATCH_LBL_SCORE',          'fr', 'Score'),
('MATCH_LBL_SCORE',          'en', 'Score'),
('MATCH_LBL_SCORE',          'es', 'Marcador'),

('MATCH_LBL_ROUND',          'fr', 'Journée / Tour'),
('MATCH_LBL_ROUND',          'en', 'Round'),
('MATCH_LBL_ROUND',          'es', 'Jornada'),

('MATCH_LBL_NOTE',           'fr', 'Note'),
('MATCH_LBL_NOTE',           'en', 'Note'),
('MATCH_LBL_NOTE',           'es', 'Nota'),

('MATCH_LBL_STATUS',         'fr', 'Statut'),
('MATCH_LBL_STATUS',         'en', 'Status'),
('MATCH_LBL_STATUS',         'es', 'Estado'),

('MATCH_BTN_ADD',            'fr', 'Ajouter un match'),
('MATCH_BTN_ADD',            'en', 'Add match'),
('MATCH_BTN_ADD',            'es', 'Agregar partido'),

('MATCH_BTN_ENTER_SCORE',    'fr', 'Saisir le score'),
('MATCH_BTN_ENTER_SCORE',    'en', 'Enter score'),
('MATCH_BTN_ENTER_SCORE',    'es', 'Introducir marcador'),

('MATCH_TITLE_LIST',         'fr', 'Matchs'),
('MATCH_TITLE_LIST',         'en', 'Matches'),
('MATCH_TITLE_LIST',         'es', 'Partidos'),

('MATCH_TITLE_VIEW',         'fr', 'Fiche match'),
('MATCH_TITLE_VIEW',         'en', 'Match details'),
('MATCH_TITLE_VIEW',         'es', 'Detalle del partido'),

('MATCH_TITLE_ADD',          'fr', 'Nouveau match'),
('MATCH_TITLE_ADD',          'en', 'New match'),
('MATCH_TITLE_ADD',          'es', 'Nuevo partido'),

('MATCH_TITLE_EDIT',         'fr', 'Modifier le match'),
('MATCH_TITLE_EDIT',         'en', 'Edit match'),
('MATCH_TITLE_EDIT',         'es', 'Editar partido'),

('MATCH_MSG_ADDED',          'fr', 'Match ajouté avec succès.'),
('MATCH_MSG_ADDED',          'en', 'Match added successfully.'),
('MATCH_MSG_ADDED',          'es', 'Partido agregado con éxito.'),

('MATCH_MSG_UPDATED',        'fr', 'Match mis à jour avec succès.'),
('MATCH_MSG_UPDATED',        'en', 'Match updated successfully.'),
('MATCH_MSG_UPDATED',        'es', 'Partido actualizado con éxito.'),

('MATCH_MSG_DELETED',        'fr', 'Match supprimé.'),
('MATCH_MSG_DELETED',        'en', 'Match deleted.'),
('MATCH_MSG_DELETED',        'es', 'Partido eliminado.'),

('MATCH_ERR_MISSING_FIELDS', 'fr', 'Veuillez sélectionner une journée et au moins une équipe.'),
('MATCH_ERR_MISSING_FIELDS', 'en', 'Please select a round and at least one team.'),
('MATCH_ERR_MISSING_FIELDS', 'es', 'Seleccione una jornada y al menos un equipo.'),

('MATCH_ERR_SAME_TEAMS',     'fr', 'Les deux équipes doivent être différentes.'),
('MATCH_ERR_SAME_TEAMS',     'en', 'Both teams must be different.'),
('MATCH_ERR_SAME_TEAMS',     'es', 'Los dos equipos deben ser diferentes.'),

('MATCH_ROLE_PLAYER', 'fr', 'Joueur'),
('MATCH_ROLE_PLAYER', 'en', 'Player'),
('MATCH_ROLE_PLAYER', 'es', 'Jugador'),

('MATCH_ROLE_CAPTAIN', 'fr', 'Capitaine'),
('MATCH_ROLE_CAPTAIN', 'en', 'Captain'),
('MATCH_ROLE_CAPTAIN', 'es', 'Capitán'),

('MATCH_ROLE_COACH', 'fr', 'Entraîneur'),
('MATCH_ROLE_COACH', 'en', 'Coach'),
('MATCH_ROLE_COACH', 'es', 'Entrenador'),

('MATCH_ROLE_REFEREE_CHAIR', 'fr', 'Arbitre de chaise'),
('MATCH_ROLE_REFEREE_CHAIR', 'en', 'Chair referee'),
('MATCH_ROLE_REFEREE_CHAIR', 'es', 'Árbitro de silla'),

('MATCH_ROLE_REFEREE_ZONE', 'fr', 'Arbitre de zone'),
('MATCH_ROLE_REFEREE_ZONE', 'en', 'Zone referee'),
('MATCH_ROLE_REFEREE_ZONE', 'es', 'Árbitro de zona'),

('STAT_TYPE_GOAL', 'fr', 'But'),
('STAT_TYPE_GOAL', 'en', 'Goal'),
('STAT_TYPE_GOAL', 'es', 'Gol'),

('STAT_TYPE_YELLOW_CARD', 'fr', 'Carton jaune'),
('STAT_TYPE_YELLOW_CARD', 'en', 'Yellow card'),
('STAT_TYPE_YELLOW_CARD', 'es', 'Tarjeta amarilla'),

('STAT_TYPE_RED_CARD', 'fr', 'Carton rouge'),
('STAT_TYPE_RED_CARD', 'en', 'Red card'),
('STAT_TYPE_RED_CARD', 'es', 'Tarjeta roja'),

('STAT_TYPE_WHITE_CARD', 'fr', 'Carton blanc (cheval)'),
('STAT_TYPE_WHITE_CARD', 'en', 'White card (horse)'),
('STAT_TYPE_WHITE_CARD', 'es', 'Tarjeta blanca (caballo)'),

('MATCH_LBL_THIRD_TEAM', 'fr', 'Troisième équipe (triangulaire)'),
('MATCH_LBL_THIRD_TEAM', 'en', 'Third team (three-way match)'),
('MATCH_LBL_THIRD_TEAM', 'es', 'Tercer equipo (triangular)'),

('MATCH_LBL_ENCOUNTER', 'fr', 'Rencontre'),
('MATCH_LBL_ENCOUNTER', 'en', 'Fixture'),
('MATCH_LBL_ENCOUNTER', 'es', 'Encuentro'),

('MATCH_LBL_TBD', 'fr', 'À déterminer'),
('MATCH_LBL_TBD', 'en', 'To be determined'),
('MATCH_LBL_TBD', 'es', 'Por determinar'),

('MATCH_LBL_NONE', 'fr', 'Aucune'),
('MATCH_LBL_NONE', 'en', 'None'),
('MATCH_LBL_NONE', 'es', 'Ninguno'),

('MATCH_LBL_OVERTIME', 'fr', 'Après prolongation'),
('MATCH_LBL_OVERTIME', 'en', 'After overtime'),
('MATCH_LBL_OVERTIME', 'es', 'Después de la prórroga'),

('MATCH_LBL_OVERTIME_SHORT', 'fr', 'a.p.'),
('MATCH_LBL_OVERTIME_SHORT', 'en', 'OT'),
('MATCH_LBL_OVERTIME_SHORT', 'es', 'pr.'),

('MATCH_LBL_FORCED', 'fr', 'Résultat imposé'),
('MATCH_LBL_FORCED', 'en', 'Awarded result'),
('MATCH_LBL_FORCED', 'es', 'Resultado impuesto'),

('MATCH_LBL_FORCED_WINNER', 'fr', 'Vainqueur imposé (forfait…)'),
('MATCH_LBL_FORCED_WINNER', 'en', 'Awarded winner (forfeit…)'),
('MATCH_LBL_FORCED_WINNER', 'es', 'Ganador impuesto (incomparecencia…)'),

('MATCH_LBL_FORCED_NONE', 'fr', 'Non : résultat calculé avec le score'),
('MATCH_LBL_FORCED_NONE', 'en', 'No: result computed from the score'),
('MATCH_LBL_FORCED_NONE', 'es', 'No: resultado calculado con el marcador'),

('MATCH_LBL_FORCED_REASON', 'fr', 'Motif du résultat imposé'),
('MATCH_LBL_FORCED_REASON', 'en', 'Reason for the awarded result'),
('MATCH_LBL_FORCED_REASON', 'es', 'Motivo del resultado impuesto'),

('MATCH_BTN_SAVE_SCORE', 'fr', 'Enregistrer le score'),
('MATCH_BTN_SAVE_SCORE', 'en', 'Save score'),
('MATCH_BTN_SAVE_SCORE', 'es', 'Guardar marcador'),

('MATCH_MSG_SCORE_FROM_EVENTS', 'fr', 'Score calculé à partir des événements du match : il ne se saisit pas directement.'),
('MATCH_MSG_SCORE_FROM_EVENTS', 'en', 'Score computed from the match events: it cannot be entered directly.'),
('MATCH_MSG_SCORE_FROM_EVENTS', 'es', 'Marcador calculado a partir de los eventos del partido: no se introduce directamente.'),

('MATCH_ERR_TEAM_LOCKED', 'fr', 'Une équipe qui a déjà une composition ou des événements ne peut pas être changée.'),
('MATCH_ERR_TEAM_LOCKED', 'en', 'A team that already has a lineup or events cannot be changed.'),
('MATCH_ERR_TEAM_LOCKED', 'es', 'Un equipo que ya tiene alineación o eventos no se puede cambiar.'),

('MATCH_ERR_SEASON_LOCKED', 'fr', 'Le détail des matchs de cette saison a été purgé : ses matchs sont en lecture seule.'),
('MATCH_ERR_SEASON_LOCKED', 'en', 'The match details of this season have been purged: its matches are read-only.'),
('MATCH_ERR_SEASON_LOCKED', 'es', 'El detalle de los partidos de esta temporada ha sido purgado: sus partidos son de solo lectura.'),

('MATCH_ERR_SCORE_INCOMPLETE', 'fr', 'Saisissez le score de toutes les équipes, ou d''aucune.'),
('MATCH_ERR_SCORE_INCOMPLETE', 'en', 'Enter the score of every team, or of none.'),
('MATCH_ERR_SCORE_INCOMPLETE', 'es', 'Introduzca el marcador de todos los equipos, o de ninguno.'),

('MATCH_ERR_FORCED_WINNER', 'fr', 'Le vainqueur imposé ne fait pas partie des équipes du match.'),
('MATCH_ERR_FORCED_WINNER', 'en', 'The awarded winner is not one of the teams of the match.'),
('MATCH_ERR_FORCED_WINNER', 'es', 'El ganador impuesto no es uno de los equipos del partido.'),

('MATCH_LBL_PERIOD_SCORES', 'fr', 'Score par période'),
('MATCH_LBL_PERIOD_SCORES', 'en', 'Score by period'),
('MATCH_LBL_PERIOD_SCORES', 'es', 'Marcador por período'),

('MATCH_LBL_PERIOD', 'fr', 'Période %s'),
('MATCH_LBL_PERIOD', 'en', 'Period %s'),
('MATCH_LBL_PERIOD', 'es', 'Período %s'),

('MATCH_LBL_PERIOD_OVERTIME', 'fr', 'Prolongation'),
('MATCH_LBL_PERIOD_OVERTIME', 'en', 'Overtime'),
('MATCH_LBL_PERIOD_OVERTIME', 'es', 'Prórroga'),

('MATCH_LBL_TOTAL', 'fr', 'Total'),
('MATCH_LBL_TOTAL', 'en', 'Total'),
('MATCH_LBL_TOTAL', 'es', 'Total'),

('MATCH_LBL_EVENTS', 'fr', 'Événements'),
('MATCH_LBL_EVENTS', 'en', 'Events'),
('MATCH_LBL_EVENTS', 'es', 'Eventos'),

('MATCH_LBL_EVENT_TYPE', 'fr', 'Type'),
('MATCH_LBL_EVENT_TYPE', 'en', 'Type'),
('MATCH_LBL_EVENT_TYPE', 'es', 'Tipo'),

('MATCH_LBL_TIME', 'fr', 'Temps'),
('MATCH_LBL_TIME', 'en', 'Time'),
('MATCH_LBL_TIME', 'es', 'Tiempo'),

('MATCH_LBL_STATS', 'fr', 'Statistiques des joueurs'),
('MATCH_LBL_STATS', 'en', 'Player statistics'),
('MATCH_LBL_STATS', 'es', 'Estadísticas de los jugadores'),

('MATCH_LBL_LINEUPS', 'fr', 'Compositions'),
('MATCH_LBL_LINEUPS', 'en', 'Lineups'),
('MATCH_LBL_LINEUPS', 'es', 'Alineaciones'),

('MATCH_LBL_NUMBER', 'fr', 'N°'),
('MATCH_LBL_NUMBER', 'en', 'No.'),
('MATCH_LBL_NUMBER', 'es', 'N.º'),

('MATCH_LBL_PLAYER', 'fr', 'Joueur'),
('MATCH_LBL_PLAYER', 'en', 'Player'),
('MATCH_LBL_PLAYER', 'es', 'Jugador'),

('MATCH_LBL_UNKNOWN_PLAYER', 'fr', 'Joueur inconnu'),
('MATCH_LBL_UNKNOWN_PLAYER', 'en', 'Unknown player'),
('MATCH_LBL_UNKNOWN_PLAYER', 'es', 'Jugador desconocido'),

('MATCH_LBL_HORSE', 'fr', 'Cheval'),
('MATCH_LBL_HORSE', 'en', 'Horse'),
('MATCH_LBL_HORSE', 'es', 'Caballo'),

('MATCH_LBL_ROLE', 'fr', 'Rôle'),
('MATCH_LBL_ROLE', 'en', 'Role'),
('MATCH_LBL_ROLE', 'es', 'Función'),

('MATCH_LBL_REFEREES', 'fr', 'Arbitres'),
('MATCH_LBL_REFEREES', 'en', 'Referees'),
('MATCH_LBL_REFEREES', 'es', 'Árbitros'),

('SPORT_SEASON_LBL_DETAIL', 'fr', 'Détail des matchs'),
('SPORT_SEASON_LBL_DETAIL', 'en', 'Match details'),
('SPORT_SEASON_LBL_DETAIL', 'es', 'Detalle de los partidos'),

('SPORT_SEASON_LBL_EVENTS', 'fr', 'Événements conservés'),
('SPORT_SEASON_LBL_EVENTS', 'en', 'Events kept'),
('SPORT_SEASON_LBL_EVENTS', 'es', 'Eventos conservados'),

('SPORT_SEASON_LBL_CLOSED_AT', 'fr', 'Saison clôturée le'),
('SPORT_SEASON_LBL_CLOSED_AT', 'en', 'Season closed on'),
('SPORT_SEASON_LBL_CLOSED_AT', 'es', 'Temporada cerrada el'),

('SPORT_SEASON_LBL_PURGED_AT', 'fr', 'Détail purgé, matchs en lecture seule depuis le'),
('SPORT_SEASON_LBL_PURGED_AT', 'en', 'Details purged, matches read-only since'),
('SPORT_SEASON_LBL_PURGED_AT', 'es', 'Detalle purgado, partidos de solo lectura desde el'),

('SPORT_SEASON_BTN_CLOSE', 'fr', 'Clôturer la saison'),
('SPORT_SEASON_BTN_CLOSE', 'en', 'Close season'),
('SPORT_SEASON_BTN_CLOSE', 'es', 'Cerrar temporada'),

('SPORT_SEASON_BTN_PURGE', 'fr', 'Purger le détail des matchs'),
('SPORT_SEASON_BTN_PURGE', 'en', 'Purge match details'),
('SPORT_SEASON_BTN_PURGE', 'es', 'Purgar el detalle de los partidos'),

('SPORT_SEASON_CONFIRM_CLOSE', 'fr', 'Clôturer cette saison ? Le détail des matchs (minute et ordre des buts) des saisons terminées avant son début sera supprimé définitivement.'),
('SPORT_SEASON_CONFIRM_CLOSE', 'en', 'Close this season? The match details (minute and order of goals) of the seasons that ended before it started will be permanently deleted.'),
('SPORT_SEASON_CONFIRM_CLOSE', 'es', '¿Cerrar esta temporada? El detalle de los partidos (minuto y orden de los goles) de las temporadas terminadas antes de su inicio se eliminará definitivamente.'),

('SPORT_SEASON_CONFIRM_PURGE', 'fr', 'Supprimer définitivement le détail des matchs de cette saison (minute et ordre des buts) ? Les scores, buteurs et cartons sont conservés, mais les matchs passent en lecture seule.'),
('SPORT_SEASON_CONFIRM_PURGE', 'en', 'Permanently delete the match details of this season (minute and order of goals)? Scores, scorers and cards are kept, but the matches become read-only.'),
('SPORT_SEASON_CONFIRM_PURGE', 'es', '¿Eliminar definitivamente el detalle de los partidos de esta temporada (minuto y orden de los goles)? Se conservan marcadores, goleadores y tarjetas, pero los partidos pasan a solo lectura.'),

('SPORT_SEASON_MSG_CLOSED', 'fr', 'Saison clôturée. Événements supprimés dans les saisons précédentes : %d.'),
('SPORT_SEASON_MSG_CLOSED', 'en', 'Season closed. Events deleted in previous seasons: %d.'),
('SPORT_SEASON_MSG_CLOSED', 'es', 'Temporada cerrada. Eventos eliminados en las temporadas anteriores: %d.'),

('SPORT_SEASON_MSG_PURGED', 'fr', 'Détail des matchs purgé. Événements supprimés : %d.'),
('SPORT_SEASON_MSG_PURGED', 'en', 'Match details purged. Events deleted: %d.'),
('SPORT_SEASON_MSG_PURGED', 'es', 'Detalle de los partidos purgado. Eventos eliminados: %d.'),

('SPORT_SEASON_ERR_INCONSISTENT', 'fr', 'Purge refusée : les compteurs ne correspondent pas aux événements (%s, matchs n° %s).'),
('SPORT_SEASON_ERR_INCONSISTENT', 'en', 'Purge refused: counters do not match the events (%s, matches no. %s).'),
('SPORT_SEASON_ERR_INCONSISTENT', 'es', 'Purga rechazada: los contadores no coinciden con los eventos (%s, partidos n.º %s).'),

('COMPETITION_GROUP_MSG_NO_ROUND', 'fr', 'Aucune journée dans ce groupe.'),
('COMPETITION_GROUP_MSG_NO_ROUND', 'en', 'No round in this group.'),
('COMPETITION_GROUP_MSG_NO_ROUND', 'es', 'Ninguna jornada en este grupo.'),

('MATCH_MSG_NONE_IN_ROUND', 'fr', 'Aucun match dans cette journée.'),
('MATCH_MSG_NONE_IN_ROUND', 'en', 'No match in this round.'),
('MATCH_MSG_NONE_IN_ROUND', 'es', 'Ningún partido en esta jornada.'),

('STANDING_MSG_EMPTY', 'fr', 'Aucune donnée de classement disponible pour ce groupe.'),
('STANDING_MSG_EMPTY', 'en', 'No standings available for this group.'),
('STANDING_MSG_EMPTY', 'es', 'No hay datos de clasificación para este grupo.'),

('STANDING_BTN_FIRST_CALC', 'fr', 'Lancer le premier calcul'),
('STANDING_BTN_FIRST_CALC', 'en', 'Run the first calculation'),
('STANDING_BTN_FIRST_CALC', 'es', 'Iniciar el primer cálculo'),

('STANDING_BTN_ADJUST', 'fr', 'Ajuster manuellement'),
('STANDING_BTN_ADJUST', 'en', 'Adjust manually'),
('STANDING_BTN_ADJUST', 'es', 'Ajustar manualmente'),

('STANDING_BTN_RESET', 'fr', 'Réinitialiser en calcul auto'),
('STANDING_BTN_RESET', 'en', 'Reset to automatic calculation'),
('STANDING_BTN_RESET', 'es', 'Restablecer el cálculo automático'),

('STANDING_CONFIRM_RESET', 'fr', 'Réinitialiser cette ligne en calcul automatique ?'),
('STANDING_CONFIRM_RESET', 'en', 'Reset this row to automatic calculation?'),
('STANDING_CONFIRM_RESET', 'es', '¿Restablecer esta línea al cálculo automático?'),

('STANDING_LBL_MANUAL', 'fr', 'Manuel'),
('STANDING_LBL_MANUAL', 'en', 'Manual'),
('STANDING_LBL_MANUAL', 'es', 'Manual'),

('STANDING_TIP_MANUAL', 'fr', 'Ligne ajustée manuellement'),
('STANDING_TIP_MANUAL', 'en', 'Row adjusted manually'),
('STANDING_TIP_MANUAL', 'es', 'Línea ajustada manualmente'),

('STANDING_TIP_PLAYED', 'fr', 'Matchs joués'),
('STANDING_TIP_PLAYED', 'en', 'Matches played'),
('STANDING_TIP_PLAYED', 'es', 'Partidos jugados'),

('STANDING_TIP_WON', 'fr', 'Victoires'),
('STANDING_TIP_WON', 'en', 'Wins'),
('STANDING_TIP_WON', 'es', 'Victorias'),

('STANDING_TIP_DRAWN', 'fr', 'Matchs nuls'),
('STANDING_TIP_DRAWN', 'en', 'Draws'),
('STANDING_TIP_DRAWN', 'es', 'Empates'),

('STANDING_TIP_LOST', 'fr', 'Défaites'),
('STANDING_TIP_LOST', 'en', 'Losses'),
('STANDING_TIP_LOST', 'es', 'Derrotas'),

('STANDING_TIP_GF', 'fr', 'Buts pour (marqués)'),
('STANDING_TIP_GF', 'en', 'Goals for (scored)'),
('STANDING_TIP_GF', 'es', 'Goles a favor (marcados)'),

('STANDING_TIP_GA', 'fr', 'Buts contre (encaissés)'),
('STANDING_TIP_GA', 'en', 'Goals against (conceded)'),
('STANDING_TIP_GA', 'es', 'Goles en contra (encajados)'),

('STANDING_TIP_GD', 'fr', 'Différence de buts'),
('STANDING_TIP_GD', 'en', 'Goal difference'),
('STANDING_TIP_GD', 'es', 'Diferencia de goles'),

('STANDING_LBL_STANDINGS',   'fr', 'Classement'),
('STANDING_LBL_STANDINGS',   'en', 'Standings'),
('STANDING_LBL_STANDINGS',   'es', 'Clasificación'),

('STANDING_LBL_RANK',        'fr', '#'),
('STANDING_LBL_RANK',        'en', '#'),
('STANDING_LBL_RANK',        'es', '#'),

('STANDING_LBL_TEAM',        'fr', 'Équipe'),
('STANDING_LBL_TEAM',        'en', 'Team'),
('STANDING_LBL_TEAM',        'es', 'Equipo'),

('STANDING_LBL_PLAYED',      'fr', 'J'),
('STANDING_LBL_PLAYED',      'en', 'P'),
('STANDING_LBL_PLAYED',      'es', 'PJ'),

('STANDING_LBL_WON',         'fr', 'G'),
('STANDING_LBL_WON',         'en', 'W'),
('STANDING_LBL_WON',         'es', 'PG'),

('STANDING_LBL_DRAWN',       'fr', 'N'),
('STANDING_LBL_DRAWN',       'en', 'D'),
('STANDING_LBL_DRAWN',       'es', 'PE'),

('STANDING_LBL_LOST',        'fr', 'P'),
('STANDING_LBL_LOST',        'en', 'L'),
('STANDING_LBL_LOST',        'es', 'PP'),

('STANDING_LBL_GF',          'fr', 'BP'),
('STANDING_LBL_GF',          'en', 'GF'),
('STANDING_LBL_GF',          'es', 'GF'),

('STANDING_LBL_GA',          'fr', 'BC'),
('STANDING_LBL_GA',          'en', 'GA'),
('STANDING_LBL_GA',          'es', 'GC'),

('STANDING_LBL_GD',          'fr', 'Diff'),
('STANDING_LBL_GD',          'en', 'GD'),
('STANDING_LBL_GD',          'es', 'DG'),

('STANDING_LBL_PTS',         'fr', 'Pts'),
('STANDING_LBL_PTS',         'en', 'Pts'),
('STANDING_LBL_PTS',         'es', 'Pts'),

('STANDING_LBL_FORM',        'fr', 'Forme'),
('STANDING_LBL_FORM',        'en', 'Form'),
('STANDING_LBL_FORM',        'es', 'Forma'),

('STANDING_BTN_RECALCULATE', 'fr', 'Recalculer'),
('STANDING_BTN_RECALCULATE', 'en', 'Recalculate'),
('STANDING_BTN_RECALCULATE', 'es', 'Recalcular'),

('STANDING_BTN_EDIT',        'fr', 'Modifier le classement'),
('STANDING_BTN_EDIT',        'en', 'Edit standings'),
('STANDING_BTN_EDIT',        'es', 'Editar clasificación'),

('STANDING_MSG_RECALCULATED','fr', 'Classement recalculé avec succès.'),
('STANDING_MSG_RECALCULATED','en', 'Standings recalculated successfully.'),
('STANDING_MSG_RECALCULATED','es', 'Clasificación recalculada con éxito.'),

('STANDING_MSG_UPDATED',     'fr', 'Classement mis à jour.'),
('STANDING_MSG_UPDATED',     'en', 'Standings updated.'),
('STANDING_MSG_UPDATED',     'es', 'Clasificación actualizada.')

ON CONFLICT (text_code, lang_code) DO UPDATE
    SET text_label = EXCLUDED.text_label;


-- ============================================================
-- DONNÉES : catégories
-- ============================================================

INSERT INTO t_sport_category (code, text_code, family, standing_scale, category_order, status_id) VALUES
('senior_mixed',  'CATEGORY_SENIOR_MIXED',  'senior', 'A', 1, 1),
('senior_female', 'CATEGORY_SENIOR_FEMALE', 'senior', 'A', 2, 1),
('cadet',         'CATEGORY_CADET',         'youth',  'B', 3, 1),
('minime',        'CATEGORY_MINIME',        'youth',  'B', 4, 1),
('benjamin',      'CATEGORY_BENJAMIN',      'youth',  'B', 5, 1),
('poussin',       'CATEGORY_POUSSIN',       'youth',  'B', 6, 1)
ON CONFLICT (code) DO UPDATE SET
    text_code = EXCLUDED.text_code, family = EXCLUDED.family,
    standing_scale = EXCLUDED.standing_scale, category_order = EXCLUDED.category_order;

-- Ancienne base : « Senior » devient senior féminine ou mixte selon le genre ; les autres textes n'ont pas
-- d'équivalent (catégorie vide, à choisir). Exécuté une seule fois : la colonne est ensuite supprimée.
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_name = 't_sport_team' AND column_name = 'category'
    ) THEN
        EXECUTE $q$
            UPDATE t_sport_team t SET category_id = c.id
            FROM t_sport_category c
            WHERE t.category_id IS NULL AND LOWER(t.category) = 'senior'
              AND c.code = CASE WHEN t.gender = 'F' THEN 'senior_female' ELSE 'senior_mixed' END
        $q$;
        ALTER TABLE t_sport_team DROP COLUMN category;
    END IF;
END $$;


-- ============================================================
-- DONNÉES : rôles dans un match et types de statistique
-- ============================================================

INSERT INTO t_sport_match_role (code, category, text_code, role_order) VALUES
('player',        'team',    'MATCH_ROLE_PLAYER',        1),
('captain',       'team',    'MATCH_ROLE_CAPTAIN',       2),
('coach',         'team',    'MATCH_ROLE_COACH',         3),
('referee_chair', 'referee', 'MATCH_ROLE_REFEREE_CHAIR', 1),
('referee_zone',  'referee', 'MATCH_ROLE_REFEREE_ZONE',  2)
ON CONFLICT (code) DO UPDATE SET
    category = EXCLUDED.category, text_code = EXCLUDED.text_code, role_order = EXCLUDED.role_order;

INSERT INTO t_sport_stat_type (sport_id, code, text_code, category, points, type_order, status_id)
SELECT s.id, v.code, v.text_code, v.category, v.points, v.type_order, 1
FROM (VALUES
    ('horseball', 'goal',          'STAT_TYPE_GOAL',          'score', 1, 1),
    ('horseball', 'yellow_card',   'STAT_TYPE_YELLOW_CARD',   'card',  0, 2),
    ('horseball', 'red_card',      'STAT_TYPE_RED_CARD',      'card',  0, 3),
    -- Carton blanc : pour un cheval, rattaché à son cavalier (t_sport_match_player.horse_name).
    ('horseball', 'white_card',    'STAT_TYPE_WHITE_CARD',    'card',  0, 4)
) AS v(sport_code, code, text_code, category, points, type_order)
JOIN t_sport_sport s ON s.code = v.sport_code
ON CONFLICT (sport_id, code) DO UPDATE SET
    text_code = EXCLUDED.text_code, category = EXCLUDED.category,
    points = EXCLUDED.points, type_order = EXCLUDED.type_order;


-- ============================================================
-- SYNCHRONISATION DES SÉQUENCES
-- ============================================================

SELECT setval('t_sport_sport_id_seq', COALESCE((SELECT MAX(id) FROM t_sport_sport), 1));
SELECT setval('t_sport_season_id_seq', COALESCE((SELECT MAX(id) FROM t_sport_season), 1));
SELECT setval('t_sport_person_id_seq', COALESCE((SELECT MAX(id) FROM t_sport_person), 1));
SELECT setval('t_sport_club_id_seq', COALESCE((SELECT MAX(id) FROM t_sport_club), 1));
SELECT setval('t_sport_section_id_seq', COALESCE((SELECT MAX(id) FROM t_sport_section), 1));
SELECT setval('t_sport_team_id_seq', COALESCE((SELECT MAX(id) FROM t_sport_team), 1));
SELECT setval('t_sport_competition_id_seq', COALESCE((SELECT MAX(id) FROM t_sport_competition), 1));
SELECT setval('t_sport_competition_edition_id_seq', COALESCE((SELECT MAX(id) FROM t_sport_competition_edition), 1));
SELECT setval('t_sport_competition_phase_id_seq', COALESCE((SELECT MAX(id) FROM t_sport_competition_phase), 1));
SELECT setval('t_sport_competition_group_id_seq', COALESCE((SELECT MAX(id) FROM t_sport_competition_group), 1));
SELECT setval('t_sport_competition_round_id_seq', COALESCE((SELECT MAX(id) FROM t_sport_competition_round), 1));
SELECT setval('t_sport_competition_entry_id_seq', COALESCE((SELECT MAX(id) FROM t_sport_competition_entry), 1));
SELECT setval('t_sport_match_id_seq', COALESCE((SELECT MAX(id) FROM t_sport_match), 1));
SELECT setval('t_sport_standing_rule_id_seq', COALESCE((SELECT MAX(id) FROM t_sport_standing_rule), 1));
SELECT setval('t_sport_standing_id_seq', COALESCE((SELECT MAX(id) FROM t_sport_standing), 1));

-- ============================================================
-- DONNÉES : traductions manquantes (Sports, Saisons)
-- Traductions des clés déclarées sans texte (sans elles, la page afficherait le code de la clé)
-- ============================================================
INSERT INTO t_sport_text (text_code, lang_code, text_label) VALUES
('SPORT_CODE_LABEL',                  'fr', 'Code unique du sport'),
('SPORT_CODE_LABEL',                  'en', 'Unique sport code'),
('SPORT_CODE_LABEL',                  'es', 'Código único del deporte'),
('SPORT_CODE_HELP',                   'fr', 'Le code ne peut plus être modifié après la création.'),
('SPORT_CODE_HELP',                   'en', 'The code cannot be changed after creation.'),
('SPORT_CODE_HELP',                   'es', 'El código no se puede modificar después de la creación.'),
('SPORT_NAME_LABEL',                  'fr', 'Nom de la discipline'),
('SPORT_NAME_LABEL',                  'en', 'Discipline name'),
('SPORT_NAME_LABEL',                  'es', 'Nombre de la disciplina'),
('SPORT_DESCRIPTION_LABEL',           'fr', 'Description'),
('SPORT_DESCRIPTION_LABEL',           'en', 'Description'),
('SPORT_DESCRIPTION_LABEL',           'es', 'Descripción'),
('SPORT_ICON_LABEL',                  'fr', 'Classe d''icône Metro UI'),
('SPORT_ICON_LABEL',                  'en', 'Metro UI icon class'),
('SPORT_ICON_LABEL',                  'es', 'Clase de icono de Metro UI'),
('SPORT_ICON_HELP',                   'fr', 'Nom de classe d''icône Metro UI (mif-*).'),
('SPORT_ICON_HELP',                   'en', 'Metro UI icon class name (mif-*).'),
('SPORT_ICON_HELP',                   'es', 'Nombre de la clase de icono de Metro UI (mif-*).'),
('SPORT_STATUS_LABEL',                'fr', 'Statut'),
('SPORT_STATUS_LABEL',                'en', 'Status'),
('SPORT_STATUS_LABEL',                'es', 'Estado'),
('SPORT_DELETE_SPORT_CONFIRM',        'fr', 'Remettre ce sport en brouillon ? Seul l''administrateur le verra.'),
('SPORT_DELETE_SPORT_CONFIRM',        'en', 'Set this sport back to draft? Only the administrator will see it.'),
('SPORT_DELETE_SPORT_CONFIRM',        'es', '¿Volver a poner este deporte en borrador? Solo el administrador lo verá.'),
('SPORT_DELETE_SEASON_CONFIRM',       'fr', 'Remettre cette saison en brouillon ? Seul l''administrateur la verra.'),
('SPORT_DELETE_SEASON_CONFIRM',       'en', 'Set this season back to draft? Only the administrator will see it.'),
('SPORT_DELETE_SEASON_CONFIRM',       'es', '¿Volver a poner esta temporada en borrador? Solo el administrador la verá.'),
('SPORT_FORCE_DELETE_CONFIRM',        'fr', 'Voulez-vous vraiment supprimer définitivement cet élément ?'),
('SPORT_FORCE_DELETE_CONFIRM',        'en', 'Do you really want to permanently delete this item?'),
('SPORT_FORCE_DELETE_CONFIRM',        'es', '¿Realmente desea eliminar permanentemente este elemento?'),
('SPORT_ERR_CODE_EXISTS',             'fr', 'Un sport avec ce code existe déjà.'),
('SPORT_ERR_CODE_EXISTS',             'en', 'A sport with this code already exists.'),
('SPORT_ERR_CODE_EXISTS',             'es', 'Ya existe un deporte con este código.'),
('SPORT_ERR_MISSING_FIELDS',          'fr', 'Veuillez remplir tous les champs obligatoires (Code et Nom).'),
('SPORT_ERR_MISSING_FIELDS',          'en', 'Please fill in all required fields (Code and Name).'),
('SPORT_ERR_MISSING_FIELDS',          'es', 'Rellene todos los campos obligatorios (Código y Nombre).'),
('SPORT_MSG_SPORT_ADDED',             'fr', 'Sport ajouté avec succès.'),
('SPORT_MSG_SPORT_ADDED',             'en', 'Sport added successfully.'),
('SPORT_MSG_SPORT_ADDED',             'es', 'Deporte añadido con éxito.'),
('SPORT_MSG_SPORT_UPDATED',           'fr', 'Sport mis à jour avec succès.'),
('SPORT_MSG_SPORT_UPDATED',           'en', 'Sport updated successfully.'),
('SPORT_MSG_SPORT_UPDATED',           'es', 'Deporte actualizado con éxito.'),
('SPORT_MSG_SPORT_DELETED',           'fr', 'Sport supprimé.'),
('SPORT_MSG_SPORT_DELETED',           'en', 'Sport deleted.'),
('SPORT_MSG_SPORT_DELETED',           'es', 'Deporte eliminado.'),
('SPORT_SEASON_CODE_LABEL',           'fr', 'Code unique de la saison'),
('SPORT_SEASON_CODE_LABEL',           'en', 'Unique season code'),
('SPORT_SEASON_CODE_LABEL',           'es', 'Código único de la temporada'),
('SPORT_SEASON_CODE_HELP',            'fr', 'Le code ne peut plus être modifié après la création.'),
('SPORT_SEASON_CODE_HELP',            'en', 'The code cannot be changed after creation.'),
('SPORT_SEASON_CODE_HELP',            'es', 'El código no se puede modificar después de la creación.'),
('SPORT_SEASON_NAME_LABEL',           'fr', 'Nom de la saison'),
('SPORT_SEASON_NAME_LABEL',           'en', 'Season name'),
('SPORT_SEASON_NAME_LABEL',           'es', 'Nombre de la temporada'),
('SPORT_ERR_SEASON_CODE_EXISTS',      'fr', 'Une saison avec ce code existe déjà.'),
('SPORT_ERR_SEASON_CODE_EXISTS',      'en', 'A season with this code already exists.'),
('SPORT_ERR_SEASON_CODE_EXISTS',      'es', 'Ya existe una temporada con este código.'),
('SPORT_ERR_SEASON_MISSING_FIELDS',   'fr', 'Veuillez remplir tous les champs obligatoires (Code, Nom, Date de début, Date de fin).'),
('SPORT_ERR_SEASON_MISSING_FIELDS',   'en', 'Please fill in all required fields (Code, Name, Start date, End date).'),
('SPORT_ERR_SEASON_MISSING_FIELDS',   'es', 'Rellene todos los campos obligatorios (Código, Nombre, Fecha de inicio, Fecha de fin).'),
('SPORT_ERR_DATES_INVALID',           'fr', 'La date de début doit être antérieure à la date de fin.'),
('SPORT_ERR_DATES_INVALID',           'en', 'The start date must be before the end date.'),
('SPORT_ERR_DATES_INVALID',           'es', 'La fecha de inicio debe ser anterior a la fecha de fin.'),
('SPORT_MSG_SEASON_ADDED',            'fr', 'Saison ajoutée avec succès.'),
('SPORT_MSG_SEASON_ADDED',            'en', 'Season added successfully.'),
('SPORT_MSG_SEASON_ADDED',            'es', 'Temporada añadida con éxito.'),
('SPORT_MSG_SEASON_UPDATED',          'fr', 'Saison mise à jour avec succès.'),
('SPORT_MSG_SEASON_UPDATED',          'en', 'Season updated successfully.'),
('SPORT_MSG_SEASON_UPDATED',          'es', 'Temporada actualizada con éxito.'),
('SPORT_MSG_SEASON_DELETED',          'fr', 'Saison supprimée.'),
('SPORT_MSG_SEASON_DELETED',          'en', 'Season deleted.'),
('SPORT_MSG_SEASON_DELETED',          'es', 'Temporada eliminada.')
ON CONFLICT (text_code, lang_code) DO UPDATE
    SET text_label = EXCLUDED.text_label;

-- ============================================================
-- Nettoyage : clés de traduction inutilisées (aucune vue ni contrôleur ne les lit)
-- La suppression d'une clé supprime aussi ses traductions (ON DELETE CASCADE).
-- ============================================================
DELETE FROM t_sport_text_key WHERE text_code IN (
    'MATCH_BTN_DELETE', 'MATCH_BTN_EDIT',
    'SPORT_SEASON_ALL_SPORTS', 'SPORT_SEASON_CODE', 'SPORT_SEASON_NAME',
    'SPORT_SEASON_SPORT', 'SPORT_SEASON_SPORT_LABEL',
    'SPORT_INFO_PANEL'
);

-- ============================================================
-- Clés utilisées par le code mais jamais déclarées (point 6 quinquies).
-- Sans elles, la page afficherait le code de la clé.
-- ============================================================
INSERT INTO t_sport_text_key (text_code) VALUES
('COMPETITION_FORCE_DELETE_CONFIRM'),
('COMPETITION_EDITION_FORCE_DELETE_CONFIRM'),
('COMPETITION_ENTRY_MANAGE_TITLE'),
('COMPETITION_ENTRY_ERR_NO_TEAM'),
('COMPETITION_ENTRY_MSG_ADDED'),
('COMPETITION_ENTRY_MSG_REMOVED'),
('COMPETITION_ENTRY_MSG_UPDATED'),
('COMPETITION_GROUP_VIEW_TITLE'),
('COMPETITION_GROUP_ADD_TITLE'),
('COMPETITION_GROUP_ERR_MISSING'),
('COMPETITION_GROUP_MSG_ADDED'),
('COMPETITION_GROUP_MSG_UPDATED'),
('COMPETITION_GROUP_MSG_DELETED'),
('COMPETITION_PHASE_VIEW_TITLE'),
('COMPETITION_PHASE_ADD_TITLE'),
('COMPETITION_PHASE_ERR_MISSING'),
('COMPETITION_PHASE_MSG_ADDED'),
('COMPETITION_PHASE_MSG_UPDATED'),
('COMPETITION_PHASE_MSG_DELETED')
ON CONFLICT (text_code) DO NOTHING;

INSERT INTO t_sport_text (text_code, lang_code, text_label) VALUES
('COMPETITION_FORCE_DELETE_CONFIRM',           'fr', 'Voulez-vous vraiment supprimer définitivement cette compétition ?'),
('COMPETITION_FORCE_DELETE_CONFIRM',           'en', 'Do you really want to permanently delete this competition?'),
('COMPETITION_FORCE_DELETE_CONFIRM',           'es', '¿Realmente desea eliminar permanentemente esta competición?'),
('COMPETITION_EDITION_FORCE_DELETE_CONFIRM',   'fr', 'Voulez-vous vraiment supprimer définitivement cette édition ?'),
('COMPETITION_EDITION_FORCE_DELETE_CONFIRM',   'en', 'Do you really want to permanently delete this edition?'),
('COMPETITION_EDITION_FORCE_DELETE_CONFIRM',   'es', '¿Realmente desea eliminar permanentemente esta edición?'),
('COMPETITION_ENTRY_MANAGE_TITLE',             'fr', 'Inscriptions'),
('COMPETITION_ENTRY_MANAGE_TITLE',             'en', 'Entries'),
('COMPETITION_ENTRY_MANAGE_TITLE',             'es', 'Inscripciones'),
('COMPETITION_ENTRY_ERR_NO_TEAM',              'fr', 'Aucune équipe sélectionnée.'),
('COMPETITION_ENTRY_ERR_NO_TEAM',              'en', 'No team selected.'),
('COMPETITION_ENTRY_ERR_NO_TEAM',              'es', 'Ningún equipo seleccionado.'),
('COMPETITION_ENTRY_MSG_ADDED',                'fr', '%d équipe(s) inscrite(s).'),
('COMPETITION_ENTRY_MSG_ADDED',                'en', '%d team(s) entered.'),
('COMPETITION_ENTRY_MSG_ADDED',                'es', '%d equipo(s) inscrito(s).'),
('COMPETITION_ENTRY_MSG_REMOVED',              'fr', 'Équipe désinscrite.'),
('COMPETITION_ENTRY_MSG_REMOVED',              'en', 'Team withdrawn.'),
('COMPETITION_ENTRY_MSG_REMOVED',              'es', 'Equipo dado de baja.'),
('COMPETITION_ENTRY_MSG_UPDATED',              'fr', 'Inscription mise à jour.'),
('COMPETITION_ENTRY_MSG_UPDATED',              'en', 'Entry updated.'),
('COMPETITION_ENTRY_MSG_UPDATED',              'es', 'Inscripción actualizada.'),
('COMPETITION_GROUP_VIEW_TITLE',               'fr', 'Groupe'),
('COMPETITION_GROUP_VIEW_TITLE',               'en', 'Group'),
('COMPETITION_GROUP_VIEW_TITLE',               'es', 'Grupo'),
('COMPETITION_GROUP_ADD_TITLE',                'fr', 'Nouveau groupe'),
('COMPETITION_GROUP_ADD_TITLE',                'en', 'New group'),
('COMPETITION_GROUP_ADD_TITLE',                'es', 'Nuevo grupo'),
('COMPETITION_GROUP_ERR_MISSING',              'fr', 'Champs obligatoires manquants.'),
('COMPETITION_GROUP_ERR_MISSING',              'en', 'Required fields are missing.'),
('COMPETITION_GROUP_ERR_MISSING',              'es', 'Faltan campos obligatorios.'),
('COMPETITION_GROUP_MSG_ADDED',                'fr', 'Groupe créé.'),
('COMPETITION_GROUP_MSG_ADDED',                'en', 'Group created.'),
('COMPETITION_GROUP_MSG_ADDED',                'es', 'Grupo creado.'),
('COMPETITION_GROUP_MSG_UPDATED',              'fr', 'Groupe mis à jour.'),
('COMPETITION_GROUP_MSG_UPDATED',              'en', 'Group updated.'),
('COMPETITION_GROUP_MSG_UPDATED',              'es', 'Grupo actualizado.'),
('COMPETITION_GROUP_MSG_DELETED',              'fr', 'Groupe supprimé.'),
('COMPETITION_GROUP_MSG_DELETED',              'en', 'Group deleted.'),
('COMPETITION_GROUP_MSG_DELETED',              'es', 'Grupo eliminado.'),
('COMPETITION_PHASE_VIEW_TITLE',               'fr', 'Phase'),
('COMPETITION_PHASE_VIEW_TITLE',               'en', 'Phase'),
('COMPETITION_PHASE_VIEW_TITLE',               'es', 'Fase'),
('COMPETITION_PHASE_ADD_TITLE',                'fr', 'Nouvelle phase'),
('COMPETITION_PHASE_ADD_TITLE',                'en', 'New phase'),
('COMPETITION_PHASE_ADD_TITLE',                'es', 'Nueva fase'),
('COMPETITION_PHASE_ERR_MISSING',              'fr', 'Champs obligatoires manquants.'),
('COMPETITION_PHASE_ERR_MISSING',              'en', 'Required fields are missing.'),
('COMPETITION_PHASE_ERR_MISSING',              'es', 'Faltan campos obligatorios.'),
('COMPETITION_PHASE_MSG_ADDED',                'fr', 'Phase créée.'),
('COMPETITION_PHASE_MSG_ADDED',                'en', 'Phase created.'),
('COMPETITION_PHASE_MSG_ADDED',                'es', 'Fase creada.'),
('COMPETITION_PHASE_MSG_UPDATED',              'fr', 'Phase mise à jour.'),
('COMPETITION_PHASE_MSG_UPDATED',              'en', 'Phase updated.'),
('COMPETITION_PHASE_MSG_UPDATED',              'es', 'Fase actualizada.'),
('COMPETITION_PHASE_MSG_DELETED',              'fr', 'Phase supprimée.'),
('COMPETITION_PHASE_MSG_DELETED',              'en', 'Phase deleted.'),
('COMPETITION_PHASE_MSG_DELETED',              'es', 'Fase eliminada.')
ON CONFLICT (text_code, lang_code) DO UPDATE
    SET text_label = EXCLUDED.text_label;

-- Nettoyage : libellés Actif / Inactif remplacés par SYS_STATUS_VAL / SYS_STATUS_DRAFT (Core\Status).
DELETE FROM t_sport_text_key WHERE text_code IN ('SPORT_ACTIVE', 'SPORT_INACTIVE');
-- Pays d'une compétition remplacé par ses zones (t_sport_competition_zone).
DELETE FROM t_sport_text_key WHERE text_code = 'COMPETITION_COUNTRY';
-- Messages « remis en brouillon » remplacés par SYS_MSG_SET_DRAFT (message avec le nom de l'objet).
DELETE FROM t_sport_text_key WHERE text_code IN (
    'SPORT_MSG_SPORT_DEACTIVATED', 'SPORT_MSG_SEASON_DEACTIVATED', 'SPORT_MSG_PERSON_DEACTIVATED',
    'CLUB_MSG_DEACTIVATED', 'TEAM_MSG_DEACTIVATED', 'COMPETITION_MSG_DEACTIVATED',
    'COMPETITION_EDITION_MSG_DEACTIVATED', 'COMPETITION_PHASE_MSG_DEACTIVATED', 'COMPETITION_GROUP_MSG_DEACTIVATED'
);
-- Statuts propres aux clubs, équipes et compétitions (tables supprimées plus haut).
DELETE FROM t_sport_text_key WHERE text_code IN (
    'CLUB_STATUS_ACTIVE', 'CLUB_STATUS_PENDING', 'CLUB_STATUS_INACTIVE', 'CLUB_STATUS_DISSOLVED',
    'TEAM_STATUS_ACTIVE', 'TEAM_STATUS_INACTIVE', 'TEAM_STATUS_DISSOLVED',
    'COMPETITION_STATUS_ACTIVE', 'COMPETITION_STATUS_INACTIVE', 'COMPETITION_STATUS_ARCHIVED'
);
-- Statuts propres aux matchs (table supprimée plus haut) : joué = résultat renseigné.
DELETE FROM t_sport_text_key WHERE text_code IN (
    'MATCH_STATUS_SCHEDULED', 'MATCH_STATUS_IN_PROGRESS', 'MATCH_STATUS_PLAYED',
    'MATCH_STATUS_POSTPONED', 'MATCH_STATUS_CANCELLED', 'MATCH_STATUS_FORFEITED'
);
