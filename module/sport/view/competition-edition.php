<?php
/**
 * Vue : Édition de compétition (Consultation View & Formulaire Add/Edit)
 * Utilise le template parent universel entity_template.php
 */

$edition     = $data['edition'] ?? null;
$phases      = $data['phases'] ?? [];
$entries     = $data['entries'] ?? [];
$subEditions = $data['subEditions'] ?? [];

$allCompetitions = $data['allCompetitions'] ?? [];
$allSeasons      = $data['allSeasons'] ?? [];
$parentCandidates = $data['parentCandidates'] ?? [];
$preselectedCompetitionId  = $data['preselectedCompetitionId'] ?? null;
$preselectedParentEditionId = $data['preselectedParentEditionId'] ?? null;

$editionCodeOrId = !empty($edition->code) ? htmlspecialchars($edition->code) : (isset($edition->id) ? (int)$edition->id : null);
$compCodeOrId    = !empty($edition->competition_code) ? htmlspecialchars($edition->competition_code) : (!empty($edition->competition_id) ? (int)$edition->competition_id : null);

// is_container : édition chapeau qui regroupe plusieurs sous-tournois (ex: Roland Garros 2024)
$isContainer = !empty($edition->is_container);

$backUrl = !empty($compCodeOrId)
    ? URLROOT . '/sport/competition/' . $compCodeOrId
    : URLROOT . '/sport/competition-editions';

$cancelUrl = $editionCodeOrId
    ? URLROOT . '/sport/competition-edition/' . $editionCodeOrId
    : $backUrl;

$formConfig = [
    'mode'           => $data['mode'] ?? 'view',
    'item'           => $edition,
    'icon'           => $isContainer ? 'mif-apps' : 'mif-calendar',
    'maxWidth'       => '1000px',
    'viewTitle'      => 'Fiche de l\'édition : ' . htmlspecialchars($edition->name ?? ''),
    'editTitle'      => $data['txt']['COMPETITION_EDITION_EDIT_TITLE'] ?? 'COMPETITION_EDITION_EDIT_TITLE',
    'addTitle'       => $data['txt']['COMPETITION_EDITION_ADD_TITLE'] ?? 'COMPETITION_EDITION_ADD_TITLE',
    'backUrl'        => $backUrl,
    'editUrl'        => $editionCodeOrId ? URLROOT . '/sport/competition-edition/edit/' . $editionCodeOrId : null,
    'cancelUrl'      => $cancelUrl,
    'formAction'     => URLROOT . '/sport/competition-edition' . (($data['mode'] === 'edit' && $editionCodeOrId) ? '/edit/' . $editionCodeOrId : ''),
    'viewAvatarIcon' => $isContainer ? 'mif-apps' : 'mif-calendar',

    // Contenu spécifique du mode View (Consultation pure)
    'viewContent' => function($item, $data) use ($phases, $entries, $subEditions, $isContainer, $compCodeOrId) { ?>
        <?php
        $date = fn($value) => !empty($value) ? date('d/m/Y', strtotime($value)) : '';
        $categoryKey   = $item->category_text_code ?? '';
        $categoryLabel = $data['txt'][$categoryKey] ?? $categoryKey;
        $infoRows = [
            ['icon' => 'mif-trophy', 'label' => $data['txt']['COMPETITION_EDITION_COMPETITION'] ?? 'COMPETITION_EDITION_COMPETITION', 'value' => $item->competition_name ?? '', 'url' => URLROOT . '/sport/competition/' . $compCodeOrId],
            ['icon' => 'mif-calendar', 'label' => $data['txt']['COMPETITION_EDITION_SEASON'] ?? 'COMPETITION_EDITION_SEASON', 'value' => $item->season_name ?? ''],
            ['icon' => 'mif-tag', 'label' => $data['txt']['TEAM_CATEGORY'] ?? 'TEAM_CATEGORY', 'value' => $categoryLabel],
            ['icon' => 'mif-apps', 'label' => $data['txt']['COMPETITION_EDITION_PARENT'] ?? 'COMPETITION_EDITION_PARENT', 'value' => $item->parent_edition_name ?? '', 'url' => !empty($item->parent_edition_id) ? URLROOT . '/sport/competition-edition/' . (int)$item->parent_edition_id : null],
            ['icon' => 'mif-list-numbered', 'label' => $data['txt']['COMPETITION_EDITION_NUMBER'] ?? 'COMPETITION_EDITION_NUMBER', 'value' => !empty($item->edition_number) ? (int)$item->edition_number : ''],
            ['icon' => 'mif-event-available', 'label' => $data['txt']['COMPETITION_EDITION_DATE_START'] ?? 'COMPETITION_EDITION_DATE_START', 'value' => $date($item->date_start)],
            ['icon' => 'mif-event-busy', 'label' => $data['txt']['COMPETITION_EDITION_DATE_END'] ?? 'COMPETITION_EDITION_DATE_END', 'value' => $date($item->date_end)],
        ];
        if ($isContainer) {
            $infoRows[] = ['icon' => 'mif-apps', 'label' => $data['txt']['COMPETITION_EDITION_SUB_TOURNAMENTS'] ?? 'COMPETITION_EDITION_SUB_TOURNAMENTS', 'value' => count($subEditions)];
        } else {
            $infoRows[] = ['icon' => 'mif-layers', 'label' => $data['txt']['COMPETITION_EDITION_PHASES'] ?? 'COMPETITION_EDITION_PHASES', 'value' => count($phases)];
            $infoRows[] = ['icon' => 'mif-groups', 'label' => $data['txt']['COMPETITION_EDITION_ENTRIES'] ?? 'COMPETITION_EDITION_ENTRIES', 'value' => count($entries)];
        }
        $infoSummary = [$item->season_name ?? '', $categoryLabel, $date($item->date_start), $date($item->date_end)];
        require 'module/system/view/common/info_block.php';
        ?>

        <?php if ($isContainer): ?>
        <!-- ===== ÉDITION CONTENEUR : afficher les sous-tournois ===== -->
        <div class="mt-4">
            <div class="d-flex flex-justify-between flex-align-center mb-2">
                <h5 class="text-bold mb-0" style="font-size: 15px; color: #1e293b;">
                    <span class="mif-apps mr-1"></span> <?php echo $data['txt']['COMPETITION_EDITION_SUB_TOURNAMENTS'] ?? 'COMPETITION_EDITION_SUB_TOURNAMENTS'; ?>
                </h5>
                <?php if (!empty($data['isAdmin']) && !empty($item)): ?>
                    <a href="<?php echo URLROOT; ?>/sport/competition-edition/tournaments/<?php echo (int)$item->id; ?>" class="button small success">
                        <span class="mif-plus mr-1"></span> <?php echo $data['txt']['COMPETITION_EDITION_NEW_SUB_TOURNAMENT'] ?? 'COMPETITION_EDITION_NEW_SUB_TOURNAMENT'; ?>
                    </a>
                <?php endif; ?>
            </div>

            <?php if (!empty($subEditions)): ?>
                <div class="row" style="gap: 0;">
                    <?php foreach ($subEditions as $sub):
                        // Nom sans celui de l'édition parente, déjà dans le titre ; catégorie en dessous si elle n'y figure pas
                        $subLabel    = \Module\Sport\Model\CompetitionEdition::shortName($sub['name'], $item->name);
                        $subCategory = $data['txt'][$sub['category_text_code'] ?? ''] ?? '';
                    ?>
                        <div class="cell-md-6 mb-3">
                            <div class="p-3 border bd-default border-radius-4 bg-white d-flex flex-align-center flex-justify-between" style="min-height: 72px;">
                                <div>
                                    <a href="<?php echo URLROOT; ?>/sport/competition-edition/<?php echo htmlspecialchars($sub['code'] ?? $sub['id']); ?>" class="text-bold d-block" style="font-size: 15px;">
                                        <?php echo htmlspecialchars($subLabel); ?>
                                    </a>
                                    <?php if ($subCategory !== '' && !str_contains($subLabel, $subCategory)): ?>
                                        <small class="text-muted d-block"><?php echo htmlspecialchars($subCategory); ?></small>
                                    <?php endif; ?>
                                    <?php if (!empty($sub['date_start']) || !empty($sub['date_end'])): ?>
                                        <small class="text-muted">
                                            <?php echo !empty($sub['date_start']) ? date('d/m/Y', strtotime($sub['date_start'])) : '?'; ?>
                                            →
                                            <?php echo !empty($sub['date_end']) ? date('d/m/Y', strtotime($sub['date_end'])) : '?'; ?>
                                        </small>
                                    <?php endif; ?>
                                </div>
                                <?php if (!empty($data['isAdmin'])): ?>
                                    <a href="<?php echo URLROOT; ?>/sport/competition-edition/edit/<?php echo htmlspecialchars($sub['code'] ?? $sub['id']); ?>" class="button flat-button small ml-2" title="Modifier">
                                        <span class="mif-pencil"></span>
                                    </a>
                                <?php endif; ?>
                            </div>
                        </div>
                    <?php endforeach; ?>
                </div>
            <?php else: ?>
                <div class="remark info mb-0">
                    Aucun tournoi défini pour cet événement. Cliquez sur « Nouveau tournoi » pour en ajouter.
                </div>
            <?php endif; ?>
        </div>

        <?php else: ?>
        <!-- ===== ÉDITION AUTONOME : afficher phases + inscriptions ===== -->

        <!-- Phases -->
        <div class="mt-4">
            <div class="d-flex flex-justify-between flex-align-center mb-2">
                <h5 class="text-bold mb-0" style="font-size: 15px; color: #1e293b;">
                    <span class="mif-layers mr-1"></span> <?php echo $data['txt']['COMPETITION_EDITION_PHASES'] ?? 'COMPETITION_EDITION_PHASES'; ?>
                </h5>
                <?php if (!empty($data['isAdmin']) && !empty($item)): ?>
                    <a href="<?php echo URLROOT; ?>/sport/competition-phase?edition_id=<?php echo (int)$item->id; ?>" class="button small success">
                        <span class="mif-plus mr-1"></span> Nouvelle phase
                    </a>
                <?php endif; ?>
            </div>

            <?php if (!empty($phases)): ?>
                <table class="table striped compact w-100" style="border: 1px solid #e2e8f0;">
                    <thead>
                        <tr>
                            <th style="width: 40px;">#</th>
                            <th><?php echo $data['txt']['COMPETITION_PHASE_NAME'] ?? 'COMPETITION_PHASE_NAME'; ?></th>
                            <th><?php echo $data['txt']['COMPETITION_PHASE_TYPE'] ?? 'COMPETITION_PHASE_TYPE'; ?></th>
                            <th class="text-center">Groupes</th>
                            <th class="text-center">Tours</th>
                            <th><?php echo $data['txt']['COMPETITION_EDITION_DATE_START'] ?? 'COMPETITION_EDITION_DATE_START'; ?></th>
                            <th><?php echo $data['txt']['COMPETITION_EDITION_DATE_END'] ?? 'COMPETITION_EDITION_DATE_END'; ?></th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach ($phases as $ph): ?>
                            <tr>
                                <td><?php echo (int)$ph['phase_order']; ?></td>
                                <td>
                                    <a href="<?php echo URLROOT; ?>/sport/competition-phase/<?php echo (int)$ph['id']; ?>" class="text-bold">
                                        <?php echo htmlspecialchars($ph['name']); ?>
                                    </a>
                                </td>
                                <td>
                                    <?php $typeLabels = ['league'=>'Championnat','cup'=>'Élimination','tournament'=>'Tournoi','ranking'=>'Classement']; ?>
                                    <span class="badge inline bg-dark fg-white">
                                        <?php echo htmlspecialchars($typeLabels[$ph['phase_type'] ?? ''] ?? $ph['phase_type']); ?>
                                    </span>
                                </td>
                                <td class="text-center"><?php echo (int)($ph['groups_count'] ?? 0); ?></td>
                                <td class="text-center"><?php echo (int)($ph['rounds_count'] ?? 0); ?></td>
                                <td><?php echo !empty($ph['date_start']) ? date('d/m/Y', strtotime($ph['date_start'])) : '—'; ?></td>
                                <td><?php echo !empty($ph['date_end'])   ? date('d/m/Y', strtotime($ph['date_end']))   : '—'; ?></td>
                            </tr>
                        <?php endforeach; ?>
                    </tbody>
                </table>
            <?php else: ?>
                <div class="remark info mb-0">
                    Aucune phase définie pour cette édition pour le moment.
                </div>
            <?php endif; ?>
        </div>

        <!-- Équipes inscrites -->
        <div class="mt-4">
            <div class="d-flex flex-justify-between flex-align-center mb-2">
                <h5 class="text-bold mb-0" style="font-size: 15px; color: #1e293b;">
                    <span class="mif-groups mr-1"></span> <?php echo $data['txt']['COMPETITION_EDITION_ENTRIES'] ?? 'COMPETITION_EDITION_ENTRIES'; ?>
                </h5>
                <?php if (!empty($data['isAdmin']) && !empty($item)): ?>
                    <a href="<?php echo URLROOT; ?>/sport/competition-entry/<?php echo (int)$item->id; ?>" class="button small success">
                        <span class="mif-plus mr-1"></span> Gérer les inscriptions
                    </a>
                <?php endif; ?>
            </div>

            <?php if (!empty($entries)): ?>
                <table class="table striped compact w-100" style="border: 1px solid #e2e8f0;">
                    <thead>
                        <tr>
                            <th style="width: 40px;">#</th>
                            <th><?php echo $data['txt']['COMPETITION_ENTRY_TEAM'] ?? 'COMPETITION_ENTRY_TEAM'; ?></th>
                            <th><?php echo $data['txt']['COMPETITION_ENTRY_GROUP'] ?? 'COMPETITION_ENTRY_GROUP'; ?></th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach ($entries as $e): ?>
                            <tr>
                                <td><?php echo !empty($e['entry_order']) ? (int)$e['entry_order'] : '—'; ?></td>
                                <td class="text-bold"><?php echo htmlspecialchars($e['team_name'] ?? ''); ?></td>
                                <td><?php echo !empty($e['group_name']) ? htmlspecialchars($e['group_name']) : '—'; ?></td>
                            </tr>
                        <?php endforeach; ?>
                    </tbody>
                </table>
            <?php else: ?>
                <div class="remark info mb-0">
                    Aucune équipe inscrite pour cette édition pour le moment.
                </div>
            <?php endif; ?>
        </div>
        <?php endif; ?>
    <?php },

    // Contenu spécifique du mode Edit / Add (Formulaire interactif)
    'formContent' => function($item, $data, $mode) use ($allCompetitions, $allSeasons, $parentCandidates, $preselectedCompetitionId, $preselectedParentEditionId) { ?>
        <div class="row">
            <div class="cell-md-8">
                <!-- Compétition parente -->
                <div class="form-group mb-3">
                    <label class="text-bold"><?php echo $data['txt']['COMPETITION_EDITION_COMPETITION'] ?? 'COMPETITION_EDITION_COMPETITION'; ?> <span class="fg-red">*</span></label>
                    <select name="competition_id" data-role="select" required>
                        <option value="">-- Choisir une compétition --</option>
                        <?php foreach ($allCompetitions as $c): ?>
                            <option value="<?php echo (int)$c['id']; ?>"
                                data-name="<?php echo htmlspecialchars($c['short_name'] ?: $c['name']); ?>" data-code="<?php echo htmlspecialchars($c['acronym'] ?: $c['code']); ?>"
                                <?php $selectedComp = $item->competition_id ?? $preselectedCompetitionId ?? 0; echo ($selectedComp == $c['id']) ? 'selected' : ''; ?>>
                                <?php echo htmlspecialchars($c['name']); ?> (<?php echo htmlspecialchars($c['sport_name'] ?? ''); ?>)
                            </option>
                        <?php endforeach; ?>
                    </select>
                </div>

                <!-- Type d'édition : autonome ou conteneur multi-tournois -->
                <div class="form-group mb-3">
                    <label class="text-bold"><?php echo $data['txt']['COMPETITION_EDITION_TYPE'] ?? 'COMPETITION_EDITION_TYPE'; ?></label>
                    <div class="d-flex flex-wrap" style="gap: 12px; margin-top: 6px;">
                        <label class="d-flex flex-align-center" style="cursor: pointer; gap: 8px;">
                            <input type="radio" name="is_container" value="0" data-role="radio"
                                <?php echo empty($item->is_container) ? 'checked' : ''; ?>>
                            <span>
                                <span class="mif-calendar mr-1"></span>
                                <strong><?php echo $data['txt']['COMPETITION_EDITION_TYPE_SINGLE'] ?? 'COMPETITION_EDITION_TYPE_SINGLE'; ?></strong>
                                <small class="d-block text-muted" style="font-weight:normal;">Ex: Top 14 2024-2025, Ligue 1 2024-2025</small>
                            </span>
                        </label>
                        <label class="d-flex flex-align-center" style="cursor: pointer; gap: 8px;">
                            <input type="radio" name="is_container" value="1" data-role="radio"
                                <?php echo !empty($item->is_container) ? 'checked' : ''; ?>>
                            <span>
                                <span class="mif-apps mr-1" style="color:#7c3aed;"></span>
                                <strong><?php echo $data['txt']['COMPETITION_EDITION_TYPE_CONTAINER'] ?? 'COMPETITION_EDITION_TYPE_CONTAINER'; ?></strong>
                                <small class="d-block text-muted" style="font-weight:normal;">Ex: Roland Garros 2024 → Simple H, Simple F, Double...</small>
                            </span>
                        </label>
                    </div>
                </div>

                <!-- Sous-édition de (édition parente) -->
                <?php if (!empty($parentCandidates)): ?>
                <div class="form-group mb-3">
                    <label class="text-bold"><?php echo $data['txt']['COMPETITION_EDITION_PARENT'] ?? 'COMPETITION_EDITION_PARENT'; ?></label>
                    <select name="parent_edition_id" data-role="select">
                        <option value="">-- Édition principale (aucune) --</option>
                        <?php foreach ($parentCandidates as $pe): ?>
                            <option value="<?php echo (int)$pe['id']; ?>" data-name="<?php echo htmlspecialchars($pe['name']); ?>" data-code="<?php echo htmlspecialchars($pe['code']); ?>" data-season="<?php echo htmlspecialchars($pe['season_name'] ?? '—'); ?>"
                                <?php echo (isset($item->parent_edition_id) && $item->parent_edition_id == $pe['id']) ? 'selected' : ((!isset($item->parent_edition_id) && $preselectedParentEditionId == $pe['id']) ? 'selected' : ''); ?>>
                                <?php echo htmlspecialchars($pe['name']); ?>
                            </option>
                        <?php endforeach; ?>
                    </select>
                    <small class="text-muted d-block mt-1">Uniquement si ce tournoi fait partie d'un événement multi-tournois (ex: Simple Hommes dans Roland Garros).</small>
                </div>
                <?php endif; ?>

                <!-- Pré-sélection parent depuis GET (création depuis fiche édition conteneur) -->
                <?php if (!empty($_GET['parent_edition_id']) && empty($parentCandidates)): ?>
                    <input type="hidden" name="parent_edition_id" value="<?php echo (int)$_GET['parent_edition_id']; ?>">
                <?php endif; ?>

                <!-- Catégorie : masquée pour un événement multi-tournois, ce sont ses tournois qui en ont une -->
                <div class="form-group mb-3" id="edition-category"<?php echo !empty($item->is_container) ? ' style="display: none;"' : ''; ?>>
                    <label class="text-bold"><?php echo $data['txt']['TEAM_CATEGORY'] ?? 'TEAM_CATEGORY'; ?></label>
                    <select name="category_id" data-role="select">
                        <?php echo \Module\Sport\Model\Category::options($data['categories'] ?? [], $item->category_id ?? null, $data['txt']); ?>
                    </select>
                </div>
                <script>
                    document.querySelectorAll('input[name="is_container"]').forEach(function (radio) {
                        radio.addEventListener('change', function () {
                            const container = document.querySelector('input[name="is_container"]:checked').value === '1';
                            document.getElementById('edition-category').style.display = container ? 'none' : '';
                        });
                    });
                </script>

                <div class="row mb-3">
                    <div class="cell-md-6">
                        <label class="text-bold"><?php echo $data['txt']['COMPETITION_EDITION_SEASON'] ?? 'COMPETITION_EDITION_SEASON'; ?></label>
                        <!-- Tournoi d'une édition parente : saison de celle-ci, non modifiable -->
                        <div id="edition-season-parent" class="py-2" style="display: none;">
                            <strong></strong>
                            <small class="text-muted d-block"><?php echo htmlspecialchars($data['txt']['COMPETITION_EDITION_SEASON_PARENT'] ?? 'COMPETITION_EDITION_SEASON_PARENT'); ?></small>
                        </div>
                        <div id="edition-season">
                        <select name="season_id" data-role="select">
                            <option value="">-- Aucune --</option>
                            <?php foreach ($allSeasons as $s): ?>
                                <option value="<?php echo (int)$s['id']; ?>" data-code="<?php echo htmlspecialchars($s['code']); ?>"
                                    <?php echo (isset($item->season_id) && $item->season_id == $s['id']) ? 'selected' : ''; ?>>
                                    <?php echo htmlspecialchars($s['name']); ?>
                                </option>
                            <?php endforeach; ?>
                        </select>
                        </div>
                    </div>
                    <div class="cell-md-6">
                        <label class="text-bold"><?php echo $data['txt']['COMPETITION_EDITION_NUMBER'] ?? 'COMPETITION_EDITION_NUMBER'; ?></label>
                        <input type="number" name="edition_number" data-role="input" min="1"
                               value="<?php echo htmlspecialchars($item->edition_number ?? ''); ?>"
                               placeholder="ex: 1, 33...">
                    </div>
                </div>

                <!-- Code -->
                <div class="form-group mb-3">
                    <label class="text-bold"><?php echo $data['txt']['COMPETITION_EDITION_CODE'] ?? 'COMPETITION_EDITION_CODE'; ?> <span class="fg-red">*</span></label>
                    <input type="text" name="code" data-role="input" required pattern="[a-z0-9_-]+" placeholder="ex: roland-garros-2024, rg-2024-simple-h"
                           value="<?php echo htmlspecialchars($item->code ?? ''); ?>" <?php echo ($mode === 'edit') ? 'readonly' : ''; ?>>
                    <?php if ($mode === 'edit'): ?>
                        <small class="fg-gray d-block mt-1"><span class="mif-lock mr-1"></span> Le code ne peut plus être modifié.</small>
                    <?php else: ?>
                        <small class="text-muted d-block mt-1">Identifiant unique (lettres minuscules, chiffres, tirets).</small>
                    <?php endif; ?>
                </div>

                <!-- Nom -->
                <div class="form-group mb-3">
                    <label class="text-bold"><?php echo $data['txt']['COMPETITION_EDITION_NAME'] ?? 'COMPETITION_EDITION_NAME'; ?> <span class="fg-red">*</span></label>
                    <input type="text" name="name" data-role="input" required placeholder="ex: Roland Garros 2024 / Simple Hommes 2024"
                           value="<?php echo htmlspecialchars($item->name ?? ''); ?>">
                </div>

                <?php if ($mode === 'add'): ?>
                <script>
                    // Nom et code proposés d'après les choix du formulaire, tant qu'ils ne sont pas saisis à la main
                    (function () {
                        const form = document.getElementById('entity-form-main');
                        const field = function (name) { return form.elements[name]; };
                        const chosen = function (name) {
                            const option = field(name) && field(name).selectedOptions ? field(name).selectedOptions[0] : null;
                            return option && option.value ? option : null;
                        };
                        const slug = function (text) {
                            return text.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().replace(/[^a-z0-9_]+/g, '-').replace(/^-|-$/g, '');
                        };
                        const manual = {};
                        const fill = function () {
                            const parent = chosen('parent_edition_id');
                            const base = parent || chosen('competition_id');
                            if (!base) return;
                            const season = parent ? null : chosen('season_id');
                            const category = field('is_container').value === '1' ? null : chosen('category_id');
                            const details = [season && season.dataset.code, category && category.textContent.trim()].filter(Boolean);
                            if (!manual.name) field('name').value = [base.dataset.name].concat(details).join(' ').slice(0, 150);
                            if (!manual.code) field('code').value = [base.dataset.code].concat(details).map(slug).join('-').slice(0, 50);
                        };
                        ['name', 'code'].forEach(function (name) {
                            field(name).addEventListener('input', function () { manual[name] = this.value !== ''; });
                        });
                        form.addEventListener('change', function (event) {
                            if (!['name', 'code'].includes(event.target.name)) fill();
                        });
                        fill();
                    })();
                </script>
                <?php endif; ?>

                <script>
                    (function () {
                        const parent = document.querySelector('select[name="parent_edition_id"]');
                        if (!parent) return;
                        const update = function () {
                            const option = parent.selectedOptions[0];
                            const locked = !!(option && option.value);
                            const text = document.getElementById('edition-season-parent');
                            text.firstElementChild.textContent = locked ? option.dataset.season : '';
                            text.style.display = locked ? '' : 'none';
                            document.getElementById('edition-season').style.display = locked ? 'none' : '';
                        };
                        parent.addEventListener('change', update);
                        update();
                    })();
                </script>

                <?php if (!empty($item->dates_from_matches)): ?>
                <div class="mb-3">
                    <strong><?php echo htmlspecialchars($data['txt']['COMPETITION_EDITION_DATE_START'] ?? 'COMPETITION_EDITION_DATE_START'); ?> :</strong> <?php echo date('d/m/Y', strtotime($item->date_start)); ?>
                    <strong class="ml-4"><?php echo htmlspecialchars($data['txt']['COMPETITION_EDITION_DATE_END'] ?? 'COMPETITION_EDITION_DATE_END'); ?> :</strong> <?php echo date('d/m/Y', strtotime($item->date_end)); ?>
                    <small class="text-muted d-block mt-1"><?php echo htmlspecialchars($data['txt']['COMPETITION_EDITION_DATES_MATCHES'] ?? 'COMPETITION_EDITION_DATES_MATCHES'); ?></small>
                </div>
                <?php else: ?>
                <div class="row mb-3">
                    <div class="cell-md-6">
                        <label class="text-bold"><?php echo $data['txt']['COMPETITION_EDITION_DATE_START'] ?? 'COMPETITION_EDITION_DATE_START'; ?></label>
                        <input type="date" name="date_start" data-role="input"
                               value="<?php echo htmlspecialchars($item->date_start ?? ''); ?>">
                    </div>
                    <div class="cell-md-6">
                        <label class="text-bold"><?php echo $data['txt']['COMPETITION_EDITION_DATE_END'] ?? 'COMPETITION_EDITION_DATE_END'; ?></label>
                        <input type="date" name="date_end" data-role="input"
                               value="<?php echo htmlspecialchars($item->date_end ?? ''); ?>">
                    </div>
                </div>
                <small class="text-muted d-block mb-3"><?php echo htmlspecialchars($data['txt']['COMPETITION_EDITION_DATES_PLANNED'] ?? 'COMPETITION_EDITION_DATES_PLANNED'); ?></small>
                <?php endif; ?>
            </div>

            <!-- Colonne latérale : Statut -->
            <div class="cell-md-4">
                <!-- Statut (création et modification) -->
                <div class="p-3 mb-3 border bd-default border-radius-4 bg-white">
                    <label class="text-bold mb-2 d-block"><?php echo $data['txt']['COMPETITION_EDITION_STATUS'] ?? 'COMPETITION_EDITION_STATUS'; ?></label>
                    <select name="status_id" data-role="select">
                        <?php echo \Core\Status::options($item->status_id ?? null, $data['txt']); ?>
                    </select>
                </div>

                <!-- Aide contextuelle -->
                <div class="p-3 border bd-default border-radius-4" style="background: #faf5ff;">
                    <h6 class="text-bold mb-2" style="color: #7c3aed; font-size: 13px;">
                        <span class="mif-help mr-1"></span> Aide — Types d'éditions
                    </h6>
                    <p class="mb-2" style="font-size: 12px; color: #374151;">
                        <strong>Édition simple :</strong> une compétition directe avec ses phases, ses poules et ses matchs.
                        <em>Exemples : Top 14 2024-2025, Ligue 1 2024-2025.</em>
                    </p>
                    <p class="mb-0" style="font-size: 12px; color: #374151;">
                        <strong>Multi-tournois :</strong> un événement chapeau qui regroupe plusieurs tournois distincts.
                        <em>Exemples : Roland Garros 2024 (Simple H, Simple F, Double...), Jeux Olympiques Paris 2024.</em>
                    </p>
                </div>
            </div>
        </div>
    <?php }
];

require 'module/system/view/common/entity_template.php';
