<?php
/**
 * Vue : Match (Consultation View & Formulaire Add/Edit)
 * Utilise le template parent universel entity_template.php
 */

$item    = $data['match'] ?? null;
$isAdmin = !empty($data['isAdmin']);
$txt     = $data['txt'];

// Titre : « Match : Équipe A - Équipe B (Compétition) »
$teamNames = array_map(
    fn($team) => $team['name'] ?? ($txt['MATCH_LBL_TBD'] ?? 'MATCH_LBL_TBD'),
    $item->teams ?? []
);
$viewTitle = htmlspecialchars(($txt['MATCH_LBL_MATCH'] ?? 'MATCH_LBL_MATCH') . ' : ' . implode(' - ', $teamNames)
    . (!empty($item->competition_name) ? ' (' . $item->competition_name . ')' : ''));

// Saison purgée : pas de bouton Modifier
$isLocked = !empty($item->season_locked);

$formConfig = [
    'mode'       => $data['mode'] ?? 'view',
    'item'       => $item,
    'icon'       => 'mif-calendar',
    'viewTitle'  => $viewTitle,
    'listTitle'  => $txt['MATCH_TITLE_LIST'] ?? 'MATCH_TITLE_LIST',
    'editTitle'  => $txt['MATCH_TITLE_EDIT'] ?? 'MATCH_TITLE_EDIT',
    'addTitle'   => $txt['MATCH_TITLE_ADD']  ?? 'MATCH_TITLE_ADD',
    'backUrl'    => URLROOT . '/' . $data['backRoute'],
    'editUrl'    => (isset($item->id) && !$isLocked) ? URLROOT . '/sport/match/edit/' . (int)$item->id : null,
    'cancelUrl'  => isset($item->id) ? URLROOT . '/sport/match/' . (int)$item->id : URLROOT . '/' . $data['backRoute'],
    'formAction' => URLROOT . '/sport/match' . (($data['mode'] === 'edit' && isset($item->id)) ? '/' . (int)$item->id : ''),

    'viewAvatarIcon' => 'mif-calendar',

    // ── Mode VIEW : Consultation pure (Zéro input) ──────────────────────────
    'viewContent' => function($item, $data) use ($isAdmin, $isLocked) {
        $txt = $data['txt']; ?>

        <!-- Bandeau : une ligne par équipe (2, ou 3 pour une triangulaire) -->
        <div class="p-4 mb-4 text-center" style="background: linear-gradient(135deg, #1e293b 0%, #0f172a 100%); border-radius: 8px; color: #fff;">
            <div class="text-upper text-bold mb-3" style="font-size: 12px; letter-spacing: 1px; color: #94a3b8;">
                <?php echo htmlspecialchars(implode(' — ', array_filter([$item->competition_name, $item->group_name, $item->round_name]))); ?>
            </div>

            <?php foreach ($item->teams as $team): ?>
                <div class="d-flex flex-align-center mb-2" style="gap: 12px; max-width: 520px; margin: 0 auto;">
                    <div style="width: 40px; min-width: 40px;">
                        <?php if (!empty($team['logo'])): ?>
                            <img src="<?php echo URLROOT . '/' . htmlspecialchars(ltrim($team['logo'], '/')); ?>" alt="" style="max-height:40px;max-width:40px;object-fit:contain;">
                        <?php endif; ?>
                    </div>
                    <div class="text-left<?php echo $team['result'] === 'W' ? ' text-bold' : ''; ?>" style="flex: 1; min-width: 0; font-size: 20px;">
                        <?php echo htmlspecialchars($team['name'] ?? ($txt['MATCH_LBL_TBD'] ?? 'MATCH_LBL_TBD')); ?>
                    </div>
                    <div class="text-bold" style="font-size: 30px; color: <?php echo $team['result'] === 'W' ? '#38bdf8' : '#cbd5e1'; ?>;">
                        <?php echo $team['points_for'] !== null ? (int)$team['points_for'] : '—'; ?>
                    </div>
                </div>
            <?php endforeach; ?>

            <?php if ($item->has_overtime && $item->is_played): ?>
                <span class="badge info" style="font-size: 11px;"><?php echo htmlspecialchars($txt['MATCH_LBL_OVERTIME'] ?? 'MATCH_LBL_OVERTIME'); ?></span>
            <?php endif; ?>
            <?php if ($item->is_forced): ?>
                <span class="badge warning" style="font-size: 11px;">
                    <?php echo htmlspecialchars(($txt['MATCH_LBL_FORCED'] ?? 'MATCH_LBL_FORCED') . (!empty($item->forced_reason) ? ' : ' . $item->forced_reason : '')); ?>
                </span>
            <?php endif; ?>
        </div>

        <!-- Détails du Match (Blocs stylisés) -->
        <div class="row">
            <?php foreach ([
                ['mif-calendar fg-blue', 'MATCH_LBL_DATE', !empty($item->match_date) ? date('d/m/Y H:i', strtotime($item->match_date)) : '—'],
                ['mif-location fg-red', 'MATCH_LBL_VENUE', !empty($item->venue_name) ? $item->venue_name : '—'],
                ['mif-organization fg-teal', 'MATCH_LBL_ROUND', !empty($item->round_name) ? $item->round_name : '—'],
            ] as [$icon, $labelKey, $value]): ?>
            <div class="cell-md-4 mb-3">
                <div class="p-3" style="background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 6px;">
                    <div class="text-muted text-upper text-bold" style="font-size: 11px; letter-spacing: 0.5px;">
                        <span class="<?php echo $icon; ?> mr-1"></span> <?php echo htmlspecialchars($txt[$labelKey] ?? $labelKey); ?>
                    </div>
                    <div class="mt-1 text-bold" style="font-size: 16px; color: #1e293b;">
                        <?php echo htmlspecialchars($value); ?>
                    </div>
                </div>
            </div>
            <?php endforeach; ?>
        </div>

        <?php if (!empty($item->note)): ?>
        <div class="mb-3">
            <div class="p-3" style="background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 6px;">
                <div class="text-muted text-upper text-bold mb-1" style="font-size: 11px; letter-spacing: 0.5px;">
                    <span class="mif-info fg-amber mr-1"></span> <?php echo $txt['MATCH_LBL_NOTE'] ?? 'MATCH_LBL_NOTE'; ?>
                </div>
                <div style="color: #334155; line-height: 1.5;">
                    <?php echo nl2br(htmlspecialchars($item->note)); ?>
                </div>
            </div>
        </div>
        <?php endif; ?>

        <?php if ($isAdmin && ($isLocked || $item->has_stats)): ?>
        <!-- Admin : pourquoi le score ne se saisit pas ici -->
        <div class="p-3 mb-3 fg-gray" style="background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 6px;">
            <span class="mif-lock mr-1"></span>
            <?php $infoKey = $isLocked ? 'MATCH_ERR_SEASON_LOCKED' : 'MATCH_MSG_SCORE_FROM_EVENTS';
            echo htmlspecialchars($txt[$infoKey] ?? $infoKey); ?>
        </div>
        <?php elseif ($isAdmin): ?>
        <!-- Bloc Admin : Saisie rapide du score -->
        <div class="card mt-3 mb-3 p-3" style="background: #f0fdf4; border: 1px solid #bbf7d0; border-radius: 6px;">
            <div class="text-bold fg-emerald mb-2" style="font-size: 14px;">
                <span class="mif-scoreboard mr-1"></span> <?php echo $txt['MATCH_BTN_ENTER_SCORE'] ?? 'MATCH_BTN_ENTER_SCORE'; ?>
            </div>
            <form method="POST" action="<?php echo URLROOT; ?>/sport/match/score/<?php echo (int)$item->id; ?>" class="d-flex flex-row flex-wrap flex-align-end" style="gap: 12px;">
                <?php echo \Core\Csrf::field(); ?>
                <?php foreach ($item->teams as $team): ?>
                <div style="flex: 1; min-width: 120px;">
                    <label class="text-bold" style="font-size: 12px;"><?php echo htmlspecialchars($team['name'] ?? ($txt['MATCH_LBL_TBD'] ?? 'MATCH_LBL_TBD')); ?></label>
                    <input type="number" name="scores[<?php echo (int)$team['team_order']; ?>]" min="0" max="999" data-role="input" value="<?php echo $team['points_for'] !== null ? (int)$team['points_for'] : ''; ?>">
                </div>
                <?php endforeach; ?>
                <div style="flex: 0 0 auto;">
                    <input type="checkbox" name="overtime" value="1" data-role="checkbox"
                           data-caption="<?php echo htmlspecialchars($txt['MATCH_LBL_OVERTIME'] ?? 'MATCH_LBL_OVERTIME'); ?>"
                           <?php echo $item->has_overtime ? 'checked' : ''; ?>>
                </div>
                <div style="flex: 0 0 auto;">
                    <button type="submit" class="button success" title="<?php echo htmlspecialchars($txt['MATCH_BTN_SAVE_SCORE'] ?? 'MATCH_BTN_SAVE_SCORE'); ?>">
                        <span class="mif-floppy-disk"></span> <span class="btn-text"><?php echo htmlspecialchars($txt['MATCH_BTN_SAVE_SCORE'] ?? 'MATCH_BTN_SAVE_SCORE'); ?></span>
                    </button>
                </div>
            </form>
        </div>
        <?php endif; ?>

        <?php require 'module/sport/view/common/match_sheet.php'; ?>

    <?php },

    // ── Mode EDIT / ADD : Formulaire interactif (Admin) ──────────────────────
    'formContent' => function($item, $data, $mode) {
        $txt       = $data['txt'];
        $teams     = array_column($item->teams ?? [], null, 'team_order');
        $hasStats  = !empty($item->has_stats);
        $teamKeys  = [1 => 'MATCH_LBL_HOME_TEAM', 2 => 'MATCH_LBL_AWAY_TEAM', 3 => 'MATCH_LBL_THIRD_TEAM'];
        $winner    = 0;
        foreach ($teams as $order => $team) {
            if (!empty($item->is_forced) && ($team['result'] ?? null) === 'W') {
                $winner = $order;
            }
        } ?>

        <!-- Journée / Tour -->
        <div class="form-group mb-3">
            <label class="text-bold"><?php echo $txt['MATCH_LBL_ROUND'] ?? 'MATCH_LBL_ROUND'; ?> <span class="fg-red">*</span></label>
            <select name="round_id" data-role="select" required>
                <option value="">-- Sélectionner une journée --</option>
                <?php foreach ($data['rounds'] as $r): ?>
                    <option value="<?php echo (int)$r['id']; ?>" <?php echo (isset($item->round_id) && (int)$item->round_id === (int)$r['id']) ? 'selected' : ''; ?>>
                        <?php echo htmlspecialchars(implode(' — ', array_filter([$r['edition_name'] ?? $r['competition_name'], $r['group_name'], $r['name']]))); ?>
                    </option>
                <?php endforeach; ?>
            </select>
        </div>

        <!-- Équipes et scores : une ligne par équipe -->
        <?php foreach ($teamKeys as $order => $labelKey): $team = $teams[$order] ?? []; ?>
        <div class="row">
            <div class="cell-md-8 mb-3">
                <div class="form-group">
                    <label class="text-bold"><?php echo htmlspecialchars($txt[$labelKey] ?? $labelKey); ?></label>
                    <select name="team_ids[<?php echo $order; ?>]" data-role="select">
                        <?php $emptyKey = $order === 3 ? 'MATCH_LBL_NONE' : 'MATCH_LBL_TBD'; ?>
                        <option value="">-- <?php echo htmlspecialchars($txt[$emptyKey] ?? $emptyKey); ?> --</option>
                        <?php foreach ($data['teams'] as $tm): ?>
                            <option value="<?php echo (int)$tm['id']; ?>" <?php echo ((int)($team['team_id'] ?? 0) === (int)$tm['id']) ? 'selected' : ''; ?>>
                                <?php echo htmlspecialchars($tm['name'] . ($tm['club_name'] ? ' (' . $tm['club_name'] . ')' : '')); ?>
                            </option>
                        <?php endforeach; ?>
                    </select>
                </div>
            </div>
            <div class="cell-md-4 mb-3">
                <div class="form-group">
                    <label class="text-bold"><?php echo htmlspecialchars($txt['MATCH_LBL_SCORE'] ?? 'MATCH_LBL_SCORE'); ?></label>
                    <input type="number" name="scores[<?php echo $order; ?>]" min="0" max="999" data-role="input"
                           value="<?php echo isset($team['points_for']) ? (int)$team['points_for'] : ''; ?>" <?php echo $hasStats ? 'readonly' : ''; ?>>
                </div>
            </div>
        </div>
        <?php endforeach; ?>

        <?php if ($hasStats): ?>
            <small class="fg-gray d-block mb-3"><span class="mif-lock mr-1"></span> <?php echo htmlspecialchars($txt['MATCH_MSG_SCORE_FROM_EVENTS'] ?? 'MATCH_MSG_SCORE_FROM_EVENTS'); ?></small>
        <?php else: ?>
            <div class="form-group mb-3">
                <input type="checkbox" name="overtime" value="1" data-role="checkbox"
                       data-caption="<?php echo htmlspecialchars($txt['MATCH_LBL_OVERTIME'] ?? 'MATCH_LBL_OVERTIME'); ?>"
                       <?php echo !empty($item->has_overtime) ? 'checked' : ''; ?>>
            </div>
        <?php endif; ?>

        <!-- Résultat imposé (forfait...) -->
        <div class="row">
            <div class="cell-md-6 mb-3">
                <div class="form-group">
                    <label class="text-bold"><?php echo htmlspecialchars($txt['MATCH_LBL_FORCED_WINNER'] ?? 'MATCH_LBL_FORCED_WINNER'); ?></label>
                    <select name="forced_winner" data-role="select">
                        <option value="0"><?php echo htmlspecialchars($txt['MATCH_LBL_FORCED_NONE'] ?? 'MATCH_LBL_FORCED_NONE'); ?></option>
                        <?php foreach ($teamKeys as $order => $labelKey): ?>
                            <option value="<?php echo $order; ?>" <?php echo $winner === $order ? 'selected' : ''; ?>><?php echo htmlspecialchars($txt[$labelKey] ?? $labelKey); ?></option>
                        <?php endforeach; ?>
                    </select>
                </div>
            </div>
            <div class="cell-md-6 mb-3">
                <div class="form-group">
                    <label class="text-bold"><?php echo htmlspecialchars($txt['MATCH_LBL_FORCED_REASON'] ?? 'MATCH_LBL_FORCED_REASON'); ?></label>
                    <input type="text" name="forced_reason" maxlength="255" data-role="input" value="<?php echo htmlspecialchars($item->forced_reason ?? ''); ?>">
                </div>
            </div>
        </div>

        <div class="row">
            <!-- Date & Heure -->
            <div class="cell-md-4 mb-3">
                <div class="form-group">
                    <label class="text-bold"><?php echo $txt['MATCH_LBL_DATE'] ?? 'MATCH_LBL_DATE'; ?></label>
                    <input type="datetime-local" name="match_date" data-role="input"
                           value="<?php echo !empty($item->match_date) ? date('Y-m-d\TH:i', strtotime($item->match_date)) : ''; ?>">
                </div>
            </div>

            <!-- Lieu / Salle / Stade -->
            <div class="cell-md-4 mb-3">
                <div class="form-group">
                    <label class="text-bold"><?php echo $txt['MATCH_LBL_VENUE'] ?? 'MATCH_LBL_VENUE'; ?></label>
                    <input type="text" name="venue_name" data-role="input" maxlength="150"
                           value="<?php echo htmlspecialchars($item->venue_name ?? ''); ?>">
                </div>
            </div>

            <!-- Statut (création et modification) -->
            <div class="cell-md-4 mb-3">
                <div class="form-group">
                    <label class="text-bold"><?php echo $txt['MATCH_LBL_STATUS'] ?? 'MATCH_LBL_STATUS'; ?></label>
                    <select name="status_id" data-role="select">
                        <?php echo \Core\Status::options($item->status_id ?? null, $txt, \Core\Status::VAL); ?>
                    </select>
                </div>
            </div>
        </div>

        <!-- Note / Remarques -->
        <div class="form-group mb-3">
            <label class="text-bold"><?php echo $txt['MATCH_LBL_NOTE'] ?? 'MATCH_LBL_NOTE'; ?></label>
            <textarea name="note" data-role="textarea" rows="3"><?php echo htmlspecialchars($item->note ?? ''); ?></textarea>
        </div>

    <?php }
];

require 'module/system/view/common/entity_template.php';
