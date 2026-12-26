<?php
namespace Module\Sport\Controller;

use Core\EntityController;

class Sport extends EntityController {
    protected bool $requireAdmin = true;
    private $sportModel;

    public function __construct() {
        $this->requireAdmin();
        $this->sportModel = $this->model('sport/Sport');
    }

    public function index($id = null, $action = null) {
        $txt     = $this->loadLanguages(['sport']);
        $isAdmin = $this->isAdmin();

        // Seuls les admins peuvent créer un nouveau sport
        if (!$id && !$isAdmin) {
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }

        $sportData = $this->resolveEntity(
            [$this->sportModel, 'getSportByCode'],
            [$this->sportModel, 'getSportById'],
            $id,
            'sport/sport',
            'sport/sports',
            $action
        );

        $isPost = ($_SERVER['REQUEST_METHOD'] === 'POST');
        $mode   = $this->resolveMode($id, $action, $isPost);

        $data = [
            'txt'     => $txt,
            'title'   => ($id ? ($mode === 'edit' ? ($txt['SPORT_EDIT_SPORT_TITLE'] ?? 'SPORT_EDIT_SPORT_TITLE') : 'Fiche du sport : ' . ($sportData['name'] ?? '')) : ($txt['SPORT_ADD_SPORT_TITLE'] ?? 'SPORT_ADD_SPORT_TITLE')) . ' - ' . SITENAME,
            'sport'   => $sportData ? (object) $sportData : null,
            'mode'    => $mode,
            'isAdmin' => $isAdmin,
            'error'   => $_SESSION['flash_error'] ?? '',
            'message' => $_SESSION['flash_message'] ?? ''
        ];

        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            if (!$isAdmin) {
                \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
            }

            $postData = [
                'id'          => $sportData ? $sportData['id'] : null,
                'code'        => $sportData ? $sportData['code'] : strtolower(trim($_POST['code'] ?? '')),
                'name'        => trim($_POST['name'] ?? ''),
                'description' => trim($_POST['description'] ?? ''),
                'icon'        => (!empty($_POST['icon']) && $_POST['icon'] !== 'mif-dribbble') ? trim($_POST['icon']) : 'mif-trophy',
                'status_id'   => \Core\Status::fromInput($_POST['status_id'] ?? null),
                'created_by'  => $_SESSION['user_id'] ?? null,
                'modified_by' => $_SESSION['user_id'] ?? null
            ];

            if (empty($postData['code']) || empty($postData['name'])) {
                $data['error'] = $txt['SPORT_ERR_MISSING_FIELDS'] ?? 'SPORT_ERR_MISSING_FIELDS';
                $data['sport'] = (object) $_POST;
            } else {
                try {
                    if ($id) {
                        $this->sportModel->updateSport($postData);
                        $_SESSION['flash_message'] = $txt['SPORT_MSG_SPORT_UPDATED'] ?? 'SPORT_MSG_SPORT_UPDATED';
                        return $this->redirect('sport/sport/' . $sportData['code']);
                    } else {
                        // Vérifier si le code existe déjà
                        $existing = $this->sportModel->getSportByCode($postData['code']);
                        if ($existing) {
                            $data['error'] = $txt['SPORT_ERR_CODE_EXISTS'] ?? 'SPORT_ERR_CODE_EXISTS';
                            $data['sport'] = (object) $_POST;
                        } else {
                            $this->sportModel->addSport($postData);
                            $_SESSION['flash_message'] = $txt['SPORT_MSG_SPORT_ADDED'] ?? 'SPORT_MSG_SPORT_ADDED';
                            return $this->redirect('sport/sports');
                        }
                    }
                } catch (\Exception $e) {
                    $data['error'] = ($txt['USER_ERR_UPDATE_FAIL'] ?? 'USER_ERR_UPDATE_FAIL') . $e->getMessage();
                    $data['sport'] = (object) $_POST;
                }
            }
        }

        $this->renderEntity('sport/sport', $data);
    }

    public function delete($id = null) {
        $txt     = $this->loadLanguages(['sport']);
        $isAdmin = $this->isAdmin();

        if (!$isAdmin) {
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }

        if (!empty($id)) {
            try {
                $userId = $_SESSION['user_id'] ?? null;
                $targetId = is_numeric($id) ? (int)$id : null;
                if (!$targetId) {
                    $s = $this->sportModel->getSportByCode($id);
                    $targetId = $s ? $s['id'] : null;
                }

                if ($targetId) {
                    $this->sportModel->softDeleteSport($targetId, $userId);
                    $row = $this->sportModel->getSportById($targetId);
                    $_SESSION['flash_message'] = \Core\Status::changedMessage(\Core\Status::DRAFT, $row['name'] ?? '', $txt);
                }
            } catch (\Exception $e) {
                $_SESSION['flash_error'] = ($txt['USER_ERR_DELETE_FAIL'] ?? 'USER_ERR_DELETE_FAIL') . $e->getMessage();
            }
        }
        return $this->redirect('sport/sports');
    }

    /**
     * Publie l'objet (statut 1)
     */
    public function activate($id = null) {
        $txt = $this->loadLanguages(['sport']);

        if (!empty($id)) {
            try {
                $userId   = $_SESSION['user_id'] ?? null;
                $targetId = is_numeric($id) ? (int)$id : null;
                if (!$targetId) {
                    $s        = $this->sportModel->getSportByCode($id);
                    $targetId = $s ? $s['id'] : null;
                }

                if ($targetId) {
                    $this->sportModel->activateSport($targetId, $userId);
                    $row = $this->sportModel->getSportById($targetId);
                    $_SESSION['flash_message'] = \Core\Status::changedMessage(\Core\Status::VAL, $row['name'] ?? '', $txt);
                }
            } catch (\Exception $e) {
                $_SESSION['flash_error'] = ($txt['USER_ERR_UPDATE_FAIL'] ?? 'USER_ERR_UPDATE_FAIL') . $e->getMessage();
            }
        }
        return $this->redirect('sport/sports');
    }

    public function forcedelete($id = null) {
        $txt = array_merge($this->loadLanguage('system'), $this->loadLanguage('user'), $this->loadLanguage('sport'));
        $isAdmin = \Core\Auth::isAdmin();

        if (!$isAdmin) {
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }

        if (!empty($id)) {
            try {
                $targetId = is_numeric($id) ? (int)$id : null;
                if (!$targetId) {
                    $s = $this->sportModel->getSportByCode($id);
                    $targetId = $s ? $s['id'] : null;
                }

                if ($targetId) {
                    $this->sportModel->forceDeleteSport($targetId);
                    $_SESSION['flash_message'] = $txt['SPORT_MSG_SPORT_DELETED'] ?? 'SPORT_MSG_SPORT_DELETED';
                }
            } catch (\Exception $e) {
                $_SESSION['flash_error'] = ($txt['USER_ERR_DELETE_FAIL'] ?? 'USER_ERR_DELETE_FAIL') . $e->getMessage();
            }
        }
        return $this->redirect('sport/sports');
    }
}
