<?php
namespace Module\Sport\Model;

use Core\Database;

class CompetitionEdition {
    private $db;

    public function __construct() {
        $this->db = new Database();
    }

    /**
     * Dates d'une édition ou d'une phase : celles du premier et du dernier match dès qu'un match a une date,
     * sinon les dates prévues, saisies dans le formulaire (gardées dans planned_date_*).
     */
    public static function withMatchDates($row) {
        if (empty($row)) {
            return $row;
        }
        $row['planned_date_start'] = $row['date_start'];
        $row['planned_date_end']   = $row['date_end'];
        $row['dates_from_matches'] = !empty($row['first_match_date']);
        if ($row['dates_from_matches']) {
            $row['date_start'] = $row['first_match_date'];
            $row['date_end']   = $row['last_match_date'];
        }
        return $row;
    }

    /**
     * Toutes les editions avec filtres
     */
    public function getAllEditions($search = '', $competitionId = null, $seasonId = null) {
        $sql = "
            SELECT e.*,
                   md.first_match_date, md.last_match_date,
                   cs.text_code  AS status_text_code,
                   se.name       AS season_name,
                   c.name        AS competition_name,
                   c.code        AS competition_code,
                   c.type_code   AS competition_type_code,
                   sp.name       AS sport_name,
                   cat.text_code AS category_text_code,
                   pe.name       AS parent_edition_name,
                   (SELECT COUNT(*) FROM t_sport_competition_phase ph WHERE ph.edition_id = e.id) AS phases_count,
                   (SELECT COUNT(*) FROM t_sport_competition_entry en WHERE en.edition_id = e.id) AS entries_count,
                   (SELECT COUNT(*) FROM t_sport_competition_edition sub WHERE sub.parent_edition_id = e.id) AS sub_editions_count
            FROM t_sport_competition_edition e
            LEFT JOIN LATERAL f_sport_edition_match_dates(e.id) md ON TRUE
            LEFT JOIN t_system_status            cs ON e.status_id      = cs.id
            LEFT JOIN t_sport_season             se ON e.season_id      = se.id
            LEFT JOIN t_sport_category           cat ON e.category_id      = cat.id
            LEFT JOIN t_sport_competition         c ON e.competition_id  = c.id
            LEFT JOIN t_sport_sport              sp ON c.sport_id        = sp.id
            LEFT JOIN t_sport_competition_edition pe ON e.parent_edition_id = pe.id
            WHERE 1=1
        ";
        if (!empty($search))        { $sql .= " AND (e.name ILIKE :search OR e.code ILIKE :search OR c.name ILIKE :search)"; }
        if (!empty($competitionId)) { $sql .= " AND e.competition_id = :competition_id"; }
        if (!empty($seasonId))      { $sql .= " AND e.season_id = :season_id"; }
        $sql .= " ORDER BY COALESCE(md.first_match_date, e.date_start) DESC, e.name ASC";

        $this->db->query($sql);
        if (!empty($search))        { $this->db->bind(':search', '%' . $search . '%'); }
        if (!empty($competitionId)) { $this->db->bind(':competition_id', (int)$competitionId); }
        if (!empty($seasonId))      { $this->db->bind(':season_id', (int)$seasonId); }
        return array_map([self::class, 'withMatchDates'], $this->db->resultSet());
    }

    /**
     * Une edition par ID
     */
    public function getEditionById($id) {
        $this->db->query("
            SELECT e.*,
                   md.first_match_date, md.last_match_date,
                   cs.text_code  AS status_text_code,
                   se.name       AS season_name,
                   c.name        AS competition_name,
                   c.code        AS competition_code,
                   c.type_code   AS competition_type_code,
                   c.sport_id    AS competition_sport_id,
                   sp.name       AS sport_name,
                   cat.text_code AS category_text_code,
                   pe.name       AS parent_edition_name,
                   u_c.username  AS created_by_name,
                   u_m.username  AS modified_by_name
            FROM t_sport_competition_edition e
            LEFT JOIN LATERAL f_sport_edition_match_dates(e.id) md ON TRUE
            LEFT JOIN t_system_status             cs ON e.status_id        = cs.id
            LEFT JOIN t_sport_season              se ON e.season_id         = se.id
            LEFT JOIN t_sport_category           cat ON e.category_id      = cat.id
            LEFT JOIN t_sport_competition          c ON e.competition_id    = c.id
            LEFT JOIN t_sport_sport               sp ON c.sport_id          = sp.id
            LEFT JOIN t_sport_competition_edition pe ON e.parent_edition_id = pe.id
            LEFT JOIN t_user_user                u_c ON e.created_by        = u_c.id
            LEFT JOIN t_user_user                u_m ON e.modified_by       = u_m.id
            WHERE e.id = :id
        ");
        $this->db->bind(':id', $id);
        return self::withMatchDates($this->db->single());
    }

    /**
     * Une edition par code
     */
    public function getEditionByCode($code) {
        $this->db->query("
            SELECT e.*,
                   md.first_match_date, md.last_match_date,
                   cs.text_code  AS status_text_code,
                   se.name       AS season_name,
                   c.name        AS competition_name,
                   c.code        AS competition_code,
                   c.type_code   AS competition_type_code,
                   c.sport_id    AS competition_sport_id,
                   sp.name       AS sport_name,
                   cat.text_code AS category_text_code,
                   pe.name       AS parent_edition_name,
                   u_c.username  AS created_by_name,
                   u_m.username  AS modified_by_name
            FROM t_sport_competition_edition e
            LEFT JOIN LATERAL f_sport_edition_match_dates(e.id) md ON TRUE
            LEFT JOIN t_system_status             cs ON e.status_id        = cs.id
            LEFT JOIN t_sport_season              se ON e.season_id         = se.id
            LEFT JOIN t_sport_category           cat ON e.category_id      = cat.id
            LEFT JOIN t_sport_competition          c ON e.competition_id    = c.id
            LEFT JOIN t_sport_sport               sp ON c.sport_id          = sp.id
            LEFT JOIN t_sport_competition_edition pe ON e.parent_edition_id = pe.id
            LEFT JOIN t_user_user                u_c ON e.created_by        = u_c.id
            LEFT JOIN t_user_user                u_m ON e.modified_by       = u_m.id
            WHERE e.code = :code
        ");
        $this->db->bind(':code', $code);
        return self::withMatchDates($this->db->single());
    }

    /**
     * Phases d une edition
     */
    public function getPhasesByEdition($editionId) {
        $this->db->query("
            SELECT ph.*,
                   md.first_match_date, md.last_match_date,
                   cs.text_code AS status_text_code,
                   (SELECT COUNT(*) FROM t_sport_competition_group g WHERE g.phase_id = ph.id) AS groups_count,
                   (SELECT COUNT(*) FROM t_sport_competition_round r WHERE r.phase_id = ph.id) AS rounds_count
            FROM t_sport_competition_phase ph
            LEFT JOIN LATERAL f_sport_phase_match_dates(ph.id) md ON TRUE
            LEFT JOIN t_system_status            cs ON ph.status_id = cs.id
            WHERE ph.edition_id = :edition_id
            ORDER BY ph.phase_order ASC
        ");
        $this->db->bind(':edition_id', $editionId);
        return array_map([self::class, 'withMatchDates'], $this->db->resultSet());
    }

    /**
     * Inscriptions d une edition (avec groupe)
     */
    public function getEntriesByEdition($editionId) {
        $this->db->query("
            SELECT en.*,
                   t.name        AS team_name,
                   t.short_name  AS team_short_name,
                   sec.sport_id  AS sport_id,
                   g.name        AS group_name,
                   g.code        AS group_code
            FROM t_sport_competition_entry en
            LEFT JOIN t_sport_team                 t ON en.team_id  = t.id
            LEFT JOIN t_sport_section            sec ON t.section_id = sec.id
            LEFT JOIN t_sport_competition_group    g ON en.group_id  = g.id
            WHERE en.edition_id = :edition_id
            ORDER BY g.group_order ASC, en.entry_order ASC, t.name ASC
        ");
        $this->db->bind(':edition_id', $editionId);
        return $this->db->resultSet();
    }

    /**
     * Sous-editions (categories) d une edition parente
     */
    public function getSubEditions($parentEditionId) {
        $this->db->query("
            SELECT e.*,
                   md.first_match_date, md.last_match_date,
                   cs.text_code  AS status_text_code,
                   cat.text_code AS category_text_code
            FROM t_sport_competition_edition e
            LEFT JOIN LATERAL f_sport_edition_match_dates(e.id) md ON TRUE
            LEFT JOIN t_sport_category          cat ON e.category_id = cat.id
            LEFT JOIN t_system_status            cs ON e.status_id = cs.id
            WHERE e.parent_edition_id = :parent_id
            ORDER BY cat.category_order ASC NULLS LAST, e.name ASC
        ");
        $this->db->bind(':parent_id', $parentEditionId);
        return array_map([self::class, 'withMatchDates'], $this->db->resultSet());
    }

    /**
     * Saisons disponibles
     */
    public function getAllSeasons() {
        $this->db->query("SELECT * FROM t_sport_season ORDER BY date_start DESC");
        return $this->db->resultSet();
    }

    /**
     * Editions parentes possibles (excluant la courante)
     */
    public function getParentEditionCandidates($competitionId, $excludeId = null) {
        $sql = "
            SELECT e.id, e.name, e.code, se.name AS season_name
            FROM t_sport_competition_edition e
            LEFT JOIN t_sport_season se ON se.id = e.season_id
            WHERE e.competition_id = :competition_id
              AND e.parent_edition_id IS NULL
        ";
        if ($excludeId) { $sql .= " AND e.id != :exclude_id"; }
        $sql .= " ORDER BY e.name ASC";
        $this->db->query($sql);
        $this->db->bind(':competition_id', (int)$competitionId);
        if ($excludeId) { $this->db->bind(':exclude_id', (int)$excludeId); }
        return $this->db->resultSet();
    }

    /**
     * Cree une edition
     */
    public function addEdition($data) {
        $this->db->query("
            INSERT INTO t_sport_competition_edition (
                competition_id, parent_edition_id, season_id, category_id, code, name,
                edition_number, is_container, date_start, date_end, status_id, created_by, created_at
            ) VALUES (
                :competition_id, :parent_edition_id, :season_id, :category_id, :code, :name,
                :edition_number, :is_container, :date_start, :date_end, :status_id, :created_by, CURRENT_TIMESTAMP
            ) RETURNING id
        ");
        $this->bindParams($data);
        $this->db->bind(':created_by', $data['created_by'] ?? null);
        $row = $this->db->single();
        return $row['id'] ?? false;
    }

    /**
     * Crée des tournois dans un événement multi-tournois : nom, code, saison et statut viennent
     * de l'édition parente. $labels : [id de catégorie => nom court, ex. « Mixte 2 »]. Tout est créé, ou rien.
     */
    public function addTournaments(array $parent, array $labels, $userId): int {
        return $this->db->transaction(function () use ($parent, $labels, $userId) {
            foreach ($labels as $categoryId => $label) {
                $this->addEdition([
                    'competition_id'    => $parent['competition_id'],
                    'parent_edition_id' => $parent['id'],
                    'season_id'         => $parent['season_id'],
                    'category_id'       => $categoryId,
                    'code'              => $this->freeCode($parent['code'] . '-' . \Core\Text::slug($label)),
                    'name'              => mb_substr($parent['name'] . ' ' . $label, 0, 150),
                    'status_id'         => $parent['status_id'],
                    'created_by'        => $userId,
                ]);
            }
            return count($labels);
        });
    }

    /**
     * Code libre : ajoute un numéro si le code demandé est déjà pris
     */
    private function freeCode(string $code): string {
        $base = substr($code, 0, 46);
        $free = $base;
        for ($i = 2; $this->getEditionByCode($free); $i++) {
            $free = $base . '-' . $i;
        }
        return $free;
    }

    /**
     * Nom court d'un tournoi, sans le nom de son édition parente :
     * « Pyrénées Tour 2026-27 Benjamins » devient « Benjamins ». Nom complet s'il est différent.
     */
    public static function shortName(string $name, string $parentName): string {
        return str_starts_with($name, $parentName . ' ') ? trim(substr($name, strlen($parentName))) : $name;
    }

    /**
     * L'édition parente change de nom : ses tournois suivent, sauf ceux dont le nom
     * ne commence pas par l'ancien nom (renommés à la main).
     */
    public function renameTournaments(int $parentId, string $oldName, string $newName): void {
        foreach ($this->getSubEditions($parentId) as $sub) {
            if (!str_starts_with($sub['name'], $oldName . ' ')) {
                continue;
            }
            $this->db->query("UPDATE t_sport_competition_edition SET name = :name WHERE id = :id");
            $this->db->bind(':name', mb_substr($newName . substr($sub['name'], strlen($oldName)), 0, 150));
            $this->db->bind(':id', (int)$sub['id']);
            $this->db->execute();
        }
    }

    /**
     * Met a jour une edition
     */
    public function updateEdition($data) {
        $this->db->query("
            UPDATE t_sport_competition_edition
            SET competition_id    = :competition_id,
                parent_edition_id = :parent_edition_id,
                season_id         = :season_id,
                category_id       = :category_id,
                name              = :name,
                edition_number    = :edition_number,
                is_container      = :is_container,
                date_start        = :date_start,
                date_end          = :date_end,
                status_id         = :status_id,
                modified_by       = :modified_by,
                modified_at       = CURRENT_TIMESTAMP
            WHERE id = :id
        ");
        unset($data['code']); // le code n'est pas modifiable : absent de la requête UPDATE
        $this->bindParams($data);
        $this->db->bind(':id', $data['id']);
        $this->db->bind(':modified_by', $data['modified_by'] ?? null);
        $result = $this->db->execute();

        // Les tournois de cette édition gardent la même saison qu'elle
        $this->db->query("
            UPDATE t_sport_competition_edition
            SET season_id = :season_id
            WHERE parent_edition_id = :id AND season_id IS DISTINCT FROM :season_id_check
        ");
        $seasonId = !empty($data['season_id']) ? (int)$data['season_id'] : null;
        $this->db->bind(':season_id', $seasonId);
        $this->db->bind(':season_id_check', $seasonId);
        $this->db->bind(':id', $data['id']);
        $this->db->execute();

        return $result;
    }

    /**
     * Soft delete
     */
    public function softDeleteEdition($id, $userId) {
        $this->db->query("
            UPDATE t_sport_competition_edition
            SET status_id = :status, modified_by = :user, modified_at = CURRENT_TIMESTAMP
            WHERE id = :id
        ");
        $this->db->bind(':id', $id);
        $this->db->bind(':status', \Core\Status::DRAFT);
        $this->db->bind(':user', $userId);
        return $this->db->execute();
    }

    /**
     * Publie l'élément (statut valide)
     */
    public function activateEdition($id, $userId) {
        $this->db->query("
            UPDATE t_sport_competition_edition
            SET status_id = :status, modified_by = :user, modified_at = CURRENT_TIMESTAMP
            WHERE id = :id
        ");
        $this->db->bind(':id', $id);
        $this->db->bind(':status', \Core\Status::VAL);
        $this->db->bind(':user', $userId);
        return $this->db->execute();
    }

    /**
     * Suppression physique
     */
    public function forceDeleteEdition($id) {
        $this->db->query("DELETE FROM t_sport_competition_edition WHERE id = :id");
        $this->db->bind(':id', $id);
        return $this->db->execute();
    }

    /**
     * Bind parametres communs
     */
    private function bindParams($data) {
        if (isset($data['code'])) { $this->db->bind(':code', strtolower(trim($data['code']))); }
        $this->db->bind(':competition_id',    (int)$data['competition_id']);
        $this->db->bind(':parent_edition_id', !empty($data['parent_edition_id']) ? (int)$data['parent_edition_id'] : null);
        $this->db->bind(':season_id',         !empty($data['season_id'])         ? (int)$data['season_id']         : null);
        // Une édition conteneur n'a pas de catégorie : ce sont ses sous-éditions qui en portent une.
        $this->db->bind(':category_id',       empty($data['is_container']) && !empty($data['category_id']) ? (int)$data['category_id'] : null);
        $this->db->bind(':name',              trim($data['name']));
        $this->db->bind(':edition_number',    !empty($data['edition_number'])     ? (int)$data['edition_number']    : null);
        $this->db->bind(':is_container',      !empty($data['is_container'])       ? true                            : false);
        $this->db->bind(':date_start',        !empty($data['date_start'])         ? $data['date_start']             : null);
        $this->db->bind(':date_end',          !empty($data['date_end'])           ? $data['date_end']               : null);
        $this->db->bind(':status_id',         \Core\Status::fromInput($data['status_id'] ?? null));
    }
}
