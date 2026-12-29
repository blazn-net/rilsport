<?php
namespace Module\Sport\Model;

use Core\Database;
use Core\Status;

/**
 * Catégories (t_sport_category) : seniors et jeunes, dans l'ordre d'affichage.
 */
class Category {
    private $db;

    public function __construct() {
        $this->db = new Database();
    }

    /**
     * Catégories valides
     */
    public function getAllCategories(): array {
        $this->db->query("
            SELECT id, code, text_code, family, standing_scale
            FROM t_sport_category
            WHERE status_id = " . Status::VAL . "
            ORDER BY category_order ASC, id ASC
        ");
        return $this->db->resultSet();
    }

    /**
     * Identifiant reçu d'un formulaire : null s'il ne correspond à aucune catégorie valide
     */
    public function idFromInput($value): ?int {
        $id = (int)$value;
        return in_array($id, array_map('intval', array_column($this->getAllCategories(), 'id')), true) ? $id : null;
    }

    /**
     * Balises <option> d'une liste déroulante, groupées par famille (Seniors, Jeunes)
     */
    public static function options(array $categories, $selectedId, array $txt): string {
        $groups = [];
        foreach ($categories as $category) {
            $groups[$category['family']][] = $category;
        }

        $html = '<option value="">' . htmlspecialchars($txt['CATEGORY_LBL_NONE'] ?? 'CATEGORY_LBL_NONE') . '</option>';
        foreach ($groups as $family => $rows) {
            $familyKey = 'CATEGORY_FAMILY_' . strtoupper($family);
            $html .= '<optgroup label="' . htmlspecialchars($txt[$familyKey] ?? $familyKey) . '">';
            foreach ($rows as $row) {
                $html .= '<option value="' . (int)$row['id'] . '"' . ((int)$selectedId === (int)$row['id'] ? ' selected' : '') . '>'
                       . htmlspecialchars($txt[$row['text_code']] ?? $row['text_code']) . '</option>';
            }
            $html .= '</optgroup>';
        }
        return $html;
    }
}
