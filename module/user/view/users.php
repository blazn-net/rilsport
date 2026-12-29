<?php
/**
 * Vue : Liste des Utilisateurs
 * Utilise le template parent universel list_template.php
 */

// Render : Nom complet avec lien
$renderUserName = function ($val, $row, $data) {
    $fullName = htmlspecialchars(trim(($row['prenom'] ?? '') . ' ' . ($row['nom'] ?? '')));
    $label = ($fullName !== '') ? $fullName : htmlspecialchars($row['username'] ?? '—');
    $userCodeOrId = !empty($row['username']) ? $row['username'] : $row['id'];
    return '<a href="' . URLROOT . '/user/' . htmlspecialchars((string)$userCodeOrId) . '" class="text-bold fg-primary" title="Consulter le profil">' . $label . '</a>';
};

// Render : Badges des rôles
$renderRoles = function ($val, $row, $data) {
    if (!isset($row['roles']) || !is_array($row['roles'])) {
        return '<span class="badge primary">none</span>';
    }
    $html = '<div class="d-flex flex-wrap" style="gap:5px;">';
    foreach ($row['roles'] as $roleId) {
        $badgeCode = $data['available_roles'][$roleId]['badge_code'] ?? 'primary';
        $textCode  = $data['available_roles'][$roleId]['text_code'] ?? $roleId;
        $label     = $data['txt'][$textCode] ?? $textCode;
        $html .= '<span class="badge ' . htmlspecialchars($badgeCode) . '">' . htmlspecialchars($label) . '</span>';
    }
    $html .= '</div>';
    return $html;
};

// Render : Date d'inscription
$renderDate = function ($val) {
    return !empty($val) ? date('d/m/Y H:i', strtotime($val)) : '—';
};

$listConfig = [
    'title'          => $data['txt']['USER_USERS_LIST'] ?? 'USER_USERS_LIST',
    'icon'           => 'mif-group',
    'addUrl'         => URLROOT . '/user',
    'addBtnText'     => $data['txt']['USER_ADD_USER_BTN'] ?? 'USER_ADD_USER_BTN',
    'listUrl'        => URLROOT . '/user/users',
    'searchValue'    => $data['search'] ?? '',
    'searchPlaceholder' => 'Pseudo, prénom, nom, email...',
    'searchFields'   => 'username,email,nom,prenom',
    'items'          => $data['users'] ?? [],
    'idField'        => 'id',
    'codeField'      => 'username',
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
            'field'       => 'avatar',
            'card' => 'media',
            'label'       => $data['txt']['SYS_COL_ICON'] ?? 'SYS_COL_ICON',
            'headerStyle' => 'width:60px;text-align:center;',
            'cellStyle'   => 'text-align:center;',
            'render'      => function () {
                return '<span class="mif-person mif-2x fg-emerald"></span>';
            },
        ],
        [
            'field' => 'username',
            'label' => $data['txt']['USER_USERNAME'] ?? 'USER_USERNAME',
            'type'  => 'code',
        ],
        [
            'field'  => 'nom',
            'card' => 'title',
            'label'  => ($data['txt']['USER_FIRSTNAME'] ?? 'USER_FIRSTNAME') . ' ' . ($data['txt']['USER_LASTNAME'] ?? 'USER_LASTNAME'),
            'render' => $renderUserName,
            'sortValue' => fn($row) => trim(($row['nom'] ?? '') . ' ' . ($row['prenom'] ?? '')) ?: ($row['username'] ?? ''),
        ],
        [
            'field' => 'email',
            'card' => 'full',
            'label' => $data['txt']['USER_EMAIL'] ?? 'USER_EMAIL',
            'type'  => 'text',
        ],
        [
            'field'  => 'roles',
            'card' => 'info',
            'label'  => $data['txt']['USER_ROLE'] ?? 'USER_ROLE',
            'render' => $renderRoles,
        ],
        [
            'field'  => 'created_at',
            'label'  => $data['txt']['USER_DATE_REG'] ?? 'USER_DATE_REG',
            'render' => $renderDate,
        ],
    ],
    'actions' => [
        'editUrl'         => URLROOT . '/user/edit/{code}',
        'disableUrl'      => URLROOT . '/user/users?action=disable&id={id}',
        'activateUrl'     => URLROOT . '/user/users?action=activate&id={id}',
        'deleteUrl'       => URLROOT . '/user/users?action=delete&id={id}',
        'disableConfirm'  => $data['txt']['USER_DISABLE_USER_CONFIRM'] ?? 'USER_DISABLE_USER_CONFIRM',
        'activateConfirm' => $data['txt']['USER_ACTIVATE_USER_CONFIRM'] ?? 'USER_ACTIVATE_USER_CONFIRM',
        'deleteConfirm'   => $data['txt']['USER_DELETE_USER_CONFIRM'] ?? 'USER_DELETE_USER_CONFIRM',
    ],
];

require 'module/system/view/common/list_template.php';
