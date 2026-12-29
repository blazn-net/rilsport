<?php
/**
 * Génère database/install.sql à partir des scripts des modules.
 * À relancer après toute modification d'un script SQL de module :
 *     php database/build_install.php
 */

if (PHP_SAPI !== 'cli') {
    http_response_code(403);
    exit;
}

// Ordre des dépendances (voir les md_dependencies.md). Les données de test sont exclues.
$modules = ['lang', 'system', 'user', 'zone', 'main', 'sport'];

$header = <<<'SQL'
-- ============================================================
-- RIL Sport : installation complète sur une base vierge
-- ============================================================
-- FICHIER GÉNÉRÉ par database/build_install.php : ne pas le modifier,
-- modifier les scripts des modules puis relancer le générateur.
--
-- La base (UTF-8) doit exister et être vide. Tout se fait dans une seule
-- transaction : en cas d'erreur, rien n'est installé.
-- Mise à jour d'une base existante : relancer les scripts des modules.
-- ============================================================

BEGIN;

SET LOCAL client_encoding = 'UTF8';

DO $$
BEGIN
    IF to_regclass('t_lang_lang') IS NOT NULL OR to_regclass('t_system_module') IS NOT NULL THEN
        RAISE EXCEPTION 'RIL Sport est déjà installé dans cette base : installation annulée, aucune donnée modifiée.';
    END IF;
END $$;

SQL;

$sql = str_replace("\r\n", "\n", $header);
foreach ($modules as $module) {
    $path = "module/$module/database/$module.sql";
    $content = file_get_contents(dirname(__DIR__) . '/' . $path);
    if ($content === false) {
        fwrite(STDERR, "Fichier illisible : $path\n");
        exit(1);
    }
    $sql .= "\n-- >>>>>>>>>> $path\n\n" . trim(str_replace("\r\n", "\n", $content)) . "\n";
}
$sql .= "\nCOMMIT;\n";

if (file_put_contents(__DIR__ . '/install.sql', $sql) === false) {
    fwrite(STDERR, "Écriture impossible : database/install.sql\n");
    exit(1);
}
echo "database/install.sql généré (" . count($modules) . " modules)\n";
