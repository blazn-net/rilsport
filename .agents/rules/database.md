# Règles BDD Impératives — Projet RIL Sport

Ces règles sont strictement obligatoires pour toute création, modification ou vérification de base de données PostgreSQL dans le projet.

## 1. Statut Obligatoire par Entité
- **Toute table métier/données DOIT posséder une colonne `status_id`** vers la table commune `t_system_status` (0 = brouillon, visible par l'admin seul ; 1 = valide, visible par tout le monde) :
  ```sql
  status_id INT NOT NULL DEFAULT 0,
  CONSTRAINT fk_[module]_[objet]_status FOREIGN KEY (status_id) REFERENCES t_system_status(id) ON DELETE RESTRICT
  ```
- Pas de table de statuts par objet (pour l'instant). Libellés : `SYS_STATUS_DRAFT`, `SYS_STATUS_VAL`.
- Données de référence des scripts : `status_id = 1` explicite. Base existante : bloc `DO $$` gardé par l'existence de la contrainte nommée.
- PHP : `Core\Status::DRAFT` / `Core\Status::VAL`, jamais de chiffre en dur.

## 2. Traductions Fixes d'Interface UI
- Chaque module DOIT posséder sa paire de tables UI :
  - `t_[module]_text_key (text_code VARCHAR(100) PRIMARY KEY)`
  - `t_[module]_text (text_code VARCHAR(100), lang_code VARCHAR(5), text_label TEXT, PRIMARY KEY(text_code, lang_code))`
- Tout libellé de l'interface (boutons, colonnes, messages d'erreur, statuts, infobulles) DOIT être inséré dans `t_[module]_text` pour chaque langue active (`fr`, `en`, `es`).
- Aucun texte utilisateur ne doit être codé en dur dans les fichiers PHP/HTML. Si une clé manque dans le dictionnaire, afficher son code (`$data['txt']['CLE'] ?? 'CLE'`), jamais un texte de secours en dur.
- Le format des codes de traduction est impérativement : `{OBJET}_{TYPE}_{NOM}` en majuscules (ex: `USER_LBL_NAME`, `USER_BTN_INVITE`).

## 3. Données Traduisibles Métier (`_i18n`)
- Pour les champs textuels dynamiques saisis par l'utilisateur (nom, description, bio...) :
  - Créer systématiquement une table `t_[module]_[objet]_i18n`.
  - Clé primaire composite : `([objet]_id, lang_code)`.
  - FK CASCADE vers la table principale et vers `t_lang_lang(lang_code)`.

## 4. Colonnes d'Audit
- Toute table principale DOIT comporter :
  ```sql
  created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  created_by  INT       DEFAULT NULL,
  modified_at TIMESTAMP DEFAULT NULL,
  modified_by INT       DEFAULT NULL,
  FOREIGN KEY (created_by)  REFERENCES t_user_user(id) ON DELETE SET NULL,
  FOREIGN KEY (modified_by) REFERENCES t_user_user(id) ON DELETE SET NULL
  ```

## 5. Ré-entrance des Scripts SQL
- Tout script SQL doit pouvoir s'exécuter 2 fois consécutives sans erreur :
  - `CREATE TABLE IF NOT EXISTS`
  - `CREATE INDEX IF NOT EXISTS`
  - `INSERT ... ON CONFLICT (...) DO NOTHING` pour les données de référence/statuts/rôles.
  - `INSERT ... ON CONFLICT (text_code, lang_code) DO UPDATE SET text_label = EXCLUDED.text_label` pour les traductions d'interface.
  - Toujours réaligner les séquences après les inserts avec `setval()`.

## 6. Documentation des Dépendances
- Tout module contenant un script SQL DOIT posséder et maintenir à jour son fichier `module/[module]/md_dependencies.md`.
- Après toute modification d'un script SQL de module, régénérer `database/install.sql` : `php database/build_install.php` (ne jamais le modifier à la main).
