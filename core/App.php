<?php
namespace Core;

/*
 * Classe de Routage App Core
 * Formatte l'URL et instancie le bon Contrôleur
 */
class App
{
    protected $currentModule = 'main';
    protected $currentController = 'Main';
    protected $currentMethod = 'index';
    protected $params = [];

    /**
     * Actions d'écriture accessibles sans le rôle admin ("module/contrôleur/méthode", en minuscules).
     * Toute autre écriture exige le rôle admin (voir Core\Auth).
     */
    public const PUBLIC_WRITE_ROUTES = ['user/auth/login', 'user/auth/logout', 'user/auth/register'];

    /**
     * Méthodes ou paramètres d'URL qui ouvrent un formulaire de saisie (GET compris).
     */
    public const WRITE_ACTIONS = ['add', 'edit', 'score'];

    public function __construct()
    {
        // Protection CSRF : toute requête POST doit porter un jeton valide
        if (Csrf::isPost() && !Csrf::isValid()) {
            Csrf::reject();
        }

        $urlOrig = $this->getUrl();
        if (empty($urlOrig)) {
            $urlOrig = ['main', 'main', 'index'];
        }
        $url = $urlOrig;

        // 1. Module Routing
        if (isset($url[0]) && is_dir('module/' . $url[0] . '/controller')) {
            $this->currentModule = $url[0];
            unset($url[0]);
            $url = $url ? array_values($url) : [];

            // 2. Load module controller
            if (isset($url[0])) {
                // Alias : mappe les pages nommées vers leur controller
                // Ex: /user/login → Controller Auth
                $aliases = [
                    'user' => [
                        'login'    => 'Auth',
                        'register' => 'Auth',
                        'logout'   => 'Auth',
                    ]
                ];

                $candidateClass = str_replace('-', '', ucwords($url[0], '-'));
                $candidateFile  = 'module/' . $this->currentModule . '/controller/' . $candidateClass . '.php';

                $controllerAliases = [
                    'sport' => [
                        'match' => 'SportMatch',
                    ]
                ];

                if (isset($controllerAliases[$this->currentModule][$url[0]])) {
                    $this->currentController = $controllerAliases[$this->currentModule][$url[0]];
                    unset($url[0]);
                } elseif (isset($aliases[$this->currentModule][$url[0]])) {
                    // On garde $url[0] intact : il sera récupéré comme méthode juste après
                    $this->currentController = $aliases[$this->currentModule][$url[0]];
                } elseif (file_exists($candidateFile)) {
                    // Contrôleur spécifique existant (ex: /lang/langs → Controller Langs)
                    $this->currentController = $candidateClass;
                    unset($url[0]);
                } else {
                    // Contrôleur par défaut du module (ex: /lang/en ou /user/1 → Controller Lang / User, param 'en' / '1')
                    $this->currentController = ucwords($this->currentModule);
                }
            } else {
                $this->currentController = ucwords($this->currentModule);
            }
        }

        $controllerName = $this->currentController;
        $className = '\\Module\\' . ucfirst($this->currentModule) . '\\Controller\\' . $this->currentController;

        if (class_exists($className)) {
            $this->currentController = new $className;
        } else {
            $txt = \Core\Language::load('system');
            ErrorPage::show(404, sprintf($txt['SYS_ERR_CONTROLLER_NOT_FOUND'] ?? 'SYS_ERR_CONTROLLER_NOT_FOUND', $className));
        }

        // Re-index
        $url = $url ? array_values($url) : [];

        // Check for method in controller
        if (isset($url[0])) {
            if (method_exists($this->currentController, $url[0])) {
                $this->currentMethod = $url[0];
                unset($url[0]);
            }
        }

        // Protection CSRF : les actions qui modifient des données sont interdites en GET
        if (in_array(strtolower($this->currentMethod), Csrf::POST_ONLY_METHODS, true) && !Csrf::isPost()) {
            Csrf::reject();
        }

        // Setup params
        $this->params = $url ? array_values($url) : [];

        // Droits : toute écriture (POST, formulaire add / edit / score) est réservée à l'admin
        $route = strtolower($this->currentModule . '/' . $controllerName . '/' . $this->currentMethod);
        if (!in_array($route, self::PUBLIC_WRITE_ROUTES, true) && $this->isWriteRequest()) {
            Auth::requireAdmin();
        }

        call_user_func_array([$this->currentController, $this->currentMethod], $this->params);
    }

    /**
     * Indique si la requête modifie des données ou ouvre un formulaire de saisie :
     * requête POST, ou méthode / paramètre d'URL listé dans WRITE_ACTIONS
     * (ex. /zone/add, /sport/match/score/12, /sport/club/edit/RIL, /sport/club/RIL/edit).
     */
    protected function isWriteRequest(): bool
    {
        if (Csrf::isPost()) {
            return true;
        }
        $parts = array_merge([$this->currentMethod], $this->params);
        foreach ($parts as $part) {
            if (is_string($part) && in_array(strtolower($part), self::WRITE_ACTIONS, true)) {
                return true;
            }
        }
        return false;
    }

    public function getUrl()
    {
        if (isset($_GET['url'])) {
            $url = rtrim($_GET['url'], '/');
            $url = filter_var($url, FILTER_SANITIZE_URL);
            $url = explode('/', $url);
            return $url;
        }
        return [];
    }
}
