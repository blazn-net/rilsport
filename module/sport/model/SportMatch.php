<?php
namespace Module\Sport\Model;

use Core\Database;

/**
 * Matchs (t_sport_match) et leurs équipes (t_sport_match_team : 2, ou 3 pour une triangulaire).
 * Compteurs et résultats : toujours calculés par la fonction SQL f_sport_match_recount.
 */
class SportMatch {
    private $db;

    /**
     * Lecture commune à la page du groupe et à la fiche. teams_json : équipes dans l'ordre (voir hydrate()).
     */
    private const SELECT_MATCH = "
        SELECT m.*,
               r.name             AS round_name,
               r.code             AS round_code,
               r.round_order,
               r.group_id,
               r.phase_id,
               g.name             AS group_name,
               ph.name            AS phase_name,
               ed.id              AS edition_id,
               ed.name            AS edition_name,
               comp.id            AS competition_id,
               comp.name          AS competition_name,
               u_c.username       AS created_by_name,
               u_m.username       AS modified_by_name,
               f_sport_round_is_locked(m.round_id) AS season_locked,
               EXISTS (
                   SELECT 1 FROM t_sport_match_team_period mp
                   JOIN t_sport_match_team mt ON mt.id = mp.match_team_id
                   WHERE mt.match_id = m.id AND mp.period = 'P'
               ) AS has_overtime,
               EXISTS (
                   SELECT 1 FROM t_sport_match_team_stat s
                   JOIN t_sport_match_team mt ON mt.id = s.match_team_id
                   WHERE mt.match_id = m.id
               ) AS has_stats,
               (
                   SELECT json_agg(json_build_object(
                              'team_id', mt.team_id, 'team_order', mt.team_order,
                              'name', t.name, 'code', t.code, 'logo', c.logo,
                              'points_for', mt.points_for, 'result', mt.result, 'rank', mt.rank,
                              'is_forced', mt.is_forced, 'forced_reason', mt.forced_reason
                          ) ORDER BY mt.team_order)
                   FROM t_sport_match_team mt
                   LEFT JOIN t_sport_team    t   ON t.id = mt.team_id
                   LEFT JOIN t_sport_section sec ON sec.id = t.section_id
                   LEFT JOIN t_sport_club    c   ON c.id = sec.club_id
                   WHERE mt.match_id = m.id
               ) AS teams_json
        FROM t_sport_match m
        INNER JOIN t_sport_competition_round   r    ON m.round_id     = r.id
        LEFT  JOIN t_sport_competition_group   g    ON r.group_id     = g.id
        LEFT  JOIN t_sport_competition_phase   ph   ON r.phase_id     = ph.id
        LEFT  JOIN t_sport_competition_edition ed   ON ph.edition_id  = ed.id
        LEFT  JOIN t_sport_competition         comp ON ed.competition_id = comp.id
        LEFT  JOIN t_user_user                 u_c  ON m.created_by   = u_c.id
        LEFT  JOIN t_user_user                 u_m  ON m.modified_by  = u_m.id
    ";

    public function __construct() {
        $this->db = new Database();
    }

    /**
     * Ajoute à une ligne : teams (équipes dans l'ordre), is_played, is_forced, forced_reason.
     */
    private function hydrate(array $row): array {
        $row['teams'] = json_decode($row['teams_json'] ?? '', true) ?: [];
        unset($row['teams_json']);

        $first = $row['teams'][0] ?? [];
        $row['is_played']     = !empty($first['result']);
        $row['is_forced']     = !empty($first['is_forced']);
        $row['forced_reason'] = $first['forced_reason'] ?? null;
        return $row;
    }

    /**
     * Matchs d'un groupe, dans l'ordre des journées puis des dates. $statusId = null : tous les statuts.
     */
    public function getMatchesByGroup(int $groupId, ?int $statusId = null): array {
        $sql = self::SELECT_MATCH . ' WHERE r.group_id = :group_id';
        if ($statusId !== null) {
            $sql .= ' AND m.status_id = :status_id';
        }
        $this->db->query($sql . ' ORDER BY r.round_order, r.id, m.match_date NULLS LAST, m.match_order, m.id');
        $this->db->bind(':group_id', $groupId);
        if ($statusId !== null) {
            $this->db->bind(':status_id', $statusId);
        }
        return array_map([$this, 'hydrate'], $this->db->resultSet());
    }

    /**
     * Récupère un match par son identifiant
     */
    public function getMatchById(int $id) {
        $this->db->query(self::SELECT_MATCH . ' WHERE m.id = :id');
        $this->db->bind(':id', $id);
        $row = $this->db->single();
        return $row ? $this->hydrate($row) : false;
    }

    /**
     * Feuille de match en lecture :
     *   players  : composition, par équipe puis rôle et numéro
     *   referees : arbitres et leur rôle
     *   periods  : période => (team_order => score ou null), prolongation 'P' en dernier
     *   events   : période => événements dans l'ordre du temps, avec le score cumulé
     *              (running : team_order => points ; seulement si l'événement rapporte des points)
     *   stats    : totaux par joueur et par type, lus seulement s'il n'y a plus d'événements (saison purgée)
     */
    public function getMatchSheet(int $matchId): array {
        $players = $this->fetchForMatch("
            SELECT mt.team_order, mp.jersey_number, mp.horse_name, r.code AS role_code, r.text_code AS role_text,
                   p.code AS person_code, p.first_name, p.last_name
            FROM t_sport_match_player mp
            JOIN t_sport_match_team mt ON mt.id = mp.match_team_id
            JOIN t_sport_match_role r  ON r.code = mp.role_code
            JOIN t_sport_person p      ON p.id = mp.person_id
            WHERE mt.match_id = :id
            ORDER BY mt.team_order, (r.code NOT IN ('player', 'captain')), mp.jersey_number NULLS LAST, r.role_order, p.last_name
        ", $matchId);

        $referees = $this->fetchForMatch("
            SELECT r.text_code AS role_text, p.code AS person_code, p.first_name, p.last_name
            FROM t_sport_match_referee mr
            JOIN t_sport_match_role r ON r.code = mr.role_code
            JOIN t_sport_person p     ON p.id = mr.person_id
            WHERE mr.match_id = :id
            ORDER BY r.role_order, p.last_name
        ", $matchId);

        $periods = [];
        foreach ($this->fetchForMatch("
            SELECT mp.period, mt.team_order, mp.score
            FROM t_sport_match_team_period mp
            JOIN t_sport_match_team mt ON mt.id = mp.match_team_id
            WHERE mt.match_id = :id
            ORDER BY (mp.period = 'P'), LENGTH(mp.period), mp.period, mt.team_order
        ", $matchId) as $row) {
            $periods[$row['period']][(int)$row['team_order']] = $row['score'];
        }

        $rows = $this->fetchForMatch("
            SELECT e.period, e.event_seconds, e.value, mt.team_order,
                   st.code AS type_code, st.text_code AS type_text, st.category, st.points,
                   mp.jersey_number, p.code AS person_code, p.first_name, p.last_name
            FROM t_sport_match_event e
            JOIN t_sport_match_team mt        ON mt.id = e.match_team_id
            JOIN t_sport_stat_type st         ON st.id = e.stat_type_id
            LEFT JOIN t_sport_match_player mp ON mp.id = e.match_player_id
            LEFT JOIN t_sport_person p        ON p.id = mp.person_id
            WHERE mt.match_id = :id
            ORDER BY (e.period = 'P'), LENGTH(e.period), e.period, e.event_seconds NULLS LAST, e.id
        ", $matchId);

        $events  = [];
        $running = [];
        foreach ($this->fetchForMatch("SELECT team_order FROM t_sport_match_team WHERE match_id = :id ORDER BY team_order", $matchId) as $team) {
            $running[(int)$team['team_order']] = 0;
        }
        foreach ($rows as $row) {
            $points = (int)$row['value'] * (int)$row['points'];
            $running[(int)$row['team_order']] += $points;
            $row['running'] = $points !== 0 ? $running : null;
            $events[$row['period']][] = $row;
        }

        return [
            'players'  => $players,
            'referees' => $referees,
            'periods'  => $periods,
            'events'   => $events,
            'stats'    => $events ? [] : $this->getMatchStats($matchId),
        ];
    }

    /**
     * Totaux par joueur et par type. Les totaux d'équipe sans joueur connu donnent une ligne sans joueur.
     */
    private function getMatchStats(int $matchId): array {
        return $this->fetchForMatch("
            WITH player_stat AS (
                SELECT mp.match_team_id, mp.person_id, mp.jersey_number, s.stat_type_id, s.value
                FROM t_sport_match_player_stat s
                JOIN t_sport_match_player mp ON mp.id = s.match_player_id
            ), team_stat AS (
                SELECT match_team_id, stat_type_id, SUM(value) AS value
                FROM t_sport_match_team_stat GROUP BY match_team_id, stat_type_id
            ), lines AS (
                SELECT match_team_id, person_id, jersey_number, stat_type_id, value FROM player_stat
                UNION ALL
                SELECT ts.match_team_id, NULL, NULL, ts.stat_type_id,
                       ts.value - COALESCE((SELECT SUM(ps.value) FROM player_stat ps
                                            WHERE ps.match_team_id = ts.match_team_id AND ps.stat_type_id = ts.stat_type_id), 0)
                FROM team_stat ts
            )
            SELECT mt.team_order, l.jersey_number, l.value, st.code AS type_code, st.text_code AS type_text, st.category,
                   p.code AS person_code, p.first_name, p.last_name
            FROM lines l
            JOIN t_sport_match_team mt ON mt.id = l.match_team_id
            JOIN t_sport_stat_type st  ON st.id = l.stat_type_id
            LEFT JOIN t_sport_person p ON p.id = l.person_id
            WHERE mt.match_id = :id AND l.value > 0
            ORDER BY mt.team_order, st.type_order, l.value DESC, l.jersey_number NULLS LAST
        ", $matchId);
    }

    private function fetchForMatch(string $sql, int $matchId): array {
        $this->db->query($sql);
        $this->db->bind(':id', $matchId);
        return $this->db->resultSet();
    }

    /**
     * Crée ou met à jour un match et ses équipes, puis recalcule les compteurs. Retourne l'id du match.
     *
     * $data : id (vide = création), round_id, match_order, match_date, venue_name, note, status_id,
     *         team_ids (1 => domicile, 2 => extérieur, 3 => troisième équipe facultative),
     *         et les clés de saveResult().
     */
    public function saveMatch(array $data, ?int $userId = null): int {
        return $this->db->transaction(function () use ($data, $userId) {
            $id = (int)($data['id'] ?? 0);

            if ($id) {
                $this->db->query("
                    UPDATE t_sport_match SET
                        round_id    = :round_id,
                        match_order = :match_order,
                        match_date  = :match_date,
                        venue_name  = :venue_name,
                        note        = :note,
                        status_id   = :status_id,
                        modified_at = CURRENT_TIMESTAMP,
                        modified_by = :user_id
                    WHERE id = :id
                    RETURNING id
                ");
                $this->db->bind(':id', $id);
            } else {
                $this->db->query("
                    INSERT INTO t_sport_match (round_id, match_order, match_date, venue_name, note, status_id, created_by)
                    VALUES (:round_id, :match_order, :match_date, :venue_name, :note, :status_id, :user_id)
                    RETURNING id
                ");
            }
            $this->db->bind(':round_id',    (int)$data['round_id']);
            $this->db->bind(':match_order', !empty($data['match_order']) ? (int)$data['match_order'] : 1);
            $this->db->bind(':match_date',  !empty($data['match_date']) ? $data['match_date'] : null);
            $this->db->bind(':venue_name',  !empty($data['venue_name']) ? trim($data['venue_name']) : null);
            $this->db->bind(':note',        !empty($data['note']) ? trim($data['note']) : null);
            $this->db->bind(':status_id',   \Core\Status::fromInput($data['status_id'] ?? null));
            $this->db->bind(':user_id',     $userId);
            $id = (int)$this->db->single()['id'];

            $this->saveTeams($id, $data['team_ids'] ?? []);
            $this->saveResult($id, $data);
            return $id;
        });
    }

    /**
     * Enregistre les équipes : toujours 2 lignes, une 3e si une troisième équipe est choisie.
     * Seules les équipes changées sont vidées puis réécrites : un échange domicile / extérieur
     * ne doit pas violer l'unicité (match, équipe).
     */
    private function saveTeams(int $matchId, array $teamIds): void {
        $orders = empty($teamIds[3]) ? [1, 2] : [1, 2, 3];

        $this->db->query("DELETE FROM t_sport_match_team WHERE match_id = :id AND team_order > :max_order");
        $this->db->bind(':id', $matchId);
        $this->db->bind(':max_order', count($orders));
        $this->db->execute();

        foreach ($orders as $order) {
            $this->db->query("
                UPDATE t_sport_match_team SET team_id = NULL
                WHERE match_id = :id AND team_order = :team_order AND team_id IS DISTINCT FROM CAST(:team_id AS INT)
            ");
            $this->db->bind(':id', $matchId);
            $this->db->bind(':team_order', $order);
            $this->db->bind(':team_id', $teamIds[$order] ?? null);
            $this->db->execute();
        }

        foreach ($orders as $order) {
            $this->db->query("
                INSERT INTO t_sport_match_team (match_id, team_order, team_id)
                VALUES (:id, :team_order, :team_id)
                ON CONFLICT (match_id, team_order) DO UPDATE SET team_id = EXCLUDED.team_id
            ");
            $this->db->bind(':id', $matchId);
            $this->db->bind(':team_order', $order);
            $this->db->bind(':team_id', $teamIds[$order] ?? null);
            $this->db->execute();
        }

        $this->db->query("SELECT f_sport_match_init_periods(:id)");
        $this->db->bind(':id', $matchId);
        $this->db->execute();
    }

    /**
     * Enregistre le score saisi et le résultat imposé, puis recalcule les compteurs.
     *
     * $data : scores        (team_order => points ou null ; ignoré si le match a des événements)
     *         overtime      (bool, ignoré si le match a des événements)
     *         forced_winner (team_order du vainqueur imposé, 0 = résultat calculé ;
     *                        clé absente = résultat imposé inchangé)
     *         forced_reason
     */
    private function saveResult(int $matchId, array $data): void {
        $match = $this->getMatchById($matchId);

        if (empty($match['has_stats'])) {
            foreach ($match['teams'] as $team) {
                $this->db->query("
                    UPDATE t_sport_match_team SET points_for = :points
                    WHERE match_id = :id AND team_order = :team_order
                ");
                $this->db->bind(':points', $data['scores'][$team['team_order']] ?? null);
                $this->db->bind(':id', $matchId);
                $this->db->bind(':team_order', $team['team_order']);
                $this->db->execute();
            }

            if (!empty($data['overtime'])) {
                $this->db->query("
                    INSERT INTO t_sport_match_team_period (match_team_id, period)
                    SELECT id, 'P' FROM t_sport_match_team WHERE match_id = :id
                    ON CONFLICT (match_team_id, period) DO NOTHING
                ");
            } else {
                $this->db->query("
                    DELETE FROM t_sport_match_team_period
                    WHERE period = 'P' AND match_team_id IN (SELECT id FROM t_sport_match_team WHERE match_id = :id)
                ");
            }
            $this->db->bind(':id', $matchId);
            $this->db->execute();
        }

        // Le résultat imposé est levé avant le calcul, puis réappliqué sur les scores à jour.
        $winner = (int)($data['forced_winner'] ?? 0);
        $reason = trim((string)($data['forced_reason'] ?? ''));
        if (!array_key_exists('forced_winner', $data) && $match['is_forced']) {
            foreach ($match['teams'] as $team) {
                if ($team['result'] === 'W') {
                    $winner = (int)$team['team_order'];
                }
            }
            $reason = (string)$match['forced_reason'];
        }

        $this->db->query("
            UPDATE t_sport_match_team SET is_forced = FALSE, forced_reason = NULL WHERE match_id = :id
        ");
        $this->db->bind(':id', $matchId);
        $this->db->execute();

        $this->db->query("SELECT f_sport_match_recount(:id)");
        $this->db->bind(':id', $matchId);
        $this->db->execute();

        if ($winner > 0) {
            $this->db->query("
                UPDATE t_sport_match_team SET
                    is_forced     = TRUE,
                    forced_reason = :reason,
                    result        = CASE WHEN team_order = :w1 THEN 'W' ELSE 'L' END,
                    rank          = CASE WHEN team_order = :w2 THEN 1 ELSE 2 END
                WHERE match_id = :id
            ");
            $this->db->bind(':reason', $reason !== '' ? $reason : null);
            $this->db->bind(':w1', $winner);
            $this->db->bind(':w2', $winner);
            $this->db->bind(':id', $matchId);
            $this->db->execute();
        }
    }

    /**
     * Saisie rapide d'un score (le résultat imposé éventuel est conservé)
     *
     * $scores : team_order => points
     */
    public function updateScore(int $id, array $scores, bool $overtime, ?int $userId = null): void {
        $this->db->transaction(function () use ($id, $scores, $overtime, $userId) {
            $this->saveResult($id, ['scores' => $scores, 'overtime' => $overtime]);

            $this->db->query("
                UPDATE t_sport_match SET modified_at = CURRENT_TIMESTAMP, modified_by = :user_id WHERE id = :id
            ");
            $this->db->bind(':user_id', $userId);
            $this->db->bind(':id', $id);
            $this->db->execute();
        });
    }

    /**
     * Numéros (team_order) des équipes qui ont une composition ou des événements :
     * elles ne peuvent plus être remplacées par une autre.
     */
    public function getLockedTeamOrders(int $matchId): array {
        $this->db->query("
            SELECT mt.team_order FROM t_sport_match_team mt
            WHERE mt.match_id = :id AND (
                EXISTS (SELECT 1 FROM t_sport_match_player p WHERE p.match_team_id = mt.id)
                OR EXISTS (SELECT 1 FROM t_sport_match_event e WHERE e.match_team_id = mt.id)
            )
        ");
        $this->db->bind(':id', $matchId);
        return array_map('intval', array_column($this->db->resultSet(), 'team_order'));
    }

    /**
     * Journée en lecture seule (détail des matchs de sa saison purgé)
     */
    public function isRoundLocked(int $roundId): bool {
        $this->db->query("SELECT f_sport_round_is_locked(:id) AS locked");
        $this->db->bind(':id', $roundId);
        return !empty($this->db->single()['locked']);
    }

    /**
     * Change le statut : brouillon (0) ou valide (1)
     */
    public function setStatus(int $id, int $statusId, ?int $userId = null): bool {
        $this->db->query("
            UPDATE t_sport_match
            SET status_id = :status_id, modified_at = CURRENT_TIMESTAMP, modified_by = :user_id
            WHERE id = :id
        ");
        $this->db->bind(':status_id', $statusId);
        $this->db->bind(':user_id', $userId);
        $this->db->bind(':id', $id);
        return $this->db->execute();
    }

    /**
     * Supprime définitivement un match (équipes, composition, événements et compteurs compris)
     */
    public function forceDeleteMatch(int $id): bool {
        $this->db->query("DELETE FROM t_sport_match WHERE id = :id");
        $this->db->bind(':id', $id);
        return $this->db->execute();
    }

    /**
     * Liste des journées / rounds avec contexte compétition
     */
    public function getRoundsList(): array {
        $this->db->query("
            SELECT r.id, r.name, r.round_order, r.group_id, r.phase_id,
                   g.name    AS group_name,
                   ph.name   AS phase_name,
                   ed.name   AS edition_name,
                   comp.name AS competition_name
            FROM t_sport_competition_round r
            LEFT JOIN t_sport_competition_group   g    ON r.group_id    = g.id
            LEFT JOIN t_sport_competition_phase   ph   ON r.phase_id    = ph.id
            LEFT JOIN t_sport_competition_edition ed   ON ph.edition_id = ed.id
            LEFT JOIN t_sport_competition         comp ON ed.competition_id = comp.id
            ORDER BY comp.name ASC, ed.name ASC, ph.phase_order ASC, g.group_order ASC, r.round_order ASC, r.name ASC
        ");
        return $this->db->resultSet();
    }

    /**
     * Liste des équipes pour les sélecteurs
     */
    public function getTeamsList(): array {
        $this->db->query("
            SELECT t.id, t.name, t.code, c.name AS club_name, c.logo AS club_logo
            FROM t_sport_team t
            LEFT JOIN t_sport_section sec ON t.section_id = sec.id
            LEFT JOIN t_sport_club c ON sec.club_id = c.id
            ORDER BY t.name ASC
        ");
        return $this->db->resultSet();
    }
}
