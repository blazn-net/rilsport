<?php
namespace Core;

/*
 * Statut commun à tous les objets (colonne status_id, table t_system_status)
 *
 * - 0 = brouillon : visible par l'admin seul
 * - 1 = valide    : visible par tout le monde
 *
 * Ne jamais écrire 0 ou 1 en dur dans le code : utiliser Status::DRAFT et Status::VAL.
 */
class Status {
    public const DRAFT = 0;
    public const VAL   = 1;

    /**
     * Clé de traduction (module system) de chaque statut.
     */
    public const TEXT_CODES = [
        self::DRAFT => 'SYS_STATUS_DRAFT',
        self::VAL   => 'SYS_STATUS_VAL',
    ];

    /**
     * Convertit une valeur reçue (formulaire, base) en statut valide.
     * Toute valeur inconnue ou absente donne $default.
     */
    public static function fromInput($value, int $default = self::DRAFT): int {
        if ($value === null || $value === '' || !is_numeric($value)) {
            return $default;
        }
        $value = (int)$value;
        return isset(self::TEXT_CODES[$value]) ? $value : $default;
    }

    /**
     * Indique si le statut est "valide".
     */
    public static function isValid($value): bool {
        return $value !== null && $value !== '' && (int)$value === self::VAL;
    }

    /**
     * Libellé traduit d'un statut.
     */
    public static function label($value, array $txt): string {
        $code = self::TEXT_CODES[self::fromInput($value)];
        return $txt[$code] ?? $code;
    }

    /**
     * Message affiché après un changement de statut, avec le nom de l'objet :
     * « <nom> publié. » ou « <nom> mis en brouillon. » (clés SYS_MSG_PUBLISHED / SYS_MSG_SET_DRAFT).
     */
    public static function changedMessage(int $status, ?string $name, array $txt): string {
        $key = $status === self::VAL ? 'SYS_MSG_PUBLISHED' : 'SYS_MSG_SET_DRAFT';
        return sprintf($txt[$key] ?? $key, trim((string)$name));
    }

    /**
     * Balises <option> d'une liste déroulante de statut.
     * $current : statut de l'objet (null pour un nouvel objet => $default sélectionné).
     */
    public static function options($current, array $txt, int $default = self::DRAFT): string {
        $selected = self::fromInput($current, $default);
        $html = '';
        foreach (self::TEXT_CODES as $value => $code) {
            $html .= '<option value="' . $value . '"' . ($value === $selected ? ' selected' : '') . '>'
                   . htmlspecialchars($txt[$code] ?? $code) . '</option>';
        }
        return $html;
    }
}
