<?php
namespace Module\Sport\Controller;

use Core\Controller;
use Core\Status;

class SportMatch extends Controller {
    private $matchModel;
    private $standingModel;

    public function __construct() {
        $this->matchModel    = $this->model('sport/SportMatch');
        $this->standingModel = $this->model('sport/Standing');
    }

    private function loadTexts(): array {
        return array_merge(
            $this->loadLanguage('system'),
            $this->loadLanguage('user'),
            $this->loadLanguage('sport')
        );
    }

    /**
     * Refuse l'accès aux non-admins et retourne les traductions.
     */
    private function requireAdminTexts(): array {
        $txt = $this->loadTexts();
        if (!\Core\Auth::isAdmin()) {
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }
        return $txt;
    }

    /**
     * Nom affiché dans les messages : « Équipe A - Équipe B ».
     */
    private function matchName(array $match, array $txt): string {
        $tbd = $txt['MATCH_LBL_TBD'] ?? 'MATCH_LBL_TBD';
        return implode(' - ', array_map(fn($team) => $team['name'] ?? $tbd, $match['teams']));
    }

    /**
     * Page d'où l'on ouvre un match : son groupe, sinon sa phase, sinon les compétitions.
     * $context : match ou journée (group_id, phase_id).
     */
    private function parentRoute(?array $context): string {
        if (!empty($context['group_id'])) {
            return 'sport/competition-group/' . (int)$context['group_id'];
        }
        if (!empty($context['phase_id'])) {
            return 'sport/competition-phase/' . (int)$context['phase_id'];
        }
        return 'sport/competitions';
    }

    /**
     * Recalcule le classement des groupes concernés.
     */
    private function recalculateStandings(array $groupIds): void {
        foreach (array_unique(array_filter(array_map('intval', $groupIds))) as $groupId) {
            $this->standingModel->recalculateGroupStandings($groupId, $_SESSION['user_id'] ?? null);
        }
    }

    /**
     * Scores reçus du formulaire : team_order => entier positif, ou null si vide.
     */
    private function postedScores(): array {
        $scores = [];
        foreach ([1, 2, 3] as $order) {
            $value = $_POST['scores'][$order] ?? '';
            $scores[$order] = is_numeric($value) ? max(0, (int)$value) : null;
        }
        return $scores;
    }

    /**
     * Un score se saisit pour toutes les équipes du match, ou pour aucune.
     */
    private function isScoreComplete(array $scores, int $teamCount): bool {
        $filled = count(array_filter(array_slice($scores, 0, $teamCount), fn($s) => $s !== null));
        return $filled === 0 || $filled === $teamCount;
    }

    public function index($id = null, $action = null) {
        $txt     = $this->loadTexts();
        $isAdmin = \Core\Auth::isAdmin();

        // Seuls les admins peuvent créer
        if (!$id && !$isAdmin) {
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }

        $matchData = null;
        if ($id !== null && $id !== '') {
            $matchData = $this->matchModel->getMatchById((int)$id);
            if (!$matchData) {
                return $this->redirect('sport/competitions');
            }
        }

        $isPost = ($_SERVER['REQUEST_METHOD'] === 'POST');
        $mode   = $id ? ((($action === 'edit' || $isPost) && $isAdmin) ? 'edit' : 'view') : 'add';

        // Saison purgée : fiche en lecture seule
        if ($mode === 'edit' && $matchData['season_locked']) {
            $_SESSION['flash_error'] = $txt['MATCH_ERR_SEASON_LOCKED'] ?? 'MATCH_ERR_SEASON_LOCKED';
            return $this->redirect('sport/match/' . (int)$id);
        }

        $data = [
            'txt'      => $txt,
            'title'    => ($id ? ($mode === 'edit' ? ($txt['MATCH_TITLE_EDIT'] ?? 'MATCH_TITLE_EDIT') : ($txt['MATCH_TITLE_VIEW'] ?? 'MATCH_TITLE_VIEW')) : ($txt['MATCH_TITLE_ADD'] ?? 'MATCH_TITLE_ADD')) . ' - ' . SITENAME,
            'match'    => $matchData ? (object)$matchData : null,
            'mode'     => $mode,
            'isAdmin'  => $isAdmin,
            'error'    => $_SESSION['flash_error'] ?? '',
            'message'  => $_SESSION['flash_message'] ?? '',
        ];

        if ($isPost) {
            if (!$isAdmin) {
                \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
            }

            $teamIds = [];
            foreach ([1, 2, 3] as $order) {
                $teamIds[$order] = !empty($_POST['team_ids'][$order]) ? (int)$_POST['team_ids'][$order] : null;
            }

            $payload = [
                'id'            => $matchData['id'] ?? null,
                'round_id'      => (int)($_POST['round_id'] ?? 0),
                'match_order'   => $_POST['match_order'] ?? ($matchData['match_order'] ?? 1),
                'match_date'    => trim($_POST['match_date'] ?? ''),
                'venue_name'    => $_POST['venue_name'] ?? '',
                'note'          => $_POST['note'] ?? '',
                'status_id'     => Status::fromInput($_POST['status_id'] ?? null),
                'team_ids'      => $teamIds,
                'scores'        => $this->postedScores(),
                'overtime'      => !empty($_POST['overtime']),
                'forced_winner' => (int)($_POST['forced_winner'] ?? 0),
                'forced_reason' => mb_substr(trim($_POST['forced_reason'] ?? ''), 0, 255),
            ];

            $errorKey = $this->validateMatch($payload, $matchData);
            if ($errorKey) {
                $data['error'] = $txt[$errorKey] ?? $errorKey;
                $data['match'] = (object)$this->formValues($payload, $matchData);
            } else {
                $savedId = $this->matchModel->saveMatch($payload, $_SESSION['user_id'] ?? null);

                // Classement du groupe actuel, et de l'ancien si la journée a changé
                $saved = $this->matchModel->getMatchById($savedId);
                $this->recalculateStandings([$saved['group_id'], $matchData['group_id'] ?? 0]);

                $msgKey = $id ? 'MATCH_MSG_UPDATED' : 'MATCH_MSG_ADDED';
                $_SESSION['flash_message'] = $txt[$msgKey] ?? $msgKey;
                return $this->redirect('sport/match/' . $savedId);
            }
        }

        if ($mode === 'view') {
            $data['sheet'] = $this->matchModel->getMatchSheet((int)$matchData['id']);
        } else {
            $data['rounds'] = $this->matchModel->getRoundsList();
            $data['teams']  = $this->matchModel->getTeamsList();
        }

        // Nouveau match : journée proposée par le bouton de la page du groupe (?round=)
        $context = $matchData;
        if ($mode === 'add') {
            $roundId = (int)($data['match']->round_id ?? $_GET['round'] ?? 0);
            foreach ($data['rounds'] as $round) {
                if ((int)$round['id'] === $roundId) {
                    $context = $round;
                    $data['match'] = $data['match'] ?? (object)['round_id' => $roundId];
                }
            }
        }
        $data['backRoute'] = $this->parentRoute($context);

        unset($_SESSION['flash_message'], $_SESSION['flash_error']);

        $this->view('system/header',  $data);
        $this->view('system/navview', $data);
        $this->view('sport/match',    $data);
        $this->view('system/footer',  $data);
    }

    /**
     * Contrôle le formulaire. Retourne la clé du message d'erreur, ou null si tout est correct.
     */
    private function validateMatch(array $payload, ?array $matchData): ?string {
        if (empty($payload['round_id'])) {
            return 'MATCH_ERR_MISSING_FIELDS';
        }

        $selected = array_filter($payload['team_ids']);
        if (count($selected) !== count(array_unique($selected))) {
            return 'MATCH_ERR_SAME_TEAMS';
        }

        // La journée choisie peut appartenir à une autre saison, purgée elle aussi
        if ($this->matchModel->isRoundLocked($payload['round_id'])) {
            return 'MATCH_ERR_SEASON_LOCKED';
        }

        if ($matchData) {
            $locked = $this->matchModel->getLockedTeamOrders((int)$matchData['id']);
            foreach ($matchData['teams'] as $team) {
                if (in_array($team['team_order'], $locked, true)
                    && $payload['team_ids'][$team['team_order']] !== $team['team_id']) {
                    return 'MATCH_ERR_TEAM_LOCKED';
                }
            }
        }

        $teamCount = $payload['team_ids'][3] ? 3 : 2;
        if ($payload['forced_winner'] < 0 || $payload['forced_winner'] > $teamCount) {
            return 'MATCH_ERR_FORCED_WINNER';
        }
        if (empty($matchData['has_stats']) && !$this->isScoreComplete($payload['scores'], $teamCount)) {
            return 'MATCH_ERR_SCORE_INCOMPLETE';
        }

        return null;
    }

    /**
     * Valeurs à réafficher dans le formulaire après une erreur, au même format que getMatchById().
     */
    private function formValues(array $payload, ?array $matchData): array {
        $teams = [];
        foreach ([1, 2, 3] as $order) {
            $teams[] = [
                'team_order' => $order,
                'team_id'    => $payload['team_ids'][$order],
                'points_for' => $payload['scores'][$order],
                'result'     => $payload['forced_winner'] === $order ? 'W' : null,
            ];
        }
        return array_merge($matchData ?? [], $payload, [
            'teams'        => $teams,
            'has_overtime' => $payload['overtime'],
            'is_forced'    => $payload['forced_winner'] > 0,
        ]);
    }

    public function edit($id = null) {
        return $this->index($id, 'edit');
    }

    /**
     * Saisie rapide du score depuis la fiche
     */
    public function score($id = null) {
        $txt   = $this->requireAdminTexts();
        $id    = (int)$id;
        $match = $this->matchModel->getMatchById($id);
        if (!$match) {
            return $this->redirect('sport/competitions');
        }

        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $scores = $this->postedScores();

            if ($match['season_locked']) {
                $errorKey = 'MATCH_ERR_SEASON_LOCKED';
            } elseif ($match['has_stats']) {
                $errorKey = 'MATCH_MSG_SCORE_FROM_EVENTS';
            } elseif (!$this->isScoreComplete($scores, count($match['teams']))) {
                $errorKey = 'MATCH_ERR_SCORE_INCOMPLETE';
            } else {
                $errorKey = null;
            }

            if ($errorKey) {
                $_SESSION['flash_error'] = $txt[$errorKey] ?? $errorKey;
            } else {
                $this->matchModel->updateScore($id, $scores, !empty($_POST['overtime']), $_SESSION['user_id'] ?? null);
                $this->recalculateStandings([$match['group_id']]);
                $_SESSION['flash_message'] = $txt['MATCH_MSG_UPDATED'] ?? 'MATCH_MSG_UPDATED';
            }
        }

        return $this->redirect('sport/match/' . $id);
    }

    /**
     * Met un match en brouillon, ou le supprime définitivement (?force=1)
     */
    public function delete($id = null) {
        $force = isset($_GET['force']) && $_GET['force'] == '1';
        return $this->changeMatch((int)$id, $force ? null : Status::DRAFT);
    }

    /**
     * Publie un match (statut valide)
     */
    public function activate($id = null) {
        return $this->changeMatch((int)$id, Status::VAL);
    }

    /**
     * Change le statut d'un match ($status) ou le supprime ($status = null), puis recalcule le classement.
     */
    private function changeMatch(int $id, ?int $status) {
        $txt   = $this->requireAdminTexts();
        $match = $this->matchModel->getMatchById($id);
        if (!$match) {
            return $this->redirect('sport/competitions');
        }

        if ($match['season_locked']) {
            $_SESSION['flash_error'] = $txt['MATCH_ERR_SEASON_LOCKED'] ?? 'MATCH_ERR_SEASON_LOCKED';
            return $this->redirect($this->parentRoute($match));
        }

        if ($status === null) {
            $this->matchModel->forceDeleteMatch($id);
            $_SESSION['flash_message'] = $txt['MATCH_MSG_DELETED'] ?? 'MATCH_MSG_DELETED';
        } else {
            $this->matchModel->setStatus($id, $status, $_SESSION['user_id'] ?? null);
            $_SESSION['flash_message'] = Status::changedMessage($status, $this->matchName($match, $txt), $txt);
        }

        $this->recalculateStandings([$match['group_id']]);
        return $this->redirect($this->parentRoute($match));
    }
}
