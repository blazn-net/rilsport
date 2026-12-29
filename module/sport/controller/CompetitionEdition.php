<?php
namespace Module\Sport\Controller;

use Core\EntityController;

class CompetitionEdition extends EntityController {
    private $editionModel;
    private $competitionModel;
    private $categoryModel;

    public function __construct() {
        $this->editionModel     = $this->model('sport/CompetitionEdition');
        $this->competitionModel = $this->model('sport/Competition');
        $this->categoryModel    = $this->model('sport/Category');
    }

    public function index($id = null, $action = null) {
        $txt     = $this->loadLanguages(['sport']);
        $isAdmin = $this->isAdmin();

        if (!$id && !$isAdmin) {
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }

        // Preselection competition via GET (creation depuis la fiche competition)
        $preselectedCompetitionId = !empty($_GET['competition_id'])   ? (int)$_GET['competition_id']   : null;
        // Preselection edition parente via GET (creation d'un sous-tournoi depuis une edition conteneur)
        $preselectedParentEditionId = !empty($_GET['parent_edition_id']) ? (int)$_GET['parent_edition_id'] : null;

        $editionData = $this->resolveEntity(
            [$this->editionModel, 'getEditionByCode'],
            [$this->editionModel, 'getEditionById'],
            $id,
            'sport/competition-edition',
            'sport/competitions',
            $action
        );

        $phases      = $editionData ? $this->editionModel->getPhasesByEdition($editionData['id']) : [];
        $entries     = $editionData ? $this->editionModel->getEntriesByEdition($editionData['id']) : [];
        $subEditions = $editionData ? $this->editionModel->getSubEditions($editionData['id']) : [];

        $isPost = ($_SERVER['REQUEST_METHOD'] === 'POST');
        $mode   = $this->resolveMode($id, $action, $isPost);

        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            if (!$isAdmin) {
                \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
            }

            $code          = strtolower(trim($_POST['code'] ?? ''));
            $name          = trim($_POST['name'] ?? '');
            $competitionId = !empty($_POST['competition_id']) ? (int)$_POST['competition_id'] : 0;

            // En cas d'erreur : retour au même formulaire, avec sa compétition et son édition parente
            $formRoute = $editionData
                ? 'sport/competition-edition/edit/' . ($editionData['code'] ?? $editionData['id'])
                : 'sport/competition-edition?competition_id=' . $competitionId . '&parent_edition_id=' . (int)($_POST['parent_edition_id'] ?? 0);

            if (empty($code) || empty($name) || empty($competitionId)) {
                $_SESSION['flash_error'] = $txt['COMPETITION_EDITION_ERR_MISSING_FIELDS'] ?? 'COMPETITION_EDITION_ERR_MISSING_FIELDS';
                return $this->redirect($formRoute);
            }

            if (!$editionData) {
                $existing = $this->editionModel->getEditionByCode($code);
                if ($existing) {
                    $_SESSION['flash_error'] = $txt['COMPETITION_EDITION_ERR_CODE_EXISTS'] ?? 'COMPETITION_EDITION_ERR_CODE_EXISTS';
                    return $this->redirect($formRoute);
                }
            }

            // La saison d'un tournoi est toujours celle de son édition parente
            if (!empty($_POST['parent_edition_id'])) {
                $parentEdition = $this->editionModel->getEditionById((int)$_POST['parent_edition_id']);
                $_POST['season_id'] = $parentEdition['season_id'] ?? null;
            }

            // Dates calculées à partir des matchs : absentes du formulaire, les dates prévues sont gardées
            $datesFromMatches = !empty($editionData['dates_from_matches']);

            // Contrôlé aussi dans le navigateur (footer.php), sans perte de la saisie
            if (!empty($_POST['date_start']) && !empty($_POST['date_end']) && $_POST['date_start'] > $_POST['date_end']) {
                $_SESSION['flash_error'] = $txt['SPORT_ERR_DATES_INVALID'] ?? 'SPORT_ERR_DATES_INVALID';
                return $this->redirect($formRoute);
            }

            $postData = [
                'id'                => $editionData ? $editionData['id'] : null,
                'code'              => $code,
                'name'              => $name,
                'competition_id'    => $competitionId,
                'parent_edition_id' => !empty($_POST['parent_edition_id']) ? (int)$_POST['parent_edition_id'] : null,
                'season_id'         => !empty($_POST['season_id'])         ? (int)$_POST['season_id']         : null,
                'category_id'       => $this->categoryModel->idFromInput($_POST['category_id'] ?? null),
                'edition_number'    => !empty($_POST['edition_number'])     ? (int)$_POST['edition_number']    : null,
                'is_container'      => !empty($_POST['is_container'])       ? true                             : false,
                'date_start'        => $datesFromMatches ? $editionData['planned_date_start'] : (!empty($_POST['date_start']) ? $_POST['date_start'] : null),
                'date_end'          => $datesFromMatches ? $editionData['planned_date_end'] : (!empty($_POST['date_end']) ? $_POST['date_end'] : null),
                'status_id'         => \Core\Status::fromInput($_POST['status_id'] ?? null),
                'created_by'        => $_SESSION['user_id'] ?? null,
                'modified_by'       => $_SESSION['user_id'] ?? null,
            ];

            if ($editionData) {
                $this->editionModel->updateEdition($postData);
                if ($name !== $editionData['name']) {
                    $this->editionModel->renameTournaments((int)$editionData['id'], $editionData['name'], $name);
                }
                $_SESSION['flash_message'] = $txt['COMPETITION_EDITION_MSG_UPDATED'] ?? 'COMPETITION_EDITION_MSG_UPDATED';
                return $this->redirect('sport/competition-edition/' . ($editionData['code'] ?? $editionData['id']));
            } else {
                $newId = $this->editionModel->addEdition($postData);
                if ($newId) {
                    $_SESSION['flash_message'] = $txt['COMPETITION_EDITION_MSG_ADDED'] ?? 'COMPETITION_EDITION_MSG_ADDED';
                    // Tournoi d'un événement : retour à cet événement, pour créer le suivant
                    if (!empty($postData['parent_edition_id'])) {
                        return $this->redirect('sport/competition-edition/' . $postData['parent_edition_id']);
                    }
                    // Événement multi-tournois : sa fiche, pour créer ses tournois
                    if ($postData['is_container']) {
                        return $this->redirect('sport/competition-edition/' . $newId);
                    }
                    // Sinon, retour à la fiche de la compétition
                    $comp = $this->competitionModel->getCompetitionById($competitionId);
                    return $this->redirect('sport/competition/' . (!empty($comp['code']) ? $comp['code'] : $competitionId));
                } else {
                    $_SESSION['flash_error'] = 'Erreur lors de la creation.';
                    return $this->redirect($formRoute);
                }
            }
        }

        $allCompetitions   = $this->competitionModel->getAllCompetitions();
        $allSeasons        = $this->editionModel->getAllSeasons();
        $parentCandidates  = [];
        $competitionIdUsed = $editionData['competition_id'] ?? $preselectedCompetitionId ?? 0;
        // Si parent_edition_id pré-sélectionné via GET, récupérer la compétition de cette édition parente
        if (empty($competitionIdUsed) && !empty($preselectedParentEditionId)) {
            $parentEditionData = $this->editionModel->getEditionById($preselectedParentEditionId);
            $competitionIdUsed = $parentEditionData['competition_id'] ?? 0;
            if (empty($preselectedCompetitionId) && !empty($competitionIdUsed)) {
                $preselectedCompetitionId = $competitionIdUsed;
            }
        }
        if ($competitionIdUsed) {
            $parentCandidates = $this->editionModel->getParentEditionCandidates($competitionIdUsed, $editionData ? $editionData['id'] : null);
        }

        // Bouton Retour : l'événement pour un de ses tournois, sinon la compétition
        $backParentId = $editionData ? $editionData['parent_edition_id'] : $preselectedParentEditionId;
        $backParent   = $backParentId ? $this->editionModel->getEditionById((int)$backParentId) : null;
        $backCompetition = $competitionIdUsed ? $this->competitionModel->getCompetitionById($competitionIdUsed) : null;
        if ($backParent) {
            $back = ['route' => 'sport/competition-edition/' . $backParent['code'], 'title' => $backParent['name']];
        } elseif ($backCompetition) {
            $back = ['route' => 'sport/competition/' . ($backCompetition['code'] ?: $backCompetition['id']), 'title' => $backCompetition['name']];
        } else {
            $back = ['route' => 'sport/competitions', 'title' => $txt['COMPETITION_NAV_COMPETITIONS'] ?? 'COMPETITION_NAV_COMPETITIONS'];
        }

        $title = $id
            ? ($mode === 'edit'
                ? ($txt['COMPETITION_EDITION_EDIT_TITLE'] ?? 'COMPETITION_EDITION_EDIT_TITLE')
                : ($txt['COMPETITION_EDITION_VIEW_TITLE'] ?? 'COMPETITION_EDITION_VIEW_TITLE'))
            : ($txt['COMPETITION_EDITION_ADD_TITLE'] ?? 'COMPETITION_EDITION_ADD_TITLE');

        $data = [
            'txt'               => $txt,
            'title'             => $title . ' - ' . SITENAME,
            'edition'           => $editionData ? (object) $editionData : null,
            'phases'            => $phases,
            'entries'           => $entries,
            'subEditions'       => $subEditions,
            'allCompetitions'   => $allCompetitions,
            'allSeasons'        => $allSeasons,
            'categories'        => $this->categoryModel->getAllCategories(),
            'parentCandidates'  => $parentCandidates,
            'preselectedCompetitionId'  => $preselectedCompetitionId,
            'preselectedParentEditionId' => $preselectedParentEditionId ?? null,
            'back'              => $back,
            'mode'              => $mode,
            'isAdmin'           => $isAdmin,
            'error'             => $_SESSION['flash_error']   ?? '',
            'message'           => $_SESSION['flash_message'] ?? '',
        ];

        $this->renderEntity('sport/competition-edition', $data);
    }

    /**
     * Création des tournois d'un événement multi-tournois : il suffit de cocher les catégories
     */
    public function tournaments($id = null) {
        $txt = $this->loadLanguages(['sport']);
        if (!$this->isAdmin()) {
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }

        $parent = $this->editionModel->getEditionById((int)$id);
        if (!$parent || empty($parent['is_container'])) {
            return $this->redirect('sport/competitions');
        }

        // Une ligne par catégorie : tournois existants et nom court proposé (« Mixte », puis « Mixte 2 »...)
        $names  = [];
        $counts = [];
        foreach ($this->editionModel->getSubEditions($parent['id']) as $sub) {
            $names[] = $this->editionModel::shortName($sub['name'], $parent['name']);
            $counts[(int)$sub['category_id']] = ($counts[(int)$sub['category_id']] ?? 0) + 1;
        }
        $rows = [];
        foreach ($this->categoryModel->getAllCategories() as $category) {
            $label = $txt[$category['text_code']] ?? $category['text_code'];
            $count = $counts[(int)$category['id']] ?? 0;
            $name  = $count === 0 ? $label : $label . ' ' . ($count + 1);
            for ($i = $count + 2; in_array($name, $names, true); $i++) {
                $name = $label . ' ' . $i;
            }
            $rows[(int)$category['id']] = ['label' => $label, 'count' => $count, 'name' => $name];
        }

        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $selected = [];
            foreach (array_map('intval', (array)($_POST['category_ids'] ?? [])) as $categoryId) {
                if (isset($rows[$categoryId])) {
                    $selected[$categoryId] = trim((string)($_POST['names'][$categoryId] ?? '')) ?: $rows[$categoryId]['name'];
                }
            }
            if (empty($selected)) {
                $_SESSION['flash_error'] = $txt['COMPETITION_EDITION_ERR_NO_CATEGORY'] ?? 'COMPETITION_EDITION_ERR_NO_CATEGORY';
                return $this->redirect('sport/competition-edition/tournaments/' . $parent['id']);
            }
            $count = $this->editionModel->addTournaments($parent, $selected, $_SESSION['user_id'] ?? null);
            $_SESSION['flash_message'] = sprintf($txt['COMPETITION_EDITION_MSG_TOURNAMENTS_ADDED'] ?? 'COMPETITION_EDITION_MSG_TOURNAMENTS_ADDED', $count);
            return $this->redirect('sport/competition-edition/' . $parent['code']);
        }

        $this->renderEntity('sport/competition-tournaments', [
            'txt'     => $txt,
            'title'   => ($txt['COMPETITION_EDITION_NEW_SUB_TOURNAMENT'] ?? 'COMPETITION_EDITION_NEW_SUB_TOURNAMENT') . ' - ' . SITENAME,
            'parent'  => $parent,
            'rows'    => $rows,
            'mode'    => 'add',
            'isAdmin' => true,
            'error'   => $_SESSION['flash_error']   ?? '',
            'message' => $_SESSION['flash_message'] ?? '',
        ]);
    }

    public function delete($id = null) {
        $txt     = $this->loadLanguages(['sport']);
        $isAdmin = $this->isAdmin();

        if (!$isAdmin || !$id) {
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }

        $edition    = $this->editionModel->getEditionById((int)$id);
        $returnUrl  = (isset($_GET['return']) && $_GET['return'] === 'list') 
            ? 'sport/competition-editions' 
            : ($edition ? 'sport/competition/' . $edition['competition_id'] : 'sport/competitions');

        $force  = isset($_GET['force']) && $_GET['force'] == 1;
        $userId = $_SESSION['user_id'] ?? null;

        if ($force) {
            $this->editionModel->forceDeleteEdition((int)$id);
            $_SESSION['flash_message'] = $txt['COMPETITION_EDITION_MSG_DELETED'] ?? 'COMPETITION_EDITION_MSG_DELETED';
        } else {
            $this->editionModel->softDeleteEdition((int)$id, $userId);
            $_SESSION['flash_message'] = \Core\Status::changedMessage(\Core\Status::DRAFT, $edition['name'] ?? '', $txt);
        }

        $this->redirect($returnUrl);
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

        $edition    = $this->editionModel->getEditionById((int)$id);
        $returnUrl  = (isset($_GET['return']) && $_GET['return'] === 'list')
            ? 'sport/competition-editions'
            : ($edition ? 'sport/competition/' . $edition['competition_id'] : 'sport/competitions');

        $userId = $_SESSION['user_id'] ?? null;
        $this->editionModel->activateEdition((int)$id, $userId);
        $_SESSION['flash_message'] = \Core\Status::changedMessage(\Core\Status::VAL, $edition['name'] ?? '', $txt);

        $this->redirect($returnUrl);
    }
}
