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

// Gestion de la langue
if (isset($_GET['lang']) && in_array($_GET['lang'], ['fr', 'en', 'es'])) {
    $_SESSION['lang'] = $_GET['lang'];
}

// Inclusion de l'initialiseur
require_once 'core/init.php';

use Core\App;

// Initialisation de la classe App (Routeur)
$app = new App();

