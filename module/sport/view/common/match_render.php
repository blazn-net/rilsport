<?php
/**
 * Rendus d'une ligne de match, inclus dans la page du groupe.
 * Définit $renderMatchTeams et $renderScore : fonctions ($val, $row, $data) qui retournent du HTML.
 */

// ── Render Rencontre (2 équipes, ou 3 pour une triangulaire) ─────────────────
$renderMatchTeams = function ($val, $row, $data) {
    $names = [];
    foreach ($row['teams'] as $team) {
        $logo = !empty($team['logo'])
            ? '<img src="' . URLROOT . '/' . htmlspecialchars(ltrim($team['logo'], '/')) . '" alt="" style="width:20px;height:20px;object-fit:contain;vertical-align:middle;margin-right:4px;">'
            : '';
        $names[] = '<span>' . $logo . htmlspecialchars($team['name'] ?? ($data['txt']['MATCH_LBL_TBD'] ?? 'MATCH_LBL_TBD')) . '</span>';
    }

    return '<a href="' . URLROOT . '/sport/match/' . (int)$row['id'] . '" class="text-bold fg-primary" style="text-decoration:none;display:inline-flex;flex-wrap:wrap;align-items:center;gap:6px;">'
         . implode('<span class="text-muted" style="font-weight:normal;font-size:12px;">-</span>', $names)
         . '</a>';
};

// ── Render Score (résultat imposé sans score : « résultat imposé ») ───────────
$renderScore = function ($val, $row, $data) {
    $link   = URLROOT . '/sport/match/' . (int)$row['id'];
    $points = array_column($row['teams'], 'points_for');

    if (!$row['is_played']) {
        return '<a href="' . $link . '" class="badge secondary" style="padding:4px 8px;text-decoration:none;">— - —</a>';
    }

    $label = in_array(null, $points, true)
        ? ($data['txt']['MATCH_LBL_FORCED'] ?? 'MATCH_LBL_FORCED')
        : implode(' - ', $points);
    $html = '<a href="' . $link . '" class="badge success text-bold" style="font-size:14px;padding:4px 10px;text-decoration:none;white-space:nowrap;">' . htmlspecialchars($label) . '</a>';

    if ($row['has_overtime']) {
        $html .= '<br><small class="fg-gray">' . htmlspecialchars($data['txt']['MATCH_LBL_OVERTIME_SHORT'] ?? 'MATCH_LBL_OVERTIME_SHORT') . '</small>';
    }
    return $html;
};
