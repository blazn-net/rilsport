<?php
namespace Module\Sport\Controller;

use Core\ListController;

class Seasons extends ListController {
    protected bool $requireAdmin = true;
    private $seasonModel;

    public function __construct() {
        $this->requireAdmin();
        $this->seasonModel = $this->model('sport/Season');
    }

    public function index() {
        $txt     = $this->loadLanguages(['sport']);
        $search  = trim($_GET['search'] ?? '');
        $seasons = $this->seasonModel->getAllSeasons($search);

        $data = $this->prepareListData(
            $txt,
            $txt['SPORT_SEASONS_MGT'] ?? 'SPORT_SEASONS_MGT',
            ['seasons' => $seasons]
        );

        $this->renderList('sport/seasons', $data);
    }
}
