<?php
namespace Module\Sport\Controller;

use Core\EntityController;

class Season extends EntityController {
    protected bool $requireAdmin = true;
    private $seasonModel;

    public function __construct() {
        $this->requireAdmin();
        $this->seasonModel = $this->model('sport/Season');
    }

    public function index($id = null, $action = null) {
        $txt     = $this->loadLanguages(['sport']);
        $isAdmin = $this->isAdmin();

        // Seuls les admins peuvent créer une nouvelle saison
        if (!$id && !$isAdmin) {
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }

        $seasonData = $this->resolveEntity(
            [$this->seasonModel, 'getSeasonByCode'],
            [$this->seasonModel, 'getSeasonById'],
            $id,
            'sport/season',
            'sport/seasons',
            $action
        );

        // Mode : view (consultation simple pour tous) ou edit/add (formulaire interactif)
        $isPost = ($_SERVER['REQUEST_METHOD'] === 'POST');
        $mode   = $this->resolveMode($id, $action, $isPost);

        $data = [
            'txt'     => $txt,
            'title'   => ($id ? ($mode === 'edit' ? ($txt['SPORT_EDIT_SEASON_TITLE'] ?? 'SPORT_EDIT_SEASON_TITLE') : 'Fiche de la saison : ' . ($seasonData['name'] ?? '')) : ($txt['SPORT_ADD_SEASON_TITLE'] ?? 'SPORT_ADD_SEASON_TITLE')) . ' - ' . SITENAME,
            'season'  => $seasonData ? (object) $seasonData : null,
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
                'id'          => $seasonData ? $seasonData['id'] : null,
                'code'        => $seasonData ? $seasonData['code'] : strtolower(trim($_POST['code'] ?? '')),
                'name'        => trim($_POST['name'] ?? ''),
                'date_start'  => trim($_POST['date_start'] ?? ''),
                'date_end'    => trim($_POST['date_end'] ?? ''),
                'status_id'   => \Core\Status::fromInput($_POST['status_id'] ?? null),
                'created_by'  => $_SESSION['user_id'] ?? null,
                'modified_by' => $_SESSION['user_id'] ?? null
            ];

            if (empty($postData['code']) || empty($postData['name']) || empty($postData['date_start']) || empty($postData['date_end'])) {
                $data['error']  = $txt['SPORT_ERR_SEASON_MISSING_FIELDS'] ?? 'SPORT_ERR_SEASON_MISSING_FIELDS';
                $data['season'] = (object) $_POST;
            } elseif ($postData['date_start'] > $postData['date_end']) {
                $data['error']  = $txt['SPORT_ERR_DATES_INVALID'] ?? 'SPORT_ERR_DATES_INVALID';
                $data['season'] = (object) $_POST;
            } else {
                try {
                    if ($id) {
                        $this->seasonModel->updateSeason($postData);
                        $_SESSION['flash_message'] = $txt['SPORT_MSG_SEASON_UPDATED'] ?? 'SPORT_MSG_SEASON_UPDATED';
                        return $this->redirect('sport/season/' . $seasonData['code']);
                    } else {
                        // Vérifier si le code existe déjà
                        $existing = $this->seasonModel->getSeasonByCode($postData['code']);
                        if ($existing) {
                            $data['error']  = $txt['SPORT_ERR_SEASON_CODE_EXISTS'] ?? 'SPORT_ERR_SEASON_CODE_EXISTS';
                            $data['season'] = (object) $_POST;
                        } else {
                            $this->seasonModel->addSeason($postData);
                            $_SESSION['flash_message'] = $txt['SPORT_MSG_SEASON_ADDED'] ?? 'SPORT_MSG_SEASON_ADDED';
                            return $this->redirect('sport/seasons');
                        }
                    }
                } catch (\Exception $e) {
                    $data['error']  = ($txt['USER_ERR_UPDATE_FAIL'] ?? 'USER_ERR_UPDATE_FAIL') . $e->getMessage();
                    $data['season'] = (object) $_POST;
                }
            }
        }

        if ($mode === 'view') {
            $data['eventCount'] = $this->seasonModel->countEvents((int)$seasonData['id']);
        }

        $this->renderEntity('sport/season', $data);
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
                    $s        = $this->seasonModel->getSeasonByCode($id);
                    $targetId = $s ? $s['id'] : null;
                }

                if ($targetId) {
                    $this->seasonModel->softDeleteSeason($targetId, $userId);
                    $row = $this->seasonModel->getSeasonById($targetId);
                    $_SESSION['flash_message'] = \Core\Status::changedMessage(\Core\Status::DRAFT, $row['name'] ?? '', $txt);
                }
            } catch (\Exception $e) {
                $_SESSION['flash_error'] = ($txt['USER_ERR_DELETE_FAIL'] ?? 'USER_ERR_DELETE_FAIL') . $e->getMessage();
            }
        }
        return $this->redirect('sport/seasons');
    }

    public function activate($id = null) {
        $txt     = array_merge($this->loadLanguage('system'), $this->loadLanguage('user'), $this->loadLanguage('sport'));
        $isAdmin = \Core\Auth::isAdmin();

        if (!$isAdmin) {
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }

        if (!empty($id)) {
            try {
                $userId   = $_SESSION['user_id'] ?? null;
                $targetId = is_numeric($id) ? (int)$id : null;
                if (!$targetId) {
                    $s        = $this->seasonModel->getSeasonByCode($id);
                    $targetId = $s ? $s['id'] : null;
                }

                if ($targetId) {
                    $this->seasonModel->activateSeason($targetId, $userId);
                    $row = $this->seasonModel->getSeasonById($targetId);
                    $_SESSION['flash_message'] = \Core\Status::changedMessage(\Core\Status::VAL, $row['name'] ?? '', $txt);
                }
            } catch (\Exception $e) {
                $_SESSION['flash_error'] = ($txt['USER_ERR_UPDATE_FAIL'] ?? 'USER_ERR_UPDATE_FAIL') . $e->getMessage();
            }
        }
        return $this->redirect('sport/seasons');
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
                    $s        = $this->seasonModel->getSeasonByCode($id);
                    $targetId = $s ? $s['id'] : null;
                }

                if ($targetId) {
                    $this->seasonModel->forceDeleteSeason($targetId);
                    $_SESSION['flash_message'] = $txt['SPORT_MSG_SEASON_DELETED'] ?? 'SPORT_MSG_SEASON_DELETED';
                }
            } catch (\Exception $e) {
                $_SESSION['flash_error'] = ($txt['USER_ERR_DELETE_FAIL'] ?? 'USER_ERR_DELETE_FAIL') . $e->getMessage();
            }
        }
        return $this->redirect('sport/seasons');
    }

    /**
     * Clôture une saison : le détail des matchs des saisons terminées avant son début est purgé.
     */
    public function close($id = null) {
        return $this->purgeDetail((int)$id, true);
    }

    /**
     * Purge le détail des matchs de cette saison sans attendre la clôture de la suivante.
     */
    public function purge($id = null) {
        return $this->purgeDetail((int)$id, false);
    }

    private function purgeDetail(int $id, bool $close) {
        $txt    = $this->loadLanguages(['sport']);
        $season = $this->seasonModel->getSeasonById($id);
        if (!$season) {
            return $this->redirect('sport/seasons');
        }

        $targets = $close ? $this->seasonModel->getPreviousUnpurgedSeasons($id) : [$season];

        // Contrôle avant toute suppression : la première saison incohérente bloque l'action
        foreach ($targets as $target) {
            $matchIds = $this->seasonModel->getInconsistentMatchIds((int)$target['id']);
            if ($matchIds) {
                $_SESSION['flash_error'] = sprintf(
                    $txt['SPORT_SEASON_ERR_INCONSISTENT'] ?? 'SPORT_SEASON_ERR_INCONSISTENT',
                    $target['name'],
                    implode(', ', $matchIds)
                );
                return $this->redirect('sport/season/' . $season['code']);
            }
        }

        $deleted = $this->seasonModel->purgeSeasons(
            array_column($targets, 'id'),
            $_SESSION['user_id'] ?? null,
            $close ? $id : null
        );
        $msgKey = $close ? 'SPORT_SEASON_MSG_CLOSED' : 'SPORT_SEASON_MSG_PURGED';
        $_SESSION['flash_message'] = sprintf($txt[$msgKey] ?? $msgKey, $deleted);
        return $this->redirect('sport/season/' . $season['code']);
    }
}
