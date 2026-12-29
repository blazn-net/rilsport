<?php
/**
 * Template Parent Universel pour les Pages List (RIL Sport)
 * 
 * Centralise l'en-tête, les alertes flash, la barre de recherche standardisée,
 * la structure du tableau responsive Metro UI, ainsi que la visibilité admin
 * des colonnes "Statut" et "Actions" (Modifier, Désactiver, Réactiver, Supprimer).
 * 
 * $config attendu :
 * - title          : Titre de la page (ex: 'Saisons')
 * - icon           : Icône Metro UI (ex: 'mif-calendar')
 * - addUrl         : URL du bouton d'ajout (ex: URLROOT . '/sport/season')
 * - addBtnText     : Libellé du bouton (par défaut: '+ Ajouter')
 * - searchFields   : Champs filtrés par la recherche Metro UI (ex: 'code,name')
 * - customFiltersHtml : HTML optionnel de filtres supplémentaires au-dessus du tableau
 * - columns        : Définition des colonnes du tableau
 *     Sur mobile, chaque ligne devient une carte. Clé 'card' de la colonne :
 *       'media' (logo ou icône), 'title' (nom, avec le lien de la fiche),
 *       'info' (à la suite des autres infos), 'full' (sur sa propre ligne) ; absente = masquée sur la carte.
 *     'cardLabel' => true : libellé de la colonne affiché devant la valeur (ex. dates).
 *     Sans colonne 'title', la liste reste un tableau sur mobile.
 *     Tri : un clic sur l'en-tête trie toutes les pages de la liste (sauf colonnes 'media').
 *       'sortable' => false : colonne sans tri ;
 *       'sortValue' => fn($row) : valeur de tri, si différente de la valeur affichée.
 * - items          : Tableau de données
 * - idField        : Nom de la clé d'ID (défaut: 'id')
 * - statusField    : Nom du champ statut (défaut: 'status_id')
 * - actions        : URLs d'actions avec placeholder {code} ou {id} ('editUrl', 'disableUrl', 'activateUrl', 'deleteUrl')
 */
$config = $listConfig ?? $data['listConfig'] ?? [];
$isAdmin = !empty($data['isAdmin']) 
    || !empty($data['is_admin']) 
    || (\Core\Auth::isAdmin());

// L'identifiant (id / #) et les colonnes de type 'code' sont visibles uniquement par les administrateurs
if (empty($isAdmin) && !empty($config['columns'])) {
    $idField = $config['idField'] ?? 'id';
    $config['columns'] = array_values(array_filter($config['columns'], function($col) use ($idField) {
        $field = $col['field'] ?? '';
        $label = $col['label'] ?? '';
        if ($field === $idField || $field === 'id' || $label === '#') {
            return false;
        }
        return empty($col['adminOnly']) && ($col['type'] ?? '') !== 'code';
    }));
}

// Cartes sur mobile. Metro UI reconstruit les cellules : il ne reprend que la classe
// donnée par data-cls-column sur l'en-tête, d'où sa présence à côté de la classe de la cellule.
$hasCards = !empty($config['items']) && in_array('title', array_column($config['columns'] ?? [], 'card'), true);
$cardClass = function (array $col): string {
    return empty($col['card']) ? '' : 'lc-' . $col['card'] . (!empty($col['cardLabel']) ? ' lc-label' : '');
};

// Tri par en-tête. Metro UI compare le HTML des cellules : chacune commence donc par une clé de tri
// en commentaire, invisible (nombres complétés par des zéros, dates AAAA-MM-JJ, texte sans accents, vides à la fin).
$isSortable = fn(array $col): bool => ($col['sortable'] ?? true) && ($col['card'] ?? '') !== 'media' && !empty($col['field']);
$sortKey = function ($value): string {
    $value = trim((string)$value);
    if ($value === '' || $value === '-' || $value === '—') {
        $key = '~';
    } elseif (is_numeric($value)) {
        $key = sprintf('%020.4f', (float)$value);
    } else {
        $key = strtr($value, [
            'à' => 'a', 'á' => 'a', 'â' => 'a', 'ã' => 'a', 'ä' => 'a', 'å' => 'a', 'ç' => 'c', 'è' => 'e', 'é' => 'e', 'ê' => 'e', 'ë' => 'e',
            'ì' => 'i', 'í' => 'i', 'î' => 'i', 'ï' => 'i', 'ñ' => 'n', 'ò' => 'o', 'ó' => 'o', 'ô' => 'o', 'õ' => 'o', 'ö' => 'o',
            'ù' => 'u', 'ú' => 'u', 'û' => 'u', 'ü' => 'u', 'ÿ' => 'y', 'œ' => 'oe', 'æ' => 'ae',
            'À' => 'a', 'Á' => 'a', 'Â' => 'a', 'Ã' => 'a', 'Ä' => 'a', 'Å' => 'a', 'Ç' => 'c', 'È' => 'e', 'É' => 'e', 'Ê' => 'e', 'Ë' => 'e',
            'Ì' => 'i', 'Í' => 'i', 'Î' => 'i', 'Ï' => 'i', 'Ñ' => 'n', 'Ò' => 'o', 'Ó' => 'o', 'Ô' => 'o', 'Õ' => 'o', 'Ö' => 'o',
            'Ù' => 'u', 'Ú' => 'u', 'Û' => 'u', 'Ü' => 'u', 'Œ' => 'oe', 'Æ' => 'ae',
            '-' => ' ', '<' => ' ', '>' => ' ',
        ]);
        $key = preg_replace('/\s+/', ' ', $key);
    }
    // Tabulation finale : plus petite que l'espace, « Pau » passe avant « Pau Nord »
    return '<!--' . $key . "\t-->";
};

// Bouton d'action d'en-tête ("+ Ajouter" pour les administrateurs)
ob_start();
if (!empty($isAdmin) && !empty($config['addUrl'])): ?>
    <a href="<?php echo htmlspecialchars($config['addUrl']); ?>"
       class="button info mt-2 mt-md-0"
       id="btn-add-main"
       title="<?php echo htmlspecialchars($config['addBtnText'] ?? $data['txt']['SYS_BTN_ADD'] ?? 'SYS_BTN_ADD'); ?>">
        <span class="mif-plus"></span>
        <span class="btn-text"><?php echo htmlspecialchars($data['txt']['SYS_BTN_ADD'] ?? 'SYS_BTN_ADD'); ?></span>
    </a>
<?php endif;
$headerActionsHtml = ob_get_clean();

// Début de la capture du contenu de la liste (filtres, tableau, pagination)
ob_start();
?>
    <?php
    // ID unique pour cette instance de table (permet plusieurs tables sur une même page sans collision).
    static $listTemplateInstance = 0;
    $listTemplateInstance++;
    $paginationWrapperId = 'list-pagination-' . $listTemplateInstance;

    // Recherche via GET (persiste dans l'URL) ou filtres personnalisés ?
    $listUrl        = $config['listUrl']    ?? '';        // ex: URLROOT . '/sport/seasons'
    $searchValue    = $config['searchValue'] ?? '';       // valeur courante de ?search=
    $showGetSearch  = ($listUrl !== '') && ($config['showSearch'] ?? true);
    $hasAnyFilter   = $showGetSearch || !empty($config['customFiltersHtml']);
    ?>

    <!-- Filtres (personnalisés + recherche GET), regroupés dans une zone repliable -->
    <?php if ($hasAnyFilter): ?>
        <?php
        $filterSectionId = 'list-filter-section-' . $listTemplateInstance;
        // Nombre de filtres en cours, visible quand la zone est repliée
        $activeFilters = count(array_filter(array_diff_key($_GET, ['url' => 1, 'lang' => 1]), fn($v) => $v !== '' && $v !== []));
        ?>
        <div class="list-filter-section mb-3" id="<?php echo $filterSectionId; ?>" style="flex-shrink: 0;">
            <div class="list-filter-summary"
                 onclick="event.preventDefault(); event.stopPropagation(); document.getElementById('<?php echo $filterSectionId; ?>').classList.toggle('collapsed'); return false;">
                <span class="list-filter-arrow">▾</span>
                <span class="mif-search mr-1"></span>
                <?php echo htmlspecialchars($data['txt']['SYS_FILTERS'] ?? 'SYS_FILTERS'); ?>
                <?php if ($activeFilters > 0): ?><span class="badge inline info ml-1"><?php echo $activeFilters; ?></span><?php endif; ?>
            </div>
            <div class="list-filter-body">
                <?php if ($showGetSearch): ?>
                <form method="GET" action="<?php echo htmlspecialchars($listUrl); ?>" class="d-flex flex-row flex-wrap flex-align-end" style="gap: 10px;">
                    <div style="flex: 2; min-width: 200px;">
                        <label class="text-bold d-block">
                            <span class="mif-search mr-1"></span>
                            <?php echo htmlspecialchars($data['txt']['SYS_SEARCH'] ?? 'SYS_SEARCH'); ?>
                        </label>
                        <input type="text" name="search" data-role="input"
                               placeholder="<?php echo htmlspecialchars($config['searchPlaceholder'] ?? $data['txt']['SYS_SEARCH_PLACEHOLDER'] ?? 'SYS_SEARCH_PLACEHOLDER'); ?>"
                               value="<?php echo htmlspecialchars($searchValue); ?>">
                    </div>

                    <div style="flex: 0 0 auto; padding-bottom: 2px;">
                        <button type="submit" class="button info mr-1" id="btn-filter-submit">
                            <span class="mif-filter-list"></span>
                            <span class="btn-text"><?php echo htmlspecialchars($data['txt']['SYS_BTN_FILTER'] ?? 'SYS_BTN_FILTER'); ?></span>
                        </button>
                        <a href="<?php echo htmlspecialchars($listUrl); ?>" class="button light" id="btn-filter-reset">
                            <span class="mif-refresh"></span>
                            <span class="btn-text"><?php echo htmlspecialchars($data['txt']['SYS_BTN_RESET'] ?? 'SYS_BTN_RESET'); ?></span>
                        </a>
                    </div>
                </form>
                <?php endif; ?>

                <?php if (!empty($config['customFiltersHtml'])): ?>
                    <?php echo $config['customFiltersHtml']; ?>
                <?php endif; ?>
            </div>

        </div>
        <script>
            // Mobile (portrait ou paysage, même condition que .list-cards dans style.css) : filtres repliés à l'ouverture
            if (window.matchMedia('(max-width: 768px), (max-height: 500px)').matches) {
                document.getElementById('<?php echo $filterSectionId; ?>').classList.add('collapsed');
            }
        </script>
        <style>
            .list-filter-section { background: #fff; border: 1px solid #e3e3e3; border-radius: 6px; }
            .list-filter-summary { padding: 10px 14px; font-size: 13px; font-weight: 600; color: #444; cursor: pointer; user-select: none; border-bottom: 1px solid #eee; }
            .list-filter-arrow { display: inline-block; font-size: 11px; color: #999; transition: transform .15s; }
            .list-filter-section.collapsed .list-filter-arrow { transform: rotate(-90deg); }
            .list-filter-section.collapsed .list-filter-summary { border-bottom: none; }
            .list-filter-body { padding: 12px 14px; }
            /* Boutons Filtrer (bleu professionnel) et Réinitialiser (gris clair neutre) */
            .list-filter-section .button.info {
                background-color: #0072c6 !important;
                border-color: #0072c6 !important;
                color: #ffffff !important;
            }
            .list-filter-section .button.info:hover {
                background-color: #005a9e !important;
                border-color: #005a9e !important;
                color: #ffffff !important;
            }
            .list-filter-section .button.light {
                background-color: #e2e8f0 !important;
                border: 1px solid #cbd5e1 !important;
                color: #334155 !important;
            }
            .list-filter-section .button.light:hover {
                background-color: #cbd5e1 !important;
                border-color: #94a3b8 !important;
                color: #1e293b !important;
            }
            .list-filter-section.collapsed .list-filter-body { display: none; }
        </style>
    <?php endif; ?>

    <?php
    // Cartes (mobile) : pas d'en-têtes, donc un menu « Trier par » avec les colonnes visibles sur la carte.
    // Clé = rang de la colonne parmi les en-têtes triables.
    $sortOptions = [];
    if ($hasCards && count($config['items']) > 1) {
        $sortableColumns = array_values(array_filter($config['columns'], $isSortable));
        foreach ($sortableColumns as $rank => $col) {
            if (!empty($col['card'])) {
                $sortOptions[$rank] = $col['label'];
            }
        }
        if (!empty($isAdmin)) {
            $sortOptions[count($sortableColumns)] = $data['txt']['SYS_COL_STATUS'] ?? 'SYS_COL_STATUS';
        }
    }
    if (!empty($sortOptions)): ?>
    <div class="list-sort">
        <select aria-label="<?php echo htmlspecialchars($data['txt']['SYS_SORT_BY'] ?? 'SYS_SORT_BY'); ?>" autocomplete="off">
            <option value="" disabled selected hidden><?php echo htmlspecialchars($data['txt']['SYS_SORT_BY'] ?? 'SYS_SORT_BY'); ?></option>
            <?php foreach ($sortOptions as $rank => $label): ?>
                <option value="<?php echo (int)$rank; ?>"><?php echo htmlspecialchars($label); ?></option>
            <?php endforeach; ?>
        </select>
        <button type="button" class="button light" disabled
                title="<?php echo htmlspecialchars($data['txt']['SYS_SORT_REVERSE'] ?? 'SYS_SORT_REVERSE'); ?>"
                aria-label="<?php echo htmlspecialchars($data['txt']['SYS_SORT_REVERSE'] ?? 'SYS_SORT_REVERSE'); ?>">
            <span class="mif-arrow-up"></span>
        </button>
        <script>
            (function (bar) {
                const select = bar.querySelector('select');
                const button = bar.querySelector('button');
                // Clic sur l'en-tête masqué : Metro UI trie (croissant, ou décroissant si déjà croissant)
                const sort = function (restart) {
                    const header = bar.nextElementSibling.querySelectorAll('table.list-cards thead .sortable-column')[select.value];
                    if (!header) return;
                    if (restart) header.classList.remove('sort-asc', 'sort-desc');
                    header.click();
                };
                select.addEventListener('change', function () {
                    button.disabled = false;
                    button.firstElementChild.className = 'mif-arrow-up';
                    sort(true);
                });
                button.addEventListener('click', function () {
                    const icon = button.firstElementChild;
                    icon.className = icon.className === 'mif-arrow-up' ? 'mif-arrow-down' : 'mif-arrow-up';
                    sort(false);
                });
            })(document.currentScript.parentElement);
        </script>
    </div>
    <?php endif; ?>

    <!-- Tableau de Données Responsive -->
    <div class="table-scroll-wrapper">
    <table class="table striped table-border mt-4 w-100<?php echo $hasCards ? ' list-cards' : (empty($config['items']) ? ' list-empty' : ''); ?>" 
           data-role="table"
           data-horizontal-scroll="true"
           data-show-search="false"
           data-pagination-wrapper="#<?php echo $paginationWrapperId; ?>"
           data-info-wrapper="#<?php echo $paginationWrapperId; ?>"
           data-show-rows-steps="false" 
           data-check="false" 
           data-rownum="false"
           <?php if (!empty($config['searchFields'])): ?>
           data-search-fields="<?php echo htmlspecialchars($config['searchFields']); ?>"
           <?php endif; ?>>
        <thead>
            <tr>
                <?php foreach ($config['columns'] as $col): ?>
                    <th <?php if ($isSortable($col)): ?>class="sortable-column"<?php endif; ?>
                        <?php if ($cardClass($col) !== ''): ?>data-cls-column="<?php echo $cardClass($col); ?>"<?php endif; ?>
                        <?php if (!empty($col['field'])): ?>data-name="<?php echo htmlspecialchars($col['field']); ?>"<?php endif; ?>
                        <?php if (!empty($col['headerStyle'])): ?>style="<?php echo htmlspecialchars($col['headerStyle']); ?>"<?php endif; ?>>
                        <?php echo htmlspecialchars($col['label']); ?>
                    </th>
                <?php endforeach; ?>

                <?php if (!empty($isAdmin)): ?>
                    <th class="sortable-column" data-cls-column="lc-status"><?php echo htmlspecialchars($data['txt']['SYS_COL_STATUS'] ?? 'SYS_COL_STATUS'); ?></th>
                    <th data-cls-column="lc-actions"><?php echo htmlspecialchars($data['txt']['SYS_COL_ACTIONS'] ?? 'SYS_COL_ACTIONS'); ?></th>
                <?php endif; ?>
            </tr>
        </thead>
        <tbody>
            <?php if (!empty($config['items'])): ?>
                <?php foreach ($config['items'] as $item): 
                    $row = is_object($item) ? (array)$item : $item;
                    $id = $row[$config['idField'] ?? 'id'] ?? '';
                    $code = !empty($row[$config['codeField'] ?? 'code']) ? $row[$config['codeField'] ?? 'code'] : $id;
                    $statusId = $row[$config['statusField'] ?? 'status_id'] ?? \Core\Status::VAL; // champ absent : considéré valide
                    $isActive = \Core\Status::isValid($statusId);
                    $statusText = \Core\Status::label($statusId, $data['txt']);
                    $badgeClass = $isActive ? 'success' : 'secondary';
                ?>
                    <tr>
                        <?php foreach ($config['columns'] as $col): 
                            $field = $col['field'] ?? '';
                            $val = $row[$field] ?? '';
                            $label = $col['label'] ?? '';
                            $type = $col['type'] ?? 'text';
                        ?>
                            <td class="<?php echo $cardClass($col); ?>" data-label="<?php echo htmlspecialchars($label); ?>"><?php
                                ob_start();
                                if (isset($col['render']) && is_callable($col['render'])) {
                                    echo call_user_func($col['render'], $val, $row, $data);
                                } elseif ($type === 'code') {
                                    echo '<code>' . htmlspecialchars((string)$val) . '</code>';
                                } elseif ($type === 'link') {
                                    $linkUrl = isset($col['linkUrl']) ? str_replace(['{code}', '{id}'], [htmlspecialchars((string)$code), htmlspecialchars((string)$id)], $col['linkUrl']) : '#';
                                    $linkTitle = $col['linkTitle'] ?? 'Consulter la fiche';
                                    echo '<a href="' . $linkUrl . '" class="text-bold fg-primary" title="' . htmlspecialchars($linkTitle) . '">' . htmlspecialchars((string)$val) . '</a>';
                                } elseif ($type === 'date') {
                                    echo !empty($val) ? htmlspecialchars(date($col['dateFormat'] ?? 'd/m/Y', strtotime($val))) : '-';
                                } elseif ($type === 'badge') {
                                    $bClass = $col['badgeClass'] ?? 'info';
                                    echo '<span class="badge ' . $bClass . '">' . htmlspecialchars((string)$val) . '</span>';
                                } else {
                                    echo htmlspecialchars((string)$val);
                                }
                                $cellHtml = trim(ob_get_clean());
                                if ($isSortable($col)) {
                                    // Nombre ou date : valeur brute ; sinon texte affiché
                                    if (isset($col['sortValue'])) {
                                        $sortSource = call_user_func($col['sortValue'], $row);
                                    } elseif ($val === null || $val === '' || (is_scalar($val) && preg_match('/^(-?\d+(\.\d+)?|\d{4}-\d{2}-\d{2}.*)$/', (string)$val))) {
                                        $sortSource = $val;
                                    } else {
                                        $sortSource = html_entity_decode(strip_tags($cellHtml), ENT_QUOTES);
                                    }
                                    echo $sortKey($sortSource);
                                }
                                // Valeur vide ("-") : repérée pour être masquée sur la carte
                                echo in_array(trim(strip_tags($cellHtml)), ['-', '—'], true) ? '<span class="lc-none">' . $cellHtml . '</span>' : $cellHtml;
                            ?></td>
                        <?php endforeach; ?>

                        <?php if (!empty($isAdmin)): ?>
                            <!-- Colonne Statut (Admin uniquement) -->
                            <td class="lc-status" data-label="<?php echo htmlspecialchars($data['txt']['SYS_COL_STATUS'] ?? 'SYS_COL_STATUS'); ?>">
                                <?php echo $sortKey($statusText); ?><span class="badge <?php echo $badgeClass; ?>"><?php echo htmlspecialchars($statusText); ?></span>
                            </td>

                            <!-- Colonne Actions (Admin uniquement) -->
                            <td class="lc-actions" data-label="<?php echo htmlspecialchars($data['txt']['SYS_COL_ACTIONS'] ?? 'SYS_COL_ACTIONS'); ?>">
                                <div class="d-flex flex-row flex-wrap" style="gap: 5px;">
                                    <?php 
                                    $actions = $config['actions'] ?? [];
                                    
                                    // 1. Modifier (Admin)
                                    if (!empty($actions['editUrl'])): 
                                        $editUrl = str_replace(['{code}', '{id}'], [htmlspecialchars((string)$code), htmlspecialchars((string)$id)], $actions['editUrl']);
                                    ?>
                                        <a href="<?php echo $editUrl; ?>" class="button small info" title="<?php echo htmlspecialchars($data['txt']['SYS_BTN_EDIT'] ?? 'SYS_BTN_EDIT'); ?>">
                                            <span class="mif-pencil"></span>
                                        </a>
                                    <?php endif; ?>

                                    <?php 
                                    // 2. Mettre en brouillon (si valide, Admin)
                                    if ($isActive && !empty($actions['disableUrl'])): 
                                        $disableUrl = str_replace(['{code}', '{id}'], [rawurlencode((string)$code), rawurlencode((string)$id)], $actions['disableUrl']);
                                        $confirmMsg = $actions['disableConfirm'] ?? ($data['txt']['SYS_CONFIRM_DISABLE'] ?? 'SYS_CONFIRM_DISABLE');
                                    ?>
                                        <button type="button" 
                                                data-post-url="<?php echo htmlspecialchars($disableUrl); ?>"
                                                data-confirm="<?php echo htmlspecialchars($confirmMsg); ?>"
                                                class="button small warning" 
                                                title="<?php echo htmlspecialchars($data['txt']['SYS_BTN_DISABLE'] ?? 'SYS_BTN_DISABLE'); ?>">
                                            <span class="mif-cancel"></span>
                                        </button>
                                    <?php endif; ?>

                                    <?php 
                                    // 3. Publier (si brouillon, Admin)
                                    if (!$isActive && !empty($actions['activateUrl'])): 
                                        $activateUrl = str_replace(['{code}', '{id}'], [rawurlencode((string)$code), rawurlencode((string)$id)], $actions['activateUrl']);
                                        $confirmMsg = $actions['activateConfirm'] ?? ($data['txt']['SYS_CONFIRM_ACTIVATE'] ?? 'SYS_CONFIRM_ACTIVATE');
                                    ?>
                                        <button type="button" 
                                                data-post-url="<?php echo htmlspecialchars($activateUrl); ?>"
                                                data-confirm="<?php echo htmlspecialchars($confirmMsg); ?>"
                                                class="button small success" 
                                                title="<?php echo htmlspecialchars($data['txt']['SYS_BTN_ACTIVATE'] ?? 'SYS_BTN_ACTIVATE'); ?>">
                                            <span class="mif-checkmark"></span>
                                        </button>
                                    <?php endif; ?>

                                    <?php 
                                    // 4. Supprimer définitivement (Admin)
                                    if (!empty($actions['deleteUrl'])): 
                                        $deleteUrl = str_replace(['{code}', '{id}'], [rawurlencode((string)$code), rawurlencode((string)$id)], $actions['deleteUrl']);
                                        $confirmMsg = $actions['deleteConfirm'] ?? ($data['txt']['SYS_CONFIRM_DELETE'] ?? 'SYS_CONFIRM_DELETE');
                                    ?>
                                        <button type="button" 
                                                data-post-url="<?php echo htmlspecialchars($deleteUrl); ?>"
                                                data-confirm="<?php echo htmlspecialchars($confirmMsg); ?>"
                                                class="button small alert" 
                                                title="<?php echo htmlspecialchars($data['txt']['SYS_BTN_DELETE'] ?? 'SYS_BTN_DELETE'); ?>">
                                            <span class="mif-bin"></span>
                                        </button>
                                    <?php endif; ?>
                                </div>
                            </td>
                        <?php endif; ?>
                    </tr>
                <?php endforeach; ?>
            <?php else: ?>
                <tr>
                    <td colspan="<?php echo count($config['columns']) + (!empty($isAdmin) ? 2 : 0); ?>" class="text-center p-4 fg-gray">
                        Aucun enregistrement trouvé.
                    </td>
                </tr>
            <?php endif; ?>
        </tbody>
    </table>
    </div>

    <!-- Pagination & infos ("Affichage de X à Y sur Z"), toujours visibles sous le tableau -->
    <div id="<?php echo $paginationWrapperId; ?>" class="list-pagination-wrapper"></div>
<?php
$listContent = ob_get_clean();

// Délégation au template maître universel de page
$pageConfig = [
    'pageClass'         => 'list-page p-4',
    'maxWidth'          => $config['maxWidth'] ?? 'none',
    'breadcrumbs'       => $config['breadcrumbs'] ?? null,
    'moduleTitle'       => $config['moduleTitle'] ?? null,
    'moduleUrl'         => $config['moduleUrl'] ?? null,
    'moduleIcon'        => $config['moduleIcon'] ?? null,
    'listTitle'         => $config['title'] ?? '',
    'listUrl'           => $config['listUrl'] ?? '',
    'listIcon'          => $config['icon'] ?? 'mif-table',
    'pageTitle'         => $config['title'] ?? null,
    'pageIcon'          => $config['icon'] ?? null,
    'headerActionsHtml' => $headerActionsHtml,
    'content'           => $listContent,
];

require __DIR__ . '/page_template.php';