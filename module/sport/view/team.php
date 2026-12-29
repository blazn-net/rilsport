<?php
/**
 * Vue : Équipe (Consultation View & Formulaire Add/Edit)
 * Utilise le template parent universel entity_template.php
 */

$team        = $data['team'] ?? null;
$allSections = $data['allSections'] ?? [];

$clubColor = (!empty($team->club_primary_color) && strtolower($team->club_primary_color) !== '#ffffff' && strtolower($team->club_primary_color) !== '#fff')
    ? htmlspecialchars($team->club_primary_color) : '#0072c6';

$avatarHtml = '<div style="width: 52px; height: 52px; min-width: 52px; border-radius: 50%; display: flex; align-items: center; justify-content: center; background: ' . $clubColor . '; color: #fff; box-shadow: 0 2px 5px rgba(0,0,0,0.15); border: 2px solid #fff;">'
            . '<span class="mif-groups mif-2x"></span></div>';

$formConfig = [
    'mode'           => $data['mode'] ?? 'view',
    'item'           => $team,
    'icon'           => 'mif-groups',
    'viewTitle'      => 'Fiche de l\'équipe : ' . htmlspecialchars($team->name ?? ''),
    'editTitle'      => $data['txt']['SPORT_EDIT_TEAM_TITLE'] ?? 'SPORT_EDIT_TEAM_TITLE',
    'addTitle'       => $data['txt']['SPORT_ADD_TEAM_TITLE'] ?? 'SPORT_ADD_TEAM_TITLE',
    'backUrl'        => URLROOT . '/sport/teams',
    'editUrl'        => !empty($team->code) ? URLROOT . '/sport/team/edit/' . htmlspecialchars($team->code) : (isset($team->id) ? URLROOT . '/sport/team/edit/' . (int)$team->id : null),
    'cancelUrl'      => !empty($team->code) ? URLROOT . '/sport/team/' . htmlspecialchars($team->code) : (isset($team->id) ? URLROOT . '/sport/team/' . (int)$team->id : URLROOT . '/sport/teams'),
    'formAction'     => URLROOT . '/sport/team' . (($data['mode'] === 'edit' && !empty($team->code)) ? '/' . htmlspecialchars($team->code) : (isset($team->id) && $data['mode'] === 'edit' ? '/' . (int)$team->id : '')),
    'viewAvatarHtml' => $avatarHtml,

    // Contenu spécifique du mode View (Consultation pure)
    'viewContent' => function($item, $data) { 
        $genderKey     = ['F' => 'TEAM_GENDER_F', 'MIXED' => 'TEAM_GENDER_MIXED'][$item->gender ?? ''] ?? 'TEAM_GENDER_M';
        $genderLabel   = $data['txt'][$genderKey] ?? $genderKey;
        $categoryKey   = $item->category_text_code ?? '';
        $categoryLabel = $data['txt'][$categoryKey] ?? $categoryKey;
        $clubPlace     = implode(', ', array_filter([$item->club_city ?? '', $item->club_country ?? '']));
    ?>
        <?php
        $infoRows = [
            ['icon' => 'mif-security', 'label' => $data['txt']['TEAM_CLUB'] ?? 'TEAM_CLUB', 'value' => ($item->club_name ?? '') . ($clubPlace !== '' ? ' (' . $clubPlace . ')' : ''), 'url' => URLROOT . '/sport/club/' . ($item->club_code ?? $item->club_id ?? '')],
            ['icon' => !empty($item->sport_icon) ? $item->sport_icon : 'mif-trophy', 'label' => $data['txt']['TEAM_SPORT'] ?? 'TEAM_SPORT', 'value' => $item->sport_name ?? ''],
            ['icon' => 'mif-organization', 'label' => $data['txt']['TEAM_SECTION'] ?? 'TEAM_SECTION', 'value' => $item->section_name ?? ''],
            ['icon' => 'mif-tag', 'label' => $data['txt']['TEAM_CATEGORY'] ?? 'TEAM_CATEGORY', 'value' => $categoryLabel],
            ['icon' => 'mif-person', 'label' => $data['txt']['TEAM_GENDER'] ?? 'TEAM_GENDER', 'value' => $genderLabel],
            ['icon' => 'mif-layers', 'label' => $data['txt']['TEAM_LEVEL'] ?? 'TEAM_LEVEL', 'value' => $item->level ?? ''],
        ];
        $infoSummary = [$item->club_name ?? '', $categoryLabel, $genderLabel];
        require 'module/system/view/common/info_block.php';
        ?>
    <?php },

    // Contenu spécifique du mode Edit / Add (Formulaire interactif)
    'formContent' => function($item, $data, $mode) use ($allSections) { ?>
        <!-- Choix de la Section rattachée (Club + Sport) -->
        <div class="form-group mb-3">
            <label class="text-bold"><?php echo $data['txt']['TEAM_SECTION'] ?? 'TEAM_SECTION'; ?> <span class="fg-red">*</span></label>
            <select name="section_id" data-role="select" required>
                <option value="">-- Choisir la section (Club & Sport) --</option>
                <?php foreach ($allSections as $sec): ?>
                    <option value="<?php echo htmlspecialchars($sec['id']); ?>" <?php echo ($item && (int)$item->section_id === (int)$sec['id']) ? 'selected' : ''; ?>>
                        <?php echo htmlspecialchars($sec['club_name']); ?> — <?php echo htmlspecialchars($sec['sport_name']); ?> (<?php echo htmlspecialchars($sec['section_name']); ?>)
                    </option>
                <?php endforeach; ?>
            </select>
            <small class="text-muted d-block mt-1">L'équipe est directement liée à la section sportive du club concerné.</small>
        </div>

        <div class="row mb-3">
            <!-- Code unique -->
            <div class="cell-sm-6">
                <label class="text-bold"><?php echo $data['txt']['TEAM_CODE'] ?? 'TEAM_CODE'; ?> <span class="fg-red">*</span></label>
                <input type="text" name="code" data-role="input" required pattern="[a-z0-9_-]+" placeholder="ex: psg-foot-pro, asr-rugby-1"
                       value="<?php echo htmlspecialchars($item->code ?? ''); ?>" <?php echo ($mode === 'edit') ? 'readonly' : ''; ?>>
                <?php if ($mode === 'edit'): ?>
                    <small class="fg-gray d-block mt-1"><span class="mif-lock mr-1"></span> Le code ne peut plus être modifié.</small>
                <?php else: ?>
                    <small class="text-muted d-block mt-1">Minuscules, chiffres et tirets uniquement.</small>
                <?php endif; ?>
            </div>

            <!-- Nom de l'équipe -->
            <div class="cell-sm-6">
                <label class="text-bold"><?php echo $data['txt']['TEAM_NAME'] ?? 'TEAM_NAME'; ?> <span class="fg-red">*</span></label>
                <input type="text" name="name" data-role="input" required placeholder="ex: Équipe Première Pro, U19 Masculin"
                       value="<?php echo htmlspecialchars($item->name ?? ''); ?>">
            </div>
        </div>

        <div class="row mb-3">
            <!-- Nom court -->
            <div class="cell-sm-6">
                <label class="text-bold"><?php echo $data['txt']['TEAM_SHORT_NAME'] ?? 'TEAM_SHORT_NAME'; ?></label>
                <input type="text" name="short_name" data-role="input" placeholder="ex: Équipe 1, PSG Pro"
                       value="<?php echo htmlspecialchars($item->short_name ?? ''); ?>">
            </div>

            <!-- Genre -->
            <div class="cell-sm-6">
                <label class="text-bold"><?php echo $data['txt']['TEAM_GENDER'] ?? 'TEAM_GENDER'; ?></label>
                <select name="gender" data-role="select">
                    <option value="M" <?php echo ($item && $item->gender === 'M') ? 'selected' : ''; ?>>Masculin</option>
                    <option value="F" <?php echo ($item && $item->gender === 'F') ? 'selected' : ''; ?>>Féminin</option>
                    <option value="MIXED" <?php echo ($item && $item->gender === 'MIXED') ? 'selected' : ''; ?>>Mixte</option>
                </select>
            </div>
        </div>

        <div class="row mb-3">
            <!-- Catégorie -->
            <div class="cell-sm-6">
                <label class="text-bold"><?php echo $data['txt']['TEAM_CATEGORY'] ?? 'TEAM_CATEGORY'; ?> <span class="fg-red">*</span></label>
                <select name="category_id" data-role="select" required>
                    <?php echo \Module\Sport\Model\Category::options($data['categories'] ?? [], $item->category_id ?? null, $data['txt']); ?>
                </select>
            </div>

            <!-- Niveau / Rang -->
            <div class="cell-sm-6">
                <label class="text-bold"><?php echo $data['txt']['TEAM_LEVEL'] ?? 'TEAM_LEVEL'; ?></label>
                <input type="text" name="level" data-role="input" placeholder="Professionnel, National, Régional..."
                       value="<?php echo htmlspecialchars($item->level ?? 'National'); ?>">
            </div>
        </div>

        <!-- Statut (création et modification) -->
        <div class="form-group mb-3">
            <label class="text-bold"><?php echo $data['txt']['TEAM_STATUS'] ?? 'TEAM_STATUS'; ?></label>
            <select name="status_id" data-role="select">
                <?php echo \Core\Status::options($item->status_id ?? null, $data['txt']); ?>
            </select>
        </div>
    <?php }
];

require 'module/system/view/common/entity_template.php';
