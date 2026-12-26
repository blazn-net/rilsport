<?php
namespace Module\Lang\Controller;

use Core\Controller;

class Lang extends Controller {
    private $langModel;

    public function __construct() {
        if (!\Core\Auth::isAdmin()) {
            $txt = array_merge($this->loadLanguage('system'), $this->loadLanguage('user'), $this->loadLanguage('lang'));
            $_SESSION['flash_error'] = $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED';
            $this->redirect('');
        }

        $this->langModel = $this->model('lang/Lang');
    }

    public function index($id = null) {
        $txt      = array_merge($this->loadLanguage('system'), $this->loadLanguage('user'), $this->loadLanguage('lang'));
        $langData = null;

        if ($id) {
            $langData = $this->langModel->getLangByCode($id);
            if (!$langData) {
                return $this->redirect('lang/langs');
            }
        }

        $data = [
            'txt'     => $txt,
            'title'   => ($id ? 'Modifier la langue' : 'Ajouter une langue') . ' - ' . SITENAME,
            'lang'    => $langData ? (object) $langData : null,
            'mode'    => $id ? 'edit' : 'add',
            'error'   => $_SESSION['flash_error'] ?? '',
            'message' => $_SESSION['flash_message'] ?? ''
        ];

        unset($_SESSION['flash_message']);
        unset($_SESSION['flash_error']);

        if ($_SERVER['REQUEST_METHOD'] == 'POST') {
            $postData = [
                'lang_code' => $id ? $id : trim($_POST['lang_code'] ?? ''),
                'lang_name' => trim($_POST['lang_name'] ?? ''),
                'lang_flag' => trim($_POST['lang_flag'] ?? ''),
                'status_id' => \Core\Status::fromInput($_POST['status_id'] ?? ($id ? $langData['status_id'] : null)),
                'user_id'   => $_SESSION['user_id'] ?? 1
            ];

            if (empty($postData['lang_code']) || empty($postData['lang_name'])) {
                $data['error'] = $txt['LANG_ERR_MISSING_LANG_FIELDS'] ?? 'LANG_ERR_MISSING_LANG_FIELDS';
                $data['lang']  = (object) $_POST;
            } else {
                try {
                    if ($id) {
                        // Modification (keeping the original code in the array)
                        $postData['lang_code'] = $id;
                        $this->langModel->updateLang($postData);

                        $_SESSION['flash_message'] = $txt['LANG_MSG_LANG_UPDATED'] ?? 'LANG_MSG_LANG_UPDATED';
                        return $this->redirect('lang/' . urlencode($id));
                    } else {
                        // Ajout
                        $this->langModel->addLang($postData);

                        $_SESSION['flash_message'] = $txt['LANG_MSG_LANG_ADDED'] ?? 'LANG_MSG_LANG_ADDED';
                        return $this->redirect('lang/langs');
                    }
                } catch (\Exception $e) {
                    $data['error'] = ($txt['USER_ERR_UPDATE_FAIL'] ?? 'USER_ERR_UPDATE_FAIL') . $e->getMessage();
                    $data['lang']  = (object) $_POST;
                }
            }
        }

        $this->view('system/header', $data);
        $this->view('system/navview', $data);
        $this->view('lang/lang', $data);
        $this->view('system/footer', $data);
    }

    public function delete($lang_code) {
        $txt = array_merge($this->loadLanguage('system'), $this->loadLanguage('user'), $this->loadLanguage('lang'));
        if (!empty($lang_code)) {
            try {
                $user_id = $_SESSION['user_id'] ?? 1;
                $this->langModel->softDeleteLang($lang_code, $user_id);
                $row = $this->langModel->getLangByCode($lang_code);
                $_SESSION['flash_message'] = \Core\Status::changedMessage(\Core\Status::DRAFT, $row['lang_name'] ?? $lang_code, $txt);
            } catch (\Exception $e) {
                $_SESSION['flash_error'] = ($txt['LANG_ERR_DEACTIVATE_LANG'] ?? 'LANG_ERR_DEACTIVATE_LANG') . $e->getMessage();
            }
        }
        return $this->redirect('lang/langs');
    }

    public function activate($lang_code) {
        $txt = array_merge($this->loadLanguage('system'), $this->loadLanguage('user'), $this->loadLanguage('lang'));
        if (!empty($lang_code)) {
            try {
                $user_id = $_SESSION['user_id'] ?? 1;
                $this->langModel->activateLang($lang_code, $user_id);
                $row = $this->langModel->getLangByCode($lang_code);
                $_SESSION['flash_message'] = \Core\Status::changedMessage(\Core\Status::VAL, $row['lang_name'] ?? $lang_code, $txt);
            } catch (\Exception $e) {
                $_SESSION['flash_error'] = ($txt['LANG_ERR_ACTIVATE_LANG'] ?? 'LANG_ERR_ACTIVATE_LANG') . $e->getMessage();
            }
        }
        return $this->redirect('lang/langs');
    }

    public function forcedelete($lang_code) {
        $txt = array_merge($this->loadLanguage('system'), $this->loadLanguage('user'), $this->loadLanguage('lang'));
        if (!empty($lang_code)) {
            try {
                $this->langModel->forceDeleteLang($lang_code);
                $_SESSION['flash_message'] = $txt['LANG_SUCCESS_DELETE_LANG'] ?? 'LANG_SUCCESS_DELETE_LANG';
            } catch (\Exception $e) {
                $_SESSION['flash_error'] = ($txt['LANG_ERR_DELETE_LANG'] ?? 'LANG_ERR_DELETE_LANG') . $e->getMessage();
            }
        }
        return $this->redirect('lang/langs');
    }
}
