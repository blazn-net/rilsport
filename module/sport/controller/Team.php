<?php
namespace Module\Sport\Controller;

use Core\EntityController;

class Team extends EntityController {
    private $teamModel;
    private $categoryModel;

    public function __construct() {
        $this->teamModel     = $this->model('sport/Team');
        $this->categoryModel = $this->model('sport/Category');
    }

    public function index($id = null, $action = null) {
        $txt     = $this->loadLanguages(['sport']);
        $isAdmin = $this->isAdmin();

        // Seuls les admins peuvent créer une nouvelle équipe
        if (!$id && !$isAdmin) {
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }

        $teamData = $this->resolveEntity(
            [$this->teamModel, 'getTeamByCode'],
            [$this->teamModel, 'getTeamById'],
            $id,
            'sport/team',
            'sport/teams',
            $action
        );

        $isPost = ($_SERVER['REQUEST_METHOD'] === 'POST');
        $mode   = $this->resolveMode($id, $action, $isPost);

        // Traitement du formulaire POST
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            if (!$isAdmin) {
                \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
            }

            $sectionId = !empty($_POST['section_id']) ? (int)$_POST['section_id'] : null;
            $code      = strtolower(trim($_POST['code'] ?? ''));
            $name      = trim($_POST['name'] ?? '');
            $categoryId = $this->categoryModel->idFromInput($_POST['category_id'] ?? null);

            if (empty($sectionId) || empty($code) || empty($name) || !$categoryId) {
                $_SESSION['flash_error'] = $txt['TEAM_ERR_MISSING_FIELDS'] ?? 'TEAM_ERR_MISSING_FIELDS';
                return $this->redirect($teamData ? 'sport/team/' . $teamData['code'] : 'sport/team');
            }

            // Vérification de l'unicité du code lors de la création
            if (!$teamData) {
                $existing = $this->teamModel->getTeamByCode($code);
                if ($existing) {
                    $_SESSION['flash_error'] = $txt['TEAM_ERR_CODE_EXISTS'] ?? 'TEAM_ERR_CODE_EXISTS';
                    return $this->redirect('sport/team');
                }
            }

            $postData = [
                'id'         => $teamData ? $teamData['id'] : null,
                'section_id' => $sectionId,
                'code'       => $code,
                'name'       => $name,
                'short_name' => trim($_POST['short_name'] ?? ''),
                'gender'     => trim($_POST['gender'] ?? 'M'),
                'category_id' => $categoryId,
                'level'      => trim($_POST['level'] ?? 'National'),
                'status_id'  => \Core\Status::fromInput($_POST['status_id'] ?? null),
                'created_by' => $_SESSION['user_id'] ?? null,
                'modified_by'=> $_SESSION['user_id'] ?? null
            ];

            if ($teamData) {
                $updated = $this->teamModel->updateTeam($postData);
                if ($updated) {
                    $_SESSION['flash_message'] = $txt['TEAM_MSG_UPDATED'] ?? 'TEAM_MSG_UPDATED';
                }
                return $this->redirect('sport/team/' . $teamData['code']);
            } else {
                $newId = $this->teamModel->addTeam($postData);
                if ($newId) {
                    $_SESSION['flash_message'] = $txt['TEAM_MSG_ADDED'] ?? 'TEAM_MSG_ADDED';
                    return $this->redirect('sport/team/' . $postData['code']);
                } else {
                    $_SESSION['flash_error'] = 'Erreur lors de la création de l\'équipe.';
                    return $this->redirect('sport/team');
                }
            }
        }

        $allSections = $this->teamModel->getAllSections();

        $title = $id
            ? ($isAdmin
                ? ($txt['SPORT_EDIT_TEAM_TITLE'] ?? 'SPORT_EDIT_TEAM_TITLE')
                : ($txt['SPORT_VIEW_TEAM_TITLE'] ?? 'SPORT_VIEW_TEAM_TITLE'))
            : ($txt['SPORT_ADD_TEAM_TITLE'] ?? 'SPORT_ADD_TEAM_TITLE');

        $data = [
            'txt'         => $txt,
            'title'       => $title . ' - ' . SITENAME,
            'team'        => $teamData ? (object) $teamData : null,
            'allSections' => $allSections,
            'categories'  => $this->categoryModel->getAllCategories(),
            'mode'        => $mode,
            'isAdmin'     => $isAdmin,
            'error'       => $_SESSION['flash_error'] ?? '',
            'message'     => $_SESSION['flash_message'] ?? ''
        ];

        $this->renderEntity('sport/team', $data);
    }

    /**
     * Suppression / Désactivation d'une équipe
     */
    public function delete($id = null) {
        $txt     = $this->loadLanguages(['sport']);
        $isAdmin = $this->isAdmin();

        if (!$isAdmin || !$id) {
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }

        $force  = isset($_GET['force']) && $_GET['force'] == 1;
        $userId = $_SESSION['user_id'] ?? null;

        if ($force) {
            $this->teamModel->forceDeleteTeam((int)$id);
            $_SESSION['flash_message'] = $txt['TEAM_MSG_DELETED'] ?? 'TEAM_MSG_DELETED';
        } else {
            $this->teamModel->softDeleteTeam((int)$id, $userId);
            $row = $this->teamModel->getTeamById((int)$id);
            $_SESSION['flash_message'] = \Core\Status::changedMessage(\Core\Status::DRAFT, $row['name'] ?? '', $txt);
        }

        $this->redirect('sport/teams');
    }

    /**
     * Publie l'élément (statut valide). Appelé en POST depuis la liste.
     */
    public function activate($id = null) {
        $txt     = $this->loadLanguages(['sport']);
        $isAdmin = $this->isAdmin();

        if (!$isAdmin || !$id) {
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }

        $userId = $_SESSION['user_id'] ?? null;
        $this->teamModel->activateTeam((int)$id, $userId);
        $row = $this->teamModel->getTeamById((int)$id);
        $_SESSION['flash_message'] = \Core\Status::changedMessage(\Core\Status::VAL, $row['name'] ?? '', $txt);

        $this->redirect('sport/teams');
    }
}
