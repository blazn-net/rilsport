<?php
namespace Core;

/*
 * Page d'erreur aux couleurs du site (en-tête, menu, pied de page)
 *
 * Remplace les die('message') en texte brut :
 *   \Core\ErrorPage::show(403, $txt['SYS_ERR_ADMIN_ONLY'] ?? 'SYS_ERR_ADMIN_ONLY');
 * Envoie le code HTTP, affiche la page puis arrête la requête.
 */
class ErrorPage {

    /**
     * Icône Metro UI et clé du titre selon le code HTTP.
     */
    private const PAGES = [
        403 => ['icon' => 'mif-blocked', 'title' => 'SYS_ERR_TITLE_403'],
        404 => ['icon' => 'mif-search',  'title' => 'SYS_ERR_TITLE_404'],
    ];

    public static function show(int $httpCode, string $message): void {
        http_response_code($httpCode);

        $txt   = Language::load('system');
        $page  = self::PAGES[$httpCode] ?? ['icon' => 'mif-warning', 'title' => 'SYS_ERR_TITLE'];
        $title = $txt[$page['title']] ?? $page['title'];

        $data = [
            'txt'       => $txt,
            'title'     => $title . ' - ' . SITENAME,
            'errorCode' => $httpCode,
            'errorIcon' => $page['icon'],
            'errorTitle'=> $title,
            'errorText' => $message,
        ];

        $view = new Controller();
        $view->view('system/header', $data);
        $view->view('system/navview', $data);
        $view->view('system/error', $data);
        $view->view('system/footer', $data);
        exit;
    }
}
