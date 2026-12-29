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
        <?php if (empty($data['labels'])): ?>
            <div class="remark info"><?php echo htmlspecialchars($data['txt']['COMPETITION_EDITION_TOURNAMENTS_NONE_LEFT'] ?? 'COMPETITION_EDITION_TOURNAMENTS_NONE_LEFT'); ?></div>
        <?php else: ?>
            <p class="mt-0"><?php echo htmlspecialchars($data['txt']['COMPETITION_EDITION_TOURNAMENTS_HELP'] ?? 'COMPETITION_EDITION_TOURNAMENTS_HELP'); ?></p>
            <?php foreach ($data['labels'] as $categoryId => $label): ?>
                <label class="check-row">
                    <input type="checkbox" name="category_ids[]" value="<?php echo (int)$categoryId; ?>">
                    <span>
                        <strong><?php echo htmlspecialchars($label); ?></strong>
                        <small class="d-block text-muted"><?php echo htmlspecialchars($parent['name'] . ' ' . $label); ?></small>
                    </span>
                </label>
            <?php endforeach; ?>
        <?php endif; ?>
        <p class="mt-4 mb-0">
            <a href="<?php echo URLROOT; ?>/sport/competition-edition?competition_id=<?php echo (int)$parent['competition_id']; ?>&amp;parent_edition_id=<?php echo (int)$parent['id']; ?>"><?php echo htmlspecialchars($data['txt']['COMPETITION_EDITION_TOURNAMENTS_OTHER'] ?? 'COMPETITION_EDITION_TOURNAMENTS_OTHER'); ?></a>
        </p>
    <?php },
];

require 'module/system/view/common/entity_template.php';
