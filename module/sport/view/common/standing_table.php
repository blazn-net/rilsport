<?php
/**
 * Tableau de classement d'un groupe, inclus dans la page du groupe.
 * Lit $data : standings, groupId, isAdmin, txt.
 */
?>
<?php if (empty($data['standings'])): ?>
    <div class="p-5 text-center text-muted">
        <span class="mif-table mif-4x d-block mb-2 fg-gray"></span>
        <p class="text-bold" style="font-size: 16px;"><?php echo htmlspecialchars($data['txt']['STANDING_MSG_EMPTY'] ?? 'STANDING_MSG_EMPTY'); ?></p>
        <?php if (!empty($data['isAdmin']) && !empty($data['groupId'])): ?>
            <a href="#" data-post-url="<?php echo URLROOT; ?>/sport/standing/recalculate/<?php echo (int)$data['groupId']; ?>" class="button success mt-2">
                <span class="mif-calculator2 mr-1"></span> <?php echo htmlspecialchars($data['txt']['STANDING_BTN_FIRST_CALC'] ?? 'STANDING_BTN_FIRST_CALC'); ?>
            </a>
        <?php endif; ?>
    </div>
<?php else: ?>
    <div class="table-container" style="overflow-x: auto;">
        <table class="table striped compact cell-border" data-horizontal-scroll="true" style="margin-bottom: 0;">
            <thead>
                <tr style="background: #f1f5f9; color: #334155; font-size: 13px;">
                    <th style="width: 50px; text-align: center;">#</th>
                    <th><?php echo htmlspecialchars($data['txt']['STANDING_LBL_TEAM'] ?? 'STANDING_LBL_TEAM'); ?></th>
                    <th style="width: 60px; text-align: center; background: #e0f2fe; color: #0369a1; font-weight: bold;"><?php echo htmlspecialchars($data['txt']['STANDING_LBL_PTS'] ?? 'STANDING_LBL_PTS'); ?></th>
                    <th style="width: 50px; text-align: center;" title="<?php echo htmlspecialchars($data['txt']['STANDING_TIP_PLAYED'] ?? 'STANDING_TIP_PLAYED'); ?>"><?php echo htmlspecialchars($data['txt']['STANDING_LBL_PLAYED'] ?? 'STANDING_LBL_PLAYED'); ?></th>
                    <th style="width: 50px; text-align: center;" title="<?php echo htmlspecialchars($data['txt']['STANDING_TIP_WON'] ?? 'STANDING_TIP_WON'); ?>"><?php echo htmlspecialchars($data['txt']['STANDING_LBL_WON'] ?? 'STANDING_LBL_WON'); ?></th>
                    <th style="width: 50px; text-align: center;" title="<?php echo htmlspecialchars($data['txt']['STANDING_TIP_DRAWN'] ?? 'STANDING_TIP_DRAWN'); ?>"><?php echo htmlspecialchars($data['txt']['STANDING_LBL_DRAWN'] ?? 'STANDING_LBL_DRAWN'); ?></th>
                    <th style="width: 50px; text-align: center;" title="<?php echo htmlspecialchars($data['txt']['STANDING_TIP_LOST'] ?? 'STANDING_TIP_LOST'); ?>"><?php echo htmlspecialchars($data['txt']['STANDING_LBL_LOST'] ?? 'STANDING_LBL_LOST'); ?></th>
                    <th style="width: 55px; text-align: center;" title="<?php echo htmlspecialchars($data['txt']['STANDING_TIP_GF'] ?? 'STANDING_TIP_GF'); ?>"><?php echo htmlspecialchars($data['txt']['STANDING_LBL_GF'] ?? 'STANDING_LBL_GF'); ?></th>
                    <th style="width: 55px; text-align: center;" title="<?php echo htmlspecialchars($data['txt']['STANDING_TIP_GA'] ?? 'STANDING_TIP_GA'); ?>"><?php echo htmlspecialchars($data['txt']['STANDING_LBL_GA'] ?? 'STANDING_LBL_GA'); ?></th>
                    <th style="width: 55px; text-align: center;" title="<?php echo htmlspecialchars($data['txt']['STANDING_TIP_GD'] ?? 'STANDING_TIP_GD'); ?>"><?php echo htmlspecialchars($data['txt']['STANDING_LBL_GD'] ?? 'STANDING_LBL_GD'); ?></th>
                    <?php if (!empty($data['isAdmin'])): ?>
                        <th style="width: 90px; text-align: center;"><?php echo htmlspecialchars($data['txt']['SYS_COL_ACTIONS'] ?? 'SYS_COL_ACTIONS'); ?></th>
                    <?php endif; ?>
                </tr>
            </thead>
            <tbody>
                <?php foreach ($data['standings'] as $idx => $row): ?>
                    <?php
                    $rank = (int)($row['rank'] ?? ($idx + 1));
                    $rankBadge = 'secondary';
                    if ($rank === 1) $rankBadge = 'warning';      // 1er = or/doré
                    elseif ($rank <= 3) $rankBadge = 'info';     // Top 3 = bleu
                    ?>
                    <tr>
                        <!-- Rang -->
                        <td style="text-align: center; vertical-align: middle;">
                            <span class="badge <?php echo $rankBadge; ?> text-bold" style="font-size: 13px; min-width: 24px;">
                                <?php echo $rank; ?>
                            </span>
                        </td>

                        <!-- Équipe -->
                        <td style="vertical-align: middle;">
                            <div class="d-flex flex-row flex-align-center" style="gap: 8px;">
                                <?php if (!empty($row['club_logo'])): ?>
                                    <img src="<?php echo URLROOT . '/' . ltrim($row['club_logo'], '/'); ?>" alt="" style="width: 24px; height: 24px; object-fit: contain;">
                                <?php endif; ?>
                                <a href="<?php echo URLROOT; ?>/sport/standing/<?php echo (int)$row['id']; ?>" class="text-bold fg-primary" style="text-decoration: none;">
                                    <?php echo htmlspecialchars($row['team_name']); ?>
                                </a>
                                <?php if (!empty($row['is_manual'])): ?>
                                    <span class="badge warning ml-1" title="<?php echo htmlspecialchars($data['txt']['STANDING_TIP_MANUAL'] ?? 'STANDING_TIP_MANUAL'); ?><?php echo !empty($row['note']) ? ' : ' . htmlspecialchars($row['note']) : ''; ?>" style="font-size: 10px; cursor: help;">
                                        <span class="mif-lock"></span> <?php echo htmlspecialchars($data['txt']['STANDING_LBL_MANUAL'] ?? 'STANDING_LBL_MANUAL'); ?>
                                    </span>
                                <?php endif; ?>
                            </div>
                        </td>

                        <!-- Points -->
                        <td style="text-align: center; vertical-align: middle; background: #f0f9ff; font-size: 15px; font-weight: bold; color: #0284c7;">
                            <?php echo (int)$row['points']; ?>
                        </td>

                        <!-- J, G, N, P, BP, BC, Diff -->
                        <td style="text-align: center; vertical-align: middle;"><?php echo (int)$row['played']; ?></td>
                        <td style="text-align: center; vertical-align: middle; font-weight: 600; color: #16a34a;"><?php echo (int)$row['won']; ?></td>
                        <td style="text-align: center; vertical-align: middle; color: #64748b;"><?php echo (int)$row['drawn']; ?></td>
                        <td style="text-align: center; vertical-align: middle; color: #dc2626;"><?php echo (int)$row['lost']; ?></td>
                        <td style="text-align: center; vertical-align: middle;"><?php echo (int)$row['goals_for']; ?></td>
                        <td style="text-align: center; vertical-align: middle;"><?php echo (int)$row['goals_against']; ?></td>
                        <td style="text-align: center; vertical-align: middle; font-weight: bold; <?php echo ($row['goal_diff'] > 0) ? 'color: #16a34a;' : (($row['goal_diff'] < 0) ? 'color: #dc2626;' : ''); ?>">
                            <?php echo ($row['goal_diff'] > 0 ? '+' : '') . (int)$row['goal_diff']; ?>
                        </td>

                        <?php if (!empty($data['isAdmin'])): ?>
                            <!-- Actions admin -->
                            <td style="text-align: center; vertical-align: middle;">
                                <div class="d-flex flex-row flex-justify-center" style="gap: 5px;">
                                    <a href="<?php echo URLROOT; ?>/sport/standing/edit/<?php echo (int)$row['id']; ?>" class="button small info" title="<?php echo htmlspecialchars($data['txt']['STANDING_BTN_ADJUST'] ?? 'STANDING_BTN_ADJUST'); ?>">
                                        <span class="mif-pencil"></span>
                                    </a>
                                    <?php if (!empty($row['is_manual'])): ?>
                                        <a href="#" data-post-url="<?php echo URLROOT; ?>/sport/standing/reset/<?php echo (int)$row['id']; ?>" class="button small light" title="<?php echo htmlspecialchars($data['txt']['STANDING_BTN_RESET'] ?? 'STANDING_BTN_RESET'); ?>" data-confirm="<?php echo htmlspecialchars($data['txt']['STANDING_CONFIRM_RESET'] ?? 'STANDING_CONFIRM_RESET'); ?>">
                                            <span class="mif-refresh"></span>
                                        </a>
                                    <?php endif; ?>
                                </div>
                            </td>
                        <?php endif; ?>
                    </tr>
                <?php endforeach; ?>
            </tbody>
        </table>
    </div>
<?php endif; ?>
