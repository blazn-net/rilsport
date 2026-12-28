<?php
namespace Module\Sport\Controller;

use Core\Controller;

class Standing extends Controller {
    private $standingModel;

    public function __construct() {
        $this->standingModel = $this->model('sport/Standing');
    }

    public function index($id = null, $action = null) {
        $txt = array_merge(
            $this->loadLanguage('system'),
            $this->loadLanguage('user'),
            $this->loadLanguage('sport')
        );

        $isAdmin = \Core\Auth::isAdmin();

        if (!$id) {
            return $this->redirect('sport/competitions');
        }

        $standingData = $this->standingModel->getStandingById((int)$id);
        if (!$standingData) {
            return $this->redirect('sport/competitions');
        }

        $isPost = ($_SERVER['REQUEST_METHOD'] === 'POST');
        $mode   = (($action === 'edit' || $isPost) && $isAdmin) ? 'edit' : 'view';

        $data = [
            'txt'      => $txt,
            'title'    => ($mode === 'edit' ? ($txt['STANDING_BTN_EDIT'] ?? 'STANDING_BTN_EDIT') : 'Classement : ' . ($standingData['team_name'] ?? '')) . ' - ' . SITENAME,
            'standing' => (object)$standingData,
            'mode'     => $mode,
            'isAdmin'  => $isAdmin,
            'error'    => $_SESSION['flash_error'] ?? '',
            'message'  => $_SESSION['flash_message'] ?? '',
        ];

        if ($isPost) {
            if (!$isAdmin) {
                \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
            }

            $currentUserId = $_SESSION['user_id'] ?? null;
            $payload = [
                'id'            => (int)$id,
                'rank'          => ($_POST['rank'] !== '' && $_POST['rank'] !== null) ? (int)$_POST['rank'] : null,
                'points'        => (int)($_POST['points'] ?? 0),
                'played'        => (int)($_POST['played'] ?? 0),
                'won'           => (int)($_POST['won'] ?? 0),
                'drawn'         => (int)($_POST['drawn'] ?? 0),
                'lost'          => (int)($_POST['lost'] ?? 0),
                'goals_for'     => (int)($_POST['goals_for'] ?? 0),
                'goals_against' => (int)($_POST['goals_against'] ?? 0),
                'goal_diff'     => (int)($_POST['goal_diff'] ?? 0),
                'note'          => !empty($_POST['note']) ? trim($_POST['note']) : null,
            ];

            $this->standingModel->updateStandingManual($payload, $currentUserId);
            $_SESSION['flash_message'] = $txt['STANDING_MSG_UPDATED'] ?? 'STANDING_MSG_UPDATED';
            return $this->redirect('sport/standing/' . $id);
        }

        unset($_SESSION['flash_message'], $_SESSION['flash_error']);

        $this->view('system/header',  $data);
        $this->view('system/navview', $data);
        $this->view('sport/standing', $data);
        $this->view('system/footer',  $data);
    }

    public function edit($id = null) {
        return $this->index($id, 'edit');
    }

    /**
     * Recalcule le classement d'un groupe (bouton de la page du groupe)
     */
    public function recalculate($groupId = null) {
        $txt = array_merge(
            $this->loadLanguage('system'),
            $this->loadLanguage('user'),
            $this->loadLanguage('sport')
        );

        if (!\Core\Auth::isAdmin()) {
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }

        $groupId = (int)$groupId;
        if ($groupId <= 0) {
            return $this->redirect('sport/competitions');
        }

        if ($this->standingModel->recalculateGroupStandings($groupId, $_SESSION['user_id'] ?? null)) {
            $_SESSION['flash_message'] = $txt['STANDING_MSG_RECALCULATED'] ?? 'STANDING_MSG_RECALCULATED';
        } else {
            $_SESSION['flash_error'] = $txt['STANDING_MSG_EMPTY'] ?? 'STANDING_MSG_EMPTY';
        }
        return $this->redirect('sport/competition-group/' . $groupId);
    }

    public function reset($id = null) {
        $txt = array_merge(
            $this->loadLanguage('system'),
            $this->loadLanguage('sport')
        );

        $isAdmin = \Core\Auth::isAdmin();
        if (!$isAdmin) {
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }

        $id = (int)$id;
        $row = $this->standingModel->getStandingById($id);
        if ($row) {
            $this->standingModel->resetStandingAuto($id);
            if (!empty($row['group_id'])) {
                $this->standingModel->recalculateGroupStandings((int)$row['group_id'], $_SESSION['user_id'] ?? null);
            }
            $_SESSION['flash_message'] = $txt['STANDING_MSG_RECALCULATED'] ?? 'STANDING_MSG_RECALCULATED';
            return $this->redirect('sport/competition-group/' . (int)$row['group_id']);
        }

        return $this->redirect('sport/competitions');
    }
}
