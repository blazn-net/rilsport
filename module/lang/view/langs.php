<?php
/**
 * Vue : Liste des Langues
 * Utilise le template parent universel list_template.php
 */

// Render : Drapeau + code CSS
$renderFlag = function ($val, $row) {
    $flag = !empty($row['lang_flag']) ? $row['lang_flag'] : '';
    if ($flag) {
        return '<span class="fi ' . htmlspecialchars($flag) . '"></span> '
             . '(' . htmlspecialchars($flag) . ')';
    }
    return '<span class="mif-earth"></span>';
};

$listConfig = [
    'title'          => $data['txt']['LANG_LANGS_MGT'] ?? 'LANG_LANGS_MGT',
    'icon'           => 'mif-language',
    'addUrl'         => URLROOT . '/lang',
    'addBtnText'     => $data['txt']['LANG_ADD_LANG_BTN'] ?? 'LANG_ADD_LANG_BTN',
    'listUrl'        => URLROOT . '/lang/langs',
    'searchValue'    => $data['search'] ?? '',
    'searchPlaceholder' => 'Code, nom de la langue...',
    'searchFields'   => 'lang_code,lang_name',
    'items'          => $data['langs'] ?? [],
    'idField'        => 'lang_code',   // clé primaire = code texte
    'statusField'    => 'status_id',
    'columns'        => [
        [
            'field'       => 'lang_code',
            'label'       => '#',
            'type'        => 'text',
            'headerStyle' => 'width:50px;text-align:center;',
            'cellStyle'   => 'text-align:center;',
        ],
        [
            'field'       => 'lang_flag',
            'card' => 'media',
            'label'       => $data['txt']['LANG_FLAG'] ?? 'LANG_FLAG',
            'render'      => $renderFlag,
            'headerStyle' => 'width:80px;text-align:center;',
            'cellStyle'   => 'text-align:center;',
        ],
        [
            'field' => 'lang_code',
            'label' => $data['txt']['LANG_CODE'] ?? 'LANG_CODE',
            'type'  => 'code',
        ],
        [
            'field'     => 'lang_name',
            'card' => 'title',
            'label'     => $data['txt']['LANG_NAME'] ?? 'LANG_NAME',
            'type'      => 'link',
            'linkUrl'   => URLROOT . '/lang/{id}',
            'linkTitle' => 'Consulter la langue',
        ],
    ],
    'actions' => [
        'editUrl'         => URLROOT . '/lang/{id}',
        'disableUrl'      => URLROOT . '/lang/delete/{id}',
        'activateUrl'     => URLROOT . '/lang/activate/{id}',
        'deleteUrl'       => URLROOT . '/lang/forcedelete/{id}',
        'disableConfirm'  => $data['txt']['LANG_DELETE_LANG_CONFIRM'] ?? 'LANG_DELETE_LANG_CONFIRM',
        'activateConfirm' => $data['txt']['LANG_ACTIVATE_LANG_CONFIRM'] ?? 'LANG_ACTIVATE_LANG_CONFIRM',
        'deleteConfirm'   => $data['txt']['LANG_FORCE_DELETE_LANG_CONFIRM'] ?? 'LANG_FORCE_DELETE_LANG_CONFIRM',
    ],
];

require 'module/system/view/common/list_template.php';
