<?php
// Boutons Retour et Annuler : élément parent, sinon la liste des compétitions
$parentId = (int)($data['phase']->edition_id ?? $data['editionData']['id'] ?? 0);
$backUrl  = URLROOT . ($parentId ? '/sport/competition-edition/' . $parentId : '/sport/competitions');
?>
<!-- Fiche / Formulaire Phase de competition -->
<main class="p-4" style="margin-top: 60px;">

    <?php if (!empty($data['message'])): ?><div class="remark success"><?php echo htmlspecialchars($data['message']); ?></div><?php endif; ?>
    <?php if (!empty($data['error'])): ?><div class="remark alert"><?php echo htmlspecialchars($data['error']); ?></div><?php endif; ?>

    <!-- Fil d ariane -->
    <?php if (!empty($data['phase'])): ?>
    <nav class="breadcrumbs mb-3">
        <a href="<?php echo URLROOT; ?>/sport/competition/<?php echo (int)$data['phase']->competition_id; ?>"><?php echo htmlspecialchars($data['phase']->competition_name ?? ''); ?></a>
        <span class="mif-arrow-right"></span>
        <a href="<?php echo URLROOT; ?>/sport/competition-edition/<?php echo (int)$data['phase']->edition_id; ?>"><?php echo htmlspecialchars($data['phase']->edition_name ?? ''); ?></a>
        <span class="mif-arrow-right"></span>
        <span><?php echo htmlspecialchars($data['phase']->name ?? ''); ?></span>
    </nav>
    <?php elseif (!empty($data['editionData'])): ?>
    <nav class="breadcrumbs mb-3">
        <a href="<?php echo URLROOT; ?>/sport/competition/<?php echo (int)$data['editionData']['competition_id']; ?>"><?php echo htmlspecialchars($data['editionData']['competition_name'] ?? ''); ?></a>
        <span class="mif-arrow-right"></span>
        <a href="<?php echo URLROOT; ?>/sport/competition-edition/<?php echo (int)$data['editionData']['id']; ?>"><?php echo htmlspecialchars($data['editionData']['name'] ?? ''); ?></a>
        <span class="mif-arrow-right"></span>
        <span>Nouvelle phase</span>
    </nav>
    <?php endif; ?>

    <!-- En-tete -->
    <div class="d-flex flex-justify-between flex-align-center flex-wrap mb-4">
        <h2 class="mb-0">
            <span class="mif-layers mr-2"></span>
            <?php echo htmlspecialchars($data['phase']->name ?? ($data['txt']['COMPETITION_PHASE_ADD_TITLE'] ?? 'COMPETITION_PHASE_ADD_TITLE')); ?>
        </h2>
        <div class="d-flex" style="gap: 8px;">
            <?php if ($data['mode'] === 'view' && !empty($data['isAdmin']) && !empty($data['phase'])): ?>
                <a href="<?php echo URLROOT; ?>/sport/competition-phase/edit/<?php echo (int)$data['phase']->id; ?>" class="button warning">
                    <span class="mif-pencil mr-1"></span><?php echo $data['txt']['SYS_BTN_EDIT'] ?? 'SYS_BTN_EDIT'; ?>
                </a>
            <?php endif; ?>
            <a href="<?php echo $backUrl; ?>" class="button secondary">
                <span class="mif-arrow-left mr-1"></span><?php echo $data['txt']['SYS_BTN_BACK'] ?? 'SYS_BTN_BACK'; ?>
            </a>
        </div>
    </div>

    <?php if ($data['mode'] === 'view'): ?>
    <!-- ====== VIEW ====== -->
    <div class="grid">
        <?php
        $phase = $data['phase'];
        $date = fn($value) => !empty($value) ? date('d/m/Y', strtotime($value)) : '';
        $typeKey   = [
            'league'     => 'COMPETITION_PHASE_TYPE_LEAGUE',
            'cup'        => 'COMPETITION_PHASE_TYPE_KNOCKOUT',
            'tournament' => 'COMPETITION_PHASE_TYPE_TOURNAMENT',
            'ranking'    => 'COMPETITION_PHASE_TYPE_RANKING',
        ][$phase->phase_type ?? ''] ?? ($phase->phase_type ?? '');
        $typeLabel = $data['txt'][$typeKey] ?? $typeKey;
        $infoRows = [
            ['icon' => 'mif-tag', 'label' => $data['txt']['SYS_COL_CODE'] ?? 'SYS_COL_CODE', 'value' => !empty($data['isAdmin']) ? ($phase->code ?? '') : ''],
            ['icon' => 'mif-filter-list', 'label' => $data['txt']['COMPETITION_TYPE'] ?? 'COMPETITION_TYPE', 'value' => $typeLabel],
            ['icon' => 'mif-list-numbered', 'label' => $data['txt']['COMPETITION_LBL_ORDER'] ?? 'COMPETITION_LBL_ORDER', 'value' => (int)($phase->phase_order ?? 1)],
            ['icon' => 'mif-event-available', 'label' => $data['txt']['COMPETITION_EDITION_DATE_START'] ?? 'COMPETITION_EDITION_DATE_START', 'value' => $date($phase->date_start)],
            ['icon' => 'mif-event-busy', 'label' => $data['txt']['COMPETITION_EDITION_DATE_END'] ?? 'COMPETITION_EDITION_DATE_END', 'value' => $date($phase->date_end)],
            ['icon' => 'mif-groups', 'label' => $data['txt']['COMPETITION_LBL_GROUPS'] ?? 'COMPETITION_LBL_GROUPS', 'value' => count($data['groups'])],
            ['icon' => 'mif-calendar', 'label' => $data['txt']['COMPETITION_LBL_ROUNDS'] ?? 'COMPETITION_LBL_ROUNDS', 'value' => count($data['rounds'])],
        ];
        $infoSummary = [$typeLabel, $date($phase->date_start), $date($phase->date_end)];
        require 'module/system/view/common/info_block.php';
        ?>

        <!-- Groupes -->
        <div class="row">
            <div class="cell-12">
                <div class="p-3 border bd-default border-radius-4 mb-4">
                    <div class="d-flex flex-justify-between flex-align-center mb-3">
                        <h5 class="mb-0"><span class="mif-groups mr-1"></span>Groupes / Poules</h5>
                        <?php if (!empty($data['isAdmin'])): ?>
                        <a href="<?php echo URLROOT; ?>/sport/competition-group?phase_id=<?php echo (int)$data['phase']->id; ?>" class="button small success">
                            <span class="mif-plus"></span> Nouveau groupe
                        </a>
                        <?php endif; ?>
                    </div>
                    <?php if (empty($data['groups'])): ?>
                        <p class="text-muted text-center">Aucun groupe defini pour cette phase.</p>
                    <?php else: ?>
                    <table class="table striped compact w-100">
                        <thead><tr>
                            <th>#</th><th>Nom</th><?php if (!empty($data['isAdmin'])): ?><th>Code</th><?php endif; ?><th>Parent</th>
                            <?php if (!empty($data['isAdmin'])): ?><th class="text-center">Actions</th><?php endif; ?>
                        </tr></thead>
                        <tbody>
                            <?php foreach ($data['groups'] as $g): ?>
                            <tr>
                                <td><?php echo (int)$g['group_order']; ?></td>
                                <td><a href="<?php echo URLROOT; ?>/sport/competition-group/<?php echo (int)$g['id']; ?>"><?php echo htmlspecialchars($g['name']); ?></a></td>
                                <?php if (!empty($data['isAdmin'])): ?><td><code><?php echo htmlspecialchars($g['code']); ?></code></td><?php endif; ?>
                                <td><?php echo htmlspecialchars($g['parent_group_name'] ?? '—'); ?></td>
                                <?php if (!empty($data['isAdmin'])): ?>
                                <td class="text-center" style="white-space:nowrap;">
                                    <a href="<?php echo URLROOT; ?>/sport/competition-group/edit/<?php echo (int)$g['id']; ?>" class="button small warning"><span class="mif-pencil"></span></a>
                                    <button type="button" data-post-url="<?php echo URLROOT; ?>/sport/competition-group/delete/<?php echo (int)$g['id']; ?>" data-confirm="Supprimer ?" class="button small alert"><span class="mif-bin"></span></button>
                                </td>
                                <?php endif; ?>
                            </tr>
                            <?php endforeach; ?>
                        </tbody>
                    </table>
                    <?php endif; ?>
                </div>
            </div>
        </div>
    </div>

    <?php else: ?>
    <!-- ====== FORM ADD/EDIT ====== -->
    <form method="POST" action="<?php echo URLROOT; ?>/sport/competition-phase<?php echo !empty($data['phase']) ? '/edit/' . (int)$data['phase']->id : ''; ?>">
        <?php echo \Core\Csrf::field(); ?>
        <div class="grid">
            <div class="row">
                <div class="cell-md-8">
                    <div class="p-3 border bd-default border-radius-4 mb-4">
                        <h5 class="mb-3">Informations</h5>
                        <input type="hidden" name="edition_id" value="<?php echo (int)($data['phase']->edition_id ?? $data['editionData']['id'] ?? 0); ?>">

                        <div class="form-group">
                            <label>Code <span class="text-alert">*</span></label>
                            <input type="text" name="code" id="phase-code" data-role="input"
                                   value="<?php echo htmlspecialchars($data['phase']->code ?? ''); ?>"
                                   <?php echo !empty($data['phase']) ? 'readonly' : ''; ?>
                                   placeholder="ex: poules, finale">
                        </div>
                        <div class="form-group">
                            <label>Nom <span class="text-alert">*</span></label>
                            <input type="text" name="name" id="phase-name" data-role="input"
                                   value="<?php echo htmlspecialchars($data['phase']->name ?? ''); ?>"
                                   placeholder="ex: Phase de groupes, Demi-finales...">
                        </div>
                        <div class="row">
                            <div class="cell-md-4">
                                <div class="form-group">
                                    <label>Type</label>
                                    <select name="phase_type" id="phase-type" data-role="select">
                                        <?php foreach ($data['phaseTypes'] as $typeKey => $typeLabel): ?>
                                        <option value="<?php echo htmlspecialchars($typeKey); ?>" <?php echo (isset($data['phase']->phase_type) && $data['phase']->phase_type === $typeKey) ? 'selected' : ''; ?>>
                                            <?php echo htmlspecialchars($typeLabel); ?>
                                        </option>
                                        <?php endforeach; ?>
                                    </select>
                                </div>
                            </div>
                            <div class="cell-md-4">
                                <div class="form-group">
                                    <label>Ordre d affichage</label>
                                    <input type="number" name="phase_order" id="phase-order" data-role="input" min="1"
                                           value="<?php echo (int)($data['phase']->phase_order ?? $data['nextOrder']); ?>">
                                </div>
                            </div>
                        </div>
                        <?php if (!empty($data['phase']->dates_from_matches)): ?>
                        <div class="mb-3">
                            <strong><?php echo htmlspecialchars($data['txt']['COMPETITION_EDITION_DATE_START'] ?? 'COMPETITION_EDITION_DATE_START'); ?> :</strong> <?php echo date('d/m/Y', strtotime($data['phase']->date_start)); ?>
                            <strong class="ml-4"><?php echo htmlspecialchars($data['txt']['COMPETITION_EDITION_DATE_END'] ?? 'COMPETITION_EDITION_DATE_END'); ?> :</strong> <?php echo date('d/m/Y', strtotime($data['phase']->date_end)); ?>
                            <small class="text-muted d-block mt-1"><?php echo htmlspecialchars($data['txt']['COMPETITION_EDITION_DATES_MATCHES'] ?? 'COMPETITION_EDITION_DATES_MATCHES'); ?></small>
                        </div>
                        <?php else: ?>
                        <div class="row">
                            <div class="cell-md-6">
                                <div class="form-group">
                                    <label><?php echo htmlspecialchars($data['txt']['COMPETITION_EDITION_DATE_START'] ?? 'COMPETITION_EDITION_DATE_START'); ?></label>
                                    <input type="date" name="date_start" id="phase-date-start" data-role="input" value="<?php echo htmlspecialchars($data['phase']->date_start ?? ''); ?>">
                                </div>
                            </div>
                            <div class="cell-md-6">
                                <div class="form-group">
                                    <label><?php echo htmlspecialchars($data['txt']['COMPETITION_EDITION_DATE_END'] ?? 'COMPETITION_EDITION_DATE_END'); ?></label>
                                    <input type="date" name="date_end" id="phase-date-end" data-role="input" value="<?php echo htmlspecialchars($data['phase']->date_end ?? ''); ?>">
                                </div>
                            </div>
                        </div>
                        <small class="text-muted d-block mb-3"><?php echo htmlspecialchars($data['txt']['COMPETITION_EDITION_DATES_PLANNED'] ?? 'COMPETITION_EDITION_DATES_PLANNED'); ?></small>
                        <?php endif; ?>
                    </div>
                </div>
                <div class="cell-md-4">
                    <div class="p-3 border bd-default border-radius-4 mb-4">
                        <h5 class="mb-3">Statut</h5>
                        <select name="status_id" id="phase-status" data-role="select">
                            <?php echo \Core\Status::options($data['phase']->status_id ?? null, $data['txt'], \Core\Status::VAL); ?>
                        </select>
                    </div>
                </div>
            </div>
            <div class="row">
                <div class="cell-12">
                    <button type="submit" class="button primary mr-2" id="phase-submit">
                        <span class="mif-checkmark mr-1"></span><?php echo !empty($data['phase']) ? ($data['txt']['SYS_BTN_SAVE'] ?? 'SYS_BTN_SAVE') : 'Creer'; ?>
                    </button>
                    <a href="<?php echo $backUrl; ?>" class="button secondary">
                        <span class="mif-cancel mr-1"></span><?php echo $data['txt']['SYS_BTN_CANCEL'] ?? 'SYS_BTN_CANCEL'; ?>
                    </a>
                </div>
            </div>
        </div>
    </form>
    <?php endif; ?>
</main>
