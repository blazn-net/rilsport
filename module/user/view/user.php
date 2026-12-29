<?php
/**
 * Vue : Utilisateur (Formulaire Profil / Add / Edit)
 * Utilise le template parent universel entity_template.php
 */

$user      = $data['user'] ?? null;
$isAdmin   = !empty($data['isAdmin']);
$backUrl   = URLROOT . '/' . ($isAdmin ? 'user/users' : 'main');

$userCodeOrId = !empty($user->username) ? htmlspecialchars($user->username) : (isset($user->id) ? (int)$user->id : null);

$formConfig = [
    'mode'           => $data['mode'] ?? 'view',
    'item'           => $user,
    'idField'        => 'id',
    'codeField'      => 'username',
    'codeAdminOnly'  => false, // l'utilisateur voit son identifiant de connexion
    'nameField'      => 'displayName',
    'statusField'    => 'status_id',
    'icon'           => 'mif-person',
    'viewTitle'      => 'Fiche de l\'utilisateur : ' . htmlspecialchars($user->displayName ?? ''),
    'editTitle'      => $data['txt']['USER_EDIT_USER_TITLE'] ?? 'USER_EDIT_USER_TITLE',
    'addTitle'       => $data['txt']['USER_ADD_USER_BTN'] ?? 'USER_ADD_USER_BTN',
    'backUrl'        => $backUrl,
    'editUrl'        => $userCodeOrId ? URLROOT . '/user/edit/' . $userCodeOrId : null,
    'cancelUrl'      => $userCodeOrId ? URLROOT . '/user/' . $userCodeOrId : $backUrl,
    'formAction'     => URLROOT . '/user' . (($data['mode'] === 'edit' && $userCodeOrId) ? '/edit/' . $userCodeOrId : ''),
    'viewAvatarIcon' => 'mif-person',

    // ── Mode VIEW : Consultation pure (Zéro input, textes & badges) ───────────
    'viewContent' => function($item, $data) {
        $roles          = $item->roles ?? [];
        $availableRoles = $data['available_roles'] ?? [];
        $roleLabels     = array_map(function ($roleId) use ($availableRoles, $data) {
            $textCode = $availableRoles[$roleId]['text_code'] ?? $roleId;
            return $data['txt'][$textCode] ?? $textCode;
        }, is_array($roles) ? $roles : []);
        $rolesText      = implode(', ', $roleLabels);
    ?>
        <?php
        $infoRows = [
            ['icon' => 'mif-person', 'label' => $data['txt']['USER_FIRSTNAME'] ?? 'USER_FIRSTNAME', 'value' => $item->prenom ?? ''],
            ['icon' => 'mif-person', 'label' => $data['txt']['USER_LASTNAME'] ?? 'USER_LASTNAME', 'value' => $item->nom ?? ''],
            ['icon' => 'mif-mail', 'label' => $data['txt']['USER_EMAIL'] ?? 'USER_EMAIL', 'value' => $item->email ?? ''],
            ['icon' => 'mif-person-card', 'label' => $data['txt']['USER_ROLE'] ?? 'USER_ROLE', 'value' => $rolesText],
        ];
        $infoSummary = [$rolesText, $item->email ?? ''];
        require 'module/system/view/common/info_block.php';
        ?>
    <?php },

    // ── Mode EDIT / ADD : Formulaire interactif ──────────────────────────────
    'formContent' => function($item, $data, $mode) use ($isAdmin) { ?>
        <div class="form-group mb-3">
            <label class="text-bold"><?php echo $data['txt']['USER_USERNAME'] ?? 'USER_USERNAME'; ?> <span class="fg-red">*</span></label>
            <input type="text" name="username" data-role="input" required
                   value="<?php echo htmlspecialchars($item->username ?? ''); ?>"
                   placeholder="ex: jdupont">
        </div>

        <div class="row mb-3">
            <div class="cell-md-6">
                <div class="form-group">
                    <label class="text-bold"><?php echo $data['txt']['USER_FIRSTNAME'] ?? 'USER_FIRSTNAME'; ?></label>
                    <input type="text" name="prenom" data-role="input" placeholder="ex: Jean"
                           value="<?php echo htmlspecialchars($item->prenom ?? ''); ?>">
                </div>
            </div>
            <div class="cell-md-6">
                <div class="form-group">
                    <label class="text-bold"><?php echo $data['txt']['USER_LASTNAME'] ?? 'USER_LASTNAME'; ?></label>
                    <input type="text" name="nom" data-role="input" placeholder="ex: Dupont"
                           value="<?php echo htmlspecialchars($item->nom ?? ''); ?>">
                </div>
            </div>
        </div>

        <div class="form-group mb-3">
            <label class="text-bold"><?php echo $data['txt']['USER_EMAIL'] ?? 'USER_EMAIL'; ?> <span class="fg-red">*</span></label>
            <input type="email" name="email" data-role="input" required placeholder="contact@example.com"
                   value="<?php echo htmlspecialchars($item->email ?? ''); ?>">
        </div>

        <div class="form-group mb-3">
            <label class="text-bold">
                <?php echo $data['txt']['USER_PASSWORD'] ?? 'USER_PASSWORD'; ?>
                <?php if ($mode === 'edit'): ?>
                    <small class="fg-gray font-normal">(<?php echo $data['txt']['USER_LEAVE_BLANK_NO_CHANGE'] ?? 'USER_LEAVE_BLANK_NO_CHANGE'; ?>)</small>
                <?php else: ?>
                    <span class="fg-red">*</span>
                <?php endif; ?>
            </label>
            <input type="password" name="password" data-role="input" <?php echo ($mode === 'add') ? 'required' : ''; ?>>
        </div>

        <?php if ($isAdmin): ?>
            <div class="form-group mb-3">
                <label class="text-bold"><?php echo $data['txt']['USER_ROLE'] ?? 'USER_ROLE'; ?></label>
                <select name="roles[]" multiple data-role="select">
                    <?php foreach ($data['available_roles'] as $role_id => $role_info): ?>
                        <?php $selected = (isset($item->roles) && is_array($item->roles) && in_array($role_id, $item->roles)) ? 'selected' : ''; ?>
                        <option value="<?php echo htmlspecialchars($role_id); ?>" <?php echo $selected; ?>>
                            <?php echo htmlspecialchars($data['txt'][$role_info['text_code']] ?? $role_info['text_code']); ?>
                        </option>
                    <?php endforeach; ?>
                </select>
            </div>

            <div class="form-group mb-3">
                <label class="text-bold"><?php echo $data['txt']['SYS_COL_STATUS'] ?? 'SYS_COL_STATUS'; ?></label>
                <select name="status_id" data-role="select">
                    <?php echo \Core\Status::options($item->status_id ?? null, $data['txt']); ?>
                </select>
            </div>
        <?php endif; ?>
    <?php }
];

require 'module/system/view/common/entity_template.php';
