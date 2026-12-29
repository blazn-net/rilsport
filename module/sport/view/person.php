<?php
/**
 * Vue : Personne (Consultation View & Formulaire Add/Edit)
 * Utilise le template parent universel entity_template.php
 */

$person   = $data['person'] ?? null;
$fullName = trim(($person->first_name ?? '') . ' ' . ($person->last_name ?? ''));
$roles    = $data['roles'] ?? [];

$formConfig = [
    'mode'           => $data['mode'] ?? 'view',
    'item'           => $person,
    'icon'           => 'mif-contacts',
    'viewTitle'      => 'Fiche de la personne : ' . htmlspecialchars($fullName),
    'editTitle'      => $data['txt']['SPORT_EDIT_PERSON_TITLE'] ?? 'SPORT_EDIT_PERSON_TITLE',
    'addTitle'       => $data['txt']['SPORT_ADD_PERSON_TITLE'] ?? 'SPORT_ADD_PERSON_TITLE',
    'backUrl'        => URLROOT . '/sport/persons',
    'editUrl'        => !empty($person->code) ? URLROOT . '/sport/person/edit/' . htmlspecialchars($person->code) : (isset($person->id) ? URLROOT . '/sport/person/edit/' . (int)$person->id : null),
    'cancelUrl'      => !empty($person->code) ? URLROOT . '/sport/person/' . htmlspecialchars($person->code) : (isset($person->id) ? URLROOT . '/sport/person/' . (int)$person->id : URLROOT . '/sport/persons'),
    'formAction'     => URLROOT . '/sport/person' . (($data['mode'] === 'edit' && !empty($person->code)) ? '/' . htmlspecialchars($person->code) : (isset($person->id) && $data['mode'] === 'edit' ? '/' . (int)$person->id : '')),
    'viewAvatarIcon' => 'mif-person',

    // Contenu spécifique du mode View (Consultation pure)
    'viewContent' => function($item, $data) { 
        $roleName  = !empty($item->role_name) ? $item->role_name : ($item->role_code ?? 'Joueur');
        $genderKey = ['M' => 'SPORT_PERSON_GENDER_M', 'F' => 'SPORT_PERSON_GENDER_F'][$item->gender ?? ''] ?? '';
        $country   = !empty($item->nationality) ? ($item->country_name ?? $item->nationality) : '';
    ?>
        <?php
        $infoRows = [
            ['icon' => 'mif-person-card', 'label' => $data['txt']['SPORT_PERSON_ROLE'] ?? 'SPORT_PERSON_ROLE', 'value' => $roleName],
            ['icon' => 'mif-person', 'label' => $data['txt']['SPORT_PERSON_GENDER'] ?? 'SPORT_PERSON_GENDER', 'value' => $data['txt'][$genderKey] ?? $genderKey],
            ['icon' => 'mif-cake', 'label' => $data['txt']['SPORT_PERSON_BIRTHDATE'] ?? 'SPORT_PERSON_BIRTHDATE', 'value' => !empty($item->birth_date) ? date('d/m/Y', strtotime($item->birth_date)) : ''],
            ['icon' => 'mif-earth', 'label' => $data['txt']['SPORT_PERSON_NATIONALITY'] ?? 'SPORT_PERSON_NATIONALITY', 'value' => $country],
        ];
        $infoSummary = [$roleName, $country];
        require 'module/system/view/common/info_block.php';
        ?>
    <?php },

    // Contenu spécifique du mode Edit / Add (Formulaire interactif)
    'formContent' => function($item, $data, $mode) use ($roles) { ?>
        <div class="form-group">
            <label class="text-bold"><?php echo $data['txt']['SPORT_PERSON_CODE_LABEL'] ?? 'SPORT_PERSON_CODE_LABEL'; ?></label>
            <input type="text" name="code" data-role="input" placeholder="ex: p-mbappe" maxlength="50"
                   value="<?php echo htmlspecialchars($item->code ?? ''); ?>"
                   <?php echo ($mode === 'edit') ? 'readonly' : 'required'; ?>>
            <?php if ($mode === 'edit'): ?>
                <small class="fg-gray d-block mt-1"><span class="mif-lock mr-1"></span> <?php echo $data['txt']['SPORT_CODE_HELP'] ?? 'SPORT_CODE_HELP'; ?></small>
            <?php else: ?>
                <small class="fg-gray d-block mt-1">Identifiant unique (lettres minuscules, chiffres, tirets).</small>
            <?php endif; ?>
        </div>

        <div class="row mt-3">
            <div class="cell-md-6">
                <div class="form-group">
                    <label class="text-bold"><?php echo $data['txt']['SPORT_PERSON_FIRSTNAME_LABEL'] ?? 'SPORT_PERSON_FIRSTNAME_LABEL'; ?></label>
                    <input type="text" name="first_name" data-role="input" placeholder="ex: Kylian" maxlength="100"
                           value="<?php echo htmlspecialchars($item->first_name ?? ''); ?>" required>
                </div>
            </div>
            <div class="cell-md-6">
                <div class="form-group">
                    <label class="text-bold"><?php echo $data['txt']['SPORT_PERSON_LASTNAME_LABEL'] ?? 'SPORT_PERSON_LASTNAME_LABEL'; ?></label>
                    <input type="text" name="last_name" data-role="input" placeholder="ex: Mbappé" maxlength="100"
                           value="<?php echo htmlspecialchars($item->last_name ?? ''); ?>" required>
                </div>
            </div>
        </div>

        <div class="row mt-3">
            <div class="cell-md-6">
                <div class="form-group">
                    <label class="text-bold"><?php echo $data['txt']['SPORT_PERSON_ROLE_LABEL'] ?? 'SPORT_PERSON_ROLE_LABEL'; ?></label>
                    <select name="role_code" data-role="select">
                        <?php if (!empty($roles)): ?>
                            <?php foreach ($roles as $r): ?>
                                <option value="<?php echo htmlspecialchars($r['code']); ?>" <?php echo (isset($item->role_code) && $item->role_code === $r['code']) ? 'selected' : ''; ?>>
                                    <?php echo htmlspecialchars($r['name']); ?>
                                </option>
                            <?php endforeach; ?>
                        <?php endif; ?>
                    </select>
                </div>
            </div>
            <div class="cell-md-6">
                <div class="form-group">
                    <label class="text-bold"><?php echo $data['txt']['SPORT_PERSON_GENDER_LABEL'] ?? 'SPORT_PERSON_GENDER_LABEL'; ?></label>
                    <select name="gender" data-role="select">
                        <?php $gender = $item->gender ?? ''; ?>
                        <option value="" <?php echo ($gender !== 'M' && $gender !== 'F') ? 'selected' : ''; ?>><?php echo htmlspecialchars($data['txt']['SPORT_NOT_SPECIFIED'] ?? 'SPORT_NOT_SPECIFIED'); ?></option>
                        <option value="M" <?php echo $gender === 'M' ? 'selected' : ''; ?>><?php echo htmlspecialchars($data['txt']['SPORT_PERSON_GENDER_M'] ?? 'SPORT_PERSON_GENDER_M'); ?></option>
                        <option value="F" <?php echo $gender === 'F' ? 'selected' : ''; ?>><?php echo htmlspecialchars($data['txt']['SPORT_PERSON_GENDER_F'] ?? 'SPORT_PERSON_GENDER_F'); ?></option>
                    </select>
                </div>
            </div>
        </div>

        <div class="row mt-3">
            <div class="cell-md-6">
                <div class="form-group">
                    <label class="text-bold"><?php echo $data['txt']['SPORT_PERSON_BIRTHDATE_LABEL'] ?? 'SPORT_PERSON_BIRTHDATE_LABEL'; ?></label>
                    <input type="date" name="birth_date" data-role="input" value="<?php echo htmlspecialchars($item->birth_date ?? ''); ?>">
                </div>
            </div>
            <div class="cell-md-6">
                <div class="form-group">
                    <label class="text-bold"><?php echo $data['txt']['SPORT_PERSON_NATIONALITY_LABEL'] ?? 'SPORT_PERSON_NATIONALITY_LABEL'; ?></label>
                    <select name="nationality" data-role="select">
                        <?php
                        $nationality = $item->nationality ?? '';
                        $codes       = array_column($data['countries'] ?? [], 'country_code');
                        ?>
                        <option value=""><?php echo htmlspecialchars($data['txt']['SPORT_NOT_SPECIFIED'] ?? 'SPORT_NOT_SPECIFIED'); ?></option>
                        <?php if ($nationality !== '' && !in_array($nationality, $codes, true)): ?>
                            <!-- Ancienne valeur texte, conservée tant qu'elle n'est pas remplacée par un pays -->
                            <option value="<?php echo htmlspecialchars($nationality); ?>" selected><?php echo htmlspecialchars($nationality); ?></option>
                        <?php endif; ?>
                        <?php foreach ($data['countries'] ?? [] as $country): ?>
                            <option value="<?php echo htmlspecialchars($country['country_code']); ?>" <?php echo $nationality === $country['country_code'] ? 'selected' : ''; ?>>
                                <?php echo htmlspecialchars($country['name']); ?> (<?php echo htmlspecialchars($country['country_code']); ?>)
                            </option>
                        <?php endforeach; ?>
                    </select>
                </div>
            </div>
        </div>

        <!-- Statut (création et modification) -->
        <div class="form-group mt-3">
            <label class="text-bold"><?php echo $data['txt']['SPORT_STATUS_LABEL'] ?? 'SPORT_STATUS_LABEL'; ?></label>
            <select name="status_id" data-role="select">
                <?php echo \Core\Status::options($item->status_id ?? null, $data['txt']); ?>
            </select>
        </div>
    <?php }
];

require 'module/system/view/common/entity_template.php';
