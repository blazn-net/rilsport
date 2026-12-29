<?php
/**
 * Vue : création des tournois d'un événement multi-tournois (une case par catégorie)
 * Utilise le template parent universel entity_template.php
 */

$parent    = $data['parent'];
$parentUrl = URLROOT . '/sport/competition-edition/' . $parent['code'];

$formConfig = [
    'mode'        => 'add',
    'icon'        => 'mif-apps',
    'maxWidth'    => '640px',
    'addTitle'    => $data['txt']['COMPETITION_EDITION_NEW_SUB_TOURNAMENT'] ?? 'COMPETITION_EDITION_NEW_SUB_TOURNAMENT',
    'listTitle'   => $parent['name'],
    'backUrl'     => $parentUrl,
    'formAction'  => URLROOT . '/sport/competition-edition/tournaments/' . (int)$parent['id'],
    'formContent' => function ($item, $data) use ($parent) { ?>
        <?php if (!in_array(0, array_column($data['rows'], 'count'), true)): ?>
            <div class="remark warning mt-0"><?php echo htmlspecialchars($data['txt']['COMPETITION_EDITION_TOURNAMENTS_ALL_USED'] ?? 'COMPETITION_EDITION_TOURNAMENTS_ALL_USED'); ?></div>
        <?php endif; ?>
        <p class="mt-0"><?php echo htmlspecialchars($data['txt']['COMPETITION_EDITION_TOURNAMENTS_HELP'] ?? 'COMPETITION_EDITION_TOURNAMENTS_HELP'); ?></p>
        <?php foreach ($data['rows'] as $categoryId => $row): ?>
            <div class="check-row">
                <label>
                    <input type="checkbox" name="category_ids[]" value="<?php echo (int)$categoryId; ?>">
                    <strong><?php echo htmlspecialchars($row['label']); ?></strong>
                    <?php if ($row['count'] > 0): ?>
                        <small class="text-muted"><?php echo htmlspecialchars(sprintf($data['txt']['COMPETITION_EDITION_TOURNAMENTS_EXISTING'] ?? 'COMPETITION_EDITION_TOURNAMENTS_EXISTING', $row['count'])); ?></small>
                    <?php endif; ?>
                </label>
                <div class="check-row-details">
                    <small class="text-muted"><?php echo htmlspecialchars($parent['name']); ?></small>
                    <input type="text" name="names[<?php echo (int)$categoryId; ?>]" maxlength="60" value="<?php echo htmlspecialchars($row['name']); ?>"
                           aria-label="<?php echo htmlspecialchars($data['txt']['COMPETITION_EDITION_NAME'] ?? 'COMPETITION_EDITION_NAME'); ?>">
                </div>
            </div>
        <?php endforeach; ?>
        <p class="mt-4 mb-0">
            <a href="<?php echo URLROOT; ?>/sport/competition-edition?competition_id=<?php echo (int)$parent['competition_id']; ?>&amp;parent_edition_id=<?php echo (int)$parent['id']; ?>"><?php echo htmlspecialchars($data['txt']['COMPETITION_EDITION_TOURNAMENTS_OTHER'] ?? 'COMPETITION_EDITION_TOURNAMENTS_OTHER'); ?></a>
        </p>
    <?php },
];

require 'module/system/view/common/entity_template.php';
