-- ============================================================
-- RIL Sport : installation complète sur une base vierge
-- ============================================================
-- FICHIER GÉNÉRÉ par database/build_install.php : ne pas le modifier,
-- modifier les scripts des modules puis relancer le générateur.
--
-- La base (UTF-8) doit exister et être vide. Tout se fait dans une seule
-- transaction : en cas d'erreur, rien n'est installé.
-- Mise à jour d'une base existante : relancer les scripts des modules.
-- ============================================================

BEGIN;

SET LOCAL client_encoding = 'UTF8';

DO $$
BEGIN
    IF to_regclass('t_lang_lang') IS NOT NULL OR to_regclass('t_system_module') IS NOT NULL THEN
        RAISE EXCEPTION 'RIL Sport est déjà installé dans cette base : installation annulée, aucune donnée modifiée.';
    END IF;
END $$;

-- >>>>>>>>>> module/lang/database/lang.sql

-- ============================================================
-- Module : lang
-- ============================================================
-- Ordre d'exécution :
--   1. Schéma : t_lang_lang (table maître des langues du système)
--   2. Schéma : t_lang_text_key, t_lang_text
--   3. Données : t_lang_lang (langues initiales)
--   4. Données : t_lang_text_key, t_lang_text (traductions LANG_)
--
-- Note : Ce fichier doit être exécuté EN PREMIER.
--        Les autres modules (user, system) en dépendent via t_lang_lang.
-- ============================================================


-- ============================================================
-- SCHÉMA : t_lang_lang (langues disponibles dans le système)
-- ============================================================

CREATE TABLE IF NOT EXISTS t_lang_lang (
    lang_code   VARCHAR(5)  PRIMARY KEY,
    lang_name   VARCHAR(50) NOT NULL,
    lang_flag   VARCHAR(20) DEFAULT '',
    -- Statut commun (0 brouillon / 1 valide) : clé étrangère vers t_system_status ajoutée par system.sql
    status_id   INT         NOT NULL DEFAULT 0,
    created_at  TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    created_by  INT         DEFAULT NULL,
    modified_at TIMESTAMP   DEFAULT NULL,
    modified_by INT         DEFAULT NULL
);


-- ============================================================
-- SCHÉMA : traductions du module lang
-- ============================================================

CREATE TABLE IF NOT EXISTS t_lang_text_key (
    text_code VARCHAR(100) PRIMARY KEY
);

CREATE TABLE IF NOT EXISTS t_lang_text (
    text_code  VARCHAR(100) NOT NULL,
    lang_code  VARCHAR(5)   NOT NULL,
    text_label TEXT         NOT NULL,
    PRIMARY KEY (text_code, lang_code),
    FOREIGN KEY (text_code) REFERENCES t_lang_text_key(text_code) ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code)     ON DELETE CASCADE
);


-- ============================================================
-- SCHÉMA : métadonnées du module lang (point 6.10)
-- ============================================================

CREATE TABLE IF NOT EXISTS t_lang_object (
    id          SERIAL       PRIMARY KEY,
    module_id   INT          NOT NULL DEFAULT 1,
    code        VARCHAR(50)  NOT NULL,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_lang_object_module_code UNIQUE (module_id, code)
);

CREATE TABLE IF NOT EXISTS t_lang_object_i18n (
    object_id   INT          NOT NULL,
    lang_code   VARCHAR(5)   NOT NULL,
    name        VARCHAR(100) NOT NULL,
    description TEXT         DEFAULT NULL,
    PRIMARY KEY (object_id, lang_code),
    FOREIGN KEY (object_id) REFERENCES t_lang_object(id)    ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS t_lang_page (
    id          SERIAL       PRIMARY KEY,
    module_id   INT          NOT NULL DEFAULT 1,
    object_id   INT          DEFAULT NULL,
    code        VARCHAR(50)  NOT NULL,
    page_type   VARCHAR(20)  NOT NULL DEFAULT 'list',
    url_path    VARCHAR(255) NOT NULL,
    is_active   BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (object_id) REFERENCES t_lang_object(id) ON DELETE SET NULL,
    CONSTRAINT uk_lang_page_module_code UNIQUE (module_id, code)
);

CREATE TABLE IF NOT EXISTS t_lang_page_i18n (
    page_id     INT          NOT NULL,
    lang_code   VARCHAR(5)   NOT NULL,
    title       VARCHAR(100) NOT NULL,
    description TEXT         DEFAULT NULL,
    PRIMARY KEY (page_id, lang_code),
    FOREIGN KEY (page_id)   REFERENCES t_lang_page(id)    ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS t_lang_table (
    id          SERIAL       PRIMARY KEY,
    module_id   INT          NOT NULL DEFAULT 1,
    object_id   INT          DEFAULT NULL,
    table_name  VARCHAR(100) NOT NULL UNIQUE,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (object_id) REFERENCES t_lang_object(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS t_lang_table_i18n (
    table_id    INT          NOT NULL,
    lang_code   VARCHAR(5)   NOT NULL,
    description TEXT         NOT NULL,
    PRIMARY KEY (table_id, lang_code),
    FOREIGN KEY (table_id)  REFERENCES t_lang_table(id)   ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS t_lang_column (
    id               SERIAL       PRIMARY KEY,
    table_id         INT          NOT NULL,
    column_name      VARCHAR(100) NOT NULL,
    data_type        VARCHAR(50)  NOT NULL,
    is_nullable      BOOLEAN      NOT NULL DEFAULT TRUE,
    is_primary_key   BOOLEAN      NOT NULL DEFAULT FALSE,
    is_foreign_key   BOOLEAN      NOT NULL DEFAULT FALSE,
    fk_target_table  VARCHAR(100) DEFAULT NULL,
    fk_target_column VARCHAR(100) DEFAULT NULL,
    FOREIGN KEY (table_id) REFERENCES t_lang_table(id) ON DELETE CASCADE,
    CONSTRAINT uk_lang_column_table_col UNIQUE (table_id, column_name)
);

CREATE TABLE IF NOT EXISTS t_lang_column_i18n (
    column_id   INT          NOT NULL,
    lang_code   VARCHAR(5)   NOT NULL,
    label       VARCHAR(100) NOT NULL,
    description TEXT         DEFAULT NULL,
    PRIMARY KEY (column_id, lang_code),
    FOREIGN KEY (column_id) REFERENCES t_lang_column(id)  ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code) ON DELETE CASCADE
);


-- ============================================================
-- DONNÉES : langues initiales
-- ============================================================

-- Français publié ; anglais et espagnol en brouillon (statut conservé lors d'une ré-exécution).
INSERT INTO t_lang_lang (lang_code, lang_name, lang_flag, status_id) VALUES
('fr', 'Français', 'fi-fr', 1),
('en', 'English',  'fi-gb', 0),
('es', 'Español',  'fi-es', 0)
ON CONFLICT (lang_code) DO NOTHING;


-- ============================================================
-- DONNÉES : métadonnées du module lang
-- ============================================================

INSERT INTO t_lang_object (id, module_id, code) VALUES
(1, 1, 'lang')
ON CONFLICT (module_id, code) DO NOTHING;

INSERT INTO t_lang_object_i18n (object_id, lang_code, name) VALUES
(1, 'fr', 'Langue'), (1, 'en', 'Language'), (1, 'es', 'Idioma')
ON CONFLICT (object_id, lang_code) DO UPDATE SET
    name = EXCLUDED.name;

INSERT INTO t_lang_page (id, module_id, object_id, code, page_type, url_path) VALUES
(1, 1, 1, 'langs', 'list', '/lang/langs'),
(2, 1, 1, 'lang',  'form', '/lang/lang')
ON CONFLICT (module_id, code) DO UPDATE SET
    object_id = EXCLUDED.object_id,
    page_type = EXCLUDED.page_type,
    url_path  = EXCLUDED.url_path;

INSERT INTO t_lang_table (id, module_id, object_id, table_name) VALUES
(1, 1, 1, 't_lang_lang'),
(2, 1, 1, 't_lang_text_key'),
(3, 1, 1, 't_lang_text'),
(4, 1, 1, 't_lang_object'),
(5, 1, 1, 't_lang_object_i18n'),
(6, 1, 1, 't_lang_page'),
(7, 1, 1, 't_lang_page_i18n'),
(8, 1, 1, 't_lang_table'),
(9, 1, 1, 't_lang_table_i18n'),
(10, 1, 1, 't_lang_column'),
(11, 1, 1, 't_lang_column_i18n')
ON CONFLICT (table_name) DO UPDATE SET
    module_id = EXCLUDED.module_id,
    object_id = EXCLUDED.object_id;


-- ============================================================
-- DONNÉES : clés de traduction
-- ============================================================

INSERT INTO t_lang_text_key (text_code) VALUES
('LANG_LANGS_MGT'),
('LANG_ADD_LANG_BTN'),
('LANG_ADD_LANG_TITLE'),
('LANG_EDIT_LANG_TITLE'),
('LANG_ADD_NOTE'),
('LANG_CODE'),
('LANG_CODE_LABEL'),
('LANG_CODE_PH'),
('LANG_CODE_HELP'),
('LANG_NAME'),
('LANG_NAME_LABEL'),
('LANG_NAME_PH'),
('LANG_FLAG'),
('LANG_FLAG_LABEL'),
('LANG_FLAG_PH'),
('LANG_FLAG_HELP'),
('LANG_NO_FLAG'),
('LANG_STATUS'),
('LANG_UNKNOWN'),
('LANG_INFO_PANEL'),
('LANG_CREATED_AT'),
('LANG_CREATED_BY'),
('LANG_MODIFIED_AT'),
('LANG_MODIFIED_BY'),
('LANG_ERR_MISSING_LANG_FIELDS'),
('LANG_MSG_LANG_UPDATED'),
('LANG_MSG_LANG_ADDED'),
('LANG_ERR_DEACTIVATE_LANG'),
('LANG_SUCCESS_DELETE_LANG'),
('LANG_ERR_DELETE_LANG'),
('LANG_DELETE_LANG_CONFIRM'),
('LANG_FORCE_DELETE_LANG_CONFIRM'),
('LANG_ERR_ACTIVATE_LANG'),
('LANG_ACTIVATE_LANG_CONFIRM')
ON CONFLICT (text_code) DO NOTHING;


-- ============================================================
-- DONNÉES : traductions (fr / en / es)
-- ============================================================

INSERT INTO t_lang_text (text_code, lang_code, text_label) VALUES

('LANG_LANGS_MGT',               'fr', 'Langues'),
('LANG_LANGS_MGT',               'en', 'Languages'),
('LANG_LANGS_MGT',               'es', 'Idiomas'),

('LANG_ADD_LANG_BTN',            'fr', 'Ajouter une langue'),
('LANG_ADD_LANG_BTN',            'en', 'Add Language'),
('LANG_ADD_LANG_BTN',            'es', 'Añadir Idioma'),

('LANG_EDIT_LANG_TITLE',         'fr', 'Modifier la langue'),
('LANG_EDIT_LANG_TITLE',         'en', 'Edit Language'),
('LANG_EDIT_LANG_TITLE',         'es', 'Editar Idioma'),

('LANG_ADD_NOTE',                'fr', 'Les traductions pour cette nouvelle langue seront créées automatiquement (vides) pour tous les modules existants.'),
('LANG_ADD_NOTE',                'en', 'Translations for this new language will be automatically created (empty) for all existing modules.'),
('LANG_ADD_NOTE',                'es', 'Las traducciones para este nuevo idioma se crearán automáticamente (vacías) para todos los módulos existentes.'),

('LANG_CODE',                    'fr', 'Code'),
('LANG_CODE',                    'en', 'Code'),
('LANG_CODE',                    'es', 'Código'),

('LANG_CODE_LABEL',              'fr', 'Code de la langue'),
('LANG_CODE_LABEL',              'en', 'Language Code'),
('LANG_CODE_LABEL',              'es', 'Código de idioma'),

('LANG_CODE_PH',                 'fr', 'ex : fr, en, es'),
('LANG_CODE_PH',                 'en', 'e.g.: fr, en, es'),
('LANG_CODE_PH',                 'es', 'ej.: fr, en, es'),

('LANG_CODE_HELP',               'fr', 'Le code de la langue ne peut pas être modifié.'),
('LANG_CODE_HELP',               'en', 'The language code cannot be changed.'),
('LANG_CODE_HELP',               'es', 'El código de idioma no se puede cambiar.'),

('LANG_NAME',                    'fr', 'Nom'),
('LANG_NAME',                    'en', 'Name'),
('LANG_NAME',                    'es', 'Nombre'),

('LANG_NAME_LABEL',              'fr', 'Nom de la langue'),
('LANG_NAME_LABEL',              'en', 'Language Name'),
('LANG_NAME_LABEL',              'es', 'Nombre del idioma'),

('LANG_NAME_PH',                 'fr', 'ex : Français, English'),
('LANG_NAME_PH',                 'en', 'e.g.: French, English'),
('LANG_NAME_PH',                 'es', 'ej.: Francés, Inglés'),

('LANG_FLAG',                    'fr', 'Drapeau'),
('LANG_FLAG',                    'en', 'Flag'),
('LANG_FLAG',                    'es', 'Bandera'),

('LANG_FLAG_LABEL',              'fr', 'Classe du drapeau'),
('LANG_FLAG_LABEL',              'en', 'Flag CSS Class'),
('LANG_FLAG_LABEL',              'es', 'Clase CSS de la bandera'),

('LANG_FLAG_PH',                 'fr', 'ex : fi-fr, fi-gb'),
('LANG_FLAG_PH',                 'en', 'e.g.: fi-fr, fi-gb'),
('LANG_FLAG_PH',                 'es', 'ej.: fi-fr, fi-gb'),

('LANG_FLAG_HELP',               'fr', 'Classe CSS flag-icons (ex : fi-fr). Laisser vide si aucun drapeau.'),
('LANG_FLAG_HELP',               'en', 'flag-icons CSS class (e.g.: fi-fr). Leave empty for no flag.'),
('LANG_FLAG_HELP',               'es', 'Clase CSS flag-icons (ej.: fi-fr). Dejar vacío si no hay bandera.'),

('LANG_NO_FLAG',                 'fr', 'Aucun drapeau'),
('LANG_NO_FLAG',                 'en', 'No flag'),
('LANG_NO_FLAG',                 'es', 'Sin bandera'),

('LANG_STATUS',                  'fr', 'Statut'),
('LANG_STATUS',                  'en', 'Status'),
('LANG_STATUS',                  'es', 'Estado'),

('LANG_UNKNOWN',                 'fr', 'Inconnu'),
('LANG_UNKNOWN',                 'en', 'Unknown'),
('LANG_UNKNOWN',                 'es', 'Desconocido'),

('LANG_INFO_PANEL',              'fr', 'Audit'),
('LANG_INFO_PANEL',              'en', 'Audit'),
('LANG_INFO_PANEL',              'es', 'Auditoría'),

('LANG_CREATED_AT',              'fr', 'Créé le :'),
('LANG_CREATED_AT',              'en', 'Created at:'),
('LANG_CREATED_AT',              'es', 'Creado el:'),

('LANG_CREATED_BY',              'fr', 'Créé par :'),
('LANG_CREATED_BY',              'en', 'Created by:'),
('LANG_CREATED_BY',              'es', 'Creado por:'),

('LANG_MODIFIED_AT',             'fr', 'Modifié le :'),
('LANG_MODIFIED_AT',             'en', 'Modified at:'),
('LANG_MODIFIED_AT',             'es', 'Modificado el:'),

('LANG_MODIFIED_BY',             'fr', 'Modifié par :'),
('LANG_MODIFIED_BY',             'en', 'Modified by:'),
('LANG_MODIFIED_BY',             'es', 'Modificado por:'),

('LANG_ERR_MISSING_LANG_FIELDS', 'fr', 'Le code et le nom de la langue sont obligatoires.'),
('LANG_ERR_MISSING_LANG_FIELDS', 'en', 'The language code and name are required.'),
('LANG_ERR_MISSING_LANG_FIELDS', 'es', 'El código y el nombre del idioma son obligatorios.'),

('LANG_MSG_LANG_UPDATED',        'fr', 'Langue mise à jour avec succès.'),
('LANG_MSG_LANG_UPDATED',        'en', 'Language updated successfully.'),
('LANG_MSG_LANG_UPDATED',        'es', 'Idioma actualizado con éxito.'),

('LANG_MSG_LANG_ADDED',          'fr', 'Langue ajoutée avec succès.'),
('LANG_MSG_LANG_ADDED',          'en', 'Language added successfully.'),
('LANG_MSG_LANG_ADDED',          'es', 'Idioma añadido con éxito.'),


('LANG_ERR_DEACTIVATE_LANG',     'fr', 'Erreur lors de la désactivation de la langue : '),
('LANG_ERR_DEACTIVATE_LANG',     'en', 'Error deactivating the language: '),
('LANG_ERR_DEACTIVATE_LANG',     'es', 'Error al desactivar el idioma: '),

('LANG_SUCCESS_DELETE_LANG',     'fr', 'Langue supprimée définitivement.'),
('LANG_SUCCESS_DELETE_LANG',     'en', 'Language permanently deleted.'),
('LANG_SUCCESS_DELETE_LANG',     'es', 'Idioma eliminado permanentemente.'),

('LANG_ERR_DELETE_LANG',         'fr', 'Erreur lors de la suppression définitive de la langue : '),
('LANG_ERR_DELETE_LANG',         'en', 'Error permanently deleting the language: '),
('LANG_ERR_DELETE_LANG',         'es', 'Error al eliminar permanentemente el idioma: '),

('LANG_DELETE_LANG_CONFIRM',     'fr', 'Remettre cette langue en brouillon ? Elle ne sera plus proposée aux visiteurs.'),
('LANG_DELETE_LANG_CONFIRM',     'en', 'Set this language back to draft? It will no longer be offered to visitors.'),
('LANG_DELETE_LANG_CONFIRM',     'es', '¿Volver a poner este idioma en borrador? Ya no se ofrecerá a los visitantes.'),

('LANG_FORCE_DELETE_LANG_CONFIRM','fr', 'Êtes-vous sûr de vouloir supprimer définitivement cette langue ? Cette action est irréversible.'),
('LANG_FORCE_DELETE_LANG_CONFIRM','en', 'Are you sure you want to permanently delete this language? This action cannot be undone.'),
('LANG_FORCE_DELETE_LANG_CONFIRM','es', '¿Está seguro de que desea eliminar permanentemente este idioma? Esta acción es irreversible.'),


('LANG_ERR_ACTIVATE_LANG',        'fr', 'Erreur lors de la réactivation de la langue : '),
('LANG_ERR_ACTIVATE_LANG',        'en', 'Error reactivating the language: '),
('LANG_ERR_ACTIVATE_LANG',        'es', 'Error al reactivar el idioma: '),

('LANG_ACTIVATE_LANG_CONFIRM',    'fr', 'Publier cette langue ? Elle sera proposée aux visiteurs.'),
('LANG_ACTIVATE_LANG_CONFIRM',    'en', 'Publish this language? It will be offered to visitors.'),
('LANG_ACTIVATE_LANG_CONFIRM',    'es', '¿Publicar este idioma? Se ofrecerá a los visitantes.')

ON CONFLICT (text_code, lang_code) DO UPDATE
    SET text_label = EXCLUDED.text_label;

-- ============================================================
-- DONNÉES : traductions manquantes
-- Traductions des clés déclarées sans texte (sans elles, la page afficherait le code de la clé)
-- ============================================================
INSERT INTO t_lang_text (text_code, lang_code, text_label) VALUES
('LANG_ADD_LANG_TITLE',               'fr', 'Ajouter une langue'),
('LANG_ADD_LANG_TITLE',               'en', 'Add a language'),
('LANG_ADD_LANG_TITLE',               'es', 'Añadir un idioma')
ON CONFLICT (text_code, lang_code) DO UPDATE
    SET text_label = EXCLUDED.text_label;

-- Nettoyage : libellés de statut remplacés par SYS_STATUS_VAL / SYS_STATUS_DRAFT (Core\Status).
DELETE FROM t_lang_text_key WHERE text_code IN ('LANG_ACTIVE', 'LANG_DRAFT');
-- Remplacés par SYS_MSG_PUBLISHED / SYS_MSG_SET_DRAFT (message avec le nom de la langue).
DELETE FROM t_lang_text_key WHERE text_code IN ('LANG_SUCCESS_DEACTIVATE_LANG', 'LANG_SUCCESS_ACTIVATE_LANG');

-- >>>>>>>>>> module/system/database/system.sql

-- ============================================================
-- Module : system
-- ============================================================
-- Ordre d'exécution :
--   1. Schéma : t_system_module, t_system_module_i18n
--   2. Schéma : t_system_object, t_system_object_i18n
--   3. Schéma : t_system_page, t_system_page_i18n
--   4. Schéma : t_system_table, t_system_table_i18n
--   5. Schéma : t_system_column, t_system_column_i18n
--   6. Schéma : t_system_text_key, t_system_text (traductions UI fixes)
--   6b. Schéma : t_system_status (statut commun 0 / 1) + conversion de t_lang_lang
--   7. Données : métadonnées et leurs traductions i18n
--   8. Données : traductions UI fixes (SYS_)
--
-- Dépendances : lang.sql (t_lang_lang)
-- ============================================================


-- ============================================================
-- SCHÉMA : métadonnées système et traductions métier (_i18n)
-- ============================================================

-- 1. Modules
CREATE TABLE IF NOT EXISTS t_system_module (
    id          SERIAL       PRIMARY KEY,
    code        VARCHAR(50)  NOT NULL UNIQUE,
    is_active   BOOLEAN      NOT NULL DEFAULT TRUE,
    is_system   BOOLEAN      NOT NULL DEFAULT FALSE,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS t_system_module_i18n (
    module_id   INT          NOT NULL,
    lang_code   VARCHAR(5)   NOT NULL,
    name        VARCHAR(100) NOT NULL,
    description TEXT         DEFAULT NULL,
    PRIMARY KEY (module_id, lang_code),
    FOREIGN KEY (module_id) REFERENCES t_system_module(id) ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code)   ON DELETE CASCADE
);

-- 2. Objets métier
CREATE TABLE IF NOT EXISTS t_system_object (
    id          SERIAL       PRIMARY KEY,
    module_id   INT          NOT NULL,
    code        VARCHAR(50)  NOT NULL,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (module_id) REFERENCES t_system_module(id) ON DELETE CASCADE,
    CONSTRAINT uk_system_object_module_code UNIQUE (module_id, code)
);

CREATE TABLE IF NOT EXISTS t_system_object_i18n (
    object_id   INT          NOT NULL,
    lang_code   VARCHAR(5)   NOT NULL,
    name        VARCHAR(100) NOT NULL,
    description TEXT         DEFAULT NULL,
    PRIMARY KEY (object_id, lang_code),
    FOREIGN KEY (object_id) REFERENCES t_system_object(id) ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code)   ON DELETE CASCADE
);

-- 3. Pages / Routes
CREATE TABLE IF NOT EXISTS t_system_page (
    id          SERIAL       PRIMARY KEY,
    module_id   INT          NOT NULL,
    object_id   INT          DEFAULT NULL,
    code        VARCHAR(50)  NOT NULL,
    page_type   VARCHAR(20)  NOT NULL DEFAULT 'list',
    url_path    VARCHAR(255) NOT NULL,
    is_active   BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (module_id) REFERENCES t_system_module(id) ON DELETE CASCADE,
    FOREIGN KEY (object_id) REFERENCES t_system_object(id) ON DELETE SET NULL,
    CONSTRAINT uk_system_page_module_code UNIQUE (module_id, code)
);

CREATE TABLE IF NOT EXISTS t_system_page_i18n (
    page_id     INT          NOT NULL,
    lang_code   VARCHAR(5)   NOT NULL,
    title       VARCHAR(100) NOT NULL,
    description TEXT         DEFAULT NULL,
    PRIMARY KEY (page_id, lang_code),
    FOREIGN KEY (page_id)   REFERENCES t_system_page(id) ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code) ON DELETE CASCADE
);

-- 4. Tables BDD
CREATE TABLE IF NOT EXISTS t_system_table (
    id          SERIAL       PRIMARY KEY,
    module_id   INT          NOT NULL,
    object_id   INT          DEFAULT NULL,
    table_name  VARCHAR(100) NOT NULL UNIQUE,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (module_id) REFERENCES t_system_module(id) ON DELETE CASCADE,
    FOREIGN KEY (object_id) REFERENCES t_system_object(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS t_system_table_i18n (
    table_id    INT          NOT NULL,
    lang_code   VARCHAR(5)   NOT NULL,
    description TEXT         NOT NULL,
    PRIMARY KEY (table_id, lang_code),
    FOREIGN KEY (table_id)  REFERENCES t_system_table(id) ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code)  ON DELETE CASCADE
);

-- 5. Colonnes BDD
CREATE TABLE IF NOT EXISTS t_system_column (
    id               SERIAL       PRIMARY KEY,
    table_id         INT          NOT NULL,
    column_name      VARCHAR(100) NOT NULL,
    data_type        VARCHAR(50)  NOT NULL,
    is_nullable      BOOLEAN      NOT NULL DEFAULT TRUE,
    is_primary_key   BOOLEAN      NOT NULL DEFAULT FALSE,
    is_foreign_key   BOOLEAN      NOT NULL DEFAULT FALSE,
    fk_target_table  VARCHAR(100) DEFAULT NULL,
    fk_target_column VARCHAR(100) DEFAULT NULL,
    FOREIGN KEY (table_id) REFERENCES t_system_table(id) ON DELETE CASCADE,
    CONSTRAINT uk_system_column_table_col UNIQUE (table_id, column_name)
);

CREATE TABLE IF NOT EXISTS t_system_column_i18n (
    column_id   INT          NOT NULL,
    lang_code   VARCHAR(5)   NOT NULL,
    label       VARCHAR(100) NOT NULL,
    description TEXT         DEFAULT NULL,
    PRIMARY KEY (column_id, lang_code),
    FOREIGN KEY (column_id) REFERENCES t_system_column(id) ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code)   ON DELETE CASCADE
);


-- ============================================================
-- SCHÉMA : text (tables de traduction UI fixes du module system)
-- ============================================================

CREATE TABLE IF NOT EXISTS t_system_text_key (
    text_code VARCHAR(100) PRIMARY KEY
);

CREATE TABLE IF NOT EXISTS t_system_text (
    text_code  VARCHAR(100) NOT NULL,
    lang_code  VARCHAR(5)   NOT NULL,
    text_label TEXT         NOT NULL,
    PRIMARY KEY (text_code, lang_code),
    FOREIGN KEY (text_code) REFERENCES t_system_text_key(text_code) ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code)       ON DELETE CASCADE
);


-- ============================================================
-- SCHÉMA : t_system_status (statut commun à tous les objets)
--   0 = brouillon : visible par l'admin seul
--   1 = valide    : visible par tout le monde
-- Toutes les colonnes status_id des objets pointent vers cette table.
-- Côté PHP : constantes Core\Status::DRAFT et Core\Status::VAL.
-- ============================================================

CREATE TABLE IF NOT EXISTS t_system_status (
    id        INT          PRIMARY KEY,
    code      VARCHAR(20)  NOT NULL UNIQUE,
    text_code VARCHAR(100) NOT NULL
);

INSERT INTO t_system_status (id, code, text_code) VALUES
(0, 'DRAFT', 'SYS_STATUS_DRAFT'),
(1, 'VAL',   'SYS_STATUS_VAL')
ON CONFLICT (id) DO UPDATE SET
    code      = EXCLUDED.code,
    text_code = EXCLUDED.text_code;

-- t_lang_lang est créée par lang.sql, exécuté avant system.sql : sa clé étrangère est ajoutée ici.
-- t_lang_lang : conversion vers 0 / 1 (1 reste valide, toute autre valeur devient brouillon)
-- et clé étrangère vers t_system_status. Exécuté une seule fois : ignoré dès que fk_lang_lang_status existe.
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_lang_lang_status') THEN
        UPDATE t_lang_lang SET status_id = CASE WHEN status_id = 1 THEN 1 ELSE 0 END;
        ALTER TABLE t_lang_lang ALTER COLUMN status_id SET DEFAULT 0;
        ALTER TABLE t_lang_lang ADD CONSTRAINT fk_lang_lang_status
            FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT;
    END IF;
END $$;


-- ============================================================
-- DONNÉES : métadonnées et traductions métier (_i18n)
-- ============================================================

-- Modules
INSERT INTO t_system_module (id, code, is_active, is_system) VALUES
(1, 'lang',   TRUE, TRUE),
(2, 'system', TRUE, TRUE),
(3, 'user',   TRUE, TRUE),
(4, 'main',   TRUE, TRUE)
ON CONFLICT (code) DO UPDATE SET
    is_active = EXCLUDED.is_active,
    is_system = EXCLUDED.is_system;

INSERT INTO t_system_module_i18n (module_id, lang_code, name, description) VALUES
(1, 'fr', 'Langue',      'Gestion des langues et traductions'),
(1, 'en', 'Language',    'Language and translation management'),
(1, 'es', 'Idioma',      'Gestión de idiomas y traducciones'),

(2, 'fr', 'Système',     'Gestion système, métadonnées et logs'),
(2, 'en', 'System',      'System management, metadata and logs'),
(2, 'es', 'Sistema',     'Gestión de sistema, metadatos y registros'),

(3, 'fr', 'Utilisateur', 'Gestion des utilisateurs et des rôles'),
(3, 'en', 'User',        'User and role management'),
(3, 'es', 'Usuario',     'Gestión de usuarios y roles'),

(4, 'fr', 'Main',        'Module principal applicatif'),
(4, 'en', 'Main',        'Main application module'),
(4, 'es', 'Main',        'Módulo principal de la aplicación')
ON CONFLICT (module_id, lang_code) DO UPDATE SET
    name        = EXCLUDED.name,
    description = EXCLUDED.description;

-- Objets métier (module system)
INSERT INTO t_system_object (id, module_id, code) VALUES
(2, 2, 'module'),
(3, 2, 'object'),
(4, 2, 'page'),
(5, 2, 'table'),
(6, 2, 'column')
ON CONFLICT (module_id, code) DO NOTHING;

INSERT INTO t_system_object_i18n (object_id, lang_code, name) VALUES
(2, 'fr', 'Module'),     (2, 'en', 'Module'),    (2, 'es', 'Módulo'),
(3, 'fr', 'Objet'),      (3, 'en', 'Object'),    (3, 'es', 'Objeto'),
(4, 'fr', 'Page'),       (4, 'en', 'Page'),      (4, 'es', 'Página'),
(5, 'fr', 'Table BDD'),  (5, 'en', 'DB Table'),  (5, 'es', 'Tabla BD'),
(6, 'fr', 'Colonne BDD'),(6, 'en', 'DB Column'), (6, 'es', 'Columna BD')
ON CONFLICT (object_id, lang_code) DO UPDATE SET
    name = EXCLUDED.name;

-- Pages / Routes (module system)
INSERT INTO t_system_page (id, module_id, object_id, code, page_type, url_path) VALUES
(3, 2, 2, 'modules', 'list',   '/system/modules'),
(4, 2, 2, 'module',  'form',   '/system/module'),
(5, 2, 3, 'objects', 'list',   '/system/objects'),
(6, 2, 3, 'object',  'form',   '/system/object'),
(7, 2, 4, 'pages',   'list',   '/system/pages'),
(8, 2, 4, 'page',    'form',   '/system/page'),
(9, 2, 5, 'tables',  'list',   '/system/tables'),
(10, 2, 5, 'table',  'form',   '/system/table'),
(11, 2, 6, 'columns','list',   '/system/columns'),
(12, 2, 6, 'column', 'form',   '/system/column')
ON CONFLICT (module_id, code) DO UPDATE SET
    object_id = EXCLUDED.object_id,
    page_type = EXCLUDED.page_type,
    url_path  = EXCLUDED.url_path;

-- Tables BDD (module system)
INSERT INTO t_system_table (id, module_id, object_id, table_name) VALUES
(4, 2, 2, 't_system_module'),
(5, 2, 3, 't_system_object'),
(6, 2, 4, 't_system_page'),
(7, 2, 5, 't_system_table'),
(8, 2, 6, 't_system_column'),
(9, 2, NULL, 't_system_text_key'),
(10, 2, NULL, 't_system_text')
ON CONFLICT (table_name) DO UPDATE SET
    module_id = EXCLUDED.module_id,
    object_id = EXCLUDED.object_id;


-- ============================================================
-- DONNÉES : traductions UI fixes (SYS_)
-- ============================================================

INSERT INTO t_system_text_key (text_code) VALUES
('SYS_HOME'), ('SYS_LOGIN'), ('SYS_REGISTER'), ('SYS_LOGOUT'), ('SYS_MVC_DESC'),
('SYS_LOGGED_IN_AS'), ('SYS_ROLE_LABEL'), ('SYS_NOT_LOGGED_IN'), ('SYS_MORE_FEATURES'),
('SYS_MY_PROFILE'), ('SYS_COPYRIGHT'), ('SYS_ERR_INVALID_MODEL_FORMAT'),
('SYS_ERR_VIEW_NOT_FOUND'), ('SYS_ERR_CONTROLLER_NOT_FOUND'), ('SYS_BTN_EDIT'),
('SYS_BTN_DISABLE'), ('SYS_BTN_DELETE'), ('SYS_MENU'),
('SYS_MODULE_TITLE'), ('SYS_OBJECT_TITLE'), ('SYS_PAGE_TITLE'), ('SYS_TABLE_TITLE'), ('SYS_COLUMN_TITLE'),
('SYS_BTN_ADD'), ('SYS_BTN_ACTIVATE'), ('SYS_MSG_PUBLISHED'), ('SYS_MSG_SET_DRAFT'), ('SYS_SEARCH_PLACEHOLDER'),
('SYS_COL_CODE'), ('SYS_COL_NAME'), ('SYS_COL_STATUS'), ('SYS_COL_ACTIONS'),
('SYS_CONFIRM_ACTIVATE'), ('SYS_CONFIRM_DISABLE'), ('SYS_CONFIRM_DELETE'),
('SYS_ERR_CSRF'),
('SYS_ERR_ADMIN_ONLY'), ('SYS_ERR_LOGIN_REQUIRED'), ('SYS_ERR_REGISTRATION_CLOSED'),
('SYS_ERR_TITLE'), ('SYS_ERR_TITLE_403'), ('SYS_ERR_TITLE_404'),
('SYS_STATUS_DRAFT'), ('SYS_STATUS_VAL')
ON CONFLICT (text_code) DO NOTHING;

INSERT INTO t_system_text (text_code, lang_code, text_label) VALUES

('SYS_HOME',                    'fr', 'Accueil'),
('SYS_HOME',                    'en', 'Home'),
('SYS_HOME',                    'es', 'Inicio'),
('SYS_LOGIN',                   'fr', 'Connexion'),
('SYS_LOGIN',                   'en', 'Login'),
('SYS_LOGIN',                   'es', 'Iniciar sesión'),
('SYS_REGISTER',                'fr', 'Inscription'),
('SYS_REGISTER',                'en', 'Register'),
('SYS_REGISTER',                'es', 'Registro'),
('SYS_LOGOUT',                  'fr', 'Déconnexion'),
('SYS_LOGOUT',                  'en', 'Logout'),
('SYS_LOGOUT',                  'es', 'Cerrar sesión'),
('SYS_MENU',                    'fr', 'Menu'),
('SYS_MENU',                    'en', 'Menu'),
('SYS_MENU',                    'es', 'Menú'),
('SYS_MVC_DESC',                'fr', 'Ce projet utilise désormais une architecture propre et moderne : le Modèle-Vue-Contrôleur (MVC).'),
('SYS_MVC_DESC',                'en', 'This project now uses a clean and modern architecture: Model-View-Controller (MVC).'),
('SYS_MVC_DESC',                'es', 'Este proyecto ahora utiliza una arquitectura limpia y moderna: Modelo-Vista-Controlador (MVC).'),
('SYS_LOGGED_IN_AS',            'fr', 'Vous êtes connecté en tant que'),
('SYS_LOGGED_IN_AS',            'en', 'You are logged in as'),
('SYS_LOGGED_IN_AS',            'es', 'Has iniciado sesión como'),
('SYS_ROLE_LABEL',              'fr', 'Rôle'),
('SYS_ROLE_LABEL',              'en', 'Role'),
('SYS_ROLE_LABEL',              'es', 'Rol'),
('SYS_NOT_LOGGED_IN',           'fr', 'Vous n''êtes pas connecté.'),
('SYS_NOT_LOGGED_IN',           'en', 'You are not logged in.'),
('SYS_NOT_LOGGED_IN',           'es', 'No has iniciado sesión.'),
('SYS_MORE_FEATURES',           'fr', 'pour accéder à plus de fonctionnalités.'),
('SYS_MORE_FEATURES',           'en', 'to access more features.'),
('SYS_MORE_FEATURES',           'es', 'para acceder a más funciones.'),
('SYS_MY_PROFILE',              'fr', 'Mon Profil'),
('SYS_MY_PROFILE',              'en', 'My Profile'),
('SYS_MY_PROFILE',              'es', 'Mi Perfil'),
('SYS_COPYRIGHT',               'fr', 'Tous droits réservés.'),
('SYS_COPYRIGHT',               'en', 'All rights reserved.'),
('SYS_COPYRIGHT',               'es', 'Todos los derechos reservados.'),
('SYS_ERR_INVALID_MODEL_FORMAT','fr', 'Format de modèle invalide. Utilisez "module/ModelName"'),
('SYS_ERR_INVALID_MODEL_FORMAT','en', 'Invalid model format. Use "module/ModelName"'),
('SYS_ERR_INVALID_MODEL_FORMAT','es', 'Formato de modelo no válido. Utilice "module/ModelName"'),
('SYS_ERR_VIEW_NOT_FOUND',      'fr', 'La vue n''existe pas : '),
('SYS_ERR_VIEW_NOT_FOUND',      'en', 'View does not exist: '),
('SYS_ERR_VIEW_NOT_FOUND',      'es', 'La vista no existe: '),
('SYS_ERR_CONTROLLER_NOT_FOUND','fr', 'Le contrôleur %s est introuvable.'),
('SYS_ERR_CONTROLLER_NOT_FOUND','en', 'The controller %s was not found.'),
('SYS_ERR_CONTROLLER_NOT_FOUND','es', 'El controlador %s no se encontró.'),
('SYS_BTN_EDIT',                'fr', 'Modifier'),
('SYS_BTN_EDIT',                'en', 'Edit'),
('SYS_BTN_EDIT',                'es', 'Editar'),
('SYS_BTN_DISABLE',             'fr', 'Mettre en brouillon'),
('SYS_BTN_DISABLE',             'en', 'Set to draft'),
('SYS_BTN_DISABLE',             'es', 'Pasar a borrador'),
('SYS_BTN_DELETE',              'fr', 'Supprimer'),
('SYS_BTN_DELETE',              'en', 'Delete'),
('SYS_BTN_DELETE',              'es', 'Eliminar'),
('SYS_MODULE_TITLE',            'fr', 'Gestion des Modules'),
('SYS_MODULE_TITLE',            'en', 'Module Management'),
('SYS_MODULE_TITLE',            'es', 'Gestión de Módulos'),
('SYS_OBJECT_TITLE',            'fr', 'Gestion des Objets'),
('SYS_OBJECT_TITLE',            'en', 'Object Management'),
('SYS_OBJECT_TITLE',            'es', 'Gestión de Objetos'),
('SYS_PAGE_TITLE',              'fr', 'Gestion des Pages'),
('SYS_PAGE_TITLE',              'en', 'Page Management'),
('SYS_PAGE_TITLE',              'es', 'Gestión de Páginas'),
('SYS_TABLE_TITLE',             'fr', 'Gestion des Tables'),
('SYS_TABLE_TITLE',             'en', 'Table Management'),
('SYS_TABLE_TITLE',             'es', 'Gestión de Tablas'),
('SYS_COLUMN_TITLE',            'fr', 'Gestion des Colonnes'),
('SYS_COLUMN_TITLE',            'en', 'Column Management'),
('SYS_COLUMN_TITLE',            'es', 'Gestión de Columnas'),
('SYS_BTN_ADD',                 'fr', 'Ajouter'),
('SYS_BTN_ADD',                 'en', 'Add'),
('SYS_BTN_ADD',                 'es', 'Añadir'),
('SYS_BTN_ACTIVATE',            'fr', 'Publier'),
('SYS_BTN_ACTIVATE',            'en', 'Publish'),
('SYS_BTN_ACTIVATE',            'es', 'Publicar'),
('SYS_MSG_PUBLISHED',           'fr', '%s publié.'),
('SYS_MSG_PUBLISHED',           'en', '%s published.'),
('SYS_MSG_PUBLISHED',           'es', '%s publicado.'),
('SYS_MSG_SET_DRAFT',           'fr', '%s mis en brouillon.'),
('SYS_MSG_SET_DRAFT',           'en', '%s set to draft.'),
('SYS_MSG_SET_DRAFT',           'es', '%s pasado a borrador.'),
('SYS_SEARCH_PLACEHOLDER',      'fr', 'Rechercher...'),
('SYS_SEARCH_PLACEHOLDER',      'en', 'Search...'),
('SYS_SEARCH_PLACEHOLDER',      'es', 'Buscar...'),
('SYS_COL_CODE',                'fr', 'Code'),
('SYS_COL_CODE',                'en', 'Code'),
('SYS_COL_CODE',                'es', 'Código'),
('SYS_COL_NAME',                'fr', 'Nom'),
('SYS_COL_NAME',                'en', 'Name'),
('SYS_COL_NAME',                'es', 'Nombre'),
('SYS_COL_STATUS',              'fr', 'Statut'),
('SYS_COL_STATUS',              'en', 'Status'),
('SYS_COL_STATUS',              'es', 'Estado'),
('SYS_COL_ACTIONS',             'fr', 'Actions'),
('SYS_COL_ACTIONS',             'en', 'Actions'),
('SYS_COL_ACTIONS',             'es', 'Acciones'),
('SYS_CONFIRM_ACTIVATE',        'fr', 'Publier cet élément ? Il sera visible par tout le monde.'),
('SYS_CONFIRM_ACTIVATE',        'en', 'Publish this item? It will be visible to everyone.'),
('SYS_CONFIRM_ACTIVATE',        'es', '¿Publicar este elemento? Será visible para todos.'),
('SYS_CONFIRM_DISABLE',         'fr', 'Remettre cet élément en brouillon ? Seul l''administrateur le verra.'),
('SYS_CONFIRM_DISABLE',         'en', 'Set this item back to draft? Only the administrator will see it.'),
('SYS_CONFIRM_DISABLE',         'es', '¿Volver a poner este elemento en borrador? Solo el administrador lo verá.'),
('SYS_CONFIRM_DELETE',          'fr', 'Voulez-vous vraiment supprimer définitivement cet élément ?'),
('SYS_CONFIRM_DELETE',          'en', 'Do you really want to permanently delete this item?'),
('SYS_CONFIRM_DELETE',          'es', '¿Realmente desea eliminar permanentemente este elemento?'),
('SYS_ERR_CSRF',                'fr', 'Requête refusée : jeton de sécurité invalide ou expiré. Rechargez la page et réessayez.'),
('SYS_ERR_CSRF',                'en', 'Request rejected: invalid or expired security token. Reload the page and try again.'),
('SYS_ERR_CSRF',                'es', 'Solicitud rechazada: token de seguridad no válido o caducado. Recargue la página e inténtelo de nuevo.'),
('SYS_ERR_ADMIN_ONLY',           'fr', 'Accès réservé à l''administrateur.'),
('SYS_ERR_ADMIN_ONLY',           'en', 'Access restricted to the administrator.'),
('SYS_ERR_ADMIN_ONLY',           'es', 'Acceso reservado al administrador.'),
('SYS_ERR_LOGIN_REQUIRED',       'fr', 'Veuillez vous connecter.'),
('SYS_ERR_LOGIN_REQUIRED',       'en', 'Please log in.'),
('SYS_ERR_LOGIN_REQUIRED',       'es', 'Por favor, inicie sesión.'),
('SYS_ERR_REGISTRATION_CLOSED',  'fr', 'Les inscriptions sont fermées.'),
('SYS_ERR_REGISTRATION_CLOSED',  'en', 'Registration is closed.'),
('SYS_ERR_REGISTRATION_CLOSED',  'es', 'Las inscripciones están cerradas.'),
('SYS_ERR_TITLE',                'fr', 'Erreur'),
('SYS_ERR_TITLE',                'en', 'Error'),
('SYS_ERR_TITLE',                'es', 'Error'),
('SYS_ERR_TITLE_403',            'fr', 'Accès refusé'),
('SYS_ERR_TITLE_403',            'en', 'Access denied'),
('SYS_ERR_TITLE_403',            'es', 'Acceso denegado'),
('SYS_ERR_TITLE_404',            'fr', 'Page introuvable'),
('SYS_ERR_TITLE_404',            'en', 'Page not found'),
('SYS_ERR_TITLE_404',            'es', 'Página no encontrada'),
('SYS_STATUS_DRAFT',             'fr', 'Brouillon'),
('SYS_STATUS_DRAFT',             'en', 'Draft'),
('SYS_STATUS_DRAFT',             'es', 'Borrador'),
('SYS_STATUS_VAL',               'fr', 'Valide'),
('SYS_STATUS_VAL',               'en', 'Valid'),
('SYS_STATUS_VAL',               'es', 'Válido')

ON CONFLICT (text_code, lang_code) DO UPDATE
    SET text_label = EXCLUDED.text_label;

-- ============================================================
-- Clés utilisées par le code mais jamais déclarées (point 6 quinquies).
-- Sans elles, la page afficherait le code de la clé.
-- ============================================================
INSERT INTO t_system_text_key (text_code) VALUES
('SYS_ACCOUNT'),
('SYS_ADMINISTRATION'),
('SYS_NAV_SYSTEM'),
('SYS_ADD_TITLE'),
('SYS_EDIT_TITLE'),
('SYS_BTN_BACK'),
('SYS_BTN_CANCEL'),
('SYS_BTN_SAVE'),
('SYS_BTN_UPDATE'),
('SYS_BTN_FILTER'),
('SYS_BTN_RESET'),
('SYS_FILTERS'),
('SYS_INFOS'),
('SYS_SORT_BY'),
('SYS_SORT_REVERSE'),
('SYS_SEARCH'),
('SYS_COL_ICON'),
('SYS_COL_LOGO'),
('SYS_AUDIT_PANEL'),
('SYS_CREATED_AT'),
('SYS_CREATED_BY'),
('SYS_MODIFIED_AT'),
('SYS_MODIFIED_BY')
ON CONFLICT (text_code) DO NOTHING;

INSERT INTO t_system_text (text_code, lang_code, text_label) VALUES
('SYS_ACCOUNT',          'fr', 'Mon compte'),
('SYS_ACCOUNT',          'en', 'My account'),
('SYS_ACCOUNT',          'es', 'Mi cuenta'),
('SYS_ADMINISTRATION',   'fr', 'Administration'),
('SYS_ADMINISTRATION',   'en', 'Administration'),
('SYS_ADMINISTRATION',   'es', 'Administración'),
('SYS_NAV_SYSTEM',       'fr', 'Système'),
('SYS_NAV_SYSTEM',       'en', 'System'),
('SYS_NAV_SYSTEM',       'es', 'Sistema'),
('SYS_ADD_TITLE',        'fr', 'Ajouter'),
('SYS_ADD_TITLE',        'en', 'Add'),
('SYS_ADD_TITLE',        'es', 'Añadir'),
('SYS_EDIT_TITLE',       'fr', 'Modifier'),
('SYS_EDIT_TITLE',       'en', 'Edit'),
('SYS_EDIT_TITLE',       'es', 'Modificar'),
('SYS_BTN_BACK',         'fr', 'Retour'),
('SYS_BTN_BACK',         'en', 'Back'),
('SYS_BTN_BACK',         'es', 'Volver'),
('SYS_BTN_CANCEL',       'fr', 'Annuler'),
('SYS_BTN_CANCEL',       'en', 'Cancel'),
('SYS_BTN_CANCEL',       'es', 'Cancelar'),
('SYS_BTN_SAVE',         'fr', 'Enregistrer'),
('SYS_BTN_SAVE',         'en', 'Save'),
('SYS_BTN_SAVE',         'es', 'Guardar'),
('SYS_BTN_UPDATE',       'fr', 'Mettre à jour'),
('SYS_BTN_UPDATE',       'en', 'Update'),
('SYS_BTN_UPDATE',       'es', 'Actualizar'),
('SYS_BTN_FILTER',       'fr', 'Filtrer'),
('SYS_BTN_FILTER',       'en', 'Filter'),
('SYS_BTN_FILTER',       'es', 'Filtrar'),
('SYS_BTN_RESET',        'fr', 'Réinitialiser'),
('SYS_BTN_RESET',        'en', 'Reset'),
('SYS_BTN_RESET',        'es', 'Restablecer'),
('SYS_FILTERS',          'fr', 'Filtres'),
('SYS_FILTERS',          'en', 'Filters'),
('SYS_FILTERS',          'es', 'Filtros'),
('SYS_SORT_BY',          'fr', 'Trier par'),
('SYS_SORT_BY',          'en', 'Sort by'),
('SYS_SORT_BY',          'es', 'Ordenar por'),
('SYS_SORT_REVERSE',     'fr', 'Inverser l''ordre'),
('SYS_SORT_REVERSE',     'en', 'Reverse order'),
('SYS_SORT_REVERSE',     'es', 'Invertir el orden'),
('SYS_INFOS',            'fr', 'Infos'),
('SYS_INFOS',            'en', 'Info'),
('SYS_INFOS',            'es', 'Info'),
('SYS_SEARCH',           'fr', 'Recherche'),
('SYS_SEARCH',           'en', 'Search'),
('SYS_SEARCH',           'es', 'Búsqueda'),
('SYS_COL_ICON',         'fr', 'Icône'),
('SYS_COL_ICON',         'en', 'Icon'),
('SYS_COL_ICON',         'es', 'Icono'),
('SYS_COL_LOGO',         'fr', 'Logo'),
('SYS_COL_LOGO',         'en', 'Logo'),
('SYS_COL_LOGO',         'es', 'Logotipo'),
('SYS_AUDIT_PANEL',      'fr', 'Audit'),
('SYS_AUDIT_PANEL',      'en', 'Audit'),
('SYS_AUDIT_PANEL',      'es', 'Auditoría'),
('SYS_CREATED_AT',       'fr', 'Créé le'),
('SYS_CREATED_AT',       'en', 'Created on'),
('SYS_CREATED_AT',       'es', 'Creado el'),
('SYS_CREATED_BY',       'fr', 'Créé par'),
('SYS_CREATED_BY',       'en', 'Created by'),
('SYS_CREATED_BY',       'es', 'Creado por'),
('SYS_MODIFIED_AT',      'fr', 'Modifié le'),
('SYS_MODIFIED_AT',      'en', 'Modified on'),
('SYS_MODIFIED_AT',      'es', 'Modificado el'),
('SYS_MODIFIED_BY',      'fr', 'Modifié par'),
('SYS_MODIFIED_BY',      'en', 'Modified by'),
('SYS_MODIFIED_BY',      'es', 'Modificado por')
ON CONFLICT (text_code, lang_code) DO UPDATE
    SET text_label = EXCLUDED.text_label;

-- Nettoyage : libellés Actif / Inactif remplacés par SYS_STATUS_VAL / SYS_STATUS_DRAFT (Core\Status).
-- La suppression d'une clé supprime aussi ses traductions (ON DELETE CASCADE).
DELETE FROM t_system_text_key WHERE text_code IN ('SYS_ACTIVE', 'SYS_INACTIVE');
-- Remplacé par SYS_MSG_PUBLISHED (message avec le nom de l'objet).
DELETE FROM t_system_text_key WHERE text_code IN ('SYS_MSG_ACTIVATED');

-- >>>>>>>>>> module/user/database/user.sql

-- ============================================================
-- Module : user
-- ============================================================
-- Ordre d'exécution :
--   1. Schéma : t_user_role, t_user_user, t_user_user_role (+ migration du statut vers t_system_status)
--   2. Schéma : t_user_text_key, t_user_text
--   3. Données : t_user_role
--   4. Données : t_user_user (admin par défaut), t_user_user_role
--   5. Données : t_user_text_key, t_user_text (traductions)
--
-- Dépendances : lang.sql (t_lang_lang), system.sql (t_system_status)
-- ============================================================


-- ============================================================
-- SCHÉMA : user (tables métier)
-- ============================================================

CREATE TABLE IF NOT EXISTS t_user_role (
    role_id    VARCHAR(50)  PRIMARY KEY,
    text_code  VARCHAR(100) NOT NULL,
    badge_code VARCHAR(50)  NOT NULL
);

CREATE TABLE IF NOT EXISTS t_user_user (
    id            SERIAL       PRIMARY KEY,
    username      VARCHAR(50)  NOT NULL UNIQUE,
    email         VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    nom           VARCHAR(100) DEFAULT NULL,
    prenom        VARCHAR(100) DEFAULT NULL,
    status_id     INT          NOT NULL DEFAULT 0,
    created_at    TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    created_by    INT          DEFAULT NULL,
    modified_at   TIMESTAMP    DEFAULT NULL,
    modified_by   INT          DEFAULT NULL,
    CONSTRAINT fk_user_user_status FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT,
    FOREIGN KEY (created_by)  REFERENCES t_user_user(id)        ON DELETE SET NULL,
    FOREIGN KEY (modified_by) REFERENCES t_user_user(id)        ON DELETE SET NULL
);

-- t_user_user : conversion vers 0 / 1 (1 reste valide, toute autre valeur devient brouillon) : un utilisateur en brouillon ne peut pas se connecter
-- et clé étrangère vers t_system_status. Exécuté une seule fois : ignoré dès que fk_user_user_status existe.
DO $$
DECLARE
    c RECORD;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_user_user_status') THEN
        -- Ancienne clé étrangère vers t_user_user_status (nom généré par PostgreSQL)
        FOR c IN
            SELECT conname FROM pg_constraint
            WHERE conrelid = 't_user_user'::regclass AND contype = 'f'
              AND confrelid = to_regclass('t_user_user_status')
        LOOP
            EXECUTE format('ALTER TABLE t_user_user DROP CONSTRAINT %I', c.conname);
        END LOOP;
        UPDATE t_user_user SET status_id = CASE WHEN status_id = 1 THEN 1 ELSE 0 END;
        ALTER TABLE t_user_user ALTER COLUMN status_id SET DEFAULT 0;
        ALTER TABLE t_user_user ADD CONSTRAINT fk_user_user_status
            FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT;
    END IF;
END $$;

-- Ancienne table des statuts utilisateur, remplacée par t_system_status
DROP TABLE IF EXISTS t_user_user_status;

CREATE TABLE IF NOT EXISTS t_user_user_role (
    user_id INT         NOT NULL,
    role    VARCHAR(50) NOT NULL,
    PRIMARY KEY (user_id, role),
    FOREIGN KEY (user_id) REFERENCES t_user_user(id)      ON DELETE CASCADE,
    FOREIGN KEY (role)    REFERENCES t_user_role(role_id) ON DELETE CASCADE
);


-- ============================================================
-- SCHÉMA : traductions du module user
-- ============================================================

CREATE TABLE IF NOT EXISTS t_user_text_key (
    text_code VARCHAR(100) PRIMARY KEY
);

CREATE TABLE IF NOT EXISTS t_user_text (
    text_code  VARCHAR(100) NOT NULL,
    lang_code  VARCHAR(5)   NOT NULL,
    text_label TEXT         NOT NULL,
    PRIMARY KEY (text_code, lang_code),
    FOREIGN KEY (text_code) REFERENCES t_user_text_key(text_code) ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code)     ON DELETE CASCADE
);


-- ============================================================
-- SCHÉMA : métadonnées du module user (point 6.10)
-- ============================================================

CREATE TABLE IF NOT EXISTS t_user_object (
    id          SERIAL       PRIMARY KEY,
    module_id   INT          NOT NULL DEFAULT 3,
    code        VARCHAR(50)  NOT NULL,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (module_id) REFERENCES t_system_module(id) ON DELETE CASCADE,
    CONSTRAINT uk_user_object_module_code UNIQUE (module_id, code)
);

CREATE TABLE IF NOT EXISTS t_user_object_i18n (
    object_id   INT          NOT NULL,
    lang_code   VARCHAR(5)   NOT NULL,
    name        VARCHAR(100) NOT NULL,
    description TEXT         DEFAULT NULL,
    PRIMARY KEY (object_id, lang_code),
    FOREIGN KEY (object_id) REFERENCES t_user_object(id)    ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS t_user_page (
    id          SERIAL       PRIMARY KEY,
    module_id   INT          NOT NULL DEFAULT 3,
    object_id   INT          DEFAULT NULL,
    code        VARCHAR(50)  NOT NULL,
    page_type   VARCHAR(20)  NOT NULL DEFAULT 'list',
    url_path    VARCHAR(255) NOT NULL,
    is_active   BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (module_id) REFERENCES t_system_module(id) ON DELETE CASCADE,
    FOREIGN KEY (object_id) REFERENCES t_user_object(id)   ON DELETE SET NULL,
    CONSTRAINT uk_user_page_module_code UNIQUE (module_id, code)
);

CREATE TABLE IF NOT EXISTS t_user_page_i18n (
    page_id     INT          NOT NULL,
    lang_code   VARCHAR(5)   NOT NULL,
    title       VARCHAR(100) NOT NULL,
    description TEXT         DEFAULT NULL,
    PRIMARY KEY (page_id, lang_code),
    FOREIGN KEY (page_id)   REFERENCES t_user_page(id)    ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS t_user_table (
    id          SERIAL       PRIMARY KEY,
    module_id   INT          NOT NULL DEFAULT 3,
    object_id   INT          DEFAULT NULL,
    table_name  VARCHAR(100) NOT NULL UNIQUE,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (module_id) REFERENCES t_system_module(id) ON DELETE CASCADE,
    FOREIGN KEY (object_id) REFERENCES t_user_object(id)   ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS t_user_table_i18n (
    table_id    INT          NOT NULL,
    lang_code   VARCHAR(5)   NOT NULL,
    description TEXT         NOT NULL,
    PRIMARY KEY (table_id, lang_code),
    FOREIGN KEY (table_id)  REFERENCES t_user_table(id)   ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS t_user_column (
    id               SERIAL       PRIMARY KEY,
    table_id         INT          NOT NULL,
    column_name      VARCHAR(100) NOT NULL,
    data_type        VARCHAR(50)  NOT NULL,
    is_nullable      BOOLEAN      NOT NULL DEFAULT TRUE,
    is_primary_key   BOOLEAN      NOT NULL DEFAULT FALSE,
    is_foreign_key   BOOLEAN      NOT NULL DEFAULT FALSE,
    fk_target_table  VARCHAR(100) DEFAULT NULL,
    fk_target_column VARCHAR(100) DEFAULT NULL,
    FOREIGN KEY (table_id) REFERENCES t_user_table(id) ON DELETE CASCADE,
    CONSTRAINT uk_user_column_table_col UNIQUE (table_id, column_name)
);

CREATE TABLE IF NOT EXISTS t_user_column_i18n (
    column_id   INT          NOT NULL,
    lang_code   VARCHAR(5)   NOT NULL,
    label       VARCHAR(100) NOT NULL,
    description TEXT         DEFAULT NULL,
    PRIMARY KEY (column_id, lang_code),
    FOREIGN KEY (column_id) REFERENCES t_user_column(id)  ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code) ON DELETE CASCADE
);


-- ============================================================
-- DONNÉES : rôles
-- ============================================================

INSERT INTO t_user_role (role_id, text_code, badge_code) VALUES
('admin', 'USER_ROLE_ADMIN', 'alert'),
('user',  'USER_ROLE_USER',  'primary')
ON CONFLICT (role_id) DO NOTHING;


-- ============================================================
-- DONNÉES : métadonnées du module user
-- ============================================================

INSERT INTO t_user_object (id, module_id, code) VALUES
(7, 3, 'user'),
(8, 3, 'role')
ON CONFLICT (module_id, code) DO NOTHING;

INSERT INTO t_user_object_i18n (object_id, lang_code, name) VALUES
(7, 'fr', 'Utilisateur'),(7, 'en', 'User'),      (7, 'es', 'Usuario'),
(8, 'fr', 'Rôle'),       (8, 'en', 'Role'),      (8, 'es', 'Rol')
ON CONFLICT (object_id, lang_code) DO UPDATE SET
    name = EXCLUDED.name;

INSERT INTO t_user_page (id, module_id, object_id, code, page_type, url_path) VALUES
(13, 3, 7, 'users',   'list',   '/user/users'),
(14, 3, 7, 'user',    'form',   '/user/user'),
(15, 3, 7, 'login',   'custom', '/user/login'),
(16, 3, 7, 'profile', 'custom', '/user/profile')
ON CONFLICT (module_id, code) DO UPDATE SET
    object_id = EXCLUDED.object_id,
    page_type = EXCLUDED.page_type,
    url_path  = EXCLUDED.url_path;

INSERT INTO t_user_table (id, module_id, object_id, table_name) VALUES
(11, 3, 7, 't_user_user'),
(13, 3, 8, 't_user_role'),
(14, 3, 8, 't_user_user_role'),
(15, 3, NULL, 't_user_text_key'),
(16, 3, NULL, 't_user_text'),
(17, 3, 7, 't_user_object'),
(18, 3, 7, 't_user_object_i18n'),
(19, 3, 7, 't_user_page'),
(20, 3, 7, 't_user_page_i18n'),
(21, 3, 7, 't_user_table'),
(22, 3, 7, 't_user_table_i18n'),
(23, 3, 7, 't_user_column'),
(24, 3, 7, 't_user_column_i18n')
ON CONFLICT (table_name) DO UPDATE SET
    module_id = EXCLUDED.module_id,
    object_id = EXCLUDED.object_id;


-- ============================================================
-- DONNÉES : utilisateurs par défaut (admin & user)
-- ============================================================

-- Créés seulement si la table est vide : relancer le script ne réécrit pas un mot de passe changé
-- et ne recrée pas un compte supprimé. Mots de passe initiaux à changer dès l'installation
-- (documentés hors du projet).
-- Note : L'utilisateur de type admin n'a besoin que du rôle 'admin' (rôle admin = tous les droits).
INSERT INTO t_user_user (username, email, password_hash, nom, prenom, status_id)
SELECT v.* FROM (VALUES
    ('willbask',   'willbask@rilsport.com',   '$2y$10$gFxOZ4d6l22xXRdhD8dHYO2Wgpt9eqyh8TeUqy07MlrcEcp2O1Sd.', 'Baskerville', 'William', 1),
    ('ireneadler', 'ireneadler@rilsport.com', '$2y$10$0qcpqf8Kgzh4FraeKCwkpu1QODtrcbCIG9q8Rsnaw7ZHJc21hFsH2', 'Adler',       'Irene',   1)
) AS v(username, email, password_hash, nom, prenom, status_id)
WHERE NOT EXISTS (SELECT 1 FROM t_user_user);

-- Attribution du rôle 'admin' à l'utilisateur admin
INSERT INTO t_user_user_role (user_id, role)
SELECT id, 'admin' FROM t_user_user WHERE username = 'willbask'
ON CONFLICT (user_id, role) DO NOTHING;

-- Attribution du rôle 'user' à l'utilisateur user
INSERT INTO t_user_user_role (user_id, role)
SELECT id, 'user' FROM t_user_user WHERE username = 'ireneadler'
ON CONFLICT (user_id, role) DO NOTHING;


-- ============================================================
-- DONNÉES : clés de traduction
-- ============================================================

INSERT INTO t_user_text_key (text_code) VALUES
('USER_USERNAME'),
('USER_LASTNAME'),
('USER_FIRSTNAME'),
('USER_PASSWORD'),
('USER_EMAIL'),
('USER_ROLE'),
('USER_ACTIONS'),
('USER_DATE_REG'),
('USER_USERS_LIST'),
('USER_ADD_USER_BTN'),
('USER_EDIT_USER_TITLE'),
('USER_LEAVE_BLANK_NO_CHANGE'),
('USER_SUBMIT'),
('USER_NO_ACCOUNT'),
('USER_ALREADY_ACCOUNT'),
('USER_ERR_INVALID_CREDS'),
('USER_ERR_PASSWORDS_MISMATCH'),
('USER_ERR_PASSWORD_LENGTH'),
('USER_ERR_USER_EXISTS'),
('USER_SUCCESS_REGISTER'),
('USER_ERR_REGISTER_FAIL'),
('USER_ERR_UPDATE_FAIL'),
('USER_ERR_ADD_USER_EXISTS'),
('USER_MSG_USER_DELETED'),
('USER_ERR_DELETE_FAIL'),
('USER_ERR_DELETE_SELF'),
('USER_ERR_UNAUTHORIZED'),
('USER_ROLE_ADMIN'),
('USER_ROLE_USER'),
('USER_DELETE_USER_CONFIRM'),
('USER_MY_PROFILE'),
('USER_SUCCESS_UPDATE_USER'),
('ERR_ACCOUNT_NOT_VALIDATED'),
('MAIN'),
('INFO')
ON CONFLICT (text_code) DO NOTHING;


-- ============================================================
-- DONNÉES : traductions (fr / en / es)
-- ============================================================

INSERT INTO t_user_text (text_code, lang_code, text_label) VALUES

('USER_USERNAME',              'fr', 'Nom d''utilisateur'),
('USER_USERNAME',              'en', 'Username'),
('USER_USERNAME',              'es', 'Nombre de usuario'),

('USER_LASTNAME',              'fr', 'Nom'),
('USER_LASTNAME',              'en', 'Last Name'),
('USER_LASTNAME',              'es', 'Apellido'),

('USER_FIRSTNAME',             'fr', 'Prénom'),
('USER_FIRSTNAME',             'en', 'First Name'),
('USER_FIRSTNAME',             'es', 'Nombre'),

('USER_PASSWORD',              'fr', 'Mot de passe'),
('USER_PASSWORD',              'en', 'Password'),
('USER_PASSWORD',              'es', 'Contraseña'),

('USER_EMAIL',                 'fr', 'Email'),
('USER_EMAIL',                 'en', 'Email Address'),
('USER_EMAIL',                 'es', 'Correo electrónico'),

('USER_ROLE',                  'fr', 'Rôle'),
('USER_ROLE',                  'en', 'Role'),
('USER_ROLE',                  'es', 'Rol'),

('USER_ACTIONS',               'fr', 'Actions'),
('USER_ACTIONS',               'en', 'Actions'),
('USER_ACTIONS',               'es', 'Acciones'),

('USER_DATE_REG',              'fr', 'Date d''inscription'),
('USER_DATE_REG',              'en', 'Registration Date'),
('USER_DATE_REG',              'es', 'Fecha de registro'),

('USER_USERS_LIST',            'fr', 'Utilisateurs'),
('USER_USERS_LIST',            'en', 'User Management'),
('USER_USERS_LIST',            'es', 'Gestión de Usuarios'),

('USER_ADD_USER_BTN',          'fr', 'Ajouter un utilisateur'),
('USER_ADD_USER_BTN',          'en', 'Add User'),
('USER_ADD_USER_BTN',          'es', 'Añadir Usuario'),

('USER_EDIT_USER_TITLE',       'fr', 'Modifier l''utilisateur'),
('USER_EDIT_USER_TITLE',       'en', 'Edit User'),
('USER_EDIT_USER_TITLE',       'es', 'Editar Usuario'),

('USER_SUBMIT',                'fr', 'Valider'),
('USER_SUBMIT',                'en', 'Submit'),
('USER_SUBMIT',                'es', 'Enviar'),

('USER_LEAVE_BLANK_NO_CHANGE', 'fr', '(laisser vide pour ne pas changer)'),
('USER_LEAVE_BLANK_NO_CHANGE', 'en', '(leave blank to keep unchanged)'),
('USER_LEAVE_BLANK_NO_CHANGE', 'es', '(dejar en blanco para no cambiar)'),

('USER_NO_ACCOUNT',            'fr', 'Pas de compte ?'),
('USER_NO_ACCOUNT',            'en', 'No account?'),
('USER_NO_ACCOUNT',            'es', '¿No tienes cuenta?'),

('USER_ALREADY_ACCOUNT',       'fr', 'Déjà inscrit ?'),
('USER_ALREADY_ACCOUNT',       'en', 'Already registered?'),
('USER_ALREADY_ACCOUNT',       'es', '¿Ya registrado?'),

('USER_ERR_INVALID_CREDS',     'fr', 'Identifiants incorrects.'),
('USER_ERR_INVALID_CREDS',     'en', 'Invalid credentials.'),
('USER_ERR_INVALID_CREDS',     'es', 'Credenciales incorrectas.'),

('USER_ERR_PASSWORDS_MISMATCH','fr', 'Les mots de passe ne correspondent pas.'),
('USER_ERR_PASSWORDS_MISMATCH','en', 'Passwords do not match.'),
('USER_ERR_PASSWORDS_MISMATCH','es', 'Las contraseñas no coinciden.'),

('USER_ERR_PASSWORD_LENGTH',   'fr', 'Le mot de passe doit contenir au moins 6 caractères.'),
('USER_ERR_PASSWORD_LENGTH',   'en', 'The password must be at least 6 characters.'),
('USER_ERR_PASSWORD_LENGTH',   'es', 'La contraseña debe tener al menos 6 caracteres.'),

('USER_ERR_USER_EXISTS',       'fr', 'Ce nom d''utilisateur ou cet email est déjà utilisé.'),
('USER_ERR_USER_EXISTS',       'en', 'This username or email is already taken.'),
('USER_ERR_USER_EXISTS',       'es', 'Este nombre de usuario o correo electrónico ya está en uso.'),

('USER_SUCCESS_REGISTER',      'fr', 'Compte créé avec succès ! Vous pouvez maintenant vous connecter.'),
('USER_SUCCESS_REGISTER',      'en', 'Account created successfully! You can now log in.'),
('USER_SUCCESS_REGISTER',      'es', '¡Cuenta creada con éxito! Ahora puede iniciar sesión.'),

('USER_ERR_REGISTER_FAIL',     'fr', 'Une erreur est survenue lors de l''inscription.'),
('USER_ERR_REGISTER_FAIL',     'en', 'An error occurred during registration.'),
('USER_ERR_REGISTER_FAIL',     'es', 'Se produjo un error durante el registro.'),

('USER_ERR_UPDATE_FAIL',       'fr', 'Erreur lors de la modification.'),
('USER_ERR_UPDATE_FAIL',       'en', 'Error during the update.'),
('USER_ERR_UPDATE_FAIL',       'es', 'Error durante la actualización.'),

('USER_ERR_ADD_USER_EXISTS',   'fr', 'Erreur lors de l''ajout (nom d''utilisateur ou email déjà utilisé).'),
('USER_ERR_ADD_USER_EXISTS',   'en', 'Error adding user (username or email already in use).'),
('USER_ERR_ADD_USER_EXISTS',   'es', 'Error al agregar (nombre de usuario o correo ya en uso).'),

('USER_MSG_USER_DELETED',      'fr', 'Utilisateur supprimé.'),
('USER_MSG_USER_DELETED',      'en', 'User deleted.'),
('USER_MSG_USER_DELETED',      'es', 'Usuario eliminado.'),

('USER_ERR_DELETE_FAIL',       'fr', 'Erreur lors de la suppression.'),
('USER_ERR_DELETE_FAIL',       'en', 'Error during deletion.'),
('USER_ERR_DELETE_FAIL',       'es', 'Error durante la eliminación.'),

('USER_ERR_DELETE_SELF',       'fr', 'Vous ne pouvez pas supprimer votre propre compte.'),
('USER_ERR_DELETE_SELF',       'en', 'You cannot delete your own account.'),
('USER_ERR_DELETE_SELF',       'es', 'No puede eliminar su propia cuenta.'),

('USER_ERR_UNAUTHORIZED',      'fr', 'Accès non autorisé.'),
('USER_ERR_UNAUTHORIZED',      'en', 'Unauthorized access. You must be an administrator.'),
('USER_ERR_UNAUTHORIZED',      'es', 'Acceso no autorizado. Debe ser administrador.'),

('USER_ROLE_ADMIN',            'fr', 'Administrateur'),
('USER_ROLE_ADMIN',            'en', 'Administrator'),
('USER_ROLE_ADMIN',            'es', 'Administrador'),

('USER_ROLE_USER',             'fr', 'Utilisateur'),
('USER_ROLE_USER',             'en', 'User'),
('USER_ROLE_USER',             'es', 'Usuario'),

('USER_DELETE_USER_CONFIRM',   'fr', 'Êtes-vous sûr de vouloir supprimer cet utilisateur ?'),
('USER_DELETE_USER_CONFIRM',   'en', 'Are you sure you want to delete this user?'),
('USER_DELETE_USER_CONFIRM',   'es', '¿Está seguro de que desea eliminar este usuario?'),

('USER_MY_PROFILE',            'fr', 'Mon profil'),
('USER_MY_PROFILE',            'en', 'My profile'),
('USER_MY_PROFILE',            'es', 'Mi perfil'),

('USER_SUCCESS_UPDATE_USER',   'fr', 'Utilisateur modifié avec succès.'),
('USER_SUCCESS_UPDATE_USER',   'en', 'User updated successfully.'),
('USER_SUCCESS_UPDATE_USER',   'es', 'Usuario actualizado con éxito.'),

('ERR_ACCOUNT_NOT_VALIDATED',  'fr', 'Le compte n''est pas encore validé.'),
('ERR_ACCOUNT_NOT_VALIDATED',  'en', 'The account has not been validated yet.'),
('ERR_ACCOUNT_NOT_VALIDATED',  'es', 'La cuenta aún no ha sido validada.'),

('MAIN',                       'fr', 'Accueil'),
('MAIN',                       'en', 'Home'),
('MAIN',                       'es', 'Inicio'),

('INFO',                       'fr', 'Informations'),
('INFO',                       'en', 'Information'),
('INFO',                       'es', 'Información')





ON CONFLICT (text_code, lang_code) DO UPDATE
    SET text_label = EXCLUDED.text_label;

-- Nettoyage : LANG_LANGS_MGT appartient au module lang (t_lang_text), plus au module user.
-- La suppression de la clé supprime ses traductions (ON DELETE CASCADE).
DELETE FROM t_user_text_key WHERE text_code = 'LANG_LANGS_MGT';

-- Nettoyage : clés devenues inutiles (les gabarits communs utilisent les clés SYS_ du module system).
DELETE FROM t_user_text_key WHERE text_code IN (
    'USER_MANAGEMENT', 'USER_BTN_UPDATE', 'USER_BTN_SAVE', 'USER_BTN_BACK',
    'CREATED_AT', 'CREATED_BY', 'MODIFIED_AT', 'MODIFIED_BY'
);

-- ============================================================
-- Clés utilisées par le code mais jamais déclarées (point 6 quinquies).
-- Sans elles, la page afficherait le code de la clé.
-- ============================================================
INSERT INTO t_user_text_key (text_code) VALUES
('USER_ACTIVATE_USER_CONFIRM'),
('USER_DISABLE_USER_CONFIRM'),
('USER_ERR_ACTION_SELF'),
('USER_ERR_ACTIVATE_FAIL'),
('USER_ERR_DISABLE_FAIL'),
('USER_MSG_USER_ACTIVATED'),
('USER_MSG_USER_DISABLED')
ON CONFLICT (text_code) DO NOTHING;

INSERT INTO t_user_text (text_code, lang_code, text_label) VALUES
('USER_ACTIVATE_USER_CONFIRM',   'fr', 'Voulez-vous vraiment réactiver cet utilisateur ?'),
('USER_ACTIVATE_USER_CONFIRM',   'en', 'Do you really want to reactivate this user?'),
('USER_ACTIVATE_USER_CONFIRM',   'es', '¿Realmente desea reactivar este usuario?'),
('USER_DISABLE_USER_CONFIRM',    'fr', 'Voulez-vous vraiment désactiver cet utilisateur ?'),
('USER_DISABLE_USER_CONFIRM',    'en', 'Do you really want to disable this user?'),
('USER_DISABLE_USER_CONFIRM',    'es', '¿Realmente desea desactivar este usuario?'),
('USER_ERR_ACTION_SELF',         'fr', 'Vous ne pouvez pas effectuer cette action sur votre propre compte.'),
('USER_ERR_ACTION_SELF',         'en', 'You cannot perform this action on your own account.'),
('USER_ERR_ACTION_SELF',         'es', 'No puede realizar esta acción en su propia cuenta.'),
('USER_ERR_ACTIVATE_FAIL',       'fr', 'Erreur lors de la réactivation.'),
('USER_ERR_ACTIVATE_FAIL',       'en', 'Error while reactivating.'),
('USER_ERR_ACTIVATE_FAIL',       'es', 'Error al reactivar.'),
('USER_ERR_DISABLE_FAIL',        'fr', 'Erreur lors de la désactivation.'),
('USER_ERR_DISABLE_FAIL',        'en', 'Error while disabling.'),
('USER_ERR_DISABLE_FAIL',        'es', 'Error al desactivar.'),
('USER_MSG_USER_ACTIVATED',      'fr', 'Utilisateur réactivé avec succès.'),
('USER_MSG_USER_ACTIVATED',      'en', 'User reactivated successfully.'),
('USER_MSG_USER_ACTIVATED',      'es', 'Usuario reactivado con éxito.'),
('USER_MSG_USER_DISABLED',       'fr', 'Utilisateur désactivé avec succès.'),
('USER_MSG_USER_DISABLED',       'en', 'User disabled successfully.'),
('USER_MSG_USER_DISABLED',       'es', 'Usuario desactivado con éxito.')
ON CONFLICT (text_code, lang_code) DO UPDATE
    SET text_label = EXCLUDED.text_label;

-- Nettoyage : statuts utilisateur remplacés par le statut commun (SYS_STATUS_VAL / SYS_STATUS_DRAFT).
DELETE FROM t_user_text_key WHERE text_code IN ('USER_STATUS_ACTIVE', 'USER_STATUS_PENDING', 'STATUS');

-- Métadonnées : la table t_user_user_status n'existe plus
DELETE FROM t_user_table WHERE table_name = 't_user_user_status';

-- >>>>>>>>>> module/zone/database/zone.sql

-- ============================================================
-- Module : zone
-- ============================================================
-- Ordre d'exécution :
--   1. Enregistrement module dans t_system_module
--   2. Schéma : t_zone_type, t_zone_zone, t_zone_zone_i18n, t_zone_city
--   3. Schéma : t_zone_text_key, t_zone_text
--   4. Données : types, Monde, 7 continents (GeoNames), 193 pays membres ONU
--   5. Données : traductions UI (ZONE_)
--
-- Dépendances : lang.sql, system.sql, user.sql
--
-- Stratégie :
--   - Monde et Continents : pré-seedés avec geonames_id, children_loaded = TRUE
--   - Continents : Afrique, Amérique du Nord, Amérique du Sud, Antarctique, Asie, Europe, Océanie (GeoNames)
--   - Pays (193 membres ONU) : pré-seedés avec geonames_id, children_loaded = FALSE
--   - Admin1/Admin2 : lazy-loaded depuis GeoNames au premier clic utilisateur
--   - Chaque zone possède désormais un geonames_id officiel GeoNames
-- ============================================================

SELECT setval('t_system_module_id_seq', COALESCE((SELECT MAX(id) FROM t_system_module), 1));


-- ============================================================
-- ENREGISTREMENT MODULE DANS SYSTEM
-- ============================================================

INSERT INTO t_system_module (code, is_active, is_system) VALUES
('zone', TRUE, TRUE)
ON CONFLICT (code) DO UPDATE SET
    is_active = EXCLUDED.is_active,
    is_system = EXCLUDED.is_system;

INSERT INTO t_system_module_i18n (module_id, lang_code, name, description)
SELECT id, 'fr', 'Zone', 'Gestion des zones géographiques (continents, pays, régions)'
FROM t_system_module WHERE code = 'zone'
ON CONFLICT (module_id, lang_code) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description;

INSERT INTO t_system_module_i18n (module_id, lang_code, name, description)
SELECT id, 'en', 'Zone', 'Geographic zones management (continents, countries, regions)'
FROM t_system_module WHERE code = 'zone'
ON CONFLICT (module_id, lang_code) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description;

INSERT INTO t_system_module_i18n (module_id, lang_code, name, description)
SELECT id, 'es', 'Zona', 'Gestión de zonas geográficas (continentes, países, regiones)'
FROM t_system_module WHERE code = 'zone'
ON CONFLICT (module_id, lang_code) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description;


-- ============================================================
-- SCHÉMA : t_zone_type
-- ============================================================

CREATE TABLE IF NOT EXISTS t_zone_type (
    code  VARCHAR(20) PRIMARY KEY,
    level SMALLINT    NOT NULL,
    name  VARCHAR(100) NOT NULL
);


-- ============================================================
-- SCHÉMA : t_zone_zone
-- ============================================================

CREATE TABLE IF NOT EXISTS t_zone_zone (
    id              SERIAL       PRIMARY KEY,
    geonames_id     INT          DEFAULT NULL,
    type_code       VARCHAR(20)  NOT NULL,
    parent_id       INT          DEFAULT NULL,
    name_default    VARCHAR(200) NOT NULL,
    country_code    VARCHAR(2)   DEFAULT NULL,
    children_loaded BOOLEAN      NOT NULL DEFAULT FALSE,
    status_id       INT          NOT NULL DEFAULT 0,
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    created_by      INT          DEFAULT NULL,
    modified_at     TIMESTAMP    DEFAULT NULL,
    modified_by     INT          DEFAULT NULL,
    FOREIGN KEY (type_code)   REFERENCES t_zone_type(code)     ON DELETE RESTRICT,
    FOREIGN KEY (parent_id)   REFERENCES t_zone_zone(id)       ON DELETE SET NULL,
    CONSTRAINT fk_zone_zone_status FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT,
    FOREIGN KEY (created_by)  REFERENCES t_user_user(id)       ON DELETE SET NULL,
    FOREIGN KEY (modified_by) REFERENCES t_user_user(id)       ON DELETE SET NULL
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_zone_geonames_id
    ON t_zone_zone(geonames_id);

CREATE INDEX IF NOT EXISTS idx_zone_zone_parent   ON t_zone_zone(parent_id);
CREATE INDEX IF NOT EXISTS idx_zone_zone_type     ON t_zone_zone(type_code);
CREATE INDEX IF NOT EXISTS idx_zone_zone_country  ON t_zone_zone(country_code);


-- ============================================================
-- SCHÉMA : t_zone_zone_i18n
-- ============================================================

CREATE TABLE IF NOT EXISTS t_zone_zone_i18n (
    zone_id   INT         NOT NULL,
    lang_code VARCHAR(5)  NOT NULL,
    name      VARCHAR(200) NOT NULL,
    PRIMARY KEY (zone_id, lang_code),
    FOREIGN KEY (zone_id)   REFERENCES t_zone_zone(id)        ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code) ON DELETE CASCADE
);


-- ============================================================
-- SCHÉMA : t_zone_city
-- ============================================================

CREATE TABLE IF NOT EXISTS t_zone_city (
    id           SERIAL       PRIMARY KEY,
    geonames_id  INT          DEFAULT NULL UNIQUE,
    zone_id      INT          DEFAULT NULL,
    name_default VARCHAR(200) NOT NULL,
    country_code VARCHAR(2)   DEFAULT NULL,
    status_id    INT          NOT NULL DEFAULT 0,
    created_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    created_by   INT          DEFAULT NULL,
    FOREIGN KEY (zone_id)    REFERENCES t_zone_zone(id) ON DELETE SET NULL,
    CONSTRAINT fk_zone_city_status FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT,
    FOREIGN KEY (created_by) REFERENCES t_user_user(id) ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS idx_zone_city_zone    ON t_zone_city(zone_id);
CREATE INDEX IF NOT EXISTS idx_zone_city_country ON t_zone_city(country_code);


-- ============================================================
-- MIGRATION : statut commun 0 / 1 (t_system_status, module system)
-- ============================================================

-- t_zone_zone : conversion vers 0 / 1 (1 reste valide, toute autre valeur devient brouillon) (0 et 2 deviennent brouillon)
-- et clé étrangère vers t_system_status. Exécuté une seule fois : ignoré dès que fk_zone_zone_status existe.
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_zone_zone_status') THEN
        UPDATE t_zone_zone SET status_id = CASE WHEN status_id = 1 THEN 1 ELSE 0 END;
        ALTER TABLE t_zone_zone ALTER COLUMN status_id SET DEFAULT 0;
        ALTER TABLE t_zone_zone ADD CONSTRAINT fk_zone_zone_status
            FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT;
    END IF;
END $$;

-- t_zone_city : conversion vers 0 / 1 (1 reste valide, toute autre valeur devient brouillon)
-- et clé étrangère vers t_system_status. Exécuté une seule fois : ignoré dès que fk_zone_city_status existe.
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_zone_city_status') THEN
        UPDATE t_zone_city SET status_id = CASE WHEN status_id = 1 THEN 1 ELSE 0 END;
        ALTER TABLE t_zone_city ALTER COLUMN status_id SET DEFAULT 0;
        ALTER TABLE t_zone_city ADD CONSTRAINT fk_zone_city_status
            FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT;
    END IF;
END $$;


-- ============================================================
-- SCHÉMA : traductions UI
-- ============================================================

CREATE TABLE IF NOT EXISTS t_zone_text_key (
    text_code VARCHAR(100) PRIMARY KEY
);

CREATE TABLE IF NOT EXISTS t_zone_text (
    text_code  VARCHAR(100) NOT NULL,
    lang_code  VARCHAR(5)   NOT NULL,
    text_label TEXT         NOT NULL,
    PRIMARY KEY (text_code, lang_code),
    FOREIGN KEY (text_code) REFERENCES t_zone_text_key(text_code) ON DELETE CASCADE,
    FOREIGN KEY (lang_code) REFERENCES t_lang_lang(lang_code)     ON DELETE CASCADE
);


-- ============================================================
-- DONNÉES : Types de zones
-- ============================================================

INSERT INTO t_zone_type (code, level, name) VALUES
('world',     0, 'Monde'),
('continent', 1, 'Continent'),
('country',   2, 'Pays'),
('admin1',    3, 'Région / État / Province'),
('admin2',    4, 'Département / Comté / District')
ON CONFLICT (code) DO UPDATE SET level = EXCLUDED.level, name = EXCLUDED.name;


-- ============================================================
-- DONNÉES : Monde (root)
-- children_loaded = TRUE car les continents sont pré-seedés
-- ============================================================

INSERT INTO t_zone_zone (geonames_id, type_code, parent_id, name_default, children_loaded, status_id)
VALUES (6295630, 'world', NULL, 'Earth', TRUE, 1)
ON CONFLICT (geonames_id) DO UPDATE SET
    children_loaded = TRUE,
    name_default    = EXCLUDED.name_default;


-- ============================================================
-- DONNÉES : Continents (GeoNames IDs officiels)
-- children_loaded = TRUE car les pays sont pré-seedés
-- Statut à la création : seuls Europe, France, Occitanie et 8 départements sont valides, le reste en brouillon.
-- Europe reste valide : l'arborescence n'affiche pas les enfants d'une zone en brouillon.
-- ============================================================

DELETE FROM t_zone_zone WHERE type_code = 'continent' AND geonames_id IS NULL;

INSERT INTO t_zone_zone (geonames_id, type_code, parent_id, name_default, children_loaded, status_id)
SELECT c.geonames_id, 'continent', w.id, c.name_default, TRUE,
       CASE WHEN c.name_default = 'Europe' THEN 1 ELSE 0 END
FROM t_zone_zone w,
(VALUES
    (6255146, 'Africa'),
    (6255149, 'North America'),
    (6255150, 'South America'),
    (6255147, 'Asia'),
    (6255148, 'Europe'),
    (6255151, 'Oceania'),
    (6255152, 'Antarctica')
) AS c(geonames_id, name_default)
WHERE w.type_code = 'world'
ON CONFLICT (geonames_id) DO UPDATE SET
    type_code       = EXCLUDED.type_code,
    parent_id       = EXCLUDED.parent_id,
    name_default    = EXCLUDED.name_default,
    children_loaded = TRUE;


-- ============================================================
-- DONNÉES : Pays membres ONU (193)
-- Groupés par continent — children_loaded = FALSE (admin1 lazy), sauf France (régions pré-seedées)
-- ============================================================

-- ---- AFRIQUE (54) -----------------------------------------
INSERT INTO t_zone_zone (geonames_id, type_code, parent_id, name_default, country_code, children_loaded, status_id)
SELECT d.geonames_id, 'country', c.id, d.name_en, d.iso2, FALSE, 0
FROM t_zone_zone c,
(VALUES
    (2589581, 'Algeria',                            'DZ'),
    (3351879, 'Angola',                             'AO'),
    (2395170, 'Benin',                              'BJ'),
    (933860,  'Botswana',                           'BW'),
    (2361809, 'Burkina Faso',                       'BF'),
    (433561,  'Burundi',                            'BI'),
    (3374766, 'Cabo Verde',                         'CV'),
    (2233387, 'Cameroon',                           'CM'),
    (239880,  'Central African Republic',           'CF'),
    (2434508, 'Chad',                               'TD'),
    (921929,  'Comoros',                            'KM'),
    (2260494, 'Republic of the Congo',              'CG'),
    (203312,  'Democratic Republic of the Congo',   'CD'),
    (223816,  'Djibouti',                           'DJ'),
    (357994,  'Egypt',                              'EG'),
    (2309096, 'Equatorial Guinea',                  'GQ'),
    (338010,  'Eritrea',                            'ER'),
    (934841,  'Eswatini',                           'SZ'),
    (337996,  'Ethiopia',                           'ET'),
    (2400553, 'Gabon',                              'GA'),
    (2413451, 'Gambia',                             'GM'),
    (2300660, 'Ghana',                              'GH'),
    (2420477, 'Guinea',                             'GN'),
    (2372248, 'Guinea-Bissau',                      'GW'),
    (2287781, 'Ivory Coast',                        'CI'),
    (192950,  'Kenya',                              'KE'),
    (932692,  'Lesotho',                            'LS'),
    (2275384, 'Liberia',                            'LR'),
    (2215636, 'Libya',                              'LY'),
    (1062947, 'Madagascar',                         'MG'),
    (927384,  'Malawi',                             'MW'),
    (2453866, 'Mali',                               'ML'),
    (2378080, 'Mauritania',                         'MR'),
    (934292,  'Mauritius',                          'MU'),
    (2542007, 'Morocco',                            'MA'),
    (1036973, 'Mozambique',                         'MZ'),
    (3355338, 'Namibia',                            'NA'),
    (2440476, 'Niger',                              'NE'),
    (2328926, 'Nigeria',                            'NG'),
    (49518,   'Rwanda',                             'RW'),
    (2410758, 'São Tomé and Príncipe',              'ST'),
    (2245662, 'Senegal',                            'SN'),
    (241170,  'Seychelles',                         'SC'),
    (2403846, 'Sierra Leone',                       'SL'),
    (51537,   'Somalia',                            'SO'),
    (953987,  'South Africa',                       'ZA'),
    (7909807, 'South Sudan',                        'SS'),
    (366755,  'Sudan',                              'SD'),
    (149590,  'Tanzania',                           'TZ'),
    (2363686, 'Togo',                               'TG'),
    (2464461, 'Tunisia',                            'TN'),
    (226074,  'Uganda',                             'UG'),
    (895949,  'Zambia',                             'ZM'),
    (878675,  'Zimbabwe',                           'ZW')
) AS d(geonames_id, name_en, iso2)
WHERE c.type_code = 'continent' AND c.name_default = 'Africa'
ON CONFLICT (geonames_id) DO UPDATE SET
    type_code    = EXCLUDED.type_code,
    parent_id    = EXCLUDED.parent_id,
    name_default = EXCLUDED.name_default,
    country_code = EXCLUDED.country_code;

-- ---- AMÉRIQUE DU NORD (23) --------------------------------
INSERT INTO t_zone_zone (geonames_id, type_code, parent_id, name_default, country_code, children_loaded, status_id)
SELECT d.geonames_id, 'country', c.id, d.name_en, d.iso2, FALSE, 0
FROM t_zone_zone c,
(VALUES
    (3576396, 'Antigua and Barbuda',                      'AG'),
    (3572887, 'Bahamas',                                  'BS'),
    (3374084, 'Barbados',                                 'BB'),
    (3582678, 'Belize',                                   'BZ'),
    (6251999, 'Canada',                                   'CA'),
    (3624060, 'Costa Rica',                               'CR'),
    (3562981, 'Cuba',                                     'CU'),
    (3575830, 'Dominica',                                 'DM'),
    (3508796, 'Dominican Republic',                       'DO'),
    (3585968, 'El Salvador',                              'SV'),
    (3580239, 'Grenada',                                  'GD'),
    (3595528, 'Guatemala',                                'GT'),
    (3723988, 'Haiti',                                    'HT'),
    (3608932, 'Honduras',                                 'HN'),
    (3489940, 'Jamaica',                                  'JM'),
    (3996063, 'Mexico',                                   'MX'),
    (3617476, 'Nicaragua',                                'NI'),
    (3703430, 'Panama',                                   'PA'),
    (3575174, 'Saint Kitts and Nevis',                    'KN'),
    (3576468, 'Saint Lucia',                              'LC'),
    (3577815, 'Saint Vincent and the Grenadines',         'VC'),
    (3573591, 'Trinidad and Tobago',                      'TT'),
    (6252001, 'United States',                            'US')
) AS d(geonames_id, name_en, iso2)
WHERE c.geonames_id = 6255149
ON CONFLICT (geonames_id) DO UPDATE SET
    type_code    = EXCLUDED.type_code,
    parent_id    = EXCLUDED.parent_id,
    name_default = EXCLUDED.name_default,
    country_code = EXCLUDED.country_code;

-- ---- AMÉRIQUE DU SUD (12) ---------------------------------
INSERT INTO t_zone_zone (geonames_id, type_code, parent_id, name_default, country_code, children_loaded, status_id)
SELECT d.geonames_id, 'country', c.id, d.name_en, d.iso2, FALSE, 0
FROM t_zone_zone c,
(VALUES
    (3865483, 'Argentina',                                'AR'),
    (3923057, 'Bolivia',                                  'BO'),
    (3469034, 'Brazil',                                   'BR'),
    (3895114, 'Chile',                                    'CL'),
    (3686110, 'Colombia',                                 'CO'),
    (3658394, 'Ecuador',                                  'EC'),
    (3378535, 'Guyana',                                   'GY'),
    (3437598, 'Paraguay',                                 'PY'),
    (3932488, 'Peru',                                     'PE'),
    (3382998, 'Suriname',                                 'SR'),
    (3439705, 'Uruguay',                                  'UY'),
    (3625428, 'Venezuela',                                'VE')
) AS d(geonames_id, name_en, iso2)
WHERE c.geonames_id = 6255150
ON CONFLICT (geonames_id) DO UPDATE SET
    type_code    = EXCLUDED.type_code,
    parent_id    = EXCLUDED.parent_id,
    name_default = EXCLUDED.name_default,
    country_code = EXCLUDED.country_code;

-- Nettoyer l'ancien continent "America" virtuel s'il existait
DELETE FROM t_zone_zone WHERE type_code = 'continent' AND geonames_id IS NULL;

-- ---- ASIE (47) --------------------------------------------
INSERT INTO t_zone_zone (geonames_id, type_code, parent_id, name_default, country_code, children_loaded, status_id)
SELECT d.geonames_id, 'country', c.id, d.name_en, d.iso2, FALSE, 0
FROM t_zone_zone c,
(VALUES
    (1149361, 'Afghanistan',          'AF'),
    (174982,  'Armenia',              'AM'),
    (587116,  'Azerbaijan',           'AZ'),
    (290291,  'Bahrain',              'BH'),
    (1210997, 'Bangladesh',           'BD'),
    (1252634, 'Bhutan',               'BT'),
    (1820814, 'Brunei',               'BN'),
    (1831722, 'Cambodia',             'KH'),
    (1814991, 'China',                'CN'),
    (146669,  'Cyprus',               'CY'),
    (614540,  'Georgia',              'GE'),
    (1269750, 'India',                'IN'),
    (1643084, 'Indonesia',            'ID'),
    (130758,  'Iran',                 'IR'),
    (99237,   'Iraq',                 'IQ'),
    (294640,  'Israel',               'IL'),
    (1861060, 'Japan',                'JP'),
    (248816,  'Jordan',               'JO'),
    (1522867, 'Kazakhstan',           'KZ'),
    (285570,  'Kuwait',               'KW'),
    (1527747, 'Kyrgyzstan',           'KG'),
    (1655842, 'Laos',                 'LA'),
    (272103,  'Lebanon',              'LB'),
    (1733045, 'Malaysia',             'MY'),
    (1282028, 'Maldives',             'MV'),
    (2029969, 'Mongolia',             'MN'),
    (1327865, 'Myanmar',              'MM'),
    (1282988, 'Nepal',                'NP'),
    (1873107, 'North Korea',          'KP'),
    (286963,  'Oman',                 'OM'),
    (1168579, 'Pakistan',             'PK'),
    (1694008, 'Philippines',          'PH'),
    (289688,  'Qatar',                'QA'),
    (102358,  'Saudi Arabia',         'SA'),
    (1880251, 'Singapore',            'SG'),
    (1835841, 'South Korea',          'KR'),
    (1227603, 'Sri Lanka',            'LK'),
    (163843,  'Syria',                'SY'),
    (1220409, 'Tajikistan',           'TJ'),
    (1605651, 'Thailand',             'TH'),
    (1966436, 'Timor-Leste',          'TL'),
    (298795,  'Turkey',               'TR'),
    (1220060, 'Turkmenistan',         'TM'),
    (290557,  'United Arab Emirates', 'AE'),
    (1512440, 'Uzbekistan',           'UZ'),
    (1562822, 'Vietnam',              'VN'),
    (69543,   'Yemen',                'YE')
) AS d(geonames_id, name_en, iso2)
WHERE c.type_code = 'continent' AND c.name_default = 'Asia'
ON CONFLICT (geonames_id) DO UPDATE SET
    type_code    = EXCLUDED.type_code,
    parent_id    = EXCLUDED.parent_id,
    name_default = EXCLUDED.name_default,
    country_code = EXCLUDED.country_code;

-- ---- EUROPE (43) ------------------------------------------
INSERT INTO t_zone_zone (geonames_id, type_code, parent_id, name_default, country_code, children_loaded, status_id)
SELECT d.geonames_id, 'country', c.id, d.name_en, d.iso2, d.iso2 = 'FR',
       CASE WHEN d.iso2 = 'FR' THEN 1 ELSE 0 END
FROM t_zone_zone c,
(VALUES
    (783754,  'Albania',                'AL'),
    (3041565, 'Andorra',                'AD'),
    (2782113, 'Austria',                'AT'),
    (630336,  'Belarus',                'BY'),
    (2802361, 'Belgium',                'BE'),
    (3277605, 'Bosnia and Herzegovina', 'BA'),
    (732800,  'Bulgaria',               'BG'),
    (3202326, 'Croatia',                'HR'),
    (3077311, 'Czech Republic',         'CZ'),
    (2623032, 'Denmark',                'DK'),
    (453733,  'Estonia',                'EE'),
    (660013,  'Finland',                'FI'),
    (3017382, 'France',                 'FR'),
    (2921044, 'Germany',                'DE'),
    (390903,  'Greece',                 'GR'),
    (719819,  'Hungary',                'HU'),
    (2629691, 'Iceland',                'IS'),
    (2963597, 'Ireland',                'IE'),
    (3175395, 'Italy',                  'IT'),
    (458258,  'Latvia',                 'LV'),
    (3042058, 'Liechtenstein',          'LI'),
    (597427,  'Lithuania',              'LT'),
    (2960313, 'Luxembourg',             'LU'),
    (2562770, 'Malta',                  'MT'),
    (617790,  'Moldova',                'MD'),
    (2993457, 'Monaco',                 'MC'),
    (3194884, 'Montenegro',             'ME'),
    (2750405, 'Netherlands',            'NL'),
    (718075,  'North Macedonia',        'MK'),
    (607072,  'Norway',                 'NO'),
    (798544,  'Poland',                 'PL'),
    (2264397, 'Portugal',               'PT'),
    (798549,  'Romania',                'RO'),
    (2017370, 'Russia',                 'RU'),
    (3168068, 'San Marino',             'SM'),
    (6290252, 'Serbia',                 'RS'),
    (3057568, 'Slovakia',               'SK'),
    (3190538, 'Slovenia',               'SI'),
    (2510769, 'Spain',                  'ES'),
    (2661886, 'Sweden',                 'SE'),
    (2658434, 'Switzerland',            'CH'),
    (690791,  'Ukraine',                'UA'),
    (2635167, 'United Kingdom',         'GB')
) AS d(geonames_id, name_en, iso2)
WHERE c.type_code = 'continent' AND c.name_default = 'Europe'
ON CONFLICT (geonames_id) DO UPDATE SET
    type_code    = EXCLUDED.type_code,
    parent_id    = EXCLUDED.parent_id,
    name_default = EXCLUDED.name_default,
    country_code = EXCLUDED.country_code;

-- ---- OCÉANIE (14) -----------------------------------------
INSERT INTO t_zone_zone (geonames_id, type_code, parent_id, name_default, country_code, children_loaded, status_id)
SELECT d.geonames_id, 'country', c.id, d.name_en, d.iso2, FALSE, 0
FROM t_zone_zone c,
(VALUES
    (2077456, 'Australia',        'AU'),
    (2205218, 'Fiji',             'FJ'),
    (4030945, 'Kiribati',         'KI'),
    (2080185, 'Marshall Islands', 'MH'),
    (2081918, 'Micronesia',       'FM'),
    (2110425, 'Nauru',            'NR'),
    (2186224, 'New Zealand',      'NZ'),
    (1559582, 'Palau',            'PW'),
    (2088628, 'Papua New Guinea', 'PG'),
    (4034894, 'Samoa',            'WS'),
    (2103350, 'Solomon Islands',  'SB'),
    (4032283, 'Tonga',            'TO'),
    (2110297, 'Tuvalu',           'TV'),
    (2134431, 'Vanuatu',          'VU')
) AS d(geonames_id, name_en, iso2)
WHERE c.type_code = 'continent' AND c.name_default = 'Oceania'
ON CONFLICT (geonames_id) DO UPDATE SET
    type_code    = EXCLUDED.type_code,
    parent_id    = EXCLUDED.parent_id,
    name_default = EXCLUDED.name_default,
    country_code = EXCLUDED.country_code;


-- ============================================================
-- DONNÉES : régions de France (13) et départements d'Occitanie (13)
-- Pré-seedés : l'import GeoNames au premier clic créerait toutes les zones en statut valide.
-- ============================================================

INSERT INTO t_zone_zone (geonames_id, type_code, parent_id, name_default, country_code, children_loaded, status_id)
SELECT d.geonames_id, 'admin1', p.id, d.name_fr, 'FR', d.name_fr = 'Occitanie', d.status_id
FROM t_zone_zone p,
(VALUES
    (11071623, 'Occitanie', 1),
    (11071625, 'Auvergne-Rhône-Alpes', 0),
    (11071619, 'Bourgogne-Franche-Comté', 0),
    (3030293, 'Bretagne', 0),
    (3027939, 'Centre-Val de Loire', 0),
    (3023519, 'Corse', 0),
    (11071622, 'Grand Est', 0),
    (11071624, 'Hauts-de-France', 0),
    (3012874, 'Île-de-France', 0),
    (11071621, 'Normandie', 0),
    (11071620, 'Nouvelle-Aquitaine', 0),
    (2988289, 'Pays de la Loire', 0),
    (2985244, 'Provence-Alpes-Côte d''Azur', 0)
) AS d(geonames_id, name_fr, status_id)
WHERE p.geonames_id = 3017382
ON CONFLICT (geonames_id) DO UPDATE SET
    type_code    = EXCLUDED.type_code,
    parent_id    = EXCLUDED.parent_id,
    name_default = EXCLUDED.name_default,
    country_code = EXCLUDED.country_code;

INSERT INTO t_zone_zone (geonames_id, type_code, parent_id, name_default, country_code, children_loaded, status_id)
SELECT d.geonames_id, 'admin2', p.id, d.name_fr, 'FR', FALSE, d.status_id
FROM t_zone_zone p,
(VALUES
    (3036965, 'Ariège', 1),
    (3035691, 'Aveyron', 1),
    (3013767, 'Haute-Garonne', 1),
    (3016194, 'Gers', 1),
    (2997524, 'Lot', 1),
    (3013726, 'Hautes-Pyrénées', 1),
    (2973362, 'Tarn', 1),
    (2973357, 'Tarn-et-Garonne', 1),
    (3036264, 'Aude', 0),
    (3016670, 'Gard', 0),
    (3013500, 'Hérault', 0),
    (2997288, 'Lozère', 0),
    (2984885, 'Pyrénées-Orientales', 0)
) AS d(geonames_id, name_fr, status_id)
WHERE p.geonames_id = 11071623
ON CONFLICT (geonames_id) DO UPDATE SET
    type_code    = EXCLUDED.type_code,
    parent_id    = EXCLUDED.parent_id,
    name_default = EXCLUDED.name_default,
    country_code = EXCLUDED.country_code;

-- Nom français (langue par défaut)
INSERT INTO t_zone_zone_i18n (zone_id, lang_code, name)
SELECT id, 'fr', name_default FROM t_zone_zone
WHERE geonames_id IN (11071623, 11071625, 11071619, 3030293, 3027939, 3023519, 11071622, 11071624, 3012874, 11071621, 11071620, 2988289, 2985244, 3036965, 3035691, 3013767, 3016194, 2997524, 3013726, 2973362, 2973357, 3036264, 3016670, 3013500, 2997288, 2984885)
ON CONFLICT (zone_id, lang_code) DO UPDATE SET name = EXCLUDED.name;


-- ============================================================
-- TRADUCTIONS : Monde, Continents, Pays (via geonames_id)
-- Un seul INSERT bulk pour toutes les zones avec geonames_id
-- ============================================================

INSERT INTO t_zone_zone_i18n (zone_id, lang_code, name)
SELECT z.id, t.lang_code, t.name
FROM t_zone_zone z
JOIN (VALUES
    -- Monde
    (6295630, 'fr', 'Monde'),
    (6295630, 'en', 'World'),
    (6295630, 'es', 'Mundo'),
    -- Afrique
    (2589581, 'fr', 'Algérie'),               (2589581, 'en', 'Algeria'),                         (2589581, 'es', 'Argelia'),
    (3351879, 'fr', 'Angola'),                (3351879, 'en', 'Angola'),                           (3351879, 'es', 'Angola'),
    (2395170, 'fr', 'Bénin'),                 (2395170, 'en', 'Benin'),                            (2395170, 'es', 'Benín'),
    (933860,  'fr', 'Botswana'),              (933860,  'en', 'Botswana'),                         (933860,  'es', 'Botsuana'),
    (2361809, 'fr', 'Burkina Faso'),          (2361809, 'en', 'Burkina Faso'),                     (2361809, 'es', 'Burkina Faso'),
    (433561,  'fr', 'Burundi'),               (433561,  'en', 'Burundi'),                          (433561,  'es', 'Burundi'),
    (3374766, 'fr', 'Cap-Vert'),              (3374766, 'en', 'Cape Verde'),                       (3374766, 'es', 'Cabo Verde'),
    (2233387, 'fr', 'Cameroun'),              (2233387, 'en', 'Cameroon'),                         (2233387, 'es', 'Camerún'),
    (239880,  'fr', 'République centrafricaine'), (239880, 'en', 'Central African Republic'),      (239880,  'es', 'República Centroafricana'),
    (2434508, 'fr', 'Tchad'),                 (2434508, 'en', 'Chad'),                             (2434508, 'es', 'Chad'),
    (921929,  'fr', 'Comores'),               (921929,  'en', 'Comoros'),                          (921929,  'es', 'Comoras'),
    (2260494, 'fr', 'République du Congo'),   (2260494, 'en', 'Republic of the Congo'),            (2260494, 'es', 'República del Congo'),
    (203312,  'fr', 'République démocratique du Congo'), (203312, 'en', 'Democratic Republic of the Congo'), (203312, 'es', 'República Democrática del Congo'),
    (223816,  'fr', 'Djibouti'),              (223816,  'en', 'Djibouti'),                         (223816,  'es', 'Yibuti'),
    (357994,  'fr', 'Égypte'),                (357994,  'en', 'Egypt'),                            (357994,  'es', 'Egipto'),
    (2309096, 'fr', 'Guinée équatoriale'),    (2309096, 'en', 'Equatorial Guinea'),                (2309096, 'es', 'Guinea Ecuatorial'),
    (338010,  'fr', 'Érythrée'),              (338010,  'en', 'Eritrea'),                          (338010,  'es', 'Eritrea'),
    (934841,  'fr', 'Eswatini'),              (934841,  'en', 'Eswatini'),                         (934841,  'es', 'Esuatini'),
    (337996,  'fr', 'Éthiopie'),              (337996,  'en', 'Ethiopia'),                         (337996,  'es', 'Etiopía'),
    (2400553, 'fr', 'Gabon'),                 (2400553, 'en', 'Gabon'),                            (2400553, 'es', 'Gabón'),
    (2413451, 'fr', 'Gambie'),                (2413451, 'en', 'Gambia'),                           (2413451, 'es', 'Gambia'),
    (2300660, 'fr', 'Ghana'),                 (2300660, 'en', 'Ghana'),                            (2300660, 'es', 'Ghana'),
    (2420477, 'fr', 'Guinée'),                (2420477, 'en', 'Guinea'),                           (2420477, 'es', 'Guinea'),
    (2372248, 'fr', 'Guinée-Bissau'),         (2372248, 'en', 'Guinea-Bissau'),                    (2372248, 'es', 'Guinea-Bisáu'),
    (2287781, 'fr', 'Côte d''Ivoire'),        (2287781, 'en', 'Ivory Coast'),                      (2287781, 'es', 'Costa de Marfil'),
    (192950,  'fr', 'Kenya'),                 (192950,  'en', 'Kenya'),                            (192950,  'es', 'Kenia'),
    (932692,  'fr', 'Lesotho'),               (932692,  'en', 'Lesotho'),                          (932692,  'es', 'Lesoto'),
    (2275384, 'fr', 'Liberia'),               (2275384, 'en', 'Liberia'),                          (2275384, 'es', 'Liberia'),
    (2215636, 'fr', 'Libye'),                 (2215636, 'en', 'Libya'),                            (2215636, 'es', 'Libia'),
    (1062947, 'fr', 'Madagascar'),            (1062947, 'en', 'Madagascar'),                       (1062947, 'es', 'Madagascar'),
    (927384,  'fr', 'Malawi'),                (927384,  'en', 'Malawi'),                           (927384,  'es', 'Malaui'),
    (2453866, 'fr', 'Mali'),                  (2453866, 'en', 'Mali'),                             (2453866, 'es', 'Malí'),
    (2378080, 'fr', 'Mauritanie'),            (2378080, 'en', 'Mauritania'),                       (2378080, 'es', 'Mauritania'),
    (934292,  'fr', 'Maurice'),               (934292,  'en', 'Mauritius'),                        (934292,  'es', 'Mauricio'),
    (2542007, 'fr', 'Maroc'),                 (2542007, 'en', 'Morocco'),                          (2542007, 'es', 'Marruecos'),
    (1036973, 'fr', 'Mozambique'),            (1036973, 'en', 'Mozambique'),                       (1036973, 'es', 'Mozambique'),
    (3355338, 'fr', 'Namibie'),               (3355338, 'en', 'Namibia'),                          (3355338, 'es', 'Namibia'),
    (2440476, 'fr', 'Niger'),                 (2440476, 'en', 'Niger'),                            (2440476, 'es', 'Níger'),
    (2328926, 'fr', 'Nigeria'),               (2328926, 'en', 'Nigeria'),                          (2328926, 'es', 'Nigeria'),
    (49518,   'fr', 'Rwanda'),                (49518,   'en', 'Rwanda'),                           (49518,   'es', 'Ruanda'),
    (2410758, 'fr', 'Sao Tomé-et-Príncipe'), (2410758, 'en', 'São Tomé and Príncipe'),             (2410758, 'es', 'Santo Tomé y Príncipe'),
    (2245662, 'fr', 'Sénégal'),               (2245662, 'en', 'Senegal'),                          (2245662, 'es', 'Senegal'),
    (241170,  'fr', 'Seychelles'),            (241170,  'en', 'Seychelles'),                       (241170,  'es', 'Seychelles'),
    (2403846, 'fr', 'Sierra Leone'),          (2403846, 'en', 'Sierra Leone'),                     (2403846, 'es', 'Sierra Leona'),
    (51537,   'fr', 'Somalie'),               (51537,   'en', 'Somalia'),                          (51537,   'es', 'Somalia'),
    (953987,  'fr', 'Afrique du Sud'),        (953987,  'en', 'South Africa'),                     (953987,  'es', 'Sudáfrica'),
    (7909807, 'fr', 'Soudan du Sud'),         (7909807, 'en', 'South Sudan'),                      (7909807, 'es', 'Sudán del Sur'),
    (366755,  'fr', 'Soudan'),                (366755,  'en', 'Sudan'),                            (366755,  'es', 'Sudán'),
    (149590,  'fr', 'Tanzanie'),              (149590,  'en', 'Tanzania'),                         (149590,  'es', 'Tanzania'),
    (2363686, 'fr', 'Togo'),                  (2363686, 'en', 'Togo'),                             (2363686, 'es', 'Togo'),
    (2464461, 'fr', 'Tunisie'),               (2464461, 'en', 'Tunisia'),                          (2464461, 'es', 'Túnez'),
    (226074,  'fr', 'Ouganda'),               (226074,  'en', 'Uganda'),                           (226074,  'es', 'Uganda'),
    (895949,  'fr', 'Zambie'),                (895949,  'en', 'Zambia'),                           (895949,  'es', 'Zambia'),
    (878675,  'fr', 'Zimbabwe'),              (878675,  'en', 'Zimbabwe'),                         (878675,  'es', 'Zimbabue'),
    -- Amérique
    (3576396, 'fr', 'Antigua-et-Barbuda'),    (3576396, 'en', 'Antigua and Barbuda'),              (3576396, 'es', 'Antigua y Barbuda'),
    (3865483, 'fr', 'Argentine'),             (3865483, 'en', 'Argentina'),                        (3865483, 'es', 'Argentina'),
    (3572887, 'fr', 'Bahamas'),               (3572887, 'en', 'Bahamas'),                          (3572887, 'es', 'Bahamas'),
    (3374084, 'fr', 'Barbade'),               (3374084, 'en', 'Barbados'),                         (3374084, 'es', 'Barbados'),
    (3582678, 'fr', 'Belize'),                (3582678, 'en', 'Belize'),                           (3582678, 'es', 'Belice'),
    (3923057, 'fr', 'Bolivie'),               (3923057, 'en', 'Bolivia'),                          (3923057, 'es', 'Bolivia'),
    (3469034, 'fr', 'Brésil'),                (3469034, 'en', 'Brazil'),                           (3469034, 'es', 'Brasil'),
    (6251999, 'fr', 'Canada'),                (6251999, 'en', 'Canada'),                           (6251999, 'es', 'Canadá'),
    (3895114, 'fr', 'Chili'),                 (3895114, 'en', 'Chile'),                            (3895114, 'es', 'Chile'),
    (3686110, 'fr', 'Colombie'),              (3686110, 'en', 'Colombia'),                         (3686110, 'es', 'Colombia'),
    (3624060, 'fr', 'Costa Rica'),            (3624060, 'en', 'Costa Rica'),                       (3624060, 'es', 'Costa Rica'),
    (3562981, 'fr', 'Cuba'),                  (3562981, 'en', 'Cuba'),                             (3562981, 'es', 'Cuba'),
    (3575830, 'fr', 'Dominique'),             (3575830, 'en', 'Dominica'),                         (3575830, 'es', 'Dominica'),
    (3508796, 'fr', 'République dominicaine'),(3508796, 'en', 'Dominican Republic'),               (3508796, 'es', 'República Dominicana'),
    (3658394, 'fr', 'Équateur'),              (3658394, 'en', 'Ecuador'),                          (3658394, 'es', 'Ecuador'),
    (3585968, 'fr', 'Salvador'),              (3585968, 'en', 'El Salvador'),                      (3585968, 'es', 'El Salvador'),
    (3580239, 'fr', 'Grenade'),               (3580239, 'en', 'Grenada'),                          (3580239, 'es', 'Granada'),
    (3595528, 'fr', 'Guatemala'),             (3595528, 'en', 'Guatemala'),                        (3595528, 'es', 'Guatemala'),
    (3378535, 'fr', 'Guyana'),                (3378535, 'en', 'Guyana'),                           (3378535, 'es', 'Guyana'),
    (3723988, 'fr', 'Haïti'),                 (3723988, 'en', 'Haiti'),                            (3723988, 'es', 'Haití'),
    (3608932, 'fr', 'Honduras'),              (3608932, 'en', 'Honduras'),                         (3608932, 'es', 'Honduras'),
    (3489940, 'fr', 'Jamaïque'),              (3489940, 'en', 'Jamaica'),                          (3489940, 'es', 'Jamaica'),
    (3996063, 'fr', 'Mexique'),               (3996063, 'en', 'Mexico'),                           (3996063, 'es', 'México'),
    (3617476, 'fr', 'Nicaragua'),             (3617476, 'en', 'Nicaragua'),                        (3617476, 'es', 'Nicaragua'),
    (3703430, 'fr', 'Panama'),                (3703430, 'en', 'Panama'),                           (3703430, 'es', 'Panamá'),
    (3437598, 'fr', 'Paraguay'),              (3437598, 'en', 'Paraguay'),                         (3437598, 'es', 'Paraguay'),
    (3932488, 'fr', 'Pérou'),                 (3932488, 'en', 'Peru'),                             (3932488, 'es', 'Perú'),
    (3575174, 'fr', 'Saint-Christophe-et-Niévès'), (3575174, 'en', 'Saint Kitts and Nevis'),       (3575174, 'es', 'San Cristóbal y Nieves'),
    (3576468, 'fr', 'Sainte-Lucie'),          (3576468, 'en', 'Saint Lucia'),                      (3576468, 'es', 'Santa Lucía'),
    (3577815, 'fr', 'Saint-Vincent-et-les-Grenadines'), (3577815, 'en', 'Saint Vincent and the Grenadines'), (3577815, 'es', 'San Vicente y las Granadinas'),
    (3382998, 'fr', 'Suriname'),              (3382998, 'en', 'Suriname'),                         (3382998, 'es', 'Surinam'),
    (3573591, 'fr', 'Trinité-et-Tobago'),     (3573591, 'en', 'Trinidad and Tobago'),              (3573591, 'es', 'Trinidad y Tobago'),
    (6252001, 'fr', 'États-Unis'),            (6252001, 'en', 'United States'),                    (6252001, 'es', 'Estados Unidos'),
    (3439705, 'fr', 'Uruguay'),               (3439705, 'en', 'Uruguay'),                          (3439705, 'es', 'Uruguay'),
    (3625428, 'fr', 'Venezuela'),             (3625428, 'en', 'Venezuela'),                        (3625428, 'es', 'Venezuela'),
    -- Asie
    (1149361, 'fr', 'Afghanistan'),           (1149361, 'en', 'Afghanistan'),                      (1149361, 'es', 'Afganistán'),
    (174982,  'fr', 'Arménie'),               (174982,  'en', 'Armenia'),                          (174982,  'es', 'Armenia'),
    (587116,  'fr', 'Azerbaïdjan'),           (587116,  'en', 'Azerbaijan'),                       (587116,  'es', 'Azerbaiyán'),
    (290291,  'fr', 'Bahreïn'),               (290291,  'en', 'Bahrain'),                          (290291,  'es', 'Bahréin'),
    (1210997, 'fr', 'Bangladesh'),            (1210997, 'en', 'Bangladesh'),                       (1210997, 'es', 'Bangladesh'),
    (1252634, 'fr', 'Bhoutan'),               (1252634, 'en', 'Bhutan'),                           (1252634, 'es', 'Bután'),
    (1820814, 'fr', 'Brunei'),                (1820814, 'en', 'Brunei'),                           (1820814, 'es', 'Brunéi'),
    (1831722, 'fr', 'Cambodge'),              (1831722, 'en', 'Cambodia'),                         (1831722, 'es', 'Camboya'),
    (1814991, 'fr', 'Chine'),                 (1814991, 'en', 'China'),                            (1814991, 'es', 'China'),
    (146669,  'fr', 'Chypre'),                (146669,  'en', 'Cyprus'),                           (146669,  'es', 'Chipre'),
    (614540,  'fr', 'Géorgie'),               (614540,  'en', 'Georgia'),                          (614540,  'es', 'Georgia'),
    (1269750, 'fr', 'Inde'),                  (1269750, 'en', 'India'),                            (1269750, 'es', 'India'),
    (1643084, 'fr', 'Indonésie'),             (1643084, 'en', 'Indonesia'),                        (1643084, 'es', 'Indonesia'),
    (130758,  'fr', 'Iran'),                  (130758,  'en', 'Iran'),                             (130758,  'es', 'Irán'),
    (99237,   'fr', 'Irak'),                  (99237,   'en', 'Iraq'),                             (99237,   'es', 'Irak'),
    (294640,  'fr', 'Israël'),                (294640,  'en', 'Israel'),                           (294640,  'es', 'Israel'),
    (1861060, 'fr', 'Japon'),                 (1861060, 'en', 'Japan'),                            (1861060, 'es', 'Japón'),
    (248816,  'fr', 'Jordanie'),              (248816,  'en', 'Jordan'),                           (248816,  'es', 'Jordania'),
    (1522867, 'fr', 'Kazakhstan'),            (1522867, 'en', 'Kazakhstan'),                       (1522867, 'es', 'Kazajistán'),
    (285570,  'fr', 'Koweït'),                (285570,  'en', 'Kuwait'),                           (285570,  'es', 'Kuwait'),
    (1527747, 'fr', 'Kirghizistan'),          (1527747, 'en', 'Kyrgyzstan'),                       (1527747, 'es', 'Kirguistán'),
    (1655842, 'fr', 'Laos'),                  (1655842, 'en', 'Laos'),                             (1655842, 'es', 'Laos'),
    (272103,  'fr', 'Liban'),                 (272103,  'en', 'Lebanon'),                          (272103,  'es', 'Líbano'),
    (1733045, 'fr', 'Malaisie'),              (1733045, 'en', 'Malaysia'),                         (1733045, 'es', 'Malasia'),
    (1282028, 'fr', 'Maldives'),              (1282028, 'en', 'Maldives'),                         (1282028, 'es', 'Maldivas'),
    (2029969, 'fr', 'Mongolie'),              (2029969, 'en', 'Mongolia'),                         (2029969, 'es', 'Mongolia'),
    (1327865, 'fr', 'Myanmar'),               (1327865, 'en', 'Myanmar'),                          (1327865, 'es', 'Birmania'),
    (1282988, 'fr', 'Népal'),                 (1282988, 'en', 'Nepal'),                            (1282988, 'es', 'Nepal'),
    (1873107, 'fr', 'Corée du Nord'),         (1873107, 'en', 'North Korea'),                      (1873107, 'es', 'Corea del Norte'),
    (286963,  'fr', 'Oman'),                  (286963,  'en', 'Oman'),                             (286963,  'es', 'Omán'),
    (1168579, 'fr', 'Pakistan'),              (1168579, 'en', 'Pakistan'),                         (1168579, 'es', 'Pakistán'),
    (1694008, 'fr', 'Philippines'),           (1694008, 'en', 'Philippines'),                      (1694008, 'es', 'Filipinas'),
    (289688,  'fr', 'Qatar'),                 (289688,  'en', 'Qatar'),                            (289688,  'es', 'Catar'),
    (102358,  'fr', 'Arabie saoudite'),       (102358,  'en', 'Saudi Arabia'),                     (102358,  'es', 'Arabia Saudita'),
    (1880251, 'fr', 'Singapour'),             (1880251, 'en', 'Singapore'),                        (1880251, 'es', 'Singapur'),
    (1835841, 'fr', 'Corée du Sud'),          (1835841, 'en', 'South Korea'),                      (1835841, 'es', 'Corea del Sur'),
    (1227603, 'fr', 'Sri Lanka'),             (1227603, 'en', 'Sri Lanka'),                        (1227603, 'es', 'Sri Lanka'),
    (163843,  'fr', 'Syrie'),                 (163843,  'en', 'Syria'),                            (163843,  'es', 'Siria'),
    (1220409, 'fr', 'Tadjikistan'),           (1220409, 'en', 'Tajikistan'),                       (1220409, 'es', 'Tayikistán'),
    (1605651, 'fr', 'Thaïlande'),             (1605651, 'en', 'Thailand'),                         (1605651, 'es', 'Tailandia'),
    (1966436, 'fr', 'Timor oriental'),        (1966436, 'en', 'Timor-Leste'),                      (1966436, 'es', 'Timor Oriental'),
    (298795,  'fr', 'Turquie'),               (298795,  'en', 'Turkey'),                           (298795,  'es', 'Turquía'),
    (1220060, 'fr', 'Turkménistan'),          (1220060, 'en', 'Turkmenistan'),                     (1220060, 'es', 'Turkmenistán'),
    (290557,  'fr', 'Émirats arabes unis'),   (290557,  'en', 'United Arab Emirates'),             (290557,  'es', 'Emiratos Árabes Unidos'),
    (1512440, 'fr', 'Ouzbékistan'),           (1512440, 'en', 'Uzbekistan'),                       (1512440, 'es', 'Uzbekistán'),
    (1562822, 'fr', 'Vietnam'),               (1562822, 'en', 'Vietnam'),                          (1562822, 'es', 'Vietnam'),
    (69543,   'fr', 'Yémen'),                 (69543,   'en', 'Yemen'),                            (69543,   'es', 'Yemen'),
    -- Europe
    (783754,  'fr', 'Albanie'),               (783754,  'en', 'Albania'),                          (783754,  'es', 'Albania'),
    (3041565, 'fr', 'Andorre'),               (3041565, 'en', 'Andorra'),                          (3041565, 'es', 'Andorra'),
    (2782113, 'fr', 'Autriche'),              (2782113, 'en', 'Austria'),                          (2782113, 'es', 'Austria'),
    (630336,  'fr', 'Biélorussie'),           (630336,  'en', 'Belarus'),                          (630336,  'es', 'Bielorrusia'),
    (2802361, 'fr', 'Belgique'),              (2802361, 'en', 'Belgium'),                          (2802361, 'es', 'Bélgica'),
    (3277605, 'fr', 'Bosnie-Herzégovine'),    (3277605, 'en', 'Bosnia and Herzegovina'),           (3277605, 'es', 'Bosnia y Herzegovina'),
    (732800,  'fr', 'Bulgarie'),              (732800,  'en', 'Bulgaria'),                         (732800,  'es', 'Bulgaria'),
    (3202326, 'fr', 'Croatie'),               (3202326, 'en', 'Croatia'),                          (3202326, 'es', 'Croacia'),
    (3077311, 'fr', 'Tchéquie'),              (3077311, 'en', 'Czech Republic'),                   (3077311, 'es', 'República Checa'),
    (2623032, 'fr', 'Danemark'),              (2623032, 'en', 'Denmark'),                          (2623032, 'es', 'Dinamarca'),
    (453733,  'fr', 'Estonie'),               (453733,  'en', 'Estonia'),                          (453733,  'es', 'Estonia'),
    (660013,  'fr', 'Finlande'),              (660013,  'en', 'Finland'),                          (660013,  'es', 'Finlandia'),
    (3017382, 'fr', 'France'),                (3017382, 'en', 'France'),                           (3017382, 'es', 'Francia'),
    (2921044, 'fr', 'Allemagne'),             (2921044, 'en', 'Germany'),                          (2921044, 'es', 'Alemania'),
    (390903,  'fr', 'Grèce'),                 (390903,  'en', 'Greece'),                           (390903,  'es', 'Grecia'),
    (719819,  'fr', 'Hongrie'),               (719819,  'en', 'Hungary'),                          (719819,  'es', 'Hungría'),
    (2629691, 'fr', 'Islande'),               (2629691, 'en', 'Iceland'),                          (2629691, 'es', 'Islandia'),
    (2963597, 'fr', 'Irlande'),               (2963597, 'en', 'Ireland'),                          (2963597, 'es', 'Irlanda'),
    (3175395, 'fr', 'Italie'),                (3175395, 'en', 'Italy'),                            (3175395, 'es', 'Italia'),
    (458258,  'fr', 'Lettonie'),              (458258,  'en', 'Latvia'),                           (458258,  'es', 'Letonia'),
    (3042058, 'fr', 'Liechtenstein'),         (3042058, 'en', 'Liechtenstein'),                    (3042058, 'es', 'Liechtenstein'),
    (597427,  'fr', 'Lituanie'),              (597427,  'en', 'Lithuania'),                        (597427,  'es', 'Lituania'),
    (2960313, 'fr', 'Luxembourg'),            (2960313, 'en', 'Luxembourg'),                       (2960313, 'es', 'Luxemburgo'),
    (2562770, 'fr', 'Malte'),                 (2562770, 'en', 'Malta'),                            (2562770, 'es', 'Malta'),
    (617790,  'fr', 'Moldavie'),              (617790,  'en', 'Moldova'),                          (617790,  'es', 'Moldavia'),
    (2993457, 'fr', 'Monaco'),                (2993457, 'en', 'Monaco'),                           (2993457, 'es', 'Mónaco'),
    (3194884, 'fr', 'Monténégro'),            (3194884, 'en', 'Montenegro'),                       (3194884, 'es', 'Montenegro'),
    (2750405, 'fr', 'Pays-Bas'),              (2750405, 'en', 'Netherlands'),                      (2750405, 'es', 'Países Bajos'),
    (718075,  'fr', 'Macédoine du Nord'),     (718075,  'en', 'North Macedonia'),                  (718075,  'es', 'Macedonia del Norte'),
    (607072,  'fr', 'Norvège'),               (607072,  'en', 'Norway'),                           (607072,  'es', 'Noruega'),
    (798544,  'fr', 'Pologne'),               (798544,  'en', 'Poland'),                           (798544,  'es', 'Polonia'),
    (2264397, 'fr', 'Portugal'),              (2264397, 'en', 'Portugal'),                         (2264397, 'es', 'Portugal'),
    (798549,  'fr', 'Roumanie'),              (798549,  'en', 'Romania'),                          (798549,  'es', 'Rumanía'),
    (2017370, 'fr', 'Russie'),                (2017370, 'en', 'Russia'),                           (2017370, 'es', 'Rusia'),
    (3168068, 'fr', 'Saint-Marin'),           (3168068, 'en', 'San Marino'),                       (3168068, 'es', 'San Marino'),
    (6290252, 'fr', 'Serbie'),                (6290252, 'en', 'Serbia'),                           (6290252, 'es', 'Serbia'),
    (3057568, 'fr', 'Slovaquie'),             (3057568, 'en', 'Slovakia'),                         (3057568, 'es', 'Eslovaquia'),
    (3190538, 'fr', 'Slovénie'),              (3190538, 'en', 'Slovenia'),                         (3190538, 'es', 'Eslovenia'),
    (2510769, 'fr', 'Espagne'),               (2510769, 'en', 'Spain'),                            (2510769, 'es', 'España'),
    (2661886, 'fr', 'Suède'),                 (2661886, 'en', 'Sweden'),                           (2661886, 'es', 'Suecia'),
    (2658434, 'fr', 'Suisse'),                (2658434, 'en', 'Switzerland'),                      (2658434, 'es', 'Suiza'),
    (690791,  'fr', 'Ukraine'),               (690791,  'en', 'Ukraine'),                          (690791,  'es', 'Ucrania'),
    (2635167, 'fr', 'Royaume-Uni'),           (2635167, 'en', 'United Kingdom'),                   (2635167, 'es', 'Reino Unido'),
    -- Océanie
    (2077456, 'fr', 'Australie'),             (2077456, 'en', 'Australia'),                        (2077456, 'es', 'Australia'),
    (2205218, 'fr', 'Fidji'),                 (2205218, 'en', 'Fiji'),                             (2205218, 'es', 'Fiyi'),
    (4030945, 'fr', 'Kiribati'),              (4030945, 'en', 'Kiribati'),                         (4030945, 'es', 'Kiribati'),
    (2080185, 'fr', 'Îles Marshall'),         (2080185, 'en', 'Marshall Islands'),                 (2080185, 'es', 'Islas Marshall'),
    (2081918, 'fr', 'Micronésie'),            (2081918, 'en', 'Micronesia'),                       (2081918, 'es', 'Micronesia'),
    (2110425, 'fr', 'Nauru'),                 (2110425, 'en', 'Nauru'),                            (2110425, 'es', 'Nauru'),
    (2186224, 'fr', 'Nouvelle-Zélande'),      (2186224, 'en', 'New Zealand'),                      (2186224, 'es', 'Nueva Zelanda'),
    (1559582, 'fr', 'Palaos'),                (1559582, 'en', 'Palau'),                            (1559582, 'es', 'Palaos'),
    (2088628, 'fr', 'Papouasie-Nouvelle-Guinée'), (2088628, 'en', 'Papua New Guinea'),             (2088628, 'es', 'Papúa Nueva Guinea'),
    (4034894, 'fr', 'Samoa'),                 (4034894, 'en', 'Samoa'),                            (4034894, 'es', 'Samoa'),
    (2103350, 'fr', 'Îles Salomon'),          (2103350, 'en', 'Solomon Islands'),                  (2103350, 'es', 'Islas Salomón'),
    (4032283, 'fr', 'Tonga'),                 (4032283, 'en', 'Tonga'),                            (4032283, 'es', 'Tonga'),
    (2110297, 'fr', 'Tuvalu'),                (2110297, 'en', 'Tuvalu'),                           (2110297, 'es', 'Tuvalu'),
    (2134431, 'fr', 'Vanuatu'),               (2134431, 'en', 'Vanuatu'),                          (2134431, 'es', 'Vanuatu')
) AS t(geonames_id, lang_code, name) ON z.geonames_id = t.geonames_id
ON CONFLICT (zone_id, lang_code) DO UPDATE SET name = EXCLUDED.name;

-- Traductions des continents (GeoNames IDs officiels)
INSERT INTO t_zone_zone_i18n (zone_id, lang_code, name)
SELECT z.id, t.lang_code, t.name
FROM t_zone_zone z
JOIN (VALUES
    (6255146, 'fr', 'Afrique'),            (6255146, 'en', 'Africa'),            (6255146, 'es', 'África'),
    (6255149, 'fr', 'Amérique du Nord'),   (6255149, 'en', 'North America'),     (6255149, 'es', 'América del Norte'),
    (6255150, 'fr', 'Amérique du Sud'),    (6255150, 'en', 'South America'),     (6255150, 'es', 'América del Sur'),
    (6255147, 'fr', 'Asie'),               (6255147, 'en', 'Asia'),              (6255147, 'es', 'Asia'),
    (6255148, 'fr', 'Europe'),             (6255148, 'en', 'Europe'),            (6255148, 'es', 'Europa'),
    (6255151, 'fr', 'Océanie'),            (6255151, 'en', 'Oceania'),           (6255151, 'es', 'Oceanía'),
    (6255152, 'fr', 'Antarctique'),        (6255152, 'en', 'Antarctica'),        (6255152, 'es', 'Antártida')
) AS t(geonames_id, lang_code, name)
  ON z.geonames_id = t.geonames_id
ON CONFLICT (zone_id, lang_code) DO UPDATE SET name = EXCLUDED.name;


-- ============================================================
-- DONNÉES : Traductions UI (ZONE_)
-- ============================================================

INSERT INTO t_zone_text_key (text_code) VALUES
('ZONE_TITLE_ZONES'),
('ZONE_TITLE_ZONE_ADD'),
('ZONE_TITLE_ZONE_EDIT'),
('ZONE_LABEL_NAME'),
('ZONE_LABEL_TYPE'),
('ZONE_LABEL_PARENT'),
('ZONE_LABEL_COUNTRY_CODE'),
('ZONE_LABEL_GEONAMES_ID'),
('ZONE_LABEL_CHILDREN_LOADED'),
('ZONE_LABEL_STATUS'),
('ZONE_MSG_ZONE_ADDED'),
('ZONE_MSG_ZONE_UPDATED'),
('ZONE_MSG_ZONE_DELETED'),
('ZONE_ERR_LOAD_CHILDREN'),
('ZONE_ERR_GEONAMES_UNAVAILABLE'),
('ZONE_ERR_MISSING_FIELDS'),
('ZONE_BTN_LOAD_CHILDREN'),
('ZONE_BTN_SELECT'),
('ZONE_PLACEHOLDER_SEARCH')
ON CONFLICT (text_code) DO NOTHING;

INSERT INTO t_zone_text (text_code, lang_code, text_label)
SELECT t.text_code, t.lang_code, t.text_label
FROM (VALUES
    ('ZONE_TITLE_ZONES',              'fr', 'Zones géographiques'),
    ('ZONE_TITLE_ZONE_ADD',           'fr', 'Ajouter une zone'),
    ('ZONE_TITLE_ZONE_EDIT',          'fr', 'Modifier la zone'),
    ('ZONE_LABEL_NAME',               'fr', 'Nom'),
    ('ZONE_LABEL_TYPE',               'fr', 'Type'),
    ('ZONE_LABEL_PARENT',             'fr', 'Zone parente'),
    ('ZONE_LABEL_COUNTRY_CODE',       'fr', 'Code pays'),
    ('ZONE_LABEL_GEONAMES_ID',        'fr', 'ID GeoNames'),
    ('ZONE_LABEL_CHILDREN_LOADED',    'fr', 'Sous-zones chargées'),
    ('ZONE_LABEL_STATUS',             'fr', 'Statut'),
    ('ZONE_MSG_ZONE_ADDED',           'fr', 'Zone ajoutée avec succès.'),
    ('ZONE_MSG_ZONE_UPDATED',         'fr', 'Zone mise à jour avec succès.'),
    ('ZONE_MSG_ZONE_DELETED',         'fr', 'Zone supprimée.'),
    ('ZONE_ERR_LOAD_CHILDREN',        'fr', 'Impossible de charger les sous-zones.'),
    ('ZONE_ERR_GEONAMES_UNAVAILABLE', 'fr', 'Le service GeoNames est temporairement indisponible.'),
    ('ZONE_ERR_MISSING_FIELDS',       'fr', 'Champs obligatoires manquants.'),
    ('ZONE_BTN_LOAD_CHILDREN',        'fr', 'Charger les sous-zones'),
    ('ZONE_BTN_SELECT',               'fr', 'Sélectionner'),
    ('ZONE_PLACEHOLDER_SEARCH',       'fr', 'Rechercher une zone...'),
    ('ZONE_TITLE_ZONES',              'en', 'Geographic zones'),
    ('ZONE_TITLE_ZONE_ADD',           'en', 'Add a zone'),
    ('ZONE_TITLE_ZONE_EDIT',          'en', 'Edit zone'),
    ('ZONE_LABEL_NAME',               'en', 'Name'),
    ('ZONE_LABEL_TYPE',               'en', 'Type'),
    ('ZONE_LABEL_PARENT',             'en', 'Parent zone'),
    ('ZONE_LABEL_COUNTRY_CODE',       'en', 'Country code'),
    ('ZONE_LABEL_GEONAMES_ID',        'en', 'GeoNames ID'),
    ('ZONE_LABEL_CHILDREN_LOADED',    'en', 'Sub-zones loaded'),
    ('ZONE_LABEL_STATUS',             'en', 'Status'),
    ('ZONE_MSG_ZONE_ADDED',           'en', 'Zone added successfully.'),
    ('ZONE_MSG_ZONE_UPDATED',         'en', 'Zone updated successfully.'),
    ('ZONE_MSG_ZONE_DELETED',         'en', 'Zone deleted.'),
    ('ZONE_ERR_LOAD_CHILDREN',        'en', 'Unable to load sub-zones.'),
    ('ZONE_ERR_GEONAMES_UNAVAILABLE', 'en', 'GeoNames service is temporarily unavailable.'),
    ('ZONE_ERR_MISSING_FIELDS',       'en', 'Required fields are missing.'),
    ('ZONE_BTN_LOAD_CHILDREN',        'en', 'Load sub-zones'),
    ('ZONE_BTN_SELECT',               'en', 'Select'),
    ('ZONE_PLACEHOLDER_SEARCH',       'en', 'Search a zone...'),
    ('ZONE_TITLE_ZONES',              'es', 'Zonas geográficas'),
    ('ZONE_TITLE_ZONE_ADD',           'es', 'Añadir una zona'),
    ('ZONE_TITLE_ZONE_EDIT',          'es', 'Editar zona'),
    ('ZONE_LABEL_NAME',               'es', 'Nombre'),
    ('ZONE_LABEL_TYPE',               'es', 'Tipo'),
    ('ZONE_LABEL_PARENT',             'es', 'Zona padre'),
    ('ZONE_LABEL_COUNTRY_CODE',       'es', 'Código de país'),
    ('ZONE_LABEL_GEONAMES_ID',        'es', 'ID GeoNames'),
    ('ZONE_LABEL_CHILDREN_LOADED',    'es', 'Sub-zonas cargadas'),
    ('ZONE_LABEL_STATUS',             'es', 'Estado'),
    ('ZONE_MSG_ZONE_ADDED',           'es', 'Zona añadida con éxito.'),
    ('ZONE_MSG_ZONE_UPDATED',         'es', 'Zona actualizada con éxito.'),
    ('ZONE_MSG_ZONE_DELETED',         'es', 'Zona eliminada.'),
    ('ZONE_ERR_LOAD_CHILDREN',        'es', 'No se pueden cargar las sub-zonas.'),
    ('ZONE_ERR_GEONAMES_UNAVAILABLE', 'es', 'El servicio GeoNames no está disponible temporalmente.'),
    ('ZONE_ERR_MISSING_FIELDS',       'es', 'Faltan campos obligatorios.'),
    ('ZONE_BTN_LOAD_CHILDREN',        'es', 'Cargar sub-zonas'),
    ('ZONE_BTN_SELECT',               'es', 'Seleccionar'),
    ('ZONE_PLACEHOLDER_SEARCH',       'es', 'Buscar una zona...')
) AS t(text_code, lang_code, text_label)
ON CONFLICT (text_code, lang_code) DO UPDATE SET text_label = EXCLUDED.text_label;

-- >>>>>>>>>> module/main/database/main.sql

-- ============================================================
-- Module : main
-- ============================================================
-- Ce module ne possède pas de tables propres.
-- Les langues du système sont gérées dans le module lang.
-- Voir : module/lang/database/lang.sql
-- ============================================================

-- >>>>>>>>>> module/sport/database/sport.sql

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

COMMIT;
