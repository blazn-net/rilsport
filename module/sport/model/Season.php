<?php
namespace Module\Sport\Model;

use Core\Database;

class Season {
    private $db;

    public function __construct() {
        $this->db = new Database();
    }

    public function getAllSeasons(string $search = '') {
        if ($search !== '') {
            $like = '%' . $search . '%';
            $this->db->query("
                SELECT se.*
                FROM t_sport_season se
                WHERE se.code LIKE :s1
                   OR se.name LIKE :s2
                ORDER BY se.date_start DESC, se.id DESC
            ");
            $this->db->bind(':s1', $like);
            $this->db->bind(':s2', $like);
        } else {
            $this->db->query("
                SELECT se.*
                FROM t_sport_season se
                ORDER BY se.date_start DESC, se.id DESC
            ");
        }
        return $this->db->resultSet();
    }

    public function getSeasonById($id) {
        $this->db->query("
            SELECT se.*, 
                   u_c.username AS created_by_name, 
                   u_m.username AS modified_by_name 
            FROM t_sport_season se
            LEFT JOIN t_user_user u_c ON se.created_by = u_c.id
            LEFT JOIN t_user_user u_m ON se.modified_by = u_m.id
            WHERE se.id = :id
        ");
        $this->db->bind(':id', $id);
        return $this->db->single();
    }

    public function getSeasonByCode($code) {
        $this->db->query("
            SELECT se.*, 
                   u_c.username AS created_by_name, 
                   u_m.username AS modified_by_name 
            FROM t_sport_season se
            LEFT JOIN t_user_user u_c ON se.created_by = u_c.id
            LEFT JOIN t_user_user u_m ON se.modified_by = u_m.id
            WHERE se.code = :code
        ");
        $this->db->bind(':code', $code);
        return $this->db->single();
    }

    public function addSeason($data) {
        $this->db->query("
            INSERT INTO t_sport_season (code, name, date_start, date_end, status_id, created_by, created_at) 
            VALUES (:code, :name, :date_start, :date_end, :status_id, :created_by, CURRENT_TIMESTAMP)
        ");
        $this->db->bind(':code', $data['code']);
        $this->db->bind(':name', $data['name']);
        $this->db->bind(':date_start', $data['date_start']);
        $this->db->bind(':date_end', $data['date_end']);
        $this->db->bind(':status_id', \Core\Status::fromInput($data['status_id'] ?? null));
        $this->db->bind(':created_by', $data['created_by'] ?? null);
        return $this->db->execute();
    }

    public function updateSeason($data) {
        $this->db->query("
            UPDATE t_sport_season 
            SET name = :name, 
                date_start = :date_start, 
                date_end = :date_end, 
                status_id = :status_id, 
                modified_by = :modified_by, 
                modified_at = CURRENT_TIMESTAMP 
            WHERE id = :id
        ");
        $this->db->bind(':id', $data['id']);
        $this->db->bind(':name', $data['name']);
        $this->db->bind(':date_start', $data['date_start']);
        $this->db->bind(':date_end', $data['date_end']);
        $this->db->bind(':status_id', \Core\Status::fromInput($data['status_id'] ?? null));
        $this->db->bind(':modified_by', $data['modified_by'] ?? null);
        return $this->db->execute();
    }

    /**
     * Met en brouillon (statut 0)
     */
    public function softDeleteSeason($id, $userId) {
        $this->db->query("
            UPDATE t_sport_season
            SET status_id = :status,
                modified_by = :user,
                modified_at = CURRENT_TIMESTAMP
            WHERE id = :id
        ");
        $this->db->bind(':status', \Core\Status::DRAFT);
        $this->db->bind(':id', $id);
        $this->db->bind(':user', $userId);
        return $this->db->execute();
    }

    /**
     * Publie (statut 1)
     */
    public function activateSeason($id, $userId) {
        $this->db->query("
            UPDATE t_sport_season
            SET status_id = :status,
                modified_by = :user,
                modified_at = CURRENT_TIMESTAMP
            WHERE id = :id
        ");
        $this->db->bind(':status', \Core\Status::VAL);
        $this->db->bind(':id', $id);
        $this->db->bind(':user', $userId);
        return $this->db->execute();
    }

    public function forceDeleteSeason($id) {
        $this->db->query("DELETE FROM t_sport_season WHERE id = :id");
        $this->db->bind(':id', $id);
        return $this->db->execute();
    }

    /**
     * Nombre d'événements de match conservés pour une saison
     */
    public function countEvents(int $id): int {
        $this->db->query("
            SELECT COUNT(*) AS nb
            FROM t_sport_match_event e
            JOIN t_sport_match_team mt        ON mt.id = e.match_team_id
            JOIN t_sport_match m              ON m.id = mt.match_id
            JOIN t_sport_competition_round r  ON r.id = m.round_id
            JOIN t_sport_competition_phase ph ON ph.id = r.phase_id
            WHERE f_sport_edition_season_id(ph.edition_id) = :id
        ");
        $this->db->bind(':id', $id);
        return (int)$this->db->single()['nb'];
    }

    /**
     * Matchs dont les compteurs ne correspondent pas aux événements (vide = purge possible)
     */
    public function getInconsistentMatchIds(int $id): array {
        $this->db->query("SELECT DISTINCT match_id FROM f_sport_season_check_events(:id) ORDER BY match_id");
        $this->db->bind(':id', $id);
        return array_column($this->db->resultSet(), 'match_id');
    }

    /**
     * Saisons terminées avant le début de celle-ci et dont le détail n'est pas encore purgé
     */
    public function getPreviousUnpurgedSeasons(int $id): array {
        $this->db->query("
            SELECT prev.id, prev.name
            FROM t_sport_season se
            JOIN t_sport_season prev ON prev.date_end < se.date_start
            WHERE se.id = :id AND prev.events_purged_at IS NULL
            ORDER BY prev.date_start
        ");
        $this->db->bind(':id', $id);
        return $this->db->resultSet();
    }

    /**
     * Purge le détail des matchs des saisons données, puis clôture $closeId s'il est renseigné.
     * Tout ou rien. Retourne le nombre d'événements supprimés.
     */
    public function purgeSeasons(array $ids, ?int $userId, ?int $closeId = null): int {
        return $this->db->transaction(function () use ($ids, $userId, $closeId) {
            $deleted = 0;
            foreach ($ids as $id) {
                $this->db->query("SELECT f_sport_season_purge_events(:id, :user_id) AS nb");
                $this->db->bind(':id', (int)$id);
                $this->db->bind(':user_id', $userId);
                $deleted += (int)$this->db->single()['nb'];
            }

            if ($closeId) {
                $this->db->query("
                    UPDATE t_sport_season
                    SET closed_at = CURRENT_TIMESTAMP, modified_at = CURRENT_TIMESTAMP, modified_by = :user_id
                    WHERE id = :id AND closed_at IS NULL
                ");
                $this->db->bind(':user_id', $userId);
                $this->db->bind(':id', $closeId);
                $this->db->execute();
            }
            return $deleted;
        });
    }
}
