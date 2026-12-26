<?php
namespace Core;

/*
 * Droits d'accès selon le rôle
 *
 * - Point unique pour savoir si l'utilisateur est connecté ou admin :
 *   ne pas recoder le test sur $_SESSION['roles'] ailleurs.
 * - Le routeur (Core\App) exige le rôle admin pour toute écriture
 *   (requête POST, formulaires add / edit / score), sauf App::PUBLIC_WRITE_ROUTES.
 */
class Auth {

    /**
     * Indique si un utilisateur est connecté.
     */
    public static function isLoggedIn(): bool {
        return !empty($_SESSION['user_id']);
    }

    /**
     * Indique si l'utilisateur connecté possède le rôle admin.
     */
    public static function isAdmin(): bool {
        return self::isLoggedIn()
            && isset($_SESSION['roles'])
            && is_array($_SESSION['roles'])
            && in_array('admin', $_SESSION['roles']);
    }

    /**
     * Exige le rôle admin :
     * - non connecté : renvoi vers la page de connexion avec un message ;
     * - connecté sans le rôle admin : erreur 403.
     */
    public static function requireAdmin(): void {
        if (self::isAdmin()) {
            return;
        }

        $txt = Language::load('system');

        if (!self::isLoggedIn()) {
            $_SESSION['flash_error'] = $txt['SYS_ERR_LOGIN_REQUIRED'] ?? 'SYS_ERR_LOGIN_REQUIRED';
            header('Location: ' . URLROOT . '/user/login');
            exit;
        }

        ErrorPage::show(403, $txt['SYS_ERR_ADMIN_ONLY'] ?? 'SYS_ERR_ADMIN_ONLY');
    }
}
