<?php
namespace Module\Sport\Controller;

use Core\EntityController;

class Person extends EntityController {
    private $personModel;

    public function __construct() {
        $this->personModel = $this->model('sport/Person');
    }

    public function index($id = null, $action = null) {
        $txt     = $this->loadLanguages(['sport']);
        $isAdmin = $this->isAdmin();

        // Seuls les admins peuvent créer une nouvelle personne
        if (!$id && !$isAdmin) {
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }

        $personData = $this->resolveEntity(
            [$this->personModel, 'getPersonByCode'],
            [$this->personModel, 'getPersonById'],
            $id,
            'sport/person',
            'sport/persons',
            $action
        );

        $roles  = $this->personModel->getAllRoles();
        $countries = $this->personModel->getAllCountries();
        $isPost = ($_SERVER['REQUEST_METHOD'] === 'POST');
        $mode   = $this->resolveMode($id, $action, $isPost);

        $data = [
            'txt'     => $txt,
            'title'   => ($id ? ($mode === 'edit' ? ($txt['SPORT_EDIT_PERSON_TITLE'] ?? 'SPORT_EDIT_PERSON_TITLE') : 'Fiche de la personne : ' . (($personData['first_name'] ?? '') . ' ' . ($personData['last_name'] ?? ''))) : ($txt['SPORT_ADD_PERSON_TITLE'] ?? 'SPORT_ADD_PERSON_TITLE')) . ' - ' . SITENAME,
            'person'  => $personData ? (object) $personData : null,
            'roles'   => $roles,
            'countries' => $countries,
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
                'id'          => $personData ? $personData['id'] : null,
                'code'        => $personData ? $personData['code'] : strtolower(trim($_POST['code'] ?? '')),
                'first_name'  => trim($_POST['first_name'] ?? ''),
                'last_name'   => trim($_POST['last_name'] ?? ''),
                'gender'      => \Module\Sport\Model\Person::normalizeGender(trim($_POST['gender'] ?? '')),
                'birth_date'  => trim($_POST['birth_date'] ?? ''),
                'nationality' => trim($_POST['nationality'] ?? ''),
                'role_code'   => trim($_POST['role_code'] ?? 'player'),
                'status_id'   => \Core\Status::fromInput($_POST['status_id'] ?? null),
                'created_by'  => $_SESSION['user_id'] ?? null,
                'modified_by' => $_SESSION['user_id'] ?? null
            ];

            if (empty($postData['code']) || empty($postData['first_name']) || empty($postData['last_name'])) {
                $data['error']  = $txt['SPORT_ERR_PERSON_MISSING_FIELDS'] ?? 'SPORT_ERR_PERSON_MISSING_FIELDS';
                $data['person'] = (object) $_POST;
            } else {
                try {
                    if ($id) {
                        $this->personModel->updatePerson($postData);
                        $_SESSION['flash_message'] = $txt['SPORT_MSG_PERSON_UPDATED'] ?? 'SPORT_MSG_PERSON_UPDATED';
                        return $this->redirect('sport/person/' . $personData['code']);
                    } else {
                        // Vérifier si le code existe déjà
                        $existing = $this->personModel->getPersonByCode($postData['code']);
                        if ($existing) {
                            $data['error']  = $txt['SPORT_ERR_PERSON_CODE_EXISTS'] ?? 'SPORT_ERR_PERSON_CODE_EXISTS';
                            $data['person'] = (object) $_POST;
                        } else {
                            $this->personModel->addPerson($postData);
                            $_SESSION['flash_message'] = $txt['SPORT_MSG_PERSON_ADDED'] ?? 'SPORT_MSG_PERSON_ADDED';
                            return $this->redirect('sport/persons');
                        }
                    }
                } catch (\Exception $e) {
                    $data['error']  = ($txt['USER_ERR_UPDATE_FAIL'] ?? 'USER_ERR_UPDATE_FAIL') . $e->getMessage();
                    $data['person'] = (object) $_POST;
                }
            }
        }

        $this->renderEntity('sport/person', $data);
    }

    public function delete($id = null) {
        $txt     = $this->loadLanguages(['sport']);
        $isAdmin = $this->isAdmin();

        if (!$isAdmin) {
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }

        if (!empty($id)) {
            try {
                $userId   = $_SESSION['user_id'] ?? null;
                $targetId = is_numeric($id) ? (int)$id : null;
                if (!$targetId) {
                    $p        = $this->personModel->getPersonByCode($id);
                    $targetId = $p ? $p['id'] : null;
                }

                if ($targetId) {
                    $this->personModel->softDeletePerson($targetId, $userId);
                    $row = $this->personModel->getPersonById($targetId);
                    $_SESSION['flash_message'] = \Core\Status::changedMessage(\Core\Status::DRAFT, ($row['first_name'] ?? '') . ' ' . ($row['last_name'] ?? ''), $txt);
                }
            } catch (\Exception $e) {
                $_SESSION['flash_error'] = ($txt['USER_ERR_DELETE_FAIL'] ?? 'USER_ERR_DELETE_FAIL') . $e->getMessage();
            }
        }
        return $this->redirect('sport/persons');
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
                    $p        = $this->personModel->getPersonByCode($id);
                    $targetId = $p ? $p['id'] : null;
                }

                if ($targetId) {
                    $this->personModel->activatePerson($targetId, $userId);
                    $row = $this->personModel->getPersonById($targetId);
                    $_SESSION['flash_message'] = \Core\Status::changedMessage(\Core\Status::VAL, ($row['first_name'] ?? '') . ' ' . ($row['last_name'] ?? ''), $txt);
                }
            } catch (\Exception $e) {
                $_SESSION['flash_error'] = ($txt['USER_ERR_UPDATE_FAIL'] ?? 'USER_ERR_UPDATE_FAIL') . $e->getMessage();
            }
        }
        return $this->redirect('sport/persons');
    }

    public function forcedelete($id = null) {
        $txt     = array_merge($this->loadLanguage('system'), $this->loadLanguage('user'), $this->loadLanguage('sport'));
        $isAdmin = \Core\Auth::isAdmin();

        if (!$isAdmin) {
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }

        if (!empty($id)) {
            try {
                $targetId = is_numeric($id) ? (int)$id : null;
                if (!$targetId) {
                    $p        = $this->personModel->getPersonByCode($id);
                    $targetId = $p ? $p['id'] : null;
                }

                if ($targetId) {
                    $this->personModel->forceDeletePerson($targetId);
                    $_SESSION['flash_message'] = $txt['SPORT_MSG_PERSON_DELETED'] ?? 'SPORT_MSG_PERSON_DELETED';
                }
            } catch (\Exception $e) {
                $_SESSION['flash_error'] = ($txt['USER_ERR_DELETE_FAIL'] ?? 'USER_ERR_DELETE_FAIL') . $e->getMessage();
            }
        }
        return $this->redirect('sport/persons');
    }
}
