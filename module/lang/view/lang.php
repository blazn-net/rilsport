<?php
/**
 * Vue : Langue (Formulaire Add/Edit)
 * Utilise le template parent universel form_template.php
 */

$lang = $data['lang'] ?? null;

$formConfig = [
    'mode'        => $data['mode'] ?? 'edit',
    'item'        => $lang,
    'idField'     => 'lang_code',
    'codeField'   => 'lang_code',
    'nameField'   => 'lang_name',
    'icon'        => 'mif-language',
    'viewTitle'   => 'Langue : ' . htmlspecialchars($lang->lang_name ?? ''),
    'editTitle'   => $data['txt']['LANG_EDIT_LANG_TITLE'] ?? 'LANG_EDIT_LANG_TITLE',
    'addTitle'    => $data['txt']['LANG_ADD_LANG_TITLE'] ?? 'LANG_ADD_LANG_TITLE',
    'backUrl'     => URLROOT . '/lang/langs',
    'cancelUrl'   => URLROOT . '/lang/langs',
    'formAction'  => URLROOT . '/lang' . (($data['mode'] === 'edit' && isset($lang->lang_code)) ? '/' . htmlspecialchars($lang->lang_code) : ''),

    // Formulaire interactif Add/Edit
    'formContent' => function($item, $data, $mode) { ?>
        <?php if ($mode === 'add' && !empty($data['txt']['LANG_ADD_NOTE'])): ?>
            <div class="remark info mb-3">
                <?php echo htmlspecialchars($data['txt']['LANG_ADD_NOTE']); ?>
            </div>
        <?php endif; ?>

        <div class="form-group mb-3">
            <label class="text-bold"><?php echo $data['txt']['LANG_CODE_LABEL'] ?? 'LANG_CODE_LABEL'; ?></label>
            <input type="text" name="lang_code" data-role="input" placeholder="<?php echo htmlspecialchars($data['txt']['LANG_CODE_PH'] ?? 'LANG_CODE_PH'); ?>" maxlength="5"
                   value="<?php echo htmlspecialchars($item->lang_code ?? ''); ?>"
                   <?php echo ($mode === 'edit') ? 'readonly' : 'required'; ?>>
            <?php if ($mode === 'edit'): ?>
                <small class="fg-gray d-block mt-1"><span class="mif-lock mr-1"></span> <?php echo $data['txt']['LANG_CODE_HELP'] ?? 'LANG_CODE_HELP'; ?></small>
            <?php else: ?>
                <small class="text-muted d-block mt-1">Code sur 2 caractères minuscules (ex: fr, en, es, de, it).</small>
            <?php endif; ?>
        </div>

        <div class="form-group mb-3">
            <label class="text-bold"><?php echo $data['txt']['LANG_NAME_LABEL'] ?? 'LANG_NAME_LABEL'; ?></label>
            <input type="text" name="lang_name" data-role="input" placeholder="<?php echo htmlspecialchars($data['txt']['LANG_NAME_PH'] ?? 'LANG_NAME_PH'); ?>"
                   value="<?php echo htmlspecialchars($item->lang_name ?? ''); ?>" required>
        </div>

        <div class="form-group mb-3">
            <label class="text-bold"><?php echo $data['txt']['LANG_FLAG_LABEL'] ?? 'LANG_FLAG_LABEL'; ?></label>
            <input type="text" name="lang_flag" data-role="input" placeholder="<?php echo htmlspecialchars($data['txt']['LANG_FLAG_PH'] ?? 'LANG_FLAG_PH'); ?>"
                   value="<?php echo htmlspecialchars($item->lang_flag ?? ''); ?>">
            <small class="fg-gray d-block mt-1"><?php echo $data['txt']['LANG_FLAG_HELP'] ?? 'LANG_FLAG_HELP'; ?></small>
        </div>

        <?php if ($mode === 'edit'): ?>
        <div class="form-group mb-3">
            <label class="text-bold"><?php echo $data['txt']['LANG_STATUS'] ?? 'LANG_STATUS'; ?></label>
            <select name="status_id" data-role="select">
                <option value="1" <?php echo (isset($item->status_id) && (int)$item->status_id === 1) ? 'selected' : ''; ?>>
                    <?php echo $data['txt']['LANG_ACTIVE'] ?? 'LANG_ACTIVE'; ?>
                </option>
                <option value="2" <?php echo (isset($item->status_id) && (int)$item->status_id === 2) ? 'selected' : ''; ?>>
                    <?php echo $data['txt']['LANG_DRAFT'] ?? 'LANG_DRAFT'; ?>
                </option>
            </select>
        </div>
        <?php endif; ?>
    <?php }
];

require 'module/system/view/common/entity_template.php';
