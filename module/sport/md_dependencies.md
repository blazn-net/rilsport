# Dépendances — Module `sport`

## Fichier SQL
`module/sport/database/sport.sql`

## Dépendances requises
| Ordre | Fichier      | Raison                                                             |
|-------|--------------|--------------------------------------------------------------------|
| 1     | `lang.sql`   | `t_sport_text.lang_code` référence `t_lang_lang(lang_code)`         |
| 2     | `system.sql` | `t_sport_object.module_id` etc. référencent `t_system_module(id)`  |
| 3     | `user.sql`   | `t_sport_sport.created_by` référence `t_user_user(id)`             |
| 4     | `zone.sql`   | `t_sport_competition_zone.zone_id` référence `t_zone_zone(id)`     |

> ⚠️ **Exécuter `lang.sql`, `system.sql`, `user.sql` puis `zone.sql` avant `sport.sql`**

## Tables créées par ce module

### 1. Structure métier et traductions UI
| Table               | Description                                        |
|---------------------|----------------------------------------------------|-
| `t_sport_sport`       | Liste des disciplines sportives (id, code, name, description, icon, status_id, audit) |
| `t_sport_season`      | Saisons sportives (id, code, name, date_start, date_end, closed_at, events_purged_at, status_id, audit) |
| `t_sport_person_role` | Rôles / Fonctions des personnes (code, name)       |
| `t_sport_person`      | Personnes / Acteurs du sport (id, code, first_name, last_name, gender, birth_date, nationality, role_code, sport_id, status_id, audit) |
| `t_sport_club`        | Clubs sportifs (id, code, name, short_name, acronym, foundation_year, logo, colors, country_code, city_name, city_id, postal_code, address, website, email, phone, description, status_id, audit) |
| `t_sport_section`     | Sections sportives rattachées aux clubs (id, club_id, sport_id, code, name, logo, creation_year, status_id, audit) |
| `t_sport_team`        | Équipes sportives (id, section_id, code, name, short_name, gender, category_id, level, status_id, audit) |
| `t_sport_category`    | Catégories (id, code, text_code, family senior / youth, standing_scale barème FFE A / B, category_order, status_id, audit) |
| `t_sport_competition_type`    | Types de compétitions (league, cup, tournament, ranking, other) |
| `t_sport_competition`         | Compétition intemporelle (id, code, name, short_name, acronym, sport_id, type_code, logo, description, status_id, audit) |
| `t_sport_competition_zone`    | Zones d'une compétition, de tout niveau (competition_id, zone_id) |
| `t_sport_competition_i18n`    | Traductions des noms de compétitions (competition_id, lang_code, name, description) |
| `t_sport_competition_edition` | Édition / Saison d'une compétition (id, competition_id, parent_edition_id, season_id, category_id, code, name, edition_number, is_container, date_start, date_end, status_id, audit) |
| `t_sport_competition_phase`   | Phases d'une édition (id, edition_id, code, name, phase_type, phase_order, date_start, date_end, status_id, audit) |
| `t_sport_competition_group`   | Groupes / Poules / Conférences / Divisions (id, phase_id, parent_group_id, code, name, group_order, status_id, audit) |
| `t_sport_competition_round`   | Journées / Tours / Étapes (id, phase_id, group_id, code, name, round_order, round_type, place_from, venue_name, venue_id, date_start, date_end, status_id, audit) |
| `t_sport_competition_entry`   | Inscriptions des équipes à une édition (id, edition_id, group_id, team_id, entry_order, status_id, audit) |
| `t_sport_match`               | Matchs / Rencontres (id, round_id, match_order, match_date, venue_name, note, status_id, audit) |
| `t_sport_match_team`          | Équipes d'un match, 2 ou 3 (match_id, team_id, team_order, points_for, points_against, result W/D/L, rank, standing_points, is_forced, forced_reason) |
| `t_sport_match_role`          | Rôles dans un match : composition (joueur, capitaine, entraîneur, staff) et arbitres (chaise, zone) |
| `t_sport_match_player`        | Composition (match_team_id, person_id, role_code, jersey_number, horse_name) |
| `t_sport_match_referee`       | Arbitres d'un match (match_id, person_id, role_code) |
| `t_sport_stat_type`           | Types de statistique par sport (sport_id, code, category score / card / other, points) |
| `t_sport_match_event`         | Détail : un but ou un carton par ligne (match_team_id, period, event_seconds, stat_type_id, value, match_player_id) ; purgé en fin de vie |
| `t_sport_match_player_stat`   | Compteur : totaux par joueur et par match |
| `t_sport_match_team_period`   | Compteur : présence et score d'une équipe par période (`P` = prolongation) |
| `t_sport_match_team_stat`     | Compteur : totaux par équipe, période et type |
| `t_sport_standing_rule`       | Règles de calcul de classement par édition/phase (pts_win, pts_draw, pts_loss, tri_criteria) |
| `t_sport_standing`            | Classements d'équipes par groupe (id, group_id, team_id, rank, played, won, drawn, lost, goals_for, goals_against, goal_diff, points, is_manual, note, audit) |
| `t_sport_text_key`            | Clés de traduction du module sport                 |
| `t_sport_text`                | Traductions (fr / en / es) du module sport         |

### Fonctions SQL (compteurs et purge des matchs)
| Fonction | Rôle |
|----------|------|
| `f_sport_match_recount(match_id)` | Recalcule compteurs, score et résultat. **À appeler après toute écriture sur un match**, dans la même transaction |
| `f_sport_match_init_periods(match_id)` | Crée les périodes d'un match sans score (2 équipes, ou triangulaire) |
| `f_sport_round_is_locked(round_id)` | Vrai si la saison de la journée est purgée : ses matchs sont en lecture seule |
| `f_sport_edition_season_id(edition_id)` | Saison d'une édition, à défaut celle de l'édition parente |
| `f_sport_season_check_events(season_id)` | Liste les matchs dont les compteurs ne correspondent pas aux événements |
| `f_sport_season_purge_events(season_id, user_id)` | Contrôle, supprime les événements de la saison, la passe en lecture seule |

### 2. Métadonnées locales du module sport
| Table                 | Description                                        |
|-----------------------|----------------------------------------------------|
| `t_sport_object`      | Objets métier du module sport (sport)              |
| `t_sport_object_i18n` | Traductions des objets sport                       |
| `t_sport_page`        | Pages et routes du module sport (sports, sport)    |
| `t_sport_page_i18n`   | Traductions des pages sport                        |
| `t_sport_table`       | Tables BDD du module sport                         |
| `t_sport_table_i18n`  | Traductions des descriptions de tables sport       |
| `t_sport_column`      | Colonnes BDD des tables sport                      |
| `t_sport_column_i18n` | Traductions des libellés de colonnes sport         |


## Données initiales insérées
- Module ID : `5` (`sport`)
- Sport : HorseBall ; saison : 2026-2027 ; type de compétition : championnat
- Catégories : senior mixte, senior féminine (barème A) ; cadets, minimes, benjamins, poussins (barème B)
- Rôles des personnes : joueur, entraîneur, arbitre ; rôles dans un match : joueur, capitaine, entraîneur, arbitre de chaise, arbitre de zone
- Types de statistique HorseBall : but, carton jaune, carton rouge, carton blanc (cheval)
- Aucun club, équipe ni personne : les données de test sont dans `testdata_horseball.sql`
- Clés de traduction UI `SPORT_*`

## Ordre d'exécution recommandé
```
1. lang.sql       ← dépendance obligatoire
2. system.sql
3. user.sql
4. zone.sql
5. main.sql
6. sport.sql      ← ce fichier
```
