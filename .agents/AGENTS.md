# Rules — Projet RIL Sport

Ce fichier définit les règles principales du projet RIL Sport pour les agents d'assistance.
Les directives complètes sont détaillées dans le dossier [doc/](file:///c:/wamp64/www/rilsport/doc/) et répliquées dans [.agents/rules/](file:///c:/wamp64/www/rilsport/.agents/rules/).

---

## 1. Règles Fondamentales Base de Données

- **Statut obligatoire par entité** : Toute table de données/métier DOIT comporter `status_id INT NOT NULL DEFAULT 1` avec clé étrangère vers sa table dédiée `t_[module]_[objet]_status`.
- **Traductions UI fixes** : Chaque module possède `t_[module]_text_key` et `t_[module]_text`. Aucun texte d'interface en dur dans le code PHP/HTML. Clés de type `{OBJET}_LBL_...`, `{OBJET}_BTN_...`, etc. Toute clé utilisée est déclarée et traduite (fr/en/es) dans le SQL du module. Si la clé est absente du dictionnaire, on affiche son code : `$data['txt']['CLE'] ?? 'CLE'`, jamais un texte en dur. `Language::load()` gère déjà le repli (langue courante, sinon langue par défaut, sinon code). Les gabarits communs (`module/system/view/`) n'utilisent que des clés `SYS_`, toujours chargées.
- **Traductions métier dynamiques** : Tables suffixées en `_i18n` : `t_[module]_[objet]_i18n`.
- **Champs d'audit** : `created_at`, `created_by`, `modified_at`, `modified_by` sur toute entité principale.
- **Ré-entrance des scripts SQL** : Tous les scripts doivent pouvoir s'exécuter 2 fois consécutives sans erreur (`CREATE TABLE IF NOT EXISTS`, `ON CONFLICT (...) DO NOTHING` ou `DO UPDATE`, mise à jour des séquences `setval`).
- **Nommage des tables** : Format obligatoire `t_[module]_[objet]`.
- **Maintenance de `md_dependencies.md`** : Chaque module possède et maintient son fichier `module/[module]/md_dependencies.md`.

---

## 2. Règles d'Architecture, Interface et Navigation

- **1 module = N objets**. Structure standard : `controller/` (`[Objets].php` extends `Core\ListController`, `[Objet].php` extends `Core\EntityController`), `model/`, `view/`, `database/[nom].sql`, `md_dependencies.md`, `test_plan.md`.
- **1 objet = 1 page List + 1 page Entity**.
- **Liens de navigation (`navview.php`)** :
  - Toute page List impose un lien dans `module/system/view/navview.php`.
  - Intitulé impératif au **pluriel direct** de l'objet (ex: `Sports`, `Clubs`, `Utilisateurs`) et **JAMAIS** la mention « Gestion [Objet] ».
- **Dualité des Fiches Entity : Consultation (`View`) vs Formulaire (`Edit` / `Add`)** :
  - **Consultation (`View`)** : Textes et badges HTML purs, **interdiction formelle** de balises `<input>`, `<select>`, `<textarea>` (même `readonly` ou `disabled`), aucun bouton de soumission.
  - **Formulaire (`Edit` / `Add`)** : Éléments interactifs réservés aux utilisateurs avec privilèges d'édition (Admins).
- **Règle de Parité Stricte de Visibilité (List vs Entity)** :
  - Les champs, colonnes et informations visibles ou non visibles doivent être **strictement identiques** entre la page List et la page Entity pour chaque profil d'utilisateur (visiteurs vs administrateurs).
  - **Identifiant technique (`id` / `#`)** : La colonne `#` (`id`) sur la page List ET la mention de l'ID technique sur la fiche Entity (mode View) sont visibles **uniquement pour les administrateurs** (`!empty($isAdmin)`), totalement masqués pour les non-admins. Même règle pour le **code métier** (colonnes de type `code`, code sur la fiche) : les non-admins ne voient que le nom.
  - **Statut (`status_id`)** : La colonne « Statut » sur la page List ET le badge « Statut » dans l'en-tête de la fiche Entity (mode View) sont visibles **uniquement pour les administrateurs** (`!empty($isAdmin)`), totalement masqués pour les non-admins sur les deux pages.
  - **Actions & Modification** : Le bouton « + Ajouter » et la colonne « Actions » sur la page List, ainsi que le bouton « Modifier » et l'accès aux formulaires interactifs (`Edit` / `Add`) sur la page Entity, sont réservés **uniquement aux administrateurs**.
  - **Données métier** : Tout champ ou donnée restreinte aux administrateurs sur la page List doit l'être également sur la page Entity (et inversement). Zéro fuite d'information d'administration vers les visiteurs sur la fiche Entity.
- **Template Maître de Page (`page_template.php`)** :
  - Wrapper universel qui centralise la balise `<main>`, le fil d'Ariane responsive Metro UI (`ul.breadcrumbs`), les boutons d'action d'en-tête et les alertes flash.
  - `list_template.php` et `entity_template.php` s'appuient dessus pour garantir une cohérence visuelle totale.
- **Pages List standardisées (`list_template.php`)** :
  - Toute page List s'appuie de préférence sur le template universel `module/system/view/common/list_template.php`.
  - Le clic sur le nom de l'objet dans la liste ouvre **toujours** la fiche en mode **Consultation (`View`)** pour tous (visiteurs et admins).
  - Le mode Édition (`Edit`) est accessible aux admins via le bouton Modifier (crayon `mif-pencil`) de la colonne Actions ou via le bouton « Modifier » en haut de la fiche `View`.
  - Le **bouton « + Ajouter »**, la colonne **Actions**, la colonne **Statut** et la colonne **`#` (`id`)** sont visibles **uniquement pour les administrateurs** (`!empty($isAdmin)`), totalement masqués pour les non-admins.
  - Libellés de dates : Intitulés concis « Début » et « Fin » (et non « Date de début / fin »).
- **Fiches Individuelles Entity standardisées (`entity_template.php`)** :
  - Toute fiche individuelle s'appuie obligatoirement sur le template universel `module/system/view/common/entity_template.php`.
  - Les contrôleurs héritent de `Core\EntityController` avec résolution prioritaire par code métier et redirection 302 pour les IDs.
  - **Mode View (Consultation)** : Zéro balise d'entrée (`<input>`, `<select>`), textes et blocs d'informations stylisés, panneau d'audit replié par défaut, mention de l'ID, badge Statut et bouton Modifier (bleu `button info`) visibles **uniquement pour les administrateurs** (`!empty($isAdmin)`).
  - **Mode Edit / Add (Formulaire)** : Formulaire dans une card réservé aux administrateurs, champ Code `readonly` en mode édition, validation stricte, boutons de pied Enregistrer/Mettre à jour (vert `button success`, `mif-floppy-disk`) et Annuler (neutre `button secondary`, `mif-cancel`).
- **Règles Mobile First (Point [20260908-2319]) — Viewport étroit ≤ 414px** :
  - **Boutons avec icône seule** : Sur mobile (≤ 414px), les boutons n'affichent **que leur icône** (pas de texte, classe `.btn-text` masquée), format carré ergonomique 36×36px avec infobulle `title`.
  - **Listes en cartes** (largeur ≤ 768px, ou hauteur ≤ 500px : téléphone en paysage) : sur les pages List, chaque ligne devient une carte entièrement cliquable, sans défilement horizontal. Chaque colonne utile déclare sa place avec la clé `card` (`media`, `title`, `info`, `full`) dans `$listConfig['columns']` ; les autres sont masquées sur mobile. Filtres repliés à l'ouverture. Styles `.list-cards` dans `style.css`.
  - **Tableaux qui restent des tableaux** (classement, tableaux des fiches) : réduits aux colonnes qui tiennent à l'écran. Le défilement horizontal du seul tableau reste un dernier recours, jamais celui de la page.
  - Zéro débordement horizontal global sur la page (`main { overflow-x: hidden !important; }`).
  - Cibles tactiles ≥ 44px, volet `NavView` replié en hamburger et fermeture au tap extérieur.

- **Protection CSRF** : tout formulaire POST inclut `\Core\Csrf::field()`. Les actions qui modifient des données (suppression, désactivation, déconnexion…) passent par `data-post-url` (POST + jeton), jamais par un lien GET. Détails : `doc/architecture_rules.md` §4.F.

---

## 3. Conventions de Vocabulaire et Nommage

- **Pluriel = Page List** (ex: `Users`, `Sports`, route `/[module]/[objets]`, classe `extends Core\ListController`).
- **Singulier = Page Entity** (ex: `User`, `Sport`, route consultation `/[module]/[objet]/[code]`, route édition `/[module]/[objet]/edit/[code]`, route création `/[module]/[objet]`, classe `extends Core\EntityController`).
- Classes PHP en PascalCase, méthodes en camelCase.

---

## 4. Suivi des Tâches & Issues

Le suivi des tâches s'effectue via les **GitHub Issues** (`blazn-net/rilsport/issues`) et le **GitHub Project** (`https://github.com/users/blazn-net/projects/2`).
Pour les sous-tâches, elles sont gérées comme de vraies Sub-issues GitHub liées hiérarchiquement à leur tâche parente.

---

## 5. Skills disponibles

Les skills sont des guides detailles a lire avant d'entreprendre certaines taches.

| Skill | Chemin | Quand l'utiliser |
|-------|--------|-----------------|
| `list-page` | `.agents/skills/list-page/SKILL.md` | Avant toute creation ou modification d'une **page List** (tableau de donnees) |
| `form-page` | `.agents/skills/form-page/SKILL.md` | Avant toute creation ou modification d'une **page Form ou View** (fiche individuelle) |

> **IMPORTANT** :
> - Avant de creer/modifier une **page List** -> lire `.agents/skills/list-page/SKILL.md`
> - Avant de creer/modifier une **page Form/View** -> lire `.agents/skills/form-page/SKILL.md`
> - Pour un **nouveau module complet** -> lire les deux skills