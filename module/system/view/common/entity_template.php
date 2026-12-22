<?php
/**
 * Template Parent Universel pour les Fiches Individuelles Entity (View / Edit / Add) — RIL Sport
 * 
 * Centralise :
 * - L'en-tête (titre selon mode, bouton Modifier pour admin en view, bouton Retour)
 * - Les alertes flash (message / error)
 * - Mode VIEW : card, avatar/icône, titre, code monospace, badge statut, divider, panneau d'audit replié par défaut
 * - Mode EDIT/ADD : balise form, panneau d'audit replié en edit, boutons Enregistrer (success) / Annuler (neutre)
 * 
 * $config (ou $entityConfig, $formConfig, $data['entityConfig']) attendu :
 * - mode            : 'view' | 'edit' | 'add' (défaut: $data['mode'] ?? 'view')
 * - item            : entité courante (objet ou tableau associatif)
 * - icon            : icône Metro UI (ex: 'mif-calendar')
 * - title           : titre générique ou par mode :
 *                     viewTitle, editTitle, addTitle
 * - editUrl         : URL vers le mode édition (ex: URLROOT . '/module/objet/edit/12')
 * - backUrl         : URL de retour (ex: URLROOT . '/module/objets')
 * - cancelUrl       : URL du bouton Annuler (défaut: viewUrl ou backUrl)
 * - formAction      : URL action du <form>
 * - idField         : nom de la clé id (défaut: 'id')
 * - codeField       : nom du champ code (défaut: 'code')
 * - nameField       : nom du champ nom (défaut: 'name')
 * - statusField     : nom du champ statut (défaut: 'status_id')
 * - viewAvatarHtml  : HTML optionnel pour l'avatar/logo de la fiche view
 * - viewAvatarIcon  : icône de repli de l'avatar (défaut: $config['icon'] ?? 'mif-file')
 * - viewContent     : callable ($item, $data) ou HTML du corps en consultation
 * - formContent     : callable ($item, $data, $mode) ou HTML des champs du formulaire
 * - showAudit       : booléen (défaut: true)
 * - auditData       : objet/tableau pour l'audit si différent de item
 */

$cfg = $entityConfig ?? $data['entityConfig'] ?? $formConfig ?? $data['formConfig'] ?? $config ?? [];

$mode      = $cfg['mode'] ?? $data['mode'] ?? 'view';
$item      = $cfg['item'] ?? null;
$row       = is_object($item) ? (array)$item : ($item ?? []);
$isAdmin   = !empty($data['isAdmin']);

// Clés d'identification
$idField     = $cfg['idField']     ?? 'id';
$codeField   = $cfg['codeField']   ?? 'code';
$nameField   = $cfg['nameField']   ?? 'name';
$statusField = $cfg['statusField'] ?? 'status_id';

$itemId     = $row[$idField]     ?? null;
$itemCode   = $row[$codeField]   ?? '';
$itemName   = $row[$nameField]   ?? '';
$itemStatus = isset($row[$statusField]) ? (int)$row[$statusField] : 1;

// Titres
if ($mode === 'edit') {
    $pageTitle = $cfg['editTitle'] ?? ($data['txt']['SYS_EDIT_TITLE'] ?? 'Modifier');
} elseif ($mode === 'add') {
    $pageTitle = $cfg['addTitle'] ?? ($data['txt']['SYS_ADD_TITLE'] ?? 'Ajouter');
} else {
    $pageTitle = $cfg['viewTitle'] ?? ('Fiche : ' . htmlspecialchars($itemName));
}

// Options d'affichage
$maxWidth    = $cfg['maxWidth']    ?? '960px';
$formEnctype = !empty($cfg['enctype']) ? ' enctype="' . htmlspecialchars($cfg['enctype']) . '"' : '';

// URLs & Navigation
$backUrl   = $cfg['backUrl']   ?? '#';
$editUrl   = $cfg['editUrl']   ?? null;
$deleteUrl = $cfg['deleteUrl'] ?? null;
$deleteConfirm = $cfg['deleteConfirm'] ?? ($data['txt']['SYS_CONFIRM_DELETE'] ?? 'Êtes-vous sûr de vouloir supprimer cet élément ?');
$cancelUrl = $cfg['cancelUrl'] ?? ($mode === 'edit' && ($itemCode || $itemId) ? str_replace('/edit', '', (string)$editUrl) : $backUrl);
$formAction = $cfg['formAction'] ?? '';

// Titre de la liste parent (contexte de section pour le fil d'Ariane en mode view)
$listTitle = $cfg['listTitle'] ?? $cfg['sectionTitle'] ?? null;
if (empty($listTitle) && !empty($backUrl) && $backUrl !== '#') {
    $pathParts = explode('/', trim((string)parse_url($backUrl, PHP_URL_PATH), '/'));
    $lastPart = end($pathParts);
    $listTitle = !empty($lastPart) ? ucfirst($lastPart) : 'Retour';
}

// Statut (view)
$isActive   = ($itemStatus === 1);
$badgeClass = $isActive ? 'success' : 'secondary';
$statusText = $isActive ? ($data['txt']['SPORT_ACTIVE'] ?? $data['txt']['SYS_STATUS_ACTIVE'] ?? 'Actif')
                        : ($data['txt']['SPORT_INACTIVE'] ?? $data['txt']['SYS_STATUS_INACTIVE'] ?? 'Inactif');

// Audit
$showAudit  = $cfg['showAudit'] ?? true;
$auditObj   = $cfg['auditData'] ?? $row;
$auditCreatedAt  = !empty($auditObj['created_at']) ? date('d/m/Y H:i', strtotime($auditObj['created_at'])) : '-';
$auditCreatedBy  = !empty($auditObj['created_by_name']) ? htmlspecialchars($auditObj['created_by_name']) : '-';
$auditModifiedAt = !empty($auditObj['modified_at']) ? date('d/m/Y H:i', strtotime($auditObj['modified_at'])) : '-';
$auditModifiedBy = !empty($auditObj['modified_by_name']) ? htmlspecialchars($auditObj['modified_by_name']) : '-';

// Actions d'en-tête (alignées à droite du fil d'Ariane)
ob_start();
if ($mode === 'view' && $isAdmin && !empty($editUrl)): ?>
    <a href="<?php echo htmlspecialchars($editUrl); ?>"
       class="button info"
       id="btn-edit-main"
       title="<?php echo htmlspecialchars($data['txt']['SYS_BTN_EDIT'] ?? 'Modifier'); ?>">
        <span class="mif-pencil"></span>
        <span class="btn-text"><?php echo htmlspecialchars($data['txt']['SYS_BTN_EDIT'] ?? 'Modifier'); ?></span>
    </a>
<?php endif; ?>
<?php if (in_array($mode, ['edit', 'add'])): ?>
    <button class="button success" type="submit" form="entity-form-main" id="btn-save-header"
            title="<?php echo htmlspecialchars($mode === 'edit' ? ($data['txt']['SYS_BTN_UPDATE'] ?? 'Mettre à jour') : ($data['txt']['SYS_BTN_SAVE'] ?? 'Enregistrer')); ?>">
        <span class="mif-floppy-disk"></span>
        <span class="btn-text">
            <?php echo htmlspecialchars($mode === 'edit'
                ? ($data['txt']['SYS_BTN_UPDATE'] ?? $data['txt']['USER_BTN_UPDATE'] ?? 'Mettre à jour')
                : ($data['txt']['SYS_BTN_SAVE']   ?? $data['txt']['USER_BTN_SAVE']   ?? 'Enregistrer')); ?>
        </span>
    </button>
    <?php if (!empty($cancelUrl)): ?>
    <a href="<?php echo htmlspecialchars($cancelUrl); ?>" class="button secondary" id="btn-cancel-header"
       title="<?php echo htmlspecialchars($data['txt']['SYS_BTN_CANCEL'] ?? 'Annuler'); ?>">
        <span class="mif-cancel"></span>
        <span class="btn-text"><?php echo htmlspecialchars($data['txt']['SYS_BTN_CANCEL'] ?? 'Annuler'); ?></span>
    </a>
    <?php endif; ?>
<?php endif; ?>
<?php if (!empty($backUrl)): ?>
    <a href="<?php echo htmlspecialchars($backUrl); ?>"
       class="button"
       id="btn-back-main"
       title="<?php echo htmlspecialchars($data['txt']['SYS_BTN_BACK'] ?? $data['txt']['USER_BTN_BACK'] ?? 'Retour'); ?>">
        <span class="mif-arrow-left"></span>
        <span class="btn-text"><?php echo htmlspecialchars($data['txt']['SYS_BTN_BACK'] ?? 'Retour'); ?></span>
    </a>
<?php endif;
$headerActionsHtml = ob_get_clean();

// Sous-action courante pour le fil d'Ariane (en mode Edit ou Add)
$actionTitle = null;
$actionIcon  = null;
if ($mode === 'edit') {
    $actionTitle = $data['txt']['SYS_BTN_EDIT'] ?? $data['txt']['USER_BTN_EDIT'] ?? 'Modifier';
    $actionIcon  = 'mif-pencil';
} elseif ($mode === 'add') {
    $actionTitle = $data['txt']['SYS_BTN_ADD'] ?? $data['txt']['USER_BTN_ADD'] ?? 'Ajouter';
    $actionIcon  = 'mif-plus';
}

// Début de la capture du contenu spécifique (Card View ou Card Edit/Add)
ob_start();
?>

    <?php if ($mode === 'view'): ?>
        <!-- ============================================================== -->
        <!-- MODE VIEW : Consultation pure (Zéro input, textes & badges)   -->
        <!-- ============================================================== -->
        <?php if (!empty($cfg['rawView']) && is_callable($cfg['rawView'])): ?>
            <?php call_user_func($cfg['rawView'], $item, $data); ?>
        <?php else: ?>
            <div class="card p-4">
                <!-- En-tête de la fiche : Avatar/Logo + Nom + Code + Badge statut -->
                <div class="d-flex flex-align-center flex-wrap mb-3" style="gap: 14px;">
                    <?php if (!empty($cfg['viewAvatarHtml'])): ?>
                        <?php echo $cfg['viewAvatarHtml']; ?>
                    <?php else: 
                        $avatarIcon = $cfg['viewAvatarIcon'] ?? $cfg['icon'] ?? 'mif-file';
                    ?>
                        <div style="width: 52px; height: 52px; min-width: 52px; border-radius: 50%; display: flex; align-items: center; justify-content: center; background: #0072c6; color: #fff; box-shadow: 0 2px 5px rgba(0,0,0,0.1);">
                            <span class="<?php echo htmlspecialchars($avatarIcon); ?> mif-2x"></span>
                        </div>
                    <?php endif; ?>

                    <div style="flex: 1; min-width: 200px;">
                        <h3 class="m-0" style="color: #1e293b;"><?php echo htmlspecialchars($itemName); ?></h3>
                        <?php if ($itemCode !== ''): ?>
                            <small class="fg-gray">Code : <code class="p-1 text-bold" style="background:#f1f5f9; color:#0284c7; border-radius:4px; font-size:12px;"><?php echo htmlspecialchars($itemCode); ?></code></small>
                        <?php endif; ?>
                        <?php if (!empty($isAdmin) && !empty($itemId)): ?>
                            <small class="fg-gray ml-2">ID : <span class="text-bold"><?php echo htmlspecialchars((string)$itemId); ?></span></small>
                        <?php endif; ?>
                    </div>

                    <?php if (!empty($isAdmin)): ?>
                        <div class="ml-auto">
                            <span class="badge <?php echo $badgeClass; ?> p-2 text-bold" style="font-size: 12px;">
                                <span class="<?php echo $isActive ? 'mif-checkmark' : 'mif-cross'; ?> mr-1"></span>
                                <?php echo htmlspecialchars($statusText); ?>
                            </span>
                        </div>
                    <?php endif; ?>
                </div>

                <div class="divider my-3"></div>

                <!-- Corps de consultation spécifique -->
                <div class="view-body mb-4">
                    <?php 
                    if (isset($cfg['viewContent'])) {
                        if (is_callable($cfg['viewContent'])) {
                            call_user_func($cfg['viewContent'], $item, $data);
                        } else {
                            echo $cfg['viewContent'];
                        }
                    }
                    ?>
                </div>

                <!-- Panneau d'audit (replié par défaut) -->
                <?php if ($showAudit): ?>
                    <div data-role="panel"
                         data-title-caption="&lt;span class='mif-history mr-2'&gt;&lt;/span&gt;<?php echo htmlspecialchars($data['txt']['SYS_AUDIT_PANEL'] ?? $data['txt']['SPORT_INFO_PANEL'] ?? 'Audit'); ?>"
                         data-collapsible="true"
                         data-collapsed="true"
                         class="mt-4">
                        <div class="row">
                            <div class="cell-md-6">
                                <p class="mb-2"><strong><span class="mif-calendar mr-1 fg-gray"></span><?php echo htmlspecialchars($data['txt']['SYS_CREATED_AT'] ?? $data['txt']['CREATED_AT'] ?? 'Créé le'); ?> :</strong> <?php echo $auditCreatedAt; ?></p>
                                <p class="mb-0"><strong><span class="mif-user mr-1 fg-gray"></span><?php echo htmlspecialchars($data['txt']['SYS_CREATED_BY'] ?? $data['txt']['CREATED_BY'] ?? 'Créé par'); ?> :</strong> <?php echo $auditCreatedBy; ?></p>
                            </div>
                            <div class="cell-md-6 mt-2 mt-md-0">
                                <p class="mb-2"><strong><span class="mif-pencil mr-1 fg-gray"></span><?php echo htmlspecialchars($data['txt']['SYS_MODIFIED_AT'] ?? $data['txt']['MODIFIED_AT'] ?? 'Modifié le'); ?> :</strong> <?php echo $auditModifiedAt; ?></p>
                                <p class="mb-0"><strong><span class="mif-user-check mr-1 fg-gray"></span><?php echo htmlspecialchars($data['txt']['SYS_MODIFIED_BY'] ?? $data['txt']['MODIFIED_BY'] ?? 'Modifié par'); ?> :</strong> <?php echo $auditModifiedBy; ?></p>
                            </div>
                        </div>
                    </div>
                <?php endif; ?>
            </div>
        <?php endif; ?>

    <?php else: ?>
        <!-- ============================================================== -->
        <!-- MODE EDIT / ADD : Formulaire interactif pour Administrateurs    -->
        <!-- ============================================================== -->
        <div class="card p-4">
            <form method="POST" action="<?php echo htmlspecialchars($formAction); ?>"<?php echo $formEnctype; ?> class="form-container" id="entity-form-main">
                <?php echo \Core\Csrf::field(); ?>
                <!-- Corps du formulaire spécifique -->
                <div class="form-body">
                    <?php 
                    if (isset($cfg['formContent'])) {
                        if (is_callable($cfg['formContent'])) {
                            call_user_func($cfg['formContent'], $item, $data, $mode);
                        } else {
                            echo $cfg['formContent'];
                        }
                    }
                    ?>
                </div>

                <!-- Panneau d'audit (replié par défaut en mode Edit, masqué en Add) -->
                <?php if ($showAudit && $mode === 'edit'): ?>
                    <div data-role="panel"
                         data-title-caption="&lt;span class='mif-history mr-2'&gt;&lt;/span&gt;<?php echo htmlspecialchars($data['txt']['SYS_AUDIT_PANEL'] ?? $data['txt']['SPORT_INFO_PANEL'] ?? 'Audit'); ?>"
                         data-collapsible="true"
                         data-collapsed="true"
                         class="mt-4">
                        <div class="row">
                            <div class="cell-md-6">
                                <p class="mb-2"><strong><span class="mif-calendar mr-1 fg-gray"></span><?php echo htmlspecialchars($data['txt']['SYS_CREATED_AT'] ?? $data['txt']['CREATED_AT'] ?? 'Créé le'); ?> :</strong> <?php echo $auditCreatedAt; ?></p>
                                <p class="mb-0"><strong><span class="mif-user mr-1 fg-gray"></span><?php echo htmlspecialchars($data['txt']['SYS_CREATED_BY'] ?? $data['txt']['CREATED_BY'] ?? 'Créé par'); ?> :</strong> <?php echo $auditCreatedBy; ?></p>
                            </div>
                            <div class="cell-md-6 mt-2 mt-md-0">
                                <p class="mb-2"><strong><span class="mif-pencil mr-1 fg-gray"></span><?php echo htmlspecialchars($data['txt']['SYS_MODIFIED_AT'] ?? $data['txt']['MODIFIED_AT'] ?? 'Modifié le'); ?> :</strong> <?php echo $auditModifiedAt; ?></p>
                                <p class="mb-0"><strong><span class="mif-user-check mr-1 fg-gray"></span><?php echo htmlspecialchars($data['txt']['SYS_MODIFIED_BY'] ?? $data['txt']['MODIFIED_BY'] ?? 'Modifié par'); ?> :</strong> <?php echo $auditModifiedBy; ?></p>
                            </div>
                        </div>
                    </div>
                <?php endif; ?>

                <!-- Barre de boutons bas : Supprimer uniquement (boutons Save/Cancel déplacés en en-tête) -->
                <?php if ($mode === 'edit' && !empty($deleteUrl)): ?>
                <div class="form-group mt-4 d-flex flex-justify-end flex-wrap" style="gap: 10px;">
                    <button type="button"
                       data-post-url="<?php echo htmlspecialchars($deleteUrl); ?>"
                       data-confirm="<?php echo htmlspecialchars($deleteConfirm); ?>"
                       class="button alert"
                       id="btn-delete-main">
                        <span class="mif-bin mr-1"></span>
                        <span class="btn-text"><?php echo htmlspecialchars($data['txt']['SYS_BTN_DELETE'] ?? 'Supprimer'); ?></span>
                    </button>
                </div>
                <?php endif; ?>
            </form>
        </div>
    <?php endif; ?>
<?php
$entityCardContent = ob_get_clean();

// Configuration transmise au template maître de page
$pageConfig = [
    'pageClass'         => 'entity-page form-page p-4',
    'maxWidth'          => $maxWidth,
    'breadcrumbs'       => $cfg['breadcrumbs'] ?? null,
    'moduleTitle'       => $cfg['moduleTitle'] ?? null,
    'moduleUrl'         => $cfg['moduleUrl'] ?? null,
    'moduleIcon'        => $cfg['moduleIcon'] ?? null,
    'listTitle'         => $listTitle,
    'listUrl'           => $backUrl,
    'listIcon'          => $cfg['icon'] ?? 'mif-file-text',
    'actionTitle'       => $actionTitle,
    'actionIcon'        => $actionIcon,
    'headerActionsHtml' => $headerActionsHtml,
    'content'           => $entityCardContent,
];

require __DIR__ . '/page_template.php';
