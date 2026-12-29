<?php
/**
 * Vue : Liste des Équipes
 * Utilise le template parent universel list_template.php
 */

// Barre de filtres personnalisée (club / sport / genre) — non gérée nativement
// par le template, on la construit ici et on la passe via customFiltersHtml.
ob_start();
?>
<form method="GET" action="<?php echo URLROOT; ?>/sport/teams" class="d-flex flex-row flex-wrap flex-align-end" style="gap: 10px;">
    <div style="flex: 1.5; min-width: 160px;">
        <label class="text-bold d-block"><span class="mif-search mr-1"></span><?php echo $data['txt']['SYS_SEARCH'] ?? 'SYS_SEARCH'; ?></label>
        <input type="text" name="search" data-role="input" placeholder="Nom d'équipe, code..." value="<?php echo htmlspecialchars($data['search'] ?? ''); ?>">
    </div>

    <div style="flex: 1.2; min-width: 150px;">
        <label class="text-bold d-block"><span class="mif-security mr-1"></span><?php echo $data['txt']['TEAM_CLUB'] ?? 'TEAM_CLUB'; ?></label>
        <select name="club" data-role="select">
            <option value="">-- Tous les clubs --</option>
            <?php foreach ($data['clubs'] as $cl): ?>
                <option value="<?php echo htmlspecialchars($cl['id']); ?>" <?php echo ($data['selectedClub'] == $cl['id']) ? 'selected' : ''; ?>>
                    <?php echo htmlspecialchars($cl['name']); ?>
                </option>
            <?php endforeach; ?>
        </select>
    </div>

    <div style="flex: 1.2; min-width: 140px;">
        <label class="text-bold d-block"><span class="mif-trophy mr-1"></span><?php echo $data['txt']['TEAM_SPORT'] ?? 'TEAM_SPORT'; ?></label>
        <select name="sport" data-role="select">
            <option value="">-- Tous les sports --</option>
            <?php foreach ($data['sports'] as $sp): ?>
                <option value="<?php echo htmlspecialchars($sp['id']); ?>" <?php echo ($data['selectedSport'] == $sp['id']) ? 'selected' : ''; ?>>
                    <?php echo htmlspecialchars($sp['name']); ?>
                </option>
            <?php endforeach; ?>
        </select>
    </div>

    <div style="flex: 0.9; min-width: 110px;">
        <label class="text-bold d-block"><span class="mif-person mr-1"></span><?php echo $data['txt']['TEAM_GENDER'] ?? 'TEAM_GENDER'; ?></label>
        <select name="gender" data-role="select">
            <option value="">-- Tous --</option>
            <option value="M" <?php echo ($data['selectedGender'] === 'M') ? 'selected' : ''; ?>>Masculin</option>
            <option value="F" <?php echo ($data['selectedGender'] === 'F') ? 'selected' : ''; ?>>Féminin</option>
            <option value="MIXED" <?php echo ($data['selectedGender'] === 'MIXED') ? 'selected' : ''; ?>>Mixte</option>
        </select>
    </div>

    <div style="flex: 0 0 auto; padding-bottom: 2px;">
        <button type="submit" class="button info mr-1"><span class="mif-filter-list"></span> <span class="btn-text">Filtrer</span></button>
        <a href="<?php echo URLROOT; ?>/sport/teams" class="button light"><span class="mif-refresh"></span> <span class="btn-text">Réinitialiser</span></a>
    </div>
</form>
<?php
$teamsFiltersHtml = ob_get_clean();

// Rendu personnalisé de l'icône/logo de l'équipe
$renderTeamLogo = function ($val, $row) {
    if (!empty($row['club_logo'])) {
        $logoUrl = URLROOT . '/' . ltrim($row['club_logo'], '/');
        return '<img src="' . htmlspecialchars($logoUrl) . '" alt="" style="max-height:36px;max-width:36px;object-fit:contain;vertical-align:middle;">';
    }
    $color = !empty($row['club_primary_color']) ? htmlspecialchars($row['club_primary_color']) : '#0072c6';
    return '<span class="mif-security mif-2x" style="color:' . $color . ';"></span>';
};

// Rendu personnalisé de la colonne "Équipe" (nom + sous-titre)
$renderTeamName = function ($val, $row, $data) {
    $codeOrId = !empty($row['code']) ? $row['code'] : $row['id'];
    $html  = '<a href="' . URLROOT . '/sport/team/' . htmlspecialchars((string)$codeOrId) . '" ';
    $html .= 'class="text-bold fg-primary" ';
    $html .= 'title="' . (!empty($data['isAdmin']) ? "Modifier l'équipe" : 'Consulter la fiche') . '">';
    $html .= htmlspecialchars($val);
    $html .= '</a>';
    if (!empty($row['short_name'])) {
        $html .= ' <small class="fg-gray">(' . htmlspecialchars($row['short_name']) . ')</small>';
    }
    return $html;
};

// Rendu personnalisé de la colonne "Club" (icône couleur + nom, lien vers la fiche club)
$renderTeamClub = function ($val, $row) {
    $color = !empty($row['club_primary_color']) ? htmlspecialchars($row['club_primary_color']) : '#0072c6';
    $clubCodeOrId = !empty($row['club_code']) ? $row['club_code'] : $row['club_id'];
    $html  = '<a href="' . URLROOT . '/sport/club/' . htmlspecialchars((string)$clubCodeOrId) . '" class="fg-dark text-bold">';
    $html .= '<span class="mif-security mr-1" style="color: ' . $color . ';"></span>';
    $html .= htmlspecialchars($val);
    $html .= '</a>';
    return $html;
};

// Rendu personnalisé de la colonne "Discipline" (icône + nom)
$renderTeamSport = function ($val, $row) {
    $icon = !empty($row['sport_icon']) ? htmlspecialchars($row['sport_icon']) : 'mif-trophy';
    return '<span class="' . $icon . ' mr-1"></span>' . htmlspecialchars($val);
};

// Rendu personnalisé de la colonne "Catégorie / Genre" (2 badges)
$renderTeamCategoryGender = function ($val, $row, $data) {
    $genderLabel = ($row['gender'] === 'F') ? 'Féminin' : (($row['gender'] === 'MIXED') ? 'Mixte' : 'Masculin');
    $genderBadge = ($row['gender'] === 'F') ? 'alert' : (($row['gender'] === 'MIXED') ? 'warning' : 'info');
    $html  = '<span class="badge light mr-1">' . htmlspecialchars($val ? ($data['txt'][$val] ?? $val) : '—') . '</span>';
    $html .= '<span class="badge ' . $genderBadge . '">' . htmlspecialchars($genderLabel) . '</span>';
    return $html;
};

// Rendu avec repli "-" si vide (colonne Niveau)
$renderOrDash = function ($val) {
    return htmlspecialchars(($val !== null && $val !== '') ? $val : '-');
};

$listConfig = [
    'title'        => $data['txt']['SPORT_TEAMS_MGT'] ?? 'SPORT_TEAMS_MGT',
    'icon'         => 'mif-groups',
    'addUrl'       => URLROOT . '/sport/team',
    'addBtnText'   => $data['txt']['SPORT_ADD_TEAM_BTN'] ?? 'SPORT_ADD_TEAM_BTN',
    'showSearch'   => false, // recherche gérée par la barre de filtres serveur ci-dessus
    'customFiltersHtml' => $teamsFiltersHtml,
    'items'        => $data['teams'] ?? [],
    'idField'      => 'id',
    'statusField'  => 'status_id',
    'columns'      => [
        [
            'field'       => 'id',
            'label'       => '#',
            'type'        => 'text',
            'headerStyle' => 'width:50px;text-align:center;',
            'cellStyle'   => 'text-align:center;',
        ],
        [
            'field'       => 'club_logo',
            'card' => 'media',
            'label'       => $data['txt']['SYS_COL_LOGO'] ?? 'SYS_COL_LOGO',
            'render'      => $renderTeamLogo,
            'headerStyle' => 'width:60px;text-align:center;',
            'cellStyle'   => 'text-align:center;',
        ],
        [
            'field' => 'code',
            'label' => $data['txt']['SYS_COL_CODE'] ?? 'SYS_COL_CODE',
            'type'  => 'code',
        ],
        [
            'field'  => 'name',
            'card' => 'title',
            'label'  => $data['txt']['TEAM_NAME'] ?? 'TEAM_NAME',
            'render' => $renderTeamName,
        ],
        [
            'field'  => 'club_name',
            'card' => 'info',
            'label'  => $data['txt']['TEAM_CLUB'] ?? 'TEAM_CLUB',
            'render' => $renderTeamClub,
        ],
        [
            'field'  => 'sport_name',
            'label'  => $data['txt']['TEAM_SPORT'] ?? 'TEAM_SPORT',
            'render' => $renderTeamSport,
        ],
        [
            'field'  => 'category_text_code',
            'card' => 'info',
            'label'  => ($data['txt']['TEAM_CATEGORY'] ?? 'TEAM_CATEGORY') . ' / ' . ($data['txt']['TEAM_GENDER'] ?? 'TEAM_GENDER'),
            'render' => $renderTeamCategoryGender,
        ],
        [
            'field'  => 'level',
            'card' => 'info',
            'label'  => $data['txt']['TEAM_LEVEL'] ?? 'TEAM_LEVEL',
            'render' => $renderOrDash,
        ],
    ],
    'actions' => [
        'editUrl'        => URLROOT . '/sport/team/edit/{code}',
        'disableUrl'     => URLROOT . '/sport/team/delete/{id}',
        'activateUrl'    => URLROOT . '/sport/team/activate/{id}',
        'deleteUrl'      => URLROOT . '/sport/team/delete/{id}?force=1',
        'disableConfirm' => $data['txt']['TEAM_DELETE_CONFIRM'] ?? 'TEAM_DELETE_CONFIRM',
        'activateConfirm'=> $data['txt']['SYS_CONFIRM_ACTIVATE'] ?? 'SYS_CONFIRM_ACTIVATE',
        'deleteConfirm'  => 'Voulez-vous vraiment supprimer définitivement cette équipe ?',
    ],
];

require 'module/system/view/common/list_template.php';
