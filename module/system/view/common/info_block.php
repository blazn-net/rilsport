<?php
/**
 * Bloc repliable des fiches (Infos, audit) : un champ par ligne, icône et libellé puis valeur.
 *
 * Variables attendues :
 * - $infoRows    : [['icon' => icône Metro (optionnelle), 'label' => libellé, 'value' => texte,
 *                  'url' => lien (optionnel)], ...] ;
 *                  les valeurs vides ne sont pas affichées
 * - $infoSummary : textes affichés sur la ligne du titre quand le bloc est replié (les vides sont ignorés)
 * - $infoTitle   : titre (défaut : SYS_INFOS)
 * - $infoIcon    : icône du titre (défaut : mif-info)
 * - $infoClosed  : true = toujours replié à l'ouverture ; sinon ouvert sur grand écran et
 *                  replié sur mobile (même condition que .list-cards dans style.css)
 */
$infoRows    = array_filter($infoRows ?? [], fn($row) => trim((string)($row['value'] ?? '')) !== '');
$infoTitle   = $infoTitle ?? $data['txt']['SYS_INFOS'] ?? 'SYS_INFOS';
$infoIcon    = $infoIcon ?? 'mif-info';
$infoClosed  = !empty($infoClosed);
$infoSummary = array_filter($infoSummary ?? [], fn($text) => trim((string)$text) !== '');
if (!empty($infoRows)): ?>
<details class="info-block mb-4"<?php echo $infoClosed ? '' : ' open'; ?>>
    <summary>
        <span class="info-block-title"><span class="<?php echo htmlspecialchars($infoIcon); ?> mr-1"></span><?php echo htmlspecialchars($infoTitle); ?></span>
        <span class="info-block-summary"><?php echo htmlspecialchars(implode(' · ', $infoSummary)); ?></span>
    </summary>
    <dl>
        <?php foreach ($infoRows as $row): ?>
            <div>
                <dt><?php if (!empty($row['icon'])): ?><span class="<?php echo htmlspecialchars($row['icon']); ?> mr-1"></span><?php endif; ?><?php echo htmlspecialchars($row['label']); ?></dt>
                <dd><?php if (!empty($row['url'])): ?><a href="<?php echo htmlspecialchars($row['url']); ?>"<?php echo str_starts_with($row['url'], 'http') && !str_starts_with($row['url'], URLROOT) ? ' target="_blank" rel="noopener"' : ''; ?>><?php echo htmlspecialchars((string)$row['value']); ?></a><?php else: ?><?php echo htmlspecialchars((string)$row['value']); ?><?php endif; ?></dd>
            </div>
        <?php endforeach; ?>
    </dl>
</details>
<?php if (!$infoClosed): ?>
<script>
    if (window.matchMedia('(max-width: 768px), (max-height: 500px)').matches) {
        document.currentScript.previousElementSibling.removeAttribute('open');
    }
</script>
<?php endif; ?>
<?php endif;
