<?php
namespace Module\Lang\Controller;

use Core\Controller;

class Langs extends Controller {
    private $langModel;

    public function __construct() {
        if (!isset($_SESSION['user_id']) || !isset($_SESSION['roles']) || !in_array('admin', $_SESSION['roles'])) {
            $txt = array_merge($this->loadLanguage('system'), $this->loadLanguage('user'), $this->loadLanguage('lang'));
            $_SESSION['flash_error'] = $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED';
            $this->redirect('');
        }

        $this->langModel = $this->model('lang/Lang');
    }

    public function index() {
        $txt    = array_merge($this->loadLanguage('system'), $this->loadLanguage('user'), $this->loadLanguage('lang'));
        $search = trim($_GET['search'] ?? '');
        $langs  = $this->langModel->getAllLangs($search);

        $data = [
            'txt'     => $txt,
            'title'   => ($txt['LANG_LANGS_MGT'] ?? 'LANG_LANGS_MGT') . ' - ' . SITENAME,
            'langs'   => $langs,
            'search'  => $search,
            'isAdmin' => true,   // accès réservé aux admins (vérifié dans __construct)
            'message' => $_SESSION['flash_message'] ?? '',
            'error'   => $_SESSION['flash_error'] ?? ''
        ];

        unset($_SESSION['flash_message']);
        unset($_SESSION['flash_error']);

        $this->view('system/header', $data);
        $this->view('system/navview', $data);
        $this->view('lang/langs', $data);
        $this->view('system/footer', $data);
    }
}
