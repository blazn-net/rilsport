<!DOCTYPE html>
<html lang="<?php echo $_SESSION['lang'] ?? 'fr'; ?>">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
    <!-- Configuration Locale de Metro UI -->
    <meta name="metro4:locale" content="<?php echo (isset($_SESSION['lang']) && $_SESSION['lang'] == 'en') ? 'en-US' : ((isset($_SESSION['lang']) && $_SESSION['lang'] == 'es') ? 'es-MX' : 'fr-FR'); ?>">
    <!-- Jeton CSRF : lu par le script des actions POST (footer.php) -->
    <meta name="csrf-token" content="<?php echo htmlspecialchars(\Core\Csrf::token()); ?>">
    <title><?php echo isset($data['title']) ? $data['title'] : SITENAME; ?></title>
    <!-- Metro UI v5 CSS et Icônes -->
    <link rel="stylesheet" href="https://cdn.metroui.org.ua/current/metro.css">
    <link rel="stylesheet" href="https://cdn.metroui.org.ua/current/icons.css">
    <!-- Emojis/Drapeaux (Windows ne les affichant pas nativement) -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/flag-icons/7.1.0/css/flag-icons.min.css">
    <link rel="stylesheet" href="<?php echo URLROOT; ?>/style.css?v=<?php echo time(); ?>">
</head>
<body class="bg-light">

<div id="navview" data-role="navview" data-expand-point="md">
    <script>
        // Mobile : menu masqué, ouvert par-dessus la page avec le bouton hamburger (classe menu-open, style.css).
        // Doit précéder le chargement de Metro UI.
        (function () {
            var nav = document.getElementById('navview');
            var mobile = window.matchMedia('(max-width: 768px), (max-height: 500px)');

            function setOpen(open) {
                nav.classList.toggle('menu-open', open);
                var button = nav.querySelector('.nav-toggle');
                if (button) {
                    button.setAttribute('aria-expanded', open ? 'true' : 'false');
                }
            }

            // Sur mobile, le menu garde toujours ses libellés : Metro UI ne doit pas le réduire aux icônes.
            // La classe handmade empêche Metro UI de changer cet état aux redimensionnements.
            function keepExpanded() {
                if (mobile.matches && (!nav.classList.contains('expanded') || nav.classList.contains('compacted')
                        || !nav.classList.contains('handmade'))) {
                    nav.classList.remove('compacted');
                    nav.classList.add('expanded', 'handmade');
                }
            }
            new MutationObserver(keepExpanded).observe(nav, { attributes: true, attributeFilter: ['class'] });
            keepExpanded();

            mobile.addEventListener('change', function (e) {
                setOpen(false);
                if (e.matches) {
                    keepExpanded();
                    return;
                }
                // Retour sur grand écran : état choisi par l'utilisateur (mémorisé par Metro UI)
                var compact = !!window.Metro && Metro.storage.getItem('navview:compacted') === true;
                nav.classList.toggle('expanded', !compact);
                nav.classList.toggle('compacted', compact);
                nav.classList.toggle('handmade', compact);
            });

            // Phase de capture : sur mobile, le clic ne doit pas atteindre Metro UI (repli en icônes)
            nav.addEventListener('click', function (e) {
                if (!mobile.matches || !e.target.closest('.nav-toggle, .pull-button, .menu-backdrop')) {
                    return;
                }
                e.stopPropagation();
                setOpen(!nav.classList.contains('menu-open'));
            }, true);
            document.addEventListener('keydown', function (e) {
                if (e.key === 'Escape' && nav.classList.contains('menu-open')) {
                    setOpen(false);
                }
            });
            // Retour à la page précédente : le navigateur peut la réafficher avec le menu ouvert
            window.addEventListener('pageshow', function () {
                setOpen(false);
            });
        })();
    </script>

