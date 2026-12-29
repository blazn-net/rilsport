<?php
namespace Module\Sport\Controller;

use Core\Controller;

class CompetitionGroup extends Controller {
    private $groupModel;
    private $phaseModel;
    private $matchModel;
    private $standingModel;

    public function __construct() {
        $this->groupModel = $this->model('sport/CompetitionGroup');
        $this->phaseModel = $this->model('sport/CompetitionPhase');
        $this->matchModel = $this->model('sport/SportMatch');
        $this->standingModel = $this->model('sport/Standing');
    }

    public function index($id = null, $action = null) {
        $txt = array_merge(
            $this->loadLanguage('system'),
            $this->loadLanguage('user'),
            $this->loadLanguage('sport')
        );
        $isAdmin = \Core\Auth::isAdmin();

        if (!$id && !$isAdmin) { \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED'); }

        $groupData  = null;
        $entries    = [];
        $prePhaseId = !empty($_GET['phase_id']) ? (int)$_GET['phase_id'] : null;

        if ($id !== null && $id !== '') {
            $groupData = $this->groupModel->getGroupById((int)$id);
            if (!$groupData) { return $this->redirect('sport/competitions'); }
            $entries = $this->groupModel->getEntriesByGroup($groupData['id']);
        }

        $mode = $id ? (($action === 'edit' && $isAdmin) ? 'edit' : 'view') : 'add';

        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            if (!$isAdmin) { \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED'); }

            $name    = trim($_POST['name'] ?? '');
            $phaseId = !empty($_POST['phase_id']) ? (int)$_POST['phase_id'] : 0;

            if (empty($name) || empty($phaseId)) {
                $_SESSION['flash_error'] = $txt['COMPETITION_GROUP_ERR_MISSING'] ?? 'COMPETITION_GROUP_ERR_MISSING';
                return $this->redirect($groupData ? 'sport/competition-group/edit/' . $groupData['id'] : 'sport/competition-group?phase_id=' . $phaseId);
            }

            $postData = [
                'id'              => $groupData ? $groupData['id'] : null,
                'code'            => strtolower(trim($_POST['code'] ?? '')),
                'phase_id'        => $phaseId,
                'parent_group_id' => !empty($_POST['parent_group_id']) ? (int)$_POST['parent_group_id'] : null,
                'name'            => $name,
                'group_order'     => !empty($_POST['group_order']) ? (int)$_POST['group_order'] : $this->groupModel->getNextOrder($phaseId),
                'status_id'       => \Core\Status::fromInput($_POST['status_id'] ?? null, \Core\Status::VAL),
                'created_by'      => $_SESSION['user_id'] ?? null,
                'modified_by'     => $_SESSION['user_id'] ?? null,
            ];

            if ($groupData) {
                $this->groupModel->updateGroup($postData);
                $_SESSION['flash_message'] = $txt['COMPETITION_GROUP_MSG_UPDATED'] ?? 'COMPETITION_GROUP_MSG_UPDATED';
                return $this->redirect('sport/competition-group/' . $groupData['id']);
            } else {
                $newId = $this->groupModel->addGroup($postData);
                if ($newId) {
                    $_SESSION['flash_message'] = $txt['COMPETITION_GROUP_MSG_ADDED'] ?? 'COMPETITION_GROUP_MSG_ADDED';
                    return $this->redirect('sport/competition-phase/' . $phaseId);
                }
                $_SESSION['flash_error'] = 'Erreur lors de la creation.';
                return $this->redirect('sport/competition-group?phase_id=' . $phaseId);
            }
        }

        $phaseId          = $groupData['phase_id'] ?? $prePhaseId ?? 0;
        $phaseData        = $phaseId ? $this->phaseModel->getPhaseById($phaseId) : null;
        $nextOrder        = $phaseId ? $this->groupModel->getNextOrder($phaseId) : 1;
        $parentCandidates = $phaseId ? $this->groupModel->getParentGroupCandidates($phaseId, $groupData ? $groupData['id'] : null) : [];

        // Fiche : classement et matchs par journée (brouillons visibles par l'admin seulement)
        $standings = [];
        $rounds    = [];
        if ($mode === 'view') {
            $standings = $this->standingModel->getStandingsByGroup((int)$groupData['id']);
            $matches   = $this->matchModel->getMatchesByGroup((int)$groupData['id'], $isAdmin ? null : \Core\Status::VAL);
            foreach ($this->groupModel->getRoundsByGroup($groupData['id']) as $round) {
                $round['matches'] = array_filter($matches, fn($m) => (int)$m['round_id'] === (int)$round['id']);
                $rounds[] = $round;
            }
        }

        $data = [
            'txt'              => $txt,
            'title'            => ($groupData ? ($txt['COMPETITION_GROUP_VIEW_TITLE'] ?? 'COMPETITION_GROUP_VIEW_TITLE') : ($txt['COMPETITION_GROUP_ADD_TITLE'] ?? 'COMPETITION_GROUP_ADD_TITLE')) . ' - ' . SITENAME,
            'group'            => $groupData ? (object)$groupData : null,
            'groupId'          => (int)($groupData['id'] ?? 0),
            'entries'          => $entries,
            'standings'        => $standings,
            'rounds'           => $rounds,
            'phaseData'        => $phaseData,
            'nextOrder'        => $nextOrder,
            'parentCandidates' => $parentCandidates,
            'mode'             => $mode,
            'isAdmin'          => $isAdmin,
            'error'            => $_SESSION['flash_error']   ?? '',
            'message'          => $_SESSION['flash_message'] ?? '',
        ];
        unset($_SESSION['flash_message'], $_SESSION['flash_error']);

        $this->view('system/header',  $data);
        $this->view('system/navview', $data);
        $this->view('sport/competition-group', $data);
        $this->view('system/footer',  $data);
    }

    public function edit($id = null) { return $this->index($id, 'edit'); }

    public function delete($id = null) {
        $txt     = array_merge($this->loadLanguage('system'), $this->loadLanguage('sport'));
        $isAdmin = \Core\Auth::isAdmin();
        if (!$isAdmin || !$id) { \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED'); }

        $group     = $this->groupModel->getGroupById((int)$id);
        $returnUrl = $group ? 'sport/competition-phase/' . $group['phase_id'] : 'sport/competitions';

        $force  = isset($_GET['force']) && $_GET['force'] == 1;
        $userId = $_SESSION['user_id'] ?? null;

        if ($force) {
            $this->groupModel->forceDeleteGroup((int)$id);
            $_SESSION['flash_message'] = $txt['COMPETITION_GROUP_MSG_DELETED'] ?? 'COMPETITION_GROUP_MSG_DELETED';
        } else {
            $this->groupModel->softDeleteGroup((int)$id, $userId);
            $_SESSION['flash_message'] = \Core\Status::changedMessage(\Core\Status::DRAFT, $group['name'] ?? '', $txt);
        }
        $this->redirect($returnUrl);
    }
}
