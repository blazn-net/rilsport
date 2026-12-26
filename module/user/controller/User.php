<?php
namespace Module\User\Controller;

use Core\EntityController;

class User extends EntityController
{
    private $userModel;

    public function __construct()
    {
        if (!isset($_SESSION['user_id'])) {
            $txt = $this->loadLanguages();
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }
        $this->userModel = $this->model('user/User');
    }

    public function index($id = null, $action = null)
    {
        $txt     = $this->loadLanguages();
        $isAdmin = $this->isAdmin();

        $userData = $this->resolveEntity(
            [$this->userModel, 'findUserByEmailOrUsername'],
            [$this->userModel, 'getUserById'],
            $id,
            'user',
            $isAdmin ? 'user/users' : 'main',
            $action,
            'username'
        );

        if (!$isAdmin) {
            if ($id === null || ((int)($userData['id'] ?? 0) !== (int)$_SESSION['user_id'])) {
                \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
            }
        }

        $userObj = $userData ? (object) $userData : null;
        if ($userObj) {
            $fullName = trim(($userObj->prenom ?? '') . ' ' . ($userObj->nom ?? ''));
            $userObj->displayName = ($fullName !== '') ? $fullName : ($userObj->username ?? '');
        }

        $isPost  = ($_SERVER['REQUEST_METHOD'] === 'POST');
        $canEdit = $isAdmin || ($userData !== null && (int)$userData['id'] === (int)$_SESSION['user_id']);
        $mode    = $this->resolveMode($id, $action, $isPost, $canEdit);

        $title = $id
            ? ($mode === 'edit'
                ? ($txt['USER_EDIT_USER_TITLE'] ?? 'USER_EDIT_USER_TITLE')
                : ('Fiche de l\'utilisateur : ' . ($userObj->displayName ?? '')))
            : ($txt['USER_ADD_USER_BTN'] ?? 'USER_ADD_USER_BTN');

        $data = [
            'txt'                => $txt,
            'title'              => $title . ' - ' . SITENAME,
            'user'               => $userObj,
            'message'            => $_SESSION['flash_message'] ?? '',
            'error'              => $_SESSION['flash_error'] ?? '',
            'mode'               => $mode,
            'id'                 => $id,
            'isAdmin'            => $isAdmin,
            'is_admin'           => $isAdmin,
            'available_roles'    => $this->userModel->getAllRoles(),
            'available_statuses' => $this->userModel->getUserStatuses()
        ];

        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            if (!$canEdit) {
                \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
            }

            $postData = [
                'username' => trim($_POST['username'] ?? ''),
                'email'    => trim($_POST['email'] ?? ''),
                'nom'      => trim($_POST['nom'] ?? ''),
                'prenom'   => trim($_POST['prenom'] ?? '')
            ];
            
            if ($isAdmin) {
                $postData['roles']     = isset($_POST['roles']) && is_array($_POST['roles']) ? $_POST['roles'] : [];
                $postData['status_id'] = isset($_POST['status_id']) ? (int) $_POST['status_id'] : 2;
            } else {
                if ($id) {
                    $postData['roles']     = $userObj ? ($userObj->roles ?? ['user']) : ['user'];
                    $postData['status_id'] = $userObj ? ($userObj->status_id ?? 1) : 1;
                } else {
                    $postData['roles']     = ['user'];
                    $postData['status_id'] = 2;
                }
            }

            if ($userData) {
                $postData['id']       = (int)$userData['id'];
                $postData['password'] = !empty($_POST['password']) ? password_hash($_POST['password'], PASSWORD_DEFAULT) : '';

                if ($this->userModel->updateUser($postData)) {
                    if ($userData['id'] == $_SESSION['user_id']) {
                        $_SESSION['username'] = $postData['username'];
                    }
                    $_SESSION['flash_message'] = $txt['USER_SUCCESS_UPDATE_USER'] ?? 'USER_SUCCESS_UPDATE_USER';
                    return $this->redirect('user/' . urlencode($postData['username'] ?? $userData['username']));
                } else {
                    $data['error'] = $txt['USER_ERR_UPDATE_FAIL'] ?? 'USER_ERR_UPDATE_FAIL';
                }
            } else {
                $postData['password'] = password_hash($_POST['password'], PASSWORD_DEFAULT);
                if ($this->userModel->addUser($postData)) {
                    return $this->redirect('user/users');
                } else {
                    $data['error'] = $txt['USER_ERR_ADD_USER_EXISTS'] ?? 'USER_ERR_ADD_USER_EXISTS';
                }
            }

            // Repopulate user object with failed post data to avoid wiping out the form
            if (!empty($data['error'])) {
                $data['user'] = (object) array_merge((array)($userObj ?? []), $postData);
                $data['mode'] = 'edit';
            }
        }

        $this->renderEntity('user/user', $data);
    }
}
