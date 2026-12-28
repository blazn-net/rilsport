<!-- Fiche / Formulaire Groupe de competition -->
<main class="p-4" style="margin-top: 60px;">

    <?php if (!empty($data['message'])): ?><div class="remark success"><?php echo htmlspecialchars($data['message']); ?></div><?php endif; ?>
    <?php if (!empty($data['error'])): ?><div class="remark alert"><?php echo htmlspecialchars($data['error']); ?></div><?php endif; ?>

    <!-- Fil d ariane -->
    <?php if (!empty($data['group']) && !empty($data['phaseData'])): ?>
    <nav class="breadcrumbs mb-3">
        <a href="<?php echo URLROOT; ?>/sport/competition/<?php echo (int)$data['group']->competition_id; ?>"><?php echo htmlspecialchars($data['group']->competition_name ?? ''); ?></a>
        <span class="mif-arrow-right"></span>
        <a href="<?php echo URLROOT; ?>/sport/competition-edition/<?php echo (int)$data['group']->edition_id; ?>"><?php echo htmlspecialchars($data['group']->edition_name ?? ''); ?></a>
        <span class="mif-arrow-right"></span>
        <a href="<?php echo URLROOT; ?>/sport/competition-phase/<?php echo (int)$data['group']->phase_id; ?>"><?php echo htmlspecialchars($data['group']->phase_name ?? ''); ?></a>
        <span class="mif-arrow-right"></span>
        <span><?php echo htmlspecialchars($data['group']->name ?? ''); ?></span>
    </nav>
    <?php elseif (!empty($data['phaseData'])): ?>
    <nav class="breadcrumbs mb-3">
        <a href="<?php echo URLROOT; ?>/sport/competition-phase/<?php echo (int)$data['phaseData']['id']; ?>"><?php echo htmlspecialchars($data['phaseData']['name'] ?? ''); ?></a>
        <span class="mif-arrow-right"></span>
        <span>Nouveau groupe</span>
    </nav>
    <?php endif; ?>

    <!-- En-tete -->
    <div class="d-flex flex-justify-between flex-align-center flex-wrap mb-4">
        <h2 class="mb-0">
            <span class="mif-users mr-2"></span>
            <?php echo htmlspecialchars($data['group']->name ?? ($data['txt']['COMPETITION_GROUP_ADD_TITLE'] ?? 'COMPETITION_GROUP_ADD_TITLE')); ?>
        </h2>
        <div class="d-flex" style="gap: 8px;">
            <?php if ($data['mode'] === 'view' && !empty($data['isAdmin']) && !empty($data['group'])): ?>
                <a href="<?php echo URLROOT; ?>/sport/competition-group/edit/<?php echo (int)$data['group']->id; ?>" class="button warning">
                    <span class="mif-pencil mr-1"></span><?php echo $data['txt']['SYS_BTN_EDIT'] ?? 'SYS_BTN_EDIT'; ?>
                </a>
            <?php endif; ?>
            <a href="<?php echo URLROOT; ?>/sport/competition-phase/<?php echo (int)($data['group']->phase_id ?? $data['phaseData']['id'] ?? 0); ?>" class="button secondary">
                <span class="mif-arrow-left mr-1"></span><?php echo $data['txt']['SYS_BTN_BACK'] ?? 'SYS_BTN_BACK'; ?>
            </a>
        </div>
    </div>

    <?php if ($data['mode'] === 'view'): ?>
    <!-- VIEW -->
    <div class="grid">
        <div class="row">
            <div class="cell-md-8">
                <div class="p-3 border bd-default border-radius-4 mb-4">
                    <h5 class="mb-3">Informations</h5>
                    <table class="table compact w-100">
                        <tbody>
                            <tr><td class="text-bold" style="width:35%">Code</td><td><code><?php echo htmlspecialchars($data['group']->code ?? ''); ?></code></td></tr>
                            <tr><td class="text-bold">Nom</td><td><?php echo htmlspecialchars($data['group']->name ?? ''); ?></td></tr>
                            <tr><td class="text-bold">Ordre</td><td><?php echo (int)($data['group']->group_order ?? 1); ?></td></tr>
                            <?php if (!empty($data['group']->parent_group_name)): ?>
                            <tr><td class="text-bold">Groupe parent</td><td><?php echo htmlspecialchars($data['group']->parent_group_name); ?></td></tr>
                            <?php endif; ?>
                        </tbody>
                    </table>
                </div>
            </div>
            <div class="cell-md-4">
                <div class="p-3 border bd-default border-radius-4 mb-4 text-center">
                    <div style="font-size:2em;font-weight:700;"><?php echo count($data['entries']); ?></div>
                    <div class="text-muted">Equipes inscrites</div>
                </div>
            </div>
        </div>

        <!-- Classement du groupe -->
        <div class="row">
            <div class="cell-12">
                <div class="p-3 border bd-default border-radius-4 mb-4">
                    <div class="d-flex flex-justify-between flex-align-center flex-wrap mb-3" style="gap: 8px;">
                        <h5 class="mb-0"><span class="mif-table mr-1"></span><?php echo htmlspecialchars($data['txt']['STANDING_LBL_STANDINGS'] ?? 'STANDING_LBL_STANDINGS'); ?></h5>
                        <?php if (!empty($data['isAdmin']) && !empty($data['standings'])): ?>
                        <?php $label = htmlspecialchars($data['txt']['STANDING_BTN_RECALCULATE'] ?? 'STANDING_BTN_RECALCULATE'); ?>
                        <button type="button" class="button small success" title="<?php echo $label; ?>"
                                data-post-url="<?php echo URLROOT; ?>/sport/standing/recalculate/<?php echo (int)$data['groupId']; ?>">
                            <span class="mif-calculator2"></span> <span class="btn-text"><?php echo $label; ?></span>
                        </button>
                        <?php endif; ?>
                    </div>
                    <?php require 'module/sport/view/common/standing_table.php'; ?>
                </div>
            </div>
        </div>

        <!-- Matchs par journee -->
        <?php
        require 'module/sport/view/common/match_render.php';
        $txt = fn($key) => htmlspecialchars($data['txt'][$key] ?? $key);
        ?>
        <div class="row">
            <div class="cell-12">
                <div class="p-3 border bd-default border-radius-4">
                    <h5 class="mb-3"><span class="mif-calendar mr-1"></span><?php echo $txt('MATCH_LBL_MATCHES'); ?></h5>
                    <?php if (empty($data['rounds'])): ?>
                        <p class="text-muted text-center"><?php echo $txt('COMPETITION_GROUP_MSG_NO_ROUND'); ?></p>
                    <?php endif; ?>

                    <?php foreach ($data['rounds'] as $round): ?>
                    <div class="group-round mb-4">
                        <div class="d-flex flex-justify-between flex-align-center flex-wrap mb-2" style="gap: 8px;">
                            <div>
                                <span class="text-bold"><?php echo htmlspecialchars($round['name']); ?></span>
                                <?php $details = array_filter([!empty($round['date_start']) ? date('d/m/Y', strtotime($round['date_start'])) : '', $round['venue_name'] ?? '']); ?>
                                <small class="text-muted ml-1"><?php echo htmlspecialchars(implode(' — ', $details)); ?></small>
                            </div>
                            <?php if (!empty($data['isAdmin']) && empty($round['is_locked'])): ?>
                            <a href="<?php echo URLROOT; ?>/sport/match?round=<?php echo (int)$round['id']; ?>" class="button small success" title="<?php echo $txt('MATCH_BTN_ADD'); ?>">
                                <span class="mif-plus"></span> <span class="btn-text"><?php echo $txt('MATCH_BTN_ADD'); ?></span>
                            </a>
                            <?php endif; ?>
                        </div>

                        <?php if (empty($round['matches'])): ?>
                            <p class="text-muted"><?php echo $txt('MATCH_MSG_NONE_IN_ROUND'); ?></p>
                        <?php else: ?>
                        <div class="table-container" style="overflow-x: auto;">
                            <table class="table striped compact w-100" data-horizontal-scroll="true" style="margin-bottom: 0;">
                                <thead><tr>
                                    <th style="width: 140px;"><?php echo $txt('MATCH_LBL_DATE'); ?></th>
                                    <th><?php echo $txt('MATCH_LBL_ENCOUNTER'); ?></th>
                                    <th class="text-center" style="width: 110px;"><?php echo $txt('MATCH_LBL_SCORE'); ?></th>
                                    <th><?php echo $txt('MATCH_LBL_VENUE'); ?></th>
                                    <?php if (!empty($data['isAdmin'])): ?>
                                    <th style="width: 90px;"><?php echo $txt('SYS_COL_STATUS'); ?></th>
                                    <th class="text-center" style="width: 130px;"><?php echo $txt('SYS_COL_ACTIONS'); ?></th>
                                    <?php endif; ?>
                                </tr></thead>
                                <tbody>
                                    <?php foreach ($round['matches'] as $m): $isValid = \Core\Status::isValid($m['status_id']); ?>
                                    <tr>
                                        <td style="white-space: nowrap;"><?php echo !empty($m['match_date']) ? date('d/m/Y H:i', strtotime($m['match_date'])) : '—'; ?></td>
                                        <td><?php echo $renderMatchTeams(null, $m, $data); ?></td>
                                        <td class="text-center"><?php echo $renderScore(null, $m, $data); ?></td>
                                        <td><?php echo htmlspecialchars($m['venue_name'] ?? '—'); ?></td>
                                        <?php if (!empty($data['isAdmin'])): ?>
                                        <td><span class="badge <?php echo $isValid ? 'success' : 'secondary'; ?>"><?php echo htmlspecialchars(\Core\Status::label($m['status_id'], $data['txt'])); ?></span></td>
                                        <td class="text-center" style="white-space: nowrap;">
                                            <?php if (empty($m['season_locked'])): $matchUrl = URLROOT . '/sport/match/'; $mid = (int)$m['id']; ?>
                                            <a href="<?php echo $matchUrl . 'edit/' . $mid; ?>" class="button small info" title="<?php echo $txt('SYS_BTN_EDIT'); ?>"><span class="mif-pencil"></span></a>
                                            <?php if ($isValid): ?>
                                            <button type="button" class="button small warning" title="<?php echo $txt('SYS_BTN_DISABLE'); ?>" data-post-url="<?php echo $matchUrl . 'delete/' . $mid; ?>" data-confirm="<?php echo $txt('SYS_CONFIRM_DISABLE'); ?>"><span class="mif-cancel"></span></button>
                                            <?php else: ?>
                                            <button type="button" class="button small success" title="<?php echo $txt('SYS_BTN_ACTIVATE'); ?>" data-post-url="<?php echo $matchUrl . 'activate/' . $mid; ?>" data-confirm="<?php echo $txt('SYS_CONFIRM_ACTIVATE'); ?>"><span class="mif-checkmark"></span></button>
                                            <?php endif; ?>
                                            <button type="button" class="button small alert" title="<?php echo $txt('SYS_BTN_DELETE'); ?>" data-post-url="<?php echo $matchUrl . 'delete/' . $mid; ?>?force=1" data-confirm="<?php echo $txt('SYS_CONFIRM_DELETE'); ?>"><span class="mif-bin"></span></button>
                                            <?php endif; ?>
                                        </td>
                                        <?php endif; ?>
                                    </tr>
                                    <?php endforeach; ?>
                                </tbody>
                            </table>
                        </div>
                        <?php endif; ?>
                    </div>
                    <?php endforeach; ?>
                </div>
            </div>
        </div>
    </div>

    <?php else: ?>
    <!-- FORM -->
    <form method="POST" action="<?php echo URLROOT; ?>/sport/competition-group<?php echo !empty($data['group']) ? '/edit/' . (int)$data['group']->id : ''; ?>">
        <?php echo \Core\Csrf::field(); ?>
        <div class="grid">
            <div class="row">
                <div class="cell-md-8">
                    <div class="p-3 border bd-default border-radius-4 mb-4">
                        <h5 class="mb-3">Informations</h5>
                        <input type="hidden" name="phase_id" value="<?php echo (int)($data['group']->phase_id ?? $data['phaseData']['id'] ?? 0); ?>">

                        <div class="form-group">
                            <label>Code <span class="text-alert">*</span></label>
                            <input type="text" name="code" id="group-code" data-role="input"
                                   value="<?php echo htmlspecialchars($data['group']->code ?? ''); ?>"
                                   <?php echo !empty($data['group']) ? 'readonly' : ''; ?>
                                   placeholder="ex: groupe-a, poule-1, est, atlantique">
                        </div>
                        <div class="form-group">
                            <label>Nom <span class="text-alert">*</span></label>
                            <input type="text" name="name" id="group-name" data-role="input"
                                   value="<?php echo htmlspecialchars($data['group']->name ?? ''); ?>"
                                   placeholder="ex: Groupe A, Poule 1, Conference Est...">
                        </div>
                        <div class="row">
                            <div class="cell-md-6">
                                <div class="form-group">
                                    <label>Ordre d affichage</label>
                                    <input type="number" name="group_order" id="group-order" data-role="input" min="1"
                                           value="<?php echo (int)($data['group']->group_order ?? $data['nextOrder']); ?>">
                                </div>
                            </div>
                            <?php if (!empty($data['parentCandidates'])): ?>
                            <div class="cell-md-6">
                                <div class="form-group">
                                    <label>Groupe parent <small class="text-muted">(sous-groupe de)</small></label>
                                    <select name="parent_group_id" id="group-parent" data-role="select">
                                        <option value="">-- Groupe principal --</option>
                                        <?php foreach ($data['parentCandidates'] as $pg): ?>
                                        <option value="<?php echo (int)$pg['id']; ?>" <?php echo (isset($data['group']->parent_group_id) && $data['group']->parent_group_id == $pg['id']) ? 'selected' : ''; ?>>
                                            <?php echo htmlspecialchars($pg['name']); ?>
                                        </option>
                                        <?php endforeach; ?>
                                    </select>
                                </div>
                            </div>
                            <?php endif; ?>
                        </div>
                    </div>
                </div>
                <div class="cell-md-4">
                    <div class="p-3 border bd-default border-radius-4 mb-4">
                        <h5 class="mb-3">Statut</h5>
                        <select name="status_id" id="group-status" data-role="select">
                            <?php echo \Core\Status::options($data['group']->status_id ?? null, $data['txt'], \Core\Status::VAL); ?>
                        </select>
                    </div>
                </div>
            </div>
            <div class="row">
                <div class="cell-12">
                    <button type="submit" class="button primary mr-2" id="group-submit">
                        <span class="mif-checkmark mr-1"></span><?php echo !empty($data['group']) ? ($data['txt']['SYS_BTN_SAVE'] ?? 'SYS_BTN_SAVE') : 'Creer'; ?>
                    </button>
                    <a href="<?php echo URLROOT; ?>/sport/competition-phase/<?php echo (int)($data['group']->phase_id ?? $data['phaseData']['id'] ?? 0); ?>" class="button secondary">
                        <span class="mif-cancel mr-1"></span><?php echo $data['txt']['SYS_BTN_CANCEL'] ?? 'SYS_BTN_CANCEL'; ?>
                    </a>
                </div>
            </div>
        </div>
    </form>
    <?php endif; ?>
</main>
