<?php
/**
 * Vue : Liste des Compétitions
 * Utilise le template parent universel list_template.php
 */

// ── Barre de filtres GET ──────────────────────────────────────────────────────
ob_start(); ?>
<form method="GET" action="<?php echo URLROOT; ?>/sport/competitions" class="d-flex flex-row flex-wrap flex-align-end" style="gap: 12px;">
    <div style="flex: 2; min-width: 180px;">
        <label class="text-bold d-block"><span class="mif-search mr-1"></span><?php echo $data['txt']['SYS_SEARCH'] ?? 'SYS_SEARCH'; ?></label>
        <input type="text" name="search" data-role="input" placeholder="Nom, code, sigle..." value="<?php echo htmlspecialchars($data['search'] ?? ''); ?>">
    </div>
    <div style="flex: 1.2; min-width: 160px;">
        <label class="text-bold d-block"><span class="mif-trophy mr-1"></span><?php echo $data['txt']['COMPETITION_SPORT'] ?? 'COMPETITION_SPORT'; ?></label>
        <select name="sport" data-role="select">
            <option value="">-- Tous --</option>
            <?php foreach ($data['sports'] as $s): ?>
                <option value="<?php echo (int)$s['id']; ?>" <?php echo ($data['selectedSport'] == $s['id']) ? 'selected' : ''; ?>>
                    <?php echo htmlspecialchars($s['name']); ?>
                </option>
            <?php endforeach; ?>
        </select>
    </div>
    <div style="flex: 1.2; min-width: 160px;">
        <label class="text-bold d-block"><span class="mif-filter-list mr-1"></span><?php echo $data['txt']['COMPETITION_TYPE'] ?? 'COMPETITION_TYPE'; ?></label>
        <select name="type" data-role="select">
            <option value="">-- Tous les types --</option>
            <?php foreach ($data['types'] as $t): ?>
                <option value="<?php echo htmlspecialchars($t['code']); ?>" <?php echo ($data['selectedType'] === $t['code']) ? 'selected' : ''; ?>>
                    <?php echo htmlspecialchars($data['txt'][$t['text_code']] ?? $t['code']); ?>
                </option>
            <?php endforeach; ?>
        </select>
    </div>
    <div style="flex: 0 0 auto; padding-bottom: 2px;">
        <button type="submit" class="button info mr-1"><span class="mif-filter-list"></span> <span class="btn-text">Filtrer</span></button>
        <a href="<?php echo URLROOT; ?>/sport/competitions" class="button light"><span class="mif-refresh"></span> <span class="btn-text">Réinitialiser</span></a>
    </div>
</form>
<?php $compFiltersHtml = ob_get_clean();

// ── Render Logo ───────────────────────────────────────────────────────────────
$renderCompLogo = function ($val, $row) {
    if (!empty($row['logo'])) {
        $logoUrl = URLROOT . '/' . ltrim($row['logo'], '/');
        return '<img src="' . htmlspecialchars($logoUrl) . '" alt="" style="max-height:36px;max-width:36px;object-fit:contain;vertical-align:middle;">';
    }
    return '<span class="mif-trophy mif-2x fg-amber"></span>';
};

// ── Render Nom + sigle ────────────────────────────────────────────────────────
$renderCompName = function ($val, $row, $data) {
    $codeOrId = !empty($row['code']) ? $row['code'] : $row['id'];
    $html = '<a href="' . URLROOT . '/sport/competition/' . htmlspecialchars((string)$codeOrId) . '" class="text-bold fg-primary">';
    $html .= htmlspecialchars($row['name']);
    if (!empty($row['acronym'])) {
        $html .= ' <span class="badge info ml-1">' . htmlspecialchars($row['acronym']) . '</span>';
    }
    $html .= '</a>';
    return $html;
};

// ── Render Type badge ─────────────────────────────────────────────────────────
$renderType = function ($val, $row, $data) {
    $label = $data['txt'][$row['type_text_code'] ?? ''] ?? ($row['type_text_code'] ?? '—');
    return '<span class="badge inline bg-dark fg-white">' . htmlspecialchars($label) . '</span>';
};

// ── Render Zones : les 3 premières, puis le nombre restant (liste complète au survol) ──
$renderZones = function ($val) {
    if (empty($val)) {
        return '';
    }
    [$text, $rest] = \Module\Sport\Model\Competition::shortZones($val);
    return '<span class="cell-wrap" title="' . htmlspecialchars($val) . '">'
         . htmlspecialchars($text)
         . ($rest > 0 ? ' <span class="badge inline secondary">+' . $rest . '</span>' : '')
         . '</span>';
};

// ── Config template ───────────────────────────────────────────────────────────
$listConfig = [
    'title'             => $data['txt']['COMPETITION_COMPETITIONS_MGT'] ?? 'COMPETITION_COMPETITIONS_MGT',
    'icon'              => 'mif-trophy',
    'addUrl'            => URLROOT . '/sport/competition',
    'addBtnText'        => $data['txt']['COMPETITION_ADD_BTN'] ?? 'COMPETITION_ADD_BTN',
    'showSearch'        => false,
    'customFiltersHtml' => $compFiltersHtml,
    'items'             => $data['competitions'] ?? [],
    'idField'           => 'id',
    'statusField'       => 'status_id',
    'columns'           => [
        [
            'field'       => 'id',
            'label'       => '#',
            'type'        => 'text',
            'headerStyle' => 'width:50px;text-align:center;',
            'cellStyle'   => 'text-align:center;',
        ],
        [
            'field'       => 'logo',
            'card' => 'media',
            'label'       => $data['txt']['SYS_COL_LOGO'] ?? 'SYS_COL_LOGO',
            'render'      => $renderCompLogo,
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
            'label'  => $data['txt']['COMPETITION_TABLE_NAME'] ?? 'COMPETITION_TABLE_NAME',
            'render' => $renderCompName,
        ],
        [
            'field' => 'sport_name',
            'card' => 'info',
            'label' => $data['txt']['COMPETITION_SPORT'] ?? 'COMPETITION_SPORT',
            'type'  => 'text',
        ],
        [
            'field'  => 'type_text_code',
            'card' => 'info',
            'label'  => $data['txt']['COMPETITION_TYPE'] ?? 'COMPETITION_TYPE',
            'render' => $renderType,
        ],
        [
            'field' => 'zone_names',
            'card' => 'full',
            'label' => $data['txt']['COMPETITION_LBL_ZONES'] ?? 'COMPETITION_LBL_ZONES',
            'render' => $renderZones,
        ],
        [
            'field'       => 'editions_count',
            'label'       => 'Éditions',
            'type'        => 'text',
            'headerStyle' => 'text-align:center;',
            'cellStyle'   => 'text-align:center;',
        ],
    ],
    'actions' => [
        'editUrl'        => URLROOT . '/sport/competition/edit/{code}',
        'disableUrl'     => URLROOT . '/sport/competition/delete/{id}',
        'activateUrl'    => URLROOT . '/sport/competition/activate/{id}',
        'deleteUrl'      => URLROOT . '/sport/competition/delete/{id}?force=1',
        'disableConfirm' => $data['txt']['COMPETITION_DELETE_CONFIRM'] ?? 'COMPETITION_DELETE_CONFIRM',
        'activateConfirm'=> $data['txt']['SYS_CONFIRM_ACTIVATE'] ?? 'SYS_CONFIRM_ACTIVATE',
        'deleteConfirm'  => $data['txt']['COMPETITION_FORCE_DELETE_CONFIRM'] ?? 'COMPETITION_FORCE_DELETE_CONFIRM',
    ],
];

require 'module/system/view/common/list_template.php';
