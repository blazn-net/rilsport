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
        // Téléphone en paysage (écran peu haut) : menu replié à l'ouverture et après une rotation.
        // Doit précéder le chargement de Metro UI.
        (function () {
            var nav = document.getElementById('navview');
            var shortScreen = window.matchMedia('(max-height: 500px)');
            if (shortScreen.matches) {
                nav.setAttribute('data-initial-view', 'compact');
            }
            // À la rotation, Metro UI déplie le menu dès que la largeur le permet ;
            // la classe handmade l'empêche de le refaire aux redimensionnements suivants.
            shortScreen.addEventListener('change', function (e) {
                if (e.matches) {
                    nav.classList.remove('expanded');
                    nav.classList.add('compacted', 'handmade');
                }
            });
        })();
    </script>

