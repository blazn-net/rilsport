<?php
namespace Core;

/*
 * Protection CSRF (Cross-Site Request Forgery)
 *
 * - Un jeton aléatoire est stocké en session (un par session).
 * - Tout formulaire POST doit l'envoyer dans le champ caché `csrf_token`
 *   (Csrf::field()), ou dans l'en-tête HTTP `X-CSRF-Token` pour les appels AJAX.
 * - Le routeur (Core\App) refuse toute requête POST sans jeton valide,
 *   et refuse en GET les actions qui modifient des données (Csrf::POST_ONLY_METHODS).
 */
class Csrf {
    public const FIELD  = 'csrf_token';
    public const HEADER = 'HTTP_X_CSRF_TOKEN';

    /**
     * Méthodes de contrôleur qui modifient des données : POST obligatoire.
     */
    public const POST_ONLY_METHODS = ['delete', 'forcedelete', 'activate', 'disable', 'reset', 'recalculate', 'logout'];

    /**
     * Retourne le jeton de la session (le crée au premier appel).
     */
    public static function token(): string {
        if (empty($_SESSION[self::FIELD])) {
            $_SESSION[self::FIELD] = bin2hex(random_bytes(32));
        }
        return $_SESSION[self::FIELD];
    }

    /**
     * Champ caché à placer dans chaque <form method="POST">.
     */
    public static function field(): string {
        return '<input type="hidden" name="' . self::FIELD . '" value="' . htmlspecialchars(self::token()) . '">';
    }

    /**
     * Vérifie le jeton envoyé (champ POST ou en-tête X-CSRF-Token).
     */
    public static function isValid(): bool {
        $sent = $_POST[self::FIELD] ?? ($_SERVER[self::HEADER] ?? '');
        $expected = $_SESSION[self::FIELD] ?? '';
        return is_string($sent) && $expected !== '' && hash_equals($expected, $sent);
    }

    /**
     * Indique si la requête courante est un POST.
     */
    public static function isPost(): bool {
        return ($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'POST';
    }

    /**
     * Arrête la requête avec une erreur 403.
     */
    public static function reject(): void {
        http_response_code(403);
        $txt = Language::load('system');
        die(htmlspecialchars($txt['SYS_ERR_CSRF'] ?? 'Requête refusée : jeton de sécurité invalide ou expiré. Rechargez la page et réessayez.'));
    }
}
