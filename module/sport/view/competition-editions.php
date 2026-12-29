<?php
/**
 * Vue : Liste des Éditions de compétitions
 * Utilise le template parent universel list_template.php
 */

// ── Barre de filtres GET ──────────────────────────────────────────────────────
ob_start(); ?>
<form method="GET" action="<?php echo URLROOT; ?>/sport/competition-editions" class="d-flex flex-row flex-wrap flex-align-end" style="gap: 12px;">
    <div style="flex: 2; min-width: 180px;">
        <label class="text-bold d-block"><span class="mif-search mr-1"></span><?php echo $data['txt']['SYS_SEARCH'] ?? 'SYS_SEARCH'; ?></label>
        <input type="text" name="search" data-role="input" placeholder="Nom, code..." value="<?php echo htmlspecialchars($data['search'] ?? ''); ?>">
    </div>
    <div style="flex: 1.5; min-width: 200px;">
        <label class="text-bold d-block"><span class="mif-trophy mr-1"></span><?php echo $data['txt']['COMPETITION_EDITION_COMPETITION'] ?? 'COMPETITION_EDITION_COMPETITION'; ?></label>
        <select name="competition" data-role="select">
            <option value="">-- Toutes --</option>
            <?php foreach ($data['competitions'] as $c): ?>
                <option value="<?php echo (int)$c['id']; ?>" <?php echo ($data['selectedCompetition'] == $c['id']) ? 'selected' : ''; ?>>
                    <?php echo htmlspecialchars($c['name']); ?>
                </option>
            <?php endforeach; ?>
        </select>
    </div>
    <div style="flex: 1; min-width: 150px;">
        <label class="text-bold d-block"><span class="mif-calendar mr-1"></span><?php echo $data['txt']['COMPETITION_EDITION_SEASON'] ?? 'COMPETITION_EDITION_SEASON'; ?></label>
        <select name="season" data-role="select">
            <option value="">-- Toutes --</option>
            <?php foreach ($data['seasons'] as $s): ?>
                <option value="<?php echo (int)$s['id']; ?>" <?php echo ($data['selectedSeason'] == $s['id']) ? 'selected' : ''; ?>>
                    <?php echo htmlspecialchars($s['name']); ?>
                </option>
            <?php endforeach; ?>
        </select>
    </div>
    <div style="flex: 0 0 auto; padding-bottom: 2px;">
        <button type="submit" class="button info mr-1"><span class="mif-filter-list"></span> <span class="btn-text">Filtrer</span></button>
        <a href="<?php echo URLROOT; ?>/sport/competition-editions" class="button light"><span class="mif-refresh"></span> <span class="btn-text">Réinitialiser</span></a>
    </div>
</form>
<?php $editionsFiltersHtml = ob_get_clean();

// ── Render Nom édition + édition parente ──────────────────────────────────────
$renderEditionName = function ($val, $row) {
    $codeOrId = !empty($row['code']) ? $row['code'] : $row['id'];
    $html = '<a href="' . URLROOT . '/sport/competition-edition/' . htmlspecialchars((string)$codeOrId) . '" class="text-bold fg-primary">'
          . htmlspecialchars($row['name']) . '</a>';
    if (!empty($row['is_container'])) {
        $subCount = (int)($row['sub_editions_count'] ?? 0);
        $html .= ' <span class="badge inline ml-1" style="background:#7c3aed; color:#fff; font-size:11px; padding:2px 6px;"><span class="mif-apps mr-1"></span>Multi-tournois (' . $subCount . ')</span>';
    }
    if (!empty($row['parent_edition_name'])) {
        $html .= '<br><small class="fg-gray"><span class="mif-arrow-right mr-1"></span>' . htmlspecialchars($row['parent_edition_name']) . '</small>';
    }
    return $html;
};

// ── Render Compétition (lien) ─────────────────────────────────────────────────
$renderCompetition = function ($val, $row) {
    $compCodeOrId = !empty($row['competition_code']) ? $row['competition_code'] : $row['competition_id'];
    return '<a href="' . URLROOT . '/sport/competition/' . htmlspecialchars((string)$compCodeOrId) . '" class="fg-dark">'
         . htmlspecialchars($row['competition_name'] ?? '') . '</a>';
};

// ── Render Date ───────────────────────────────────────────────────────────────
$renderDate = function ($val) {
    return !empty($val) ? date('d/m/Y', strtotime($val)) : '—';
};

// ── Config template ───────────────────────────────────────────────────────────
$listConfig = [
    'title'             => $data['txt']['COMPETITION_EDITIONS_MGT'] ?? 'COMPETITION_EDITIONS_MGT',
    'icon'              => 'mif-calendar',
    'addUrl'            => URLROOT . '/sport/competition-edition',
    'addBtnText'        => $data['txt']['COMPETITION_ADD_EDITION_BTN'] ?? 'COMPETITION_ADD_EDITION_BTN',
    'showSearch'        => false,
    'customFiltersHtml' => $editionsFiltersHtml,
    'items'             => $data['editions'] ?? [],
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
            'field'       => 'icon',
            'card' => 'media',
            'label'       => $data['txt']['SYS_COL_ICON'] ?? 'SYS_COL_ICON',
            'headerStyle' => 'width:60px;text-align:center;',
            'cellStyle'   => 'text-align:center;',
            'render'      => function ($val, $row) {
                if (!empty($row['is_container'])) {
                    return '<span class="mif-apps mif-2x" style="color:#7c3aed;" title="Événement multi-tournois"></span>';
                }
                return '<span class="mif-calendar mif-2x fg-darkOrange"></span>';
            },
        ],
        [
            'field' => 'code',
            'label' => $data['txt']['SYS_COL_CODE'] ?? 'SYS_COL_CODE',
            'type'  => 'code',
        ],
        [
            'field'  => 'name',
            'card' => 'title',
            'label'  => $data['txt']['COMPETITION_EDITION_TABLE_NAME'] ?? 'COMPETITION_EDITION_TABLE_NAME',
            'render' => $renderEditionName,
        ],
        [
            'field'  => 'competition_name',
            'card' => 'info',
            'label'  => $data['txt']['COMPETITION_EDITION_COMPETITION'] ?? 'COMPETITION_EDITION_COMPETITION',
            'render' => $renderCompetition,
        ],
        [
            'field' => 'season_name',
            'card' => 'info',
            'label' => $data['txt']['COMPETITION_EDITION_SEASON'] ?? 'COMPETITION_EDITION_SEASON',
            'type'  => 'text',
        ],
        [
            'field'  => 'date_start',
            'card' => 'info',
            'cardLabel' => true,
            'label'  => $data['txt']['COMPETITION_EDITION_DATE_START'] ?? 'COMPETITION_EDITION_DATE_START',
            'render' => $renderDate,
        ],
        [
            'field'  => 'date_end',
            'card' => 'info',
            'cardLabel' => true,
            'label'  => $data['txt']['COMPETITION_EDITION_DATE_END'] ?? 'COMPETITION_EDITION_DATE_END',
            'render' => $renderDate,
        ],
        [
            'field'       => 'phases_count',
            'label'       => $data['txt']['COMPETITION_EDITION_PHASES'] ?? 'COMPETITION_EDITION_PHASES',
            'headerStyle' => 'text-align:center;',
            'cellStyle'   => 'text-align:center;',
            'render'      => function ($val, $row) {
                if (!empty($row['is_container'])) {
                    return '<span class="text-muted">—</span>';
                }
                return (int)$val;
            },
        ],
        [
            'field'       => 'entries_count',
            'label'       => $data['txt']['COMPETITION_EDITION_ENTRIES'] ?? 'COMPETITION_EDITION_ENTRIES',
            'headerStyle' => 'text-align:center;',
            'cellStyle'   => 'text-align:center;',
            'render'      => function ($val, $row) {
                if (!empty($row['is_container'])) {
                    $subCount = (int)($row['sub_editions_count'] ?? 0);
                    return '<span class="badge inline" style="background:#ede9fe; color:#6d28d9; font-weight:bold;">' . $subCount . ' tournoi' . ($subCount > 1 ? 's' : '') . '</span>';
                }
                return (int)$val;
            },
        ],
    ],
    'actions' => [
        'editUrl'        => URLROOT . '/sport/competition-edition/edit/{code}',
        'disableUrl'     => URLROOT . '/sport/competition-edition/delete/{id}?return=list',
        'activateUrl'    => URLROOT . '/sport/competition-edition/activate/{id}?return=list',
        'deleteUrl'      => URLROOT . '/sport/competition-edition/delete/{id}?force=1&return=list',
        'disableConfirm' => $data['txt']['COMPETITION_EDITION_DELETE_CONFIRM'] ?? 'COMPETITION_EDITION_DELETE_CONFIRM',
        'activateConfirm'=> $data['txt']['SYS_CONFIRM_ACTIVATE'] ?? 'SYS_CONFIRM_ACTIVATE',
        'deleteConfirm'  => $data['txt']['COMPETITION_EDITION_FORCE_DELETE_CONFIRM'] ?? 'COMPETITION_EDITION_FORCE_DELETE_CONFIRM',
    ],
];

require 'module/system/view/common/list_template.php';
