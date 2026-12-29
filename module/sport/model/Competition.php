<?php
namespace Module\Sport\Model;

use Core\Database;
use Core\Language;

class Competition
{
    /** Noms des zones d'une compétition (alias c), de la plus grande à la plus petite ; paramètre :lang */
    private const ZONE_NAMES_SQL = "(
                       SELECT string_agg(COALESCE(zi.name, z.name_default), ', ' ORDER BY zt.level, COALESCE(zi.name, z.name_default))
                       FROM t_sport_competition_zone cz
                       JOIN t_zone_zone z            ON z.id = cz.zone_id
                       JOIN t_zone_type zt           ON zt.code = z.type_code
                       LEFT JOIN t_zone_zone_i18n zi ON zi.zone_id = z.id AND zi.lang_code = :lang
                       WHERE cz.competition_id = c.id
                   )";

    private $db;

    public function __construct()
    {
        $this->db = new Database();
    }

    /**
     * Récupère toutes les compétitions avec filtres optionnels
     */
    public function getAllCompetitions($search = '', $sportId = null, $typeCode = '')
    {
        $sql = "
            SELECT c.*,
                   ct.text_code AS type_text_code,
                   cs.text_code AS status_text_code,
                   s.name       AS sport_name,
                   s.code       AS sport_code,
                   " . self::ZONE_NAMES_SQL . " AS zone_names,
                   (SELECT COUNT(*) FROM t_sport_competition_edition e WHERE e.competition_id = c.id) AS editions_count
            FROM t_sport_competition c
            LEFT JOIN t_sport_competition_type   ct ON c.type_code  = ct.code
            LEFT JOIN t_system_status            cs ON c.status_id  = cs.id
            LEFT JOIN t_sport_sport              s  ON c.sport_id   = s.id
            WHERE 1=1
        ";

        if (!empty($search)) {
            $sql .= " AND (c.name ILIKE :search OR c.code ILIKE :search OR c.short_name ILIKE :search OR c.acronym ILIKE :search)";
        }
        if (!empty($sportId)) {
            $sql .= " AND c.sport_id = :sport_id";
        }
        if (!empty($typeCode)) {
            $sql .= " AND c.type_code = :type_code";
        }

        $sql .= " ORDER BY s.name ASC, c.name ASC";

        $this->db->query($sql);
        $this->db->bind(':lang', Language::current());

        if (!empty($search)) {
            $this->db->bind(':search', '%' . $search . '%');
        }
        if (!empty($sportId)) {
            $this->db->bind(':sport_id', (int) $sportId);
        }
        if (!empty($typeCode)) {
            $this->db->bind(':type_code', $typeCode);
        }

        return $this->db->resultSet();
    }

    /**
     * Récupère une compétition par son ID
     */
    public function getCompetitionById($id)
    {
        $this->db->query("
            SELECT c.*,
                   ct.text_code AS type_text_code,
                   cs.text_code AS status_text_code,
                   s.name       AS sport_name,
                   s.icon       AS sport_icon,
                   " . self::ZONE_NAMES_SQL . " AS zone_names,
                   u_c.username AS created_by_name,
                   u_m.username AS modified_by_name
            FROM t_sport_competition c
            LEFT JOIN t_sport_competition_type   ct ON c.type_code  = ct.code
            LEFT JOIN t_system_status            cs ON c.status_id  = cs.id
            LEFT JOIN t_sport_sport              s  ON c.sport_id   = s.id
            LEFT JOIN t_user_user               u_c ON c.created_by  = u_c.id
            LEFT JOIN t_user_user               u_m ON c.modified_by = u_m.id
            WHERE c.id = :id
        ");
        $this->db->bind(':id', $id);
        $this->db->bind(':lang', Language::current());
        return $this->db->single();
    }

    /**
     * Récupère une compétition par son code
     */
    public function getCompetitionByCode($code)
    {
        $this->db->query("
            SELECT c.*,
                   ct.text_code AS type_text_code,
                   cs.text_code AS status_text_code,
                   s.name       AS sport_name,
                   s.icon       AS sport_icon,
                   " . self::ZONE_NAMES_SQL . " AS zone_names,
                   u_c.username AS created_by_name,
                   u_m.username AS modified_by_name
            FROM t_sport_competition c
            LEFT JOIN t_sport_competition_type   ct ON c.type_code  = ct.code
            LEFT JOIN t_system_status            cs ON c.status_id  = cs.id
            LEFT JOIN t_sport_sport              s  ON c.sport_id   = s.id
            LEFT JOIN t_user_user               u_c ON c.created_by  = u_c.id
            LEFT JOIN t_user_user               u_m ON c.modified_by = u_m.id
            WHERE c.code = :code
        ");
        $this->db->bind(':code', $code);
        $this->db->bind(':lang', Language::current());
        return $this->db->single();
    }

    /**
     * Récupère les éditions principales d'une compétition
     */
    public function getEditionsByCompetition($competitionId)
    {
        $this->db->query("
            SELECT e.*,
                   md.first_match_date, md.last_match_date,
                   cs.text_code AS status_text_code,
                   se.name      AS season_name,
                   (SELECT COUNT(*) FROM t_sport_competition_edition sub WHERE sub.parent_edition_id = e.id) AS sub_editions_count
            FROM t_sport_competition_edition e
            LEFT JOIN LATERAL f_sport_edition_match_dates(e.id) md ON TRUE
            LEFT JOIN t_system_status            cs ON e.status_id = cs.id
            LEFT JOIN t_sport_season             se ON e.season_id = se.id
            WHERE e.competition_id = :competition_id
              AND e.parent_edition_id IS NULL
            ORDER BY COALESCE(md.first_match_date, e.date_start) DESC, e.name ASC
        ");
        $this->db->bind(':competition_id', $competitionId);
        return array_map([CompetitionEdition::class, 'withMatchDates'], $this->db->resultSet());
    }

    /**
     * Récupère tous les types de compétitions
     */
    public function getAllTypes()
    {
        $this->db->query("SELECT * FROM t_sport_competition_type ORDER BY code ASC");
        return $this->db->resultSet();
    }

    /**
     * Toutes les zones, du département au monde ; dans chaque niveau, les zones valides d'abord
     */
    public function getAllZones()
    {
        $this->db->query("
            SELECT z.id, zt.name AS type_name, COALESCE(zi.name, z.name_default) AS name
            FROM t_zone_zone z
            JOIN t_zone_type zt           ON zt.code = z.type_code
            LEFT JOIN t_zone_zone_i18n zi ON zi.zone_id = z.id AND zi.lang_code = :lang
            ORDER BY zt.level DESC, z.status_id DESC, name ASC
        ");
        $this->db->bind(':lang', Language::current());
        return $this->db->resultSet();
    }

    /**
     * Version courte d'une liste de zones (zone_names) : [les 3 premières, nombre restant]
     */
    public static function shortZones(?string $zoneNames): array
    {
        $zones = explode(', ', (string) $zoneNames);
        return [implode(', ', array_slice($zones, 0, 3)), max(0, count($zones) - 3)];
    }

    /**
     * Identifiants des zones d'une compétition
     */
    public function getZoneIds($competitionId): array
    {
        $this->db->query("SELECT zone_id FROM t_sport_competition_zone WHERE competition_id = :id");
        $this->db->bind(':id', (int) $competitionId);
        return array_map('intval', array_column($this->db->resultSet(), 'zone_id'));
    }

    /**
     * Remplace les zones d'une compétition ; un identifiant inconnu est ignoré
     */
    private function saveZones(int $competitionId, array $zoneIds): void
    {
        $this->db->query("DELETE FROM t_sport_competition_zone WHERE competition_id = :id");
        $this->db->bind(':id', $competitionId);
        $this->db->execute();

        foreach (array_unique(array_map('intval', $zoneIds)) as $zoneId) {
            $this->db->query("
                INSERT INTO t_sport_competition_zone (competition_id, zone_id)
                SELECT :id, z.id FROM t_zone_zone z WHERE z.id = :zone_id
            ");
            $this->db->bind(':id', $competitionId);
            $this->db->bind(':zone_id', $zoneId);
            $this->db->execute();
        }
    }

    /**
     * Crée une compétition
     */
    public function addCompetition($data)
    {
        return $this->db->transaction(function () use ($data) {
            $this->db->query("
                INSERT INTO t_sport_competition (
                    code, name, short_name, acronym, sport_id, type_code,
                    logo, description, status_id, created_by, created_at
                ) VALUES (
                    :code, :name, :short_name, :acronym, :sport_id, :type_code,
                    :logo, :description, :status_id, :created_by, CURRENT_TIMESTAMP
                ) RETURNING id
            ");
            $this->bindParams($data);
            $this->db->bind(':created_by', $data['created_by'] ?? null);
            $row = $this->db->single();
            if (empty($row['id'])) {
                return false;
            }
            $this->saveZones((int) $row['id'], $data['zone_ids'] ?? []);
            return $row['id'];
        });
    }

    /**
     * Met à jour une compétition
     */
    public function updateCompetition($data)
    {
        return $this->db->transaction(function () use ($data) {
            $sql = "
                UPDATE t_sport_competition
                SET code         = :code,
                    name         = :name,
                    short_name   = :short_name,
                    acronym      = :acronym,
                    sport_id     = :sport_id,
                    type_code    = :type_code,
                    description  = :description,
                    status_id    = :status_id,
                    modified_by  = :modified_by,
                    modified_at  = CURRENT_TIMESTAMP
            ";
            if (array_key_exists('logo', $data)) {
                $sql .= ", logo = :logo";
            }
            $sql .= " WHERE id = :id";

            $this->db->query($sql);
            $this->bindParams($data);
            $this->db->bind(':id', $data['id']);
            $this->db->bind(':modified_by', $data['modified_by'] ?? null);
            if (array_key_exists('logo', $data)) {
                $this->db->bind(':logo', $data['logo']);
            }

            $updated = $this->db->execute();
            $this->saveZones((int) $data['id'], $data['zone_ids'] ?? []);
            return $updated;
        });
    }

    /**
     * Désactivation (soft delete)
     */
    public function softDeleteCompetition($id, $userId)
    {
        $this->db->query("
            UPDATE t_sport_competition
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
    public function activateCompetition($id, $userId)
    {
        $this->db->query("
            UPDATE t_sport_competition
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
    public function forceDeleteCompetition($id)
    {
        $this->db->query("DELETE FROM t_sport_competition WHERE id = :id");
        $this->db->bind(':id', $id);
        return $this->db->execute();
    }

    /**
     * Bind des paramètres communs add/update
     */
    private function bindParams($data)
    {
        if (isset($data['code'])) {
            $this->db->bind(':code', strtolower(trim($data['code'])));
        }
        $this->db->bind(':name', trim($data['name']));
        $this->db->bind(':short_name', !empty($data['short_name']) ? trim($data['short_name']) : null);
        $this->db->bind(':acronym', !empty($data['acronym']) ? strtoupper(trim($data['acronym'])) : null);
        $this->db->bind(':sport_id', (int) $data['sport_id']);
        $this->db->bind(':type_code', trim($data['type_code']));
        $this->db->bind(':description', !empty($data['description']) ? trim($data['description']) : null);
        $this->db->bind(':status_id', \Core\Status::fromInput($data['status_id'] ?? null));
        if (array_key_exists('logo', $data)) {
            $this->db->bind(':logo', !empty($data['logo']) ? trim($data['logo']) : null);
        }
    }
}
