<?php
/**
 * Vue : Liste de l'Effectif
 * Utilise le template parent universel list_template.php
 */

// Render : Nom complet (prénom + nom)
$renderFullName = function ($val, $row, $data) {
    $fullName  = trim(($row['first_name'] ?? '') . ' ' . ($row['last_name'] ?? ''));
    $codeOrId  = !empty($row['code']) ? $row['code'] : $row['id'];
    $viewUrl   = URLROOT . '/sport/person/' . htmlspecialchars((string)$codeOrId);
    $title     = !empty($data['isAdmin']) ? 'Modifier la personne' : 'Consulter la fiche';
    $linkClass = !empty($data['isAdmin']) ? 'fg-primary' : 'fg-dark';
    return '<a href="' . $viewUrl . '" class="text-bold ' . $linkClass . '" title="' . htmlspecialchars($title) . '">'
         . htmlspecialchars($fullName) . '</a>';
};

// Render : Badge rôle coloré
$renderRole = function ($val, $row) {
    $roleBadge = 'primary';
    if (($row['role_code'] ?? '') === 'coach')    $roleBadge = 'warning';
    elseif (($row['role_code'] ?? '') === 'referee') $roleBadge = 'alert';
    elseif (($row['role_code'] ?? '') === 'official') $roleBadge = 'dark';
    elseif (($row['role_code'] ?? '') === 'staff')    $roleBadge = 'secondary';
    $roleName = !empty($row['role_name']) ? $row['role_name'] : ($row['role_code'] ?? 'Autre');
    return '<span class="badge ' . $roleBadge . '">' . htmlspecialchars($roleName) . '</span>';
};

// Render : Photo ou Avatar
$renderPersonPhoto = function ($val, $row) {
    if (!empty($row['photo'])) {
        $photoUrl = URLROOT . '/' . ltrim($row['photo'], '/');
        return '<img src="' . htmlspecialchars($photoUrl) . '" alt="" style="width:36px;height:36px;border-radius:50%;object-fit:cover;vertical-align:middle;">';
    }
    return '<span class="mif-person mif-2x fg-darkCyan"></span>';
};

$listConfig = [
    'title'          => $data['txt']['SPORT_PERSONS_MGT'] ?? 'SPORT_PERSONS_MGT',
    'icon'           => 'mif-contacts',
    'addUrl'         => URLROOT . '/sport/person',
    'addBtnText'     => $data['txt']['SPORT_ADD_PERSON_BTN'] ?? 'SPORT_ADD_PERSON_BTN',
    'listUrl'        => URLROOT . '/sport/persons',
    'searchValue'    => $data['search'] ?? '',
    'searchPlaceholder' => 'Code, prénom, nom, rôle...',
    'searchFields'   => 'code,first_name,last_name,role_name,country_name',
    'items'          => $data['persons'] ?? [],
    'idField'        => 'id',
    'statusField'    => 'status_id',
    'columns'        => [
        [
            'field'       => 'id',
            'label'       => '#',
            'type'        => 'text',
            'headerStyle' => 'width:50px;text-align:center;',
            'cellStyle'   => 'text-align:center;',
        ],
        [
            'field'       => 'photo',
            'card' => 'media',
            'label'       => $data['txt']['SYS_COL_ICON'] ?? 'SYS_COL_ICON',
            'headerStyle' => 'width:60px;text-align:center;',
            'cellStyle'   => 'text-align:center;',
            'render'      => $renderPersonPhoto,
        ],
        [
            'field' => 'code',
            'label' => $data['txt']['SPORT_PERSON_CODE'] ?? 'SPORT_PERSON_CODE',
            'type'  => 'code',
        ],
        [
            'field'  => 'last_name',
            'card' => 'title',
            'label'  => $data['txt']['SPORT_PERSON_FULLNAME'] ?? 'SPORT_PERSON_FULLNAME',
            'render' => $renderFullName,
            'sortValue' => fn($row) => ($row['last_name'] ?? '') . ' ' . ($row['first_name'] ?? ''),
        ],
        [
            'field'  => 'role_name',
            'card' => 'info',
            'label'  => $data['txt']['SPORT_PERSON_ROLE'] ?? 'SPORT_PERSON_ROLE',
            'render' => $renderRole,
        ],
        [
            'field' => 'country_name',
            'card' => 'info',
            'label' => $data['txt']['SPORT_PERSON_NATIONALITY'] ?? 'SPORT_PERSON_NATIONALITY',
            'type'  => 'text',
        ],
    ],
    'actions' => [
        'editUrl'         => URLROOT . '/sport/person/edit/{code}',
        'disableUrl'      => URLROOT . '/sport/person/delete/{id}',
        'activateUrl'     => URLROOT . '/sport/person/activate/{id}',
        'deleteUrl'       => URLROOT . '/sport/person/forcedelete/{id}',
        'disableConfirm'  => $data['txt']['SPORT_DELETE_PERSON_CONFIRM'] ?? 'SPORT_DELETE_PERSON_CONFIRM',
        'activateConfirm' => $data['txt']['SYS_CONFIRM_ACTIVATE'] ?? 'SYS_CONFIRM_ACTIVATE',
        'deleteConfirm'   => $data['txt']['SPORT_FORCE_DELETE_CONFIRM'] ?? 'SPORT_FORCE_DELETE_CONFIRM',
    ],
];

require 'module/system/view/common/list_template.php';
