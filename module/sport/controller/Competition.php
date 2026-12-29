<?php
namespace Module\Sport\Controller;

use Core\EntityController;

class Competition extends EntityController
{
    private $competitionModel;
    private $sportModel;
    const MAX_FILE_SIZE = 2097152; // 2 Mo

    public function __construct()
    {
        $this->competitionModel = $this->model('sport/Competition');
        $this->sportModel = $this->model('sport/Sport');
    }

    public function index($id = null, $action = null)
    {
        $txt = $this->loadLanguages(['sport']);
        $isAdmin = $this->isAdmin();

        if (!$id && !$isAdmin) {
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }

        $competitionData = $this->resolveEntity(
            [$this->competitionModel, 'getCompetitionByCode'],
            [$this->competitionModel, 'getCompetitionById'],
            $id,
            'sport/competition',
            'sport/competitions',
            $action
        );
        $editions = $competitionData ? $this->competitionModel->getEditionsByCompetition($competitionData['id']) : [];

        $isPost = ($_SERVER['REQUEST_METHOD'] === 'POST');
        $mode = $this->resolveMode($id, $action, $isPost);

        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            if (!$isAdmin) {
                \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
            }

            $code = strtolower(trim($_POST['code'] ?? ''));
            $name = trim($_POST['name'] ?? '');
            $sportId = !empty($_POST['sport_id']) ? (int) $_POST['sport_id'] : 0;
            $typeCode = trim($_POST['type_code'] ?? '');

            if (empty($code) || empty($name) || empty($sportId) || empty($typeCode)) {
                $_SESSION['flash_error'] = $txt['COMPETITION_ERR_MISSING_FIELDS'] ?? 'COMPETITION_ERR_MISSING_FIELDS';
                return $this->redirect($competitionData ? 'sport/competition/edit/' . ($competitionData['code'] ?? $competitionData['id']) : 'sport/competition');
            }

            if (!$competitionData) {
                $existing = $this->competitionModel->getCompetitionByCode($code);
                if ($existing) {
                    $_SESSION['flash_error'] = $txt['COMPETITION_ERR_CODE_EXISTS'] ?? 'COMPETITION_ERR_CODE_EXISTS';
                    return $this->redirect('sport/competition');
                }
            } else {
                // En édition : si le code a changé, vérifier qu'il n'est pas déjà pris
                if ($code !== $competitionData['code']) {
                    $existing = $this->competitionModel->getCompetitionByCode($code);
                    if ($existing) {
                        $_SESSION['flash_error'] = $txt['COMPETITION_ERR_CODE_EXISTS'] ?? 'COMPETITION_ERR_CODE_EXISTS';
                        return $this->redirect('sport/competition/edit/' . ($competitionData['code'] ?? $competitionData['id']));
                    }
                }
            }

            // Gestion du logo
            $logoPath = $competitionData['logo'] ?? null;
            if (isset($_FILES['logo_file']) && $_FILES['logo_file']['error'] !== UPLOAD_ERR_NO_FILE) {
                $file = $_FILES['logo_file'];
                if ($file['error'] === UPLOAD_ERR_OK && $file['size'] <= self::MAX_FILE_SIZE) {
                    $finfo = finfo_open(FILEINFO_MIME_TYPE);
                    $mimeType = finfo_file($finfo, $file['tmp_name']);
                    finfo_close($finfo);
                    $allowedMimes = ['image/png' => 'png', 'image/jpeg' => 'jpg', 'image/webp' => 'webp', 'image/svg+xml' => 'svg'];
                    if (array_key_exists($mimeType, $allowedMimes)) {
                        $ext = $allowedMimes[$mimeType];
                        $uploadDir = dirname(__DIR__, 3) . '/public/uploads/competitions/';
                        if (!is_dir($uploadDir)) {
                            mkdir($uploadDir, 0755, true);
                        }
                        $fileName = 'competition_' . preg_replace('/[^a-z0-9_-]/', '', $code) . '_' . time() . '.' . $ext;
                        if (move_uploaded_file($file['tmp_name'], $uploadDir . $fileName)) {
                            $logoPath = 'public/uploads/competitions/' . $fileName;
                        }
                    }
                }
            }

            $postData = [
                'id' => $competitionData ? $competitionData['id'] : null,
                'code' => $code,
                'name' => $name,
                'short_name' => trim($_POST['short_name'] ?? ''),
                'acronym' => trim($_POST['acronym'] ?? ''),
                'sport_id' => $sportId,
                'type_code' => $typeCode,
                'logo' => $logoPath,
                'zone_ids' => (array) ($_POST['zone_ids'] ?? []),
                'description' => trim($_POST['description'] ?? ''),
                'status_id' => \Core\Status::fromInput($_POST['status_id'] ?? null),
                'created_by' => $_SESSION['user_id'] ?? null,
                'modified_by' => $_SESSION['user_id'] ?? null,
            ];

            if ($competitionData) {
                $this->competitionModel->updateCompetition($postData);
                $_SESSION['flash_message'] = $txt['COMPETITION_MSG_UPDATED'] ?? 'COMPETITION_MSG_UPDATED';
                return $this->redirect('sport/competition/' . ($postData['code'] ?? $competitionData['id']));
            } else {
                $newId = $this->competitionModel->addCompetition($postData);
                if ($newId) {
                    $_SESSION['flash_message'] = $txt['COMPETITION_MSG_ADDED'] ?? 'COMPETITION_MSG_ADDED';
                    return $this->redirect('sport/competition/' . ($postData['code'] ?? $newId));
                } else {
                    $_SESSION['flash_error'] = 'Erreur lors de la creation.';
                    return $this->redirect('sport/competition');
                }
            }
        }

        $allSports = $this->sportModel->getAllSports();
        $allTypes = $this->competitionModel->getAllTypes();
        $zones = $this->competitionModel->getAllZones();
        $zoneIds = $competitionData ? $this->competitionModel->getZoneIds($competitionData['id']) : [];

        $title = $id
            ? ($mode === 'edit'
                ? ($txt['COMPETITION_EDIT_TITLE'] ?? 'COMPETITION_EDIT_TITLE')
                : ($txt['COMPETITION_VIEW_TITLE'] ?? 'COMPETITION_VIEW_TITLE'))
            : ($txt['COMPETITION_ADD_TITLE'] ?? 'COMPETITION_ADD_TITLE');

        $data = [
            'txt' => $txt,
            'title' => $title . ' - ' . SITENAME,
            'competition' => $competitionData ? (object) $competitionData : null,
            'editions' => $editions,
            'allSports' => $allSports,
            'allTypes' => $allTypes,
            'zones' => $zones,
            'zoneIds' => $zoneIds,
            'mode' => $mode,
            'isAdmin' => $isAdmin,
            'error' => $_SESSION['flash_error'] ?? '',
            'message' => $_SESSION['flash_message'] ?? '',
        ];

        $this->renderEntity('sport/competition', $data);
    }

    public function delete($id = null)
    {
        $txt = $this->loadLanguages(['sport']);
        $isAdmin = $this->isAdmin();

        if (!$isAdmin || !$id) {
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }

        $force = isset($_GET['force']) && $_GET['force'] == 1;
        $userId = $_SESSION['user_id'] ?? null;

        if ($force) {
            $this->competitionModel->forceDeleteCompetition((int) $id);
            $_SESSION['flash_message'] = $txt['COMPETITION_MSG_DELETED'] ?? 'COMPETITION_MSG_DELETED';
        } else {
            $this->competitionModel->softDeleteCompetition((int) $id, $userId);
            $row = $this->competitionModel->getCompetitionById((int) $id);
            $_SESSION['flash_message'] = \Core\Status::changedMessage(\Core\Status::DRAFT, $row['name'] ?? '', $txt);
        }

        $this->redirect('sport/competitions');
    }

    /**
     * Publie l'élément (statut valide). Appelé en POST depuis la liste.
     */
    public function activate($id = null)
    {
        $txt = $this->loadLanguages(['sport']);
        $isAdmin = $this->isAdmin();

        if (!$isAdmin || !$id) {
            \Core\ErrorPage::show(403, $txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }

        $userId = $_SESSION['user_id'] ?? null;
        $this->competitionModel->activateCompetition((int) $id, $userId);
        $row = $this->competitionModel->getCompetitionById((int) $id);
        $_SESSION['flash_message'] = \Core\Status::changedMessage(\Core\Status::VAL, $row['name'] ?? '', $txt);

        $this->redirect('sport/competitions');
    }
}
