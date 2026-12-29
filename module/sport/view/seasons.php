<?php
/**
 * Vue : Liste des Saisons
 * Utilise le template parent universel list_template.php
 */

$listConfig = [
    'title'          => $data['txt']['SPORT_SEASONS_MGT'] ?? 'SPORT_SEASONS_MGT',
    'icon'           => 'mif-calendar',
    'addUrl'         => URLROOT . '/sport/season',
    'addBtnText'     => $data['txt']['SYS_BTN_ADD'] ?? 'SYS_BTN_ADD',
    'listUrl'        => URLROOT . '/sport/seasons',
    'searchValue'    => $data['search'] ?? '',
    'searchPlaceholder' => 'Code, nom de la saison...',
    'searchFields'   => 'code,name',
    'items'          => $data['seasons'] ?? [],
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
            'render'      => function () {
                return '<span class="mif-calendar mif-2x fg-darkCyan"></span>';
            },
        ],
        [
            'field' => 'code',
            'label' => $data['txt']['SYS_COL_CODE'] ?? 'SYS_COL_CODE',
            'type'  => 'code',
        ],
        [
            'field'     => 'name',
            'card' => 'title',
            'label'     => $data['txt']['SYS_COL_NAME'] ?? 'SYS_COL_NAME',
            'type'      => 'link',
            'linkUrl'   => URLROOT . '/sport/season/{code}',
            'linkTitle' => 'Consulter la fiche de la saison',
        ],
        [
            'field'      => 'date_start',
            'card' => 'info',
            'cardLabel' => true,
            'label'      => $data['txt']['SPORT_SEASON_DATE_START'] ?? 'SPORT_SEASON_DATE_START',
            'type'       => 'date',
            'dateFormat' => 'd/m/Y',
        ],
        [
            'field'      => 'date_end',
            'card' => 'info',
            'cardLabel' => true,
            'label'      => $data['txt']['SPORT_SEASON_DATE_END'] ?? 'SPORT_SEASON_DATE_END',
            'type'       => 'date',
            'dateFormat' => 'd/m/Y',
        ],
    ],
    'actions' => [
        'editUrl'         => URLROOT . '/sport/season/edit/{code}',
        'disableUrl'      => URLROOT . '/sport/season/delete/{id}',
        'activateUrl'     => URLROOT . '/sport/season/activate/{id}',
        'deleteUrl'       => URLROOT . '/sport/season/forcedelete/{id}',
        'disableConfirm'  => $data['txt']['SPORT_DELETE_SEASON_CONFIRM'] ?? 'SPORT_DELETE_SEASON_CONFIRM',
        'activateConfirm' => $data['txt']['SYS_CONFIRM_ACTIVATE'] ?? 'SYS_CONFIRM_ACTIVATE',
        'deleteConfirm'   => $data['txt']['SPORT_FORCE_DELETE_CONFIRM'] ?? 'SPORT_FORCE_DELETE_CONFIRM',
    ],
];

require 'module/system/view/common/list_template.php';
