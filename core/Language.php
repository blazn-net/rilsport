<?php
namespace Core;

class Language {
    private static $db = null;

    /** Dictionnaires déjà chargés pendant la requête : [module|langue => dictionnaire] */
    private static $cache = [];

    /** Langues actives (t_lang_lang), lues une seule fois par requête */
    private static $systemLanguages = null;

    private static function db(): Database {
        if (self::$db === null) {
            self::$db = new Database();
        }
        return self::$db;
    }

    /**
     * Langue courante : celle de la session, sinon DEFAULT_LANG.
     * (index.php retire de la session une langue qui n'est plus active.)
     */
    public static function current(): string {
        return $_SESSION['lang'] ?? DEFAULT_LANG;
    }

    /**
     * Charge le dictionnaire d'un module pour la langue courante.
     *
     * Pour chaque clé déclarée dans t_[module]_text_key, le texte retourné est :
     *   1. la traduction dans la langue courante ;
     *   2. sinon la traduction dans la langue par défaut (DEFAULT_LANG) ;
     *   3. sinon le code du texte lui-même (ex: 'SPORT_CLUBS_MGT'), pour repérer les traductions manquantes.
     *
     * Le résultat est mis en cache pour la durée de la requête.
     * Si les tables n'existent pas ou en cas d'erreur, retourne un tableau vide sans faire planter l'application.
     *
     * @param string $module Le nom du module (ex: 'system', 'user')
     * @return array Le dictionnaire associatif [code => texte]
     */
    public static function load($module) {
        $module = strtolower((string) $module);
        // Le nom du module sert à construire un nom de table : on n'accepte que [a-z0-9_]
        if (!preg_match('/^[a-z0-9_]+$/', $module)) {
            return [];
        }

        $lang = self::current();
        $cacheKey = $module . '|' . $lang;
        if (isset(self::$cache[$cacheKey])) {
            return self::$cache[$cacheKey];
        }

        $textTable = "t_{$module}_text";
        $keyTable  = "t_{$module}_text_key";
        $dict = [];

        try {
            // Une seule requête : langue courante, puis langue par défaut, puis code du texte.
            // Une traduction vide ('') compte comme absente : Lang::addLang() crée des traductions
            // vides pour chaque clé lors de l'ajout d'une langue.
            self::db()->query("
                SELECT k.text_code,
                       COALESCE(NULLIF(cur.text_label, ''), NULLIF(def.text_label, ''), k.text_code) AS text_label
                FROM {$keyTable} k
                LEFT JOIN {$textTable} cur ON cur.text_code = k.text_code AND cur.lang_code = :lang
                LEFT JOIN {$textTable} def ON def.text_code = k.text_code AND def.lang_code = :default_lang
            ");
            self::db()->bind(':lang', $lang);
            self::db()->bind(':default_lang', DEFAULT_LANG);
            $dict = self::rowsToDict(self::db()->resultSet());
        } catch (\PDOException $e) {
            // Table des clés absente : on se contente des traductions de la langue courante
            try {
                self::db()->query("SELECT text_code, text_label FROM {$textTable} WHERE lang_code = :lang AND text_label <> ''");
                self::db()->bind(':lang', $lang);
                $dict = self::rowsToDict(self::db()->resultSet());
            } catch (\PDOException $e) {
                // Si la table n'existe pas, on passe discrètement
            }
        }

        return self::$cache[$cacheKey] = $dict;
    }

    private static function rowsToDict($rows): array {
        $dict = [];
        foreach ($rows ?: [] as $row) {
            $row = is_object($row) ? (array) $row : $row;
            $dict[$row['text_code']] = $row['text_label'];
        }
        return $dict;
    }

    /**
     * Récupère la liste des langues actives du système (lue une seule fois par requête).
     * @return array Tableau des langues configurées
     */
    public static function getSystemLanguages() {
        if (self::$systemLanguages !== null) {
            return self::$systemLanguages;
        }

        $langs = [];
        try {
            self::db()->query("SELECT lang_code, lang_name, lang_flag FROM t_lang_lang WHERE status_id = " . Status::VAL . " ORDER BY lang_code ASC");
            foreach (self::db()->resultSet() ?: [] as $row) {
                // Ensure array shape if resultSet returns objects depending on PDO mode
                $langs[] = is_object($row) ? (array) $row : $row;
            }
        } catch (\PDOException $e) {
            // Si la table n'existe pas, on retourne une liste vide
        }

        return self::$systemLanguages = $langs;
    }

    /**
     * Indique si un code langue correspond à une langue active du système.
     * @param string $code Code langue (ex: 'fr')
     * @return bool
     */
    public static function isSystemLanguage(string $code): bool {
        foreach (self::getSystemLanguages() as $lang) {
            if ($lang['lang_code'] === $code) {
                return true;
            }
        }
        return false;
    }
}
