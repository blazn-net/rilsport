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
