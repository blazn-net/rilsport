<?php
// Point d'entrée principal de l'application
// Cookie de session durci : inaccessible au JavaScript, non envoyé par les
// requêtes POST venant d'un autre site (défense en profondeur avec le jeton CSRF)
session_set_cookie_params([
    'httponly' => true,
    'samesite' => 'Lax',
    'secure'   => !empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off',
]);
session_start();

// Inclusion de l'initialiseur (configuration + autoloader, requis par Core\Language)
require_once 'core/init.php';

use Core\App;
use Core\Language;

// Gestion de la langue : seules les langues actives de t_lang_lang sont acceptées
if (isset($_GET['lang']) && is_string($_GET['lang']) && Language::isSystemLanguage($_GET['lang'])) {
    $_SESSION['lang'] = $_GET['lang'];
}

// Langue de la session désactivée entre-temps : on revient à la langue par défaut (DEFAULT_LANG)
if (isset($_SESSION['lang']) && !Language::isSystemLanguage($_SESSION['lang'])) {
    unset($_SESSION['lang']);
}

// Initialisation de la classe App (Routeur)
$app = new App();

