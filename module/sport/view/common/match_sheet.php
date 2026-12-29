<?php
/**
 * Feuille de match en lecture, incluse dans la fiche match :
 * score par période, événements (ou totaux si la saison est purgée), compositions, arbitres.
 * Lit $item (match, teams) et $data : sheet (SportMatch::getMatchSheet), txt.
 */
$sheet = $data['sheet'];
$t     = fn($key) => htmlspecialchars($data['txt'][$key] ?? $key);

$teamNames = [];
foreach ($item->teams as $team) {
    $teamNames[(int)$team['team_order']] = htmlspecialchars($team['name'] ?? ($data['txt']['MATCH_LBL_TBD'] ?? 'MATCH_LBL_TBD'));
}

$periodLabel = fn($period) => (string)$period === 'P'
    ? $t('MATCH_LBL_PERIOD_OVERTIME')
    : sprintf($t('MATCH_LBL_PERIOD'), htmlspecialchars((string)$period));

// Personne : lien vers sa fiche ; vide = joueur inconnu (l'équipe reste connue)
$personLink = function ($row) use ($t) {
    if (empty($row['person_code'])) {
        return '<span class="fg-gray">' . $t('MATCH_LBL_UNKNOWN_PLAYER') . '</span>';
    }
    $number = isset($row['jersey_number']) ? '<span class="fg-gray">' . (int)$row['jersey_number'] . '</span> ' : '';
    return $number . '<a href="' . URLROOT . '/sport/person/' . rawurlencode($row['person_code']) . '">'
        . htmlspecialchars($row['first_name'] . ' ' . $row['last_name']) . '</a>';
};

$typeLabel = function ($row) use ($t) {
    $colors = ['yellow_card' => '#eab308', 'red_card' => '#dc2626', 'white_card' => '#ffffff'];
    $mark = $row['category'] === 'card'
        ? '<span style="display:inline-block;width:10px;height:14px;border-radius:2px;vertical-align:middle;margin-right:6px;border:1px solid #94a3b8;background:' . ($colors[$row['type_code']] ?? '#64748b') . ';"></span>'
        : '';
    return $mark . $t($row['type_text']);
};

$hasPeriodScores = false;
foreach ($sheet['periods'] as $scores) {
    $hasPeriodScores = $hasPeriodScores || array_filter($scores, fn($s) => $s !== null);
}
$hasHorses   = (bool)array_filter(array_column($sheet['players'], 'horse_name'));
$isThreeWay  = count($teamNames) > 2;
$tableAttr   = 'class="table striped compact" data-horizontal-scroll="true" style="min-width: 100% !important; width: 100% !important; margin-bottom: 0;"';
$sectionHead = fn($icon, $key) => '<h5 class="text-bold mt-4 mb-2" style="font-size: 15px; color: #1e293b;"><span class="' . $icon . ' mr-1"></span> ' . $t($key) . '</h5>';
?>

<?php if ($hasPeriodScores): ?>
<!-- Score par période -->
<?php echo $sectionHead('mif-table', 'MATCH_LBL_PERIOD_SCORES'); ?>
<div class="table-container match-periods">
    <table <?php echo $tableAttr; ?>>
        <thead><tr>
            <th><?php echo $t('STANDING_LBL_TEAM'); ?></th>
            <?php foreach (array_keys($sheet['periods']) as $period): ?>
            <th class="text-center"><?php echo $periodLabel($period); ?></th>
            <?php endforeach; ?>
            <th class="text-center"><?php echo $t('MATCH_LBL_TOTAL'); ?></th>
        </tr></thead>
        <tbody>
            <?php foreach ($item->teams as $team): $order = (int)$team['team_order']; ?>
            <tr>
                <td class="text-bold"><?php echo $teamNames[$order]; ?></td>
                <?php foreach ($sheet['periods'] as $scores): ?>
                <td class="text-center"><?php echo isset($scores[$order]) ? (int)$scores[$order] : '—'; ?></td>
                <?php endforeach; ?>
                <td class="text-center text-bold"><?php echo $team['points_for'] !== null ? (int)$team['points_for'] : '—'; ?></td>
            </tr>
            <?php endforeach; ?>
        </tbody>
    </table>
</div>
<?php endif; ?>

<?php if ($sheet['events']): ?>
<!-- Événements par période, avec le score cumulé -->
<?php echo $sectionHead('mif-list', 'MATCH_LBL_EVENTS'); ?>
<?php foreach ($sheet['events'] as $period => $events): ?>
<div class="mb-3 match-events">
    <div class="text-bold fg-darkGray">
        <?php echo $periodLabel($period);
        // Triangulaire : équipes présentes dans cette période
        if ($isThreeWay && !empty($sheet['periods'][$period])) {
            echo ' : ' . implode(' - ', array_intersect_key($teamNames, $sheet['periods'][$period]));
        } ?>
    </div>
    <div class="table-container">
        <table <?php echo $tableAttr; ?>>
            <thead><tr>
                <th style="width: 70px;"><?php echo $t('MATCH_LBL_TIME'); ?></th>
                <th class="text-center" style="width: 90px;"><?php echo $t('MATCH_LBL_SCORE'); ?></th>
                <th><?php echo $t('MATCH_LBL_EVENT_TYPE'); ?></th>
                <th><?php echo $t('MATCH_LBL_PLAYER'); ?></th>
                <th><?php echo $t('STANDING_LBL_TEAM'); ?></th>
            </tr></thead>
            <tbody>
                <?php foreach ($events as $event): ?>
                <tr>
                    <td><?php echo $event['event_seconds'] !== null ? sprintf('%02d:%02d', intdiv((int)$event['event_seconds'], 60), (int)$event['event_seconds'] % 60) : '—'; ?></td>
                    <td class="text-center text-bold"><?php echo $event['running'] ? implode(' - ', $event['running']) : ''; ?></td>
                    <td><?php echo $typeLabel($event); ?></td>
                    <td><?php echo $personLink($event); ?></td>
                    <td><?php echo $teamNames[(int)$event['team_order']]; ?></td>
                </tr>
                <?php endforeach; ?>
            </tbody>
        </table>
    </div>
</div>
<?php endforeach; ?>

<?php elseif ($sheet['stats']): ?>
<!-- Saison purgée : totaux par joueur à la place des événements -->
<?php echo $sectionHead('mif-list', 'MATCH_LBL_STATS'); ?>
<div class="table-container match-stats">
    <table <?php echo $tableAttr; ?>>
        <thead><tr>
            <th><?php echo $t('STANDING_LBL_TEAM'); ?></th>
            <th><?php echo $t('MATCH_LBL_PLAYER'); ?></th>
            <th><?php echo $t('MATCH_LBL_EVENT_TYPE'); ?></th>
            <th class="text-center"><?php echo $t('MATCH_LBL_TOTAL'); ?></th>
        </tr></thead>
        <tbody>
            <?php foreach ($sheet['stats'] as $stat): ?>
            <tr>
                <td><?php echo $teamNames[(int)$stat['team_order']]; ?></td>
                <td><?php echo $personLink($stat); ?></td>
                <td><?php echo $typeLabel($stat); ?></td>
                <td class="text-center text-bold"><?php echo (int)$stat['value']; ?></td>
            </tr>
            <?php endforeach; ?>
        </tbody>
    </table>
</div>
<?php endif; ?>

<?php if ($sheet['players']): ?>
<!-- Compositions : un tableau par équipe -->
<?php echo $sectionHead('mif-groups', 'MATCH_LBL_LINEUPS'); ?>
<div class="row">
    <?php foreach ($teamNames as $order => $name):
        $players = array_filter($sheet['players'], fn($p) => (int)$p['team_order'] === $order);
        if (!$players) { continue; } ?>
    <div class="cell-md-6 mb-3 match-lineup">
        <div class="text-bold fg-darkGray"><?php echo $name; ?></div>
        <div class="table-container">
            <table <?php echo $tableAttr; ?>>
                <thead><tr>
                    <th style="width: 45px;"><?php echo $t('MATCH_LBL_NUMBER'); ?></th>
                    <th><?php echo $t('MATCH_LBL_PLAYER'); ?></th>
                    <?php if ($hasHorses): ?><th><?php echo $t('MATCH_LBL_HORSE'); ?></th><?php endif; ?>
                    <th><?php echo $t('MATCH_LBL_ROLE'); ?></th>
                </tr></thead>
                <tbody>
                    <?php foreach ($players as $player): ?>
                    <tr>
                        <td><?php echo $player['jersey_number'] !== null ? (int)$player['jersey_number'] : '—'; ?></td>
                        <td><?php echo $personLink(['jersey_number' => null] + $player); ?></td>
                        <?php if ($hasHorses): ?><td><?php echo htmlspecialchars($player['horse_name'] ?? '—'); ?></td><?php endif; ?>
                        <td<?php echo $player['role_code'] === 'player' ? '' : ' class="text-bold"'; ?>><?php echo $t($player['role_text']); ?></td>
                    </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
        </div>
    </div>
    <?php endforeach; ?>
</div>
<?php endif; ?>

<?php if ($sheet['referees']): ?>
<!-- Arbitres -->
<?php echo $sectionHead('mif-user-check', 'MATCH_LBL_REFEREES'); ?>
<div class="table-container match-referees">
    <table <?php echo $tableAttr; ?>>
        <tbody>
            <?php foreach ($sheet['referees'] as $referee): ?>
            <tr>
                <td style="width: 40%;"><?php echo $t($referee['role_text']); ?></td>
                <td><?php echo $personLink($referee); ?></td>
            </tr>
            <?php endforeach; ?>
        </tbody>
    </table>
</div>
<?php endif; ?>
