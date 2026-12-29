# Conventions de Nommage et Vocabulaire — Projet RIL Sport

Ce document recense les règles impératives de vocabulaire, de nommage de fichiers, de classes, de routes URL et de base de données.

---

## 1. Règle du Singulier / Pluriel

### A. Pages List (Tableaux) = Pluriel
- Fait référence au tableau récapitulatif listant tous les objets.
- Terme employé : **Nom de l'objet au pluriel** (ex: `Users`, `Sports`, `Langs`, `Clubs`).
- Route URL : `/[module]/[objets]` (ex: `/user/users`, `/sport/sports`).

### B. Pages Entity (Fiche Individuelle : View / Edit / Add) = Singulier
- Fait référence à la fiche d'une entité unique, gérant la consultation (View) sans champ de saisie, et le formulaire (Edit / Add) pour les administrateurs.
- Terme employé : **Nom de l'objet au singulier** (ex: `User`, `Sport`, `Lang`, `Club`).
- Contrôleur : hérite obligatoirement de `Core\EntityController`.
- Route URL Consultation : `/[module]/[objet]/[code]` (ex: `/sport/club/psg`, `/sport/season/2027`).
- Route URL Édition : `/[module]/[objet]/edit/[code]` (ex: `/sport/club/edit/psg`).
- Route URL Ajout : `/[module]/[objet]` (ex: `/sport/club`).
- Note canonique : les identifiants numériques sont acceptés mais redirigent automatiquement en 302 vers le code métier (ex: `/sport/season/5` $\rightarrow$ `/sport/season/test`).

---

## 2. Conventions en Base de Données

| Élément | Règle | Exemple |
|---|---|---|
| **Table principale** | `t_[module]_[objet]` | `t_user_user`, `t_sport_sport`, `t_lang_lang` |
| **Table de statut** | `t_[module]_[objet]_status` | `t_user_user_status`, `t_sport_sport_status` |
| **Table de traduction i18n** | `t_[module]_[objet]_i18n` | `t_sport_sport_i18n`, `t_zone_zone_i18n` |
| **Table de liaison N-N** | `t_[module]_[objetA]_[objetB]` | `t_user_user_role`, `t_sport_club_team` |
| **Clés de traduction UI** | `t_[module]_text_key` | `t_user_text_key`, `t_sport_text_key` |
| **Traductions UI** | `t_[module]_text` | `t_user_text`, `t_sport_text` |
| **Clé primaire simple** | `id SERIAL PRIMARY KEY` | `id` |
| **Clé étrangère** | `[objet_cible]_id` | `status_id`, `created_by`, `sport_id` |
| **Index standard** | `idx_[module]_[objet]_[colonne]` | `idx_zone_city_country` |
| **Contrainte unique** | `uq_[module]_[objet]_[colonne]` | `uq_zone_geonames_id` |

### Nommage des clés de traduction d'interface (`text_code`) :
Format obligatoire : `{OBJET}_{TYPE}_{ACTION_OU_NOM}` en **MAJUSCULES**.
- `USER_LBL_USERNAME`
- `USER_STATUS_ACTIVE`
- `SPORT_BTN_CREATE`
- `SYS_NAV_DASHBOARD`

---

## 3. Conventions de Code PHP

### A. Fichiers et Dossiers
- Fichiers de Contrôleurs : PascalCase au singulier dans `controller/` (ex: `module/sport/controller/Sport.php`).
- Fichiers de Modèles : PascalCase au singulier dans `model/` (ex: `module/sport/model/Sport.php`).
- Répertoire de Vues : Minuscules au singulier sous `view/[objet]/` (ex: `view/sport/list.php`, `view/sport/form.php`).
- Fichier SQL : Minuscules au singulier ou nom de module (ex: `database/sport.sql`).

### B. Classes et Méthodes
- Noms de classes : PascalCase (ex: `class SportController extends Controller`).
- Noms de méthodes : camelCase (ex: `public function getActiveSports()`).
- Propriétés : camelCase (ex: `protected $dbConnection`).
- Constantes : UPPER_SNAKE_CASE (ex: `const STATUS_ACTIVE = 1;`).

---

## 4. Conventions d'URL

Format standardisé du routage :
```
/[module]/[objet_ou_page]/[methode]/[id]
```

- Consultation de la liste : `/sport/sports` (ou `/sport/sports/index`)
- Formulaire d'ajout : `/sport/sport`
- Formulaire d'édition : `/sport/sport/edit/12` (ou `/sport/sport/12`)
- Action spécifique : `/sport/sport/delete/12`

---

## 5. Conventions d'Interface Utilisateur (UI) — Pages List

### A. Bouton « + Ajouter »
- **Couleur obligatoire : `info` (bleu)** — classe Metro UI `button info`
- Visible **uniquement pour les administrateurs** (`!empty($isAdmin)`)
- Placé en haut à droite de la page, aligné avec le titre `<h2>`
- **Libellé affiché : toujours « Ajouter »** (clé `SYS_BTN_ADD`) — jamais un libellé objet-spécifique
- `addBtnText` (config) = infobulle `title` uniquement (ex : « Ajouter un sport »)
- Icône : `mif-plus` + texte dans `<span class="btn-text">` (masqué sur mobile ≤ 414px)
- Exemple HTML : `<a href="..." class="button info" title="Ajouter un sport"><span class="mif-plus"></span> <span class="btn-text">Ajouter</span></a>`

### B. Boutons d'action dans la colonne « Actions »
| Action | Classe | Icône |
|---|---|---|
| Modifier | `button small info` | `mif-pencil` |
| Désactiver | `button small warning` | `mif-cancel` |
| Réactiver | `button small success` | `mif-checkmark` |
| Supprimer | `button small alert` | `mif-bin` |

### C. Colonnes admin-only
- Les colonnes **`#` (`id`)**, **Statut** et **Actions** sont visibles **uniquement pour les admins** (`!empty($isAdmin)`).
- Les visiteurs non-admins ne voient ni identifiant technique, ni code, ni statut, ni actions.

### D. Badges de statut
| Statut | Classe badge |
|---|---|
| Actif (`status_id = 1`) | `badge success` |
| Inactif / Désactivé (`status_id = 2`) | `badge secondary` |
| Brouillon (`status_id = 3`) | `badge warning` |

### E. Boutons Filtrer / Réinitialiser
- **Filtrer** : `button info` avec icône `mif-filter-list` (bleu professionnel `#0072c6`)
- **Réinitialiser** : `button light` avec icône `mif-refresh` (gris clair neutre `#e2e8f0`, texte sombre `#334155`)
- *Règle : Le rouge est strictement réservé aux suppressions (`mif-bin`, `button alert`). Le marron (`secondary` Metro) est interdit.*
- Ces boutons sont générés automatiquement par `list_template.php`

### F. Héritage obligatoire
> Toute page de type List **doit** utiliser `module/system/view/common/list_template.php`.  
> Ce template centralise : en-tête, alertes flash, barre de recherche GET, tableau responsive Metro UI, colonnes admin-only (ID, Statut, Actions), pagination et contrôles de défilement horizontal.

### G. Structure standardisée du Grid (colonnes du tableau)
Chaque tableau (grid) de page List doit obligatoirement comporter les colonnes ordonnées suivantes :
1. **`#` (id)** : Identifiant unique de l'enregistrement (masqué pour les visiteurs, visible **uniquement pour les administrateurs**).
2. **`Icône ou Logo`** : Représentation visuelle compacte (logo officiel du club/compétition, icône Metro UI `mif-...`, drapeau ou avatar).
3. **`Code`** : Identifiant court / code unique (affiché en format monospace `<code>`).
4. **`Nom`** : Nom de l'entité, obligatoirement avec un lien cliquable ouvrant la fiche en mode **Consultation (View)**.
5. **`Colonnes persos`** : Colonnes spécifiques au domaine métier (dates début/fin, rôle, discipline, localisation, etc.).
6. **`Statut`** : Badge d'état (Actif / Inactif), masqué pour les visiteurs, visible **uniquement pour les administrateurs**.
7. **`Actions`** : Boutons Modifier (`mif-pencil`), Désactiver (`mif-cancel`) / Réactiver (`mif-checkmark`), Supprimer (`mif-bin`), visible **uniquement pour les administrateurs**.

> **Zone de filtre et pagination** : Ne pas altérer la zone de filtre (recherche GET / filtres personnalisés) ni le wrapper de pagination gérés par le template parent.

---

## 6. Conventions d'Interface Utilisateur (UI) — Pages Entity (View / Edit / Add)

### A. Héritage obligatoire
> Toute fiche individuelle d'entité **doit** utiliser le template parent universel `module/system/view/common/entity_template.php`.  
> Ce template gère automatiquement : l'en-tête dynamique selon le mode, les alertes flash, le cadre de la fiche, l'avatar, les boutons d'action (Modifier, Retour, Enregistrer, Annuler) et le panneau d'audit.

### B. Dualité Consultation (`View`) vs Formulaire (`Edit` / `Add`)
- **Mode `view` (consultation pure)** :
  - **Règle de parité List / Entity** : Les champs visibles ou non visibles doivent être rigoureusement identiques entre la page List et la fiche Entity.
  - **Identifiant technique (`id`)** : L'ID est masqué pour les visiteurs et visible **uniquement pour les administrateurs** dans l'en-tête (les visiteurs n'identifient les entités que par leur code métier et leur nom).
  - **Badge Statut** : Le badge de statut dans l'en-tête est visible **uniquement pour les administrateurs** (`!empty($isAdmin)`), totalement masqué pour les visiteurs et non-admins (à l'identique de la colonne Statut sur la page List).
  - **Interdiction formelle** de toute balise d'entrée (`<input>`, `<select>`, `<textarea>`) même `readonly` ou `disabled`.
  - **Zéro bouton `submit`**.
  - Données structurées sous forme de blocs d'informations (`style="background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 6px;"`), avec icônes colorées et typographie lisible.
  - **Fil d'Ariane responsive Metro UI** (`<ul class="breadcrumbs">`) : Chaque nœud comporte une icône et son libellé (`Accueil`, `Module`, `Objet au pluriel`). Sur mobile (≤ 414px), seules les icônes sont affichées (libellés `.caption` masqués), avec infobulle `title`.
  - Panneau d'audit **replié par défaut** (`data-collapsed="true"`).
  - Bouton **Modifier** (`button info`, bleu, `mif-pencil`) visible uniquement pour les administrateurs dans l'en-tête.
- **Mode `edit` / `add` (formulaire interactif pour admins)** :
  - Formulaire encapsulé dans une card propre.
  - Champ `code` : `readonly` en mode édition avec libellé d'aide et icône cadenas, `required` en mode création.
  - Champ `status_id` : présent uniquement en mode `edit`.
  - Panneau d'audit : présent en mode `edit` uniquement, et **replié par défaut** (`data-collapsed="true"`).

### C. Boutons d'action — Form & View
| Bouton | Classe | Icône | Emplacement | Rôle |
|---|---|---|---|---|
| **Modifier** | `button info` (bleu) | `mif-pencil` | En-tête, mode View, admin only | Ouvre le formulaire d'édition `/module/objet/edit/{id}` |
| **Retour** | `button` (neutre) | `mif-arrow-left` | En-tête, tous modes | Retourne à la liste `/module/objets` |
| **Enregistrer / Mettre à jour** | `button success` (vert) | `mif-floppy-disk` | Pied form, Edit / Add | Soumet le formulaire POST |
| **Annuler** | `button secondary` (neutre) | `mif-cancel` | Pied form, Edit / Add | Quitte sans modifier (retour en View si Edit, ou vers la liste si Add) |


