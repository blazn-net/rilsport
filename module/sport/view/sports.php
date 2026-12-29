<?php
/**
 * Vue : Liste des Sports
 * Utilise le template parent universel list_template.php
 */

$listConfig = [
    'title'          => $data['txt']['SPORT_SPORTS_MGT'] ?? 'SPORT_SPORTS_MGT',
    'icon'           => 'mif-trophy',
    'addUrl'         => URLROOT . '/sport/sport',
    'addBtnText'     => $data['txt']['SPORT_ADD_SPORT_BTN'] ?? 'SPORT_ADD_SPORT_BTN',
    'listUrl'        => URLROOT . '/sport/sports',
    'searchValue'    => $data['search'] ?? '',
    'searchPlaceholder' => 'Code, nom, description...',
    'searchFields'   => 'code,name,description',
    'items'          => $data['sports'] ?? [],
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
            'field'       => 'icon',
            'card' => 'media',
            'label'       => $data['txt']['SPORT_ICON'] ?? 'SPORT_ICON',
            'headerStyle' => 'width:60px;text-align:center;',
            'cellStyle'   => 'text-align:center;',
            'render'      => function ($val) {
                $iconClass = (!empty($val) && $val !== 'mif-dribbble') ? htmlspecialchars($val) : 'mif-trophy';
                return '<span class="' . $iconClass . ' mif-2x"></span>';
            },
        ],
        [
            'field' => 'code',
            'label' => $data['txt']['SPORT_CODE'] ?? 'SPORT_CODE',
            'type'  => 'code',
        ],
        [
            'field'     => 'name',
            'card' => 'title',
            'label'     => $data['txt']['SPORT_NAME'] ?? 'SPORT_NAME',
            'type'      => 'link',
            'linkUrl'   => URLROOT . '/sport/sport/{code}',
            'linkTitle' => 'Consulter la fiche du sport',
        ],
        [
            'field' => 'description',
            'card' => 'full',
            'label' => $data['txt']['SPORT_DESCRIPTION'] ?? 'SPORT_DESCRIPTION',
            'type'  => 'text',
        ],
    ],
    'actions' => [
        'editUrl'         => URLROOT . '/sport/sport/edit/{code}',
        'disableUrl'      => URLROOT . '/sport/sport/delete/{id}',
        'activateUrl'     => URLROOT . '/sport/sport/activate/{id}',
        'deleteUrl'       => URLROOT . '/sport/sport/forcedelete/{id}',
        'disableConfirm'  => $data['txt']['SPORT_DELETE_SPORT_CONFIRM'] ?? 'SPORT_DELETE_SPORT_CONFIRM',
        'activateConfirm' => $data['txt']['SYS_CONFIRM_ACTIVATE'] ?? 'SYS_CONFIRM_ACTIVATE',
        'deleteConfirm'   => $data['txt']['SPORT_FORCE_DELETE_CONFIRM'] ?? 'SPORT_FORCE_DELETE_CONFIRM',
    ],
];

require 'module/system/view/common/list_template.php';
