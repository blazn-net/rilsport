---
name: form-page
description: >
  Standards complets pour créer ou modifier une page Entity (fiche individuelle View / Edit / Add) dans RIL Sport.
  Lire OBLIGATOIREMENT avant toute création ou modification d'une fiche d'entité.
  Couvre : le template parent universel entity_template.php, le contrôleur Core\EntityController, les 3 modes (add/view/edit), en-tête, mode View sans input, formulaire Edit/Add, boutons, contrôleur, modèle, checklist.
---

# Skill : Pages Entity (View / Edit / Add) — RIL Sport

## Quand utiliser ce skill

Activer ce skill dès que la tâche implique :
- Créer ou modifier une **page Entity** (fiche individuelle View / Edit / Add)
- Créer ou modifier une **page View** (fiche consultation sans input)
- Créer ou modifier une **page Form** (formulaire création/édition)
- Gérer un **contrôleur d'objet singulier** (`extends Core\EntityController`)

> Pour les pages List (tableau), utiliser le skill `list-page`.

---

## 1. Principe : Template Parent Universel `entity_template.php`

Toute fiche objet est gérée dans **un seul fichier** `[objet].php` qui hérite du template parent :
`module/system/view/common/entity_template.php` (qui s'appuie sur le wrapper universel `page_template.php`).

Ce template centralise et standardise :
- L'en-tête avec fil d'Ariane responsive Metro UI (`Accueil / Module / Entité` en View, complété par `Modifier` ou `Ajouter` en Form) et boutons d'actions.
- Les alertes flash (`message` et `error`).
- Le mode **VIEW** : card blanche, avatar/logo circulaire coloré, nom, code monospace, badge statut (vert Actif / gris Inactif), divider, corps de lecture, et panneau d'audit replié par défaut.
- Le mode **EDIT / ADD** : card blanche, conteneur `<form>`, panneau d'audit replié par défaut (en `edit`), boutons de validation verts (`button success`) et annulation neutres (`button secondary`).

---

## 2. Les 3 modes dans un seul fichier

| Mode | Accès | Description |
|------|-------|-------------|
| `view` | Tous | Fiche consultation, lecture seule, **aucun input** |
| `edit` | Admin | Formulaire pré-rempli, modification (Code verrouillé) |
| `add` | Admin | Formulaire vide, création (Code requis) |

Le contrôleur détermine le mode et le passe dans `$data['mode']`.

---

## 3. Structure type d'un fichier Vue (`[objet].php`)

```php
<?php
/**
 * Vue : [Objet] (Consultation View & Formulaire Add/Edit)
 * Utilise le template parent universel form_template.php
 */

$item = $data['objet'] ?? null;

$formConfig = [
    'mode'       => $data['mode'] ?? 'view',
    'item'       => $item,
    'icon'       => 'mif-calendar',
    'viewTitle'  => 'Fiche : ' . htmlspecialchars($item->name ?? ''),
    'editTitle'  => $data['txt']['MODULE_EDIT_OBJ_TITLE'] ?? 'MODULE_EDIT_OBJ_TITLE',
    'addTitle'   => $data['txt']['MODULE_ADD_OBJ_TITLE'] ?? 'MODULE_ADD_OBJ_TITLE',
    'backUrl'    => URLROOT . '/module/objets',
    'editUrl'    => isset($item->id) ? URLROOT . '/module/objet/edit/' . (int)$item->id : null,
    'cancelUrl'  => isset($item->id) ? URLROOT . '/module/objet/' . (int)$item->id : URLROOT . '/module/objets',
    'formAction' => URLROOT . '/module/objet' . (($data['mode'] === 'edit' && isset($item->id)) ? '/' . (int)$item->id : ''),

    // Avatar / Icône en mode View (optionnel, prend $icon par défaut)
    'viewAvatarIcon' => 'mif-calendar',

    // ── Mode VIEW : Consultation pure (Zéro input) ──────────────────────────
    'viewContent' => function($item, $data) { ?>
        <div class="row">
            <div class="cell-md-6 mb-3">
                <div class="p-3" style="background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 6px;">
                    <div class="text-muted text-upper text-bold" style="font-size: 11px; letter-spacing: 0.5px;">
                        <span class="mif-tag fg-emerald mr-1"></span> Libellé du champ
                    </div>
                    <div class="mt-1 text-bold" style="font-size: 18px; color: #1e293b;">
                        <?php echo !empty($item->field) ? htmlspecialchars($item->field) : '—'; ?>
                    </div>
                </div>
            </div>
        </div>
    <?php },

    // ── Mode EDIT / ADD : Formulaire interactif (Admin) ──────────────────────
    'formContent' => function($item, $data, $mode) { ?>
        <div class="form-group">
            <label class="text-bold"><?php echo $data['txt']['MODULE_CODE_LABEL'] ?? 'MODULE_CODE_LABEL'; ?></label>
            <input type="text" name="code" data-role="input" placeholder="ex: CODE_OBJET" maxlength="50"
                   value="<?php echo htmlspecialchars($item->code ?? ''); ?>"
                   <?php echo ($mode === 'edit') ? 'readonly' : 'required'; ?>>
            <?php if ($mode === 'edit'): ?>
                <small class="fg-gray d-block mt-1"><span class="mif-lock mr-1"></span> Le code ne peut plus être modifié après la création.</small>
            <?php else: ?>
                <small class="fg-gray d-block mt-1">Identifiant unique (lettres, chiffres, tirets).</small>
            <?php endif; ?>
        </div>

        <div class="form-group mt-3">
            <label class="text-bold"><?php echo $data['txt']['MODULE_NAME_LABEL'] ?? 'MODULE_NAME_LABEL'; ?></label>
            <input type="text" name="name" data-role="input" placeholder="ex: Nom complet" maxlength="100"
                   value="<?php echo htmlspecialchars($item->name ?? ''); ?>" required>
        </div>

        <?php if ($mode === 'edit'): ?>
        <div class="form-group mt-3">
            <label class="text-bold"><?php echo $data['txt']['SYS_STATUS_LABEL'] ?? 'SYS_STATUS_LABEL'; ?></label>
            <select name="status_id" data-role="select">
                <option value="1" <?php echo (isset($item->status_id) && (int)$item->status_id === 1) ? 'selected' : ''; ?>>
                    <?php echo $data['txt']['SYS_STATUS_ACTIVE'] ?? 'SYS_STATUS_ACTIVE'; ?>
                </option>
                <option value="2" <?php echo (isset($item->status_id) && (int)$item->status_id === 2) ? 'selected' : ''; ?>>
                    <?php echo $data['txt']['SYS_STATUS_INACTIVE'] ?? 'SYS_STATUS_INACTIVE'; ?>
                </option>
            </select>
        </div>
        <?php endif; ?>
    <?php }
];

require 'module/system/view/common/entity_template.php';
```

---

## 4. Clés de configuration `$formConfig`

| Clé | Requis | Description |
|-----|--------|-------------|
| `mode` | OUI | `'view'`, `'edit'`, ou `'add'` (défaut: `$data['mode']`) |
| `item` | OUI | Entité métier (objet ou tableau) |
| `icon` | OUI | Icône Metro UI principale (ex: `mif-calendar`, `mif-trophy`) |
| `viewTitle` | Recommandé | Titre en consultation (ex: `'Fiche : ' . $item->name`) |
| `editTitle` | Recommandé | Titre en édition (ex: `'Modifier la saison'`) |
| `addTitle` | Recommandé | Titre en création (ex: `'Ajouter une saison'`) |
| `backUrl` | OUI | URL du bouton Retour en en-tête (ex: `URLROOT . '/module/objets'`) |
| `editUrl` | Si view | URL d'édition pour le bouton Modifier en mode view (`/module/objet/edit/{id}`) |
| `cancelUrl` | Optionnel | URL du bouton Annuler (défaut : vue en edit, ou liste en add) |
| `formAction` | OUI (edit/add) | Cible `action="..."` du formulaire POST |
| `viewAvatarIcon` | Optionnel | Icône du cercle avatar en view (défaut: `icon`) |
| `viewAvatarHtml` | Optionnel | HTML sur-mesure pour logo/image dans l'avatar en view |
| `viewContent` | OUI (view) | `function($item, $data)` générant les champs de consultation |
| `formContent` | OUI (form) | `function($item, $data, $mode)` générant les inputs du formulaire |
| `showAudit` | Optionnel | `true` par défaut, affiche le panneau d'audit automatique |

---

## 5. Mode VIEW — Consultation (règles strictes)

- **Règle stricte de parité de visibilité (List vs Entity)** : Les champs visibles ou non visibles doivent être **strictement identiques** entre la page List et la fiche Entity pour un même profil d'utilisateur (visiteur vs administrateur).
- **Identifiant technique (`id`)** : L'ID numérique dans l'en-tête est visible **uniquement pour les administrateurs** (`!empty($isAdmin)`). Les visiteurs et non-admins ne voient que le code métier et le nom.
- **Badge Statut (`status_id`)** : Le badge de statut dans l'en-tête est visible **uniquement pour les administrateurs** (`!empty($isAdmin)`). Il est totalement masqué pour les visiteurs et non-administrateurs, à l'identique de la colonne « Statut » du grid List.
- **Bouton Modifier** : Présent en haut à droite de l'en-tête pour les administrateurs (`button info`, bleu, `mif-pencil`).
- **ZÉRO balise d'entrée** : Interdiction totale de `<input>`, `<select>`, `<textarea>`, même `readonly` ou `disabled`.
- **ZÉRO bouton `submit`**.
- Données présentées sous forme de **blocs d'information stylisés** (`style="background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 6px;"`), textes avec icônes colorées, et badges.
- **Données métier protégées** : Toute donnée masquée aux visiteurs sur la liste doit également être conditionnée à `$isAdmin` dans `viewContent`.
- **Panneau d'audit** : Automatiquement affiché et **replié par défaut** (`data-collapsed="true"`).
- **Fil d'Ariane responsive Metro UI** (`<ul class="breadcrumbs">`) : Chaque nœud comporte une icône et son libellé (`Accueil`, `Module`, `Objet au pluriel`). Sur mobile (≤ 414px), seules les icônes sont affichées (libellés `.caption` masqués), avec infobulle `title`.

---

## 6. Mode EDIT / ADD — Formulaire (ergonomie)

- **Champs dans une card** : Formulaire encapsulé dans une carte propre avec padding.
- **Champ Code** :
  - En mode `edit` : `readonly`, avec avertissement `<small><span class="mif-lock"></span> Code non modifiable.</small>`.
  - En mode `add` : `required`, actif pour saisie initiale.
- **Champ Statut** : Présent uniquement en mode `edit` via `<select name="status_id">`.
- **Panneau d'audit** : Affiché en mode `edit` uniquement, et **replié par défaut** (`data-collapsed="true"`).
- **Boutons standardisés en pied de formulaire** :
  - Validation : **`button success` (vert)** avec disquette `mif-floppy-disk` (« Enregistrer » en add, « Mettre à jour » en edit).
  - Annulation : **`button secondary`** avec icône `mif-cancel` (« Annuler »).

---

## 7. Conventions Boutons — Form & View

| Bouton | Classe | Icône | Contexte | Destination |
|--------|--------|-------|---------|-------------|
| **Modifier** | `button info` (bleu) | `mif-pencil` | En-tête, mode View, admin only | `/module/objet/edit/{id}` |
| **Retour** | `button` (neutre) | `mif-arrow-left` | En-tête, tous modes | `/module/objets` |
| **Enregistrer** | `button success` (vert) | `mif-floppy-disk` | Pied form, mode Add | Soumission POST |
| **Mettre à jour** | `button success` (vert) | `mif-floppy-disk` | Pied form, mode Edit | Soumission POST |
| **Annuler** | `button secondary` (neutre) | `mif-cancel` | Pied form, Edit / Add | `/module/objet/{id}` (edit) ou `/module/objets` (add) |

---

## 8. Contrôleur d'Entité (`Core\EntityController`)

Tout contrôleur de fiche individuelle hérite de `Core\EntityController` :

```php
<?php
namespace Module\MonModule\Controller;

use Core\EntityController;

class MonObjet extends EntityController {
    private $model;

    public function __construct() {
        $this->model = $this->model('monmodule/MonObjet');
    }

    public function index($id = null, $action = null) {
        $txt     = $this->loadLanguages(['monmodule']);
        $isAdmin = $this->isAdmin();

        // Seuls les admins peuvent créer
        if (!$id && !$isAdmin) {
            die($txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
        }

        // Résolution canonique (priorité code métier, fallback ID avec redirection 302 automatique)
        $itemData = $this->resolveEntity(
            [$this->model, 'getObjectByCode'],
            [$this->model, 'getObjectById'],
            $id,
            'monmodule/monobjet',
            'monmodule/mesobjets',
            $action
        );

        $isPost = ($_SERVER['REQUEST_METHOD'] === 'POST');
        $mode   = $this->resolveMode($id, $action, $isPost);

        $data = [
            'txt'     => $txt,
            'title'   => ($id ? ($mode === 'edit' ? 'Modifier' : 'Fiche : ' . ($itemData['name'] ?? '')) : 'Ajouter') . ' - ' . SITENAME,
            'objet'   => $itemData ? (object)$itemData : null,
            'mode'    => $mode,
            'isAdmin' => $isAdmin,
            'error'   => $_SESSION['flash_error'] ?? '',
            'message' => $_SESSION['flash_message'] ?? '',
        ];

        if ($isPost) {
            if (!$isAdmin) {
                die($txt['USER_ERR_UNAUTHORIZED'] ?? 'USER_ERR_UNAUTHORIZED');
            }

            // Validation...
            if ($validationError) {
                $data['error'] = 'Erreur de saisie...';
                $data['objet'] = (object)$_POST; // préserver la saisie utilisateur
            } else {
                // Sauvegarde...
                if ($id) {
                    $this->model->updateObject($postData);
                    $_SESSION['flash_message'] = 'Modifié avec succès.';
                    return $this->redirect('monmodule/monobjet/' . urlencode($itemData['code'] ?? $id));
                } else {
                    $this->model->addObject($postData);
                    $_SESSION['flash_message'] = 'Créé avec succès.';
                    return $this->redirect('monmodule/mesobjets');
                }
            }
        }

        $this->renderEntity('monmodule/monobjet', $data);
    }
}
```

> La méthode `edit($id = null)` est **déjà héritée** par défaut de `Core\EntityController` (inutile de la réécrire).

---

## 9. Checklist avant livraison

- [ ] `[objet].php` utilise `require 'module/system/view/common/entity_template.php'`
- [ ] Le contrôleur hérite de `Core\EntityController` et appelle `$this->renderEntity(...)`
- [ ] Résolution d'entité via `$this->resolveEntity(...)` (code métier prioritaire, redirection 302 pour ID)
- [ ] En mode **View** : **aucun input**, blocs d'informations propres, panneau d'audit replié par défaut
- [ ] Parité List / Entity respectée : ID (#), badge Statut et informations admin sont visibles **uniquement pour les administrateurs** (`!empty($isAdmin)`)
- [ ] En mode **Edit/Add** : champ Code `readonly` en edit, boutons de soumission `button success` (vert)
- [ ] Bouton d'annulation présent en pied de formulaire (`button secondary`)
- [ ] Bouton « Modifier » visible uniquement pour les admins en mode View
- [ ] Bouton « Retour » présent dans tous les modes vers la liste
- [ ] Redirection après Edit vers `/module/objet/{code}` (mode View) avec flash success
- [ ] En cas d'erreur de validation POST, l'utilisateur reste sur le formulaire `edit`/`add` avec ses saisies préservées
- [ ] Responsive mobile : boutons avec icônes ergonomiques, cibles tactiles adaptées

