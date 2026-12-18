// Nakładka PHP implementująca interfejs mysqli (proceduralny i obiektowy)
// na bazie wbudowanego rozszerzenia SQLite3 z rejestracją funkcji MySQL/MariaDB.
//
// Dzięki wstrzyknięciu przez `auto_prepend_file` w PHP-WASM kod ucznia z arkuszy
// INF.03 (mysqli_connect, mysqli_query, mysqli_fetch_array, mysqli_fetch_assoc,
// mysqli_fetch_row, mysqli_num_rows, mysqli_insert_id, mysqli_affected_rows,
// mysqli_prepare / bind_param / execute, mysqli_real_escape_string, mysqli_close
// oraz styl obiektowy `new mysqli(...)`) działa 1:1 bez zmian w składni.

export const PHP_DB_PATH = "/tebby/db.sqlite";
export const PHP_SESSIONS_DIR = "/tebby/sessions";
export const PHP_WORKSPACE_DIR = "/workspace";

/**
 * Kod PHP rejestrujący funkcje dialektu MySQL/MariaDB na instancji SQLite3
 * oraz dostarczający lekki translator zapytań wykonywanych w locie przez PHP.
 */
const PHP_MYSQL_FUNCTIONS_AND_TRANSLATOR = String.raw`
function _tebby_register_mysql_functions(SQLite3 $db): void {
    $db->createFunction('CONCAT', function (...$args) {
        $out = '';
        foreach ($args as $a) {
            if ($a === null) return null;
            $out .= (string)$a;
        }
        return $out;
    });
    $db->createFunction('CONCAT_WS', function ($sep, ...$args) {
        if ($sep === null) return null;
        $parts = [];
        foreach ($args as $a) {
            if ($a !== null) $parts[] = (string)$a;
        }
        return implode((string)$sep, $parts);
    });
    $db->createFunction('YEAR', function ($v) {
        if ($v === null) return null;
        return preg_match('/^(\d{4})/', (string)$v, $m) ? (int)$m[1] : null;
    }, 1);
    $db->createFunction('MONTH', function ($v) {
        if ($v === null) return null;
        return preg_match('/^\d{4}-(\d{1,2})/', (string)$v, $m) ? (int)$m[1] : null;
    }, 1);
    $db->createFunction('DAY', function ($v) {
        if ($v === null) return null;
        return preg_match('/^\d{4}-\d{1,2}-(\d{1,2})/', (string)$v, $m) ? (int)$m[1] : null;
    }, 1);
    $db->createFunction('DAYOFMONTH', function ($v) {
        if ($v === null) return null;
        return preg_match('/^\d{4}-\d{1,2}-(\d{1,2})/', (string)$v, $m) ? (int)$m[1] : null;
    }, 1);
    $db->createFunction('HOUR', function ($v) {
        if ($v === null) return null;
        return preg_match('/(\d{1,2}):\d{2}/', (string)$v, $m) ? (int)$m[1] : 0;
    }, 1);
    $db->createFunction('MINUTE', function ($v) {
        if ($v === null) return null;
        return preg_match('/\d{1,2}:(\d{2})/', (string)$v, $m) ? (int)$m[1] : 0;
    }, 1);
    $db->createFunction('SECOND', function ($v) {
        if ($v === null) return null;
        return preg_match('/\d{1,2}:\d{2}:(\d{2})/', (string)$v, $m) ? (int)$m[1] : 0;
    }, 1);
    $db->createFunction('NOW', fn() => date('Y-m-d H:i:s'), 0);
    $db->createFunction('CURDATE', fn() => date('Y-m-d'), 0);
    $db->createFunction('CURRENT_DATE', fn() => date('Y-m-d'), 0);
    $db->createFunction('CURTIME', fn() => date('H:i:s'), 0);
    $db->createFunction('DATEDIFF', function ($a, $b) {
        if ($a === null || $b === null) return null;
        $ta = strtotime(substr((string)$a, 0, 10));
        $tb = strtotime(substr((string)$b, 0, 10));
        if ($ta === false || $tb === false) return null;
        return (int)round(($ta - $tb) / 86400);
    }, 2);
    $db->createFunction('DATE_FORMAT', function ($date, $fmt) {
        if ($date === null || $fmt === null) return null;
        $ts = strtotime((string)$date);
        if ($ts === false) return null;
        $map = [
            '%Y' => date('Y', $ts),
            '%y' => date('y', $ts),
            '%m' => date('m', $ts),
            '%c' => date('n', $ts),
            '%d' => date('d', $ts),
            '%e' => date('j', $ts),
            '%H' => date('H', $ts),
            '%i' => date('i', $ts),
            '%s' => date('s', $ts),
        ];
        return strtr((string)$fmt, $map);
    }, 2);
    $db->createFunction('IF', function ($cond, $t, $f) {
        return ($cond && $cond !== 0 && $cond !== '0') ? $t : $f;
    }, 3);
    $db->createFunction('LEFT', function ($s, $n) {
        if ($s === null || $n === null) return null;
        return mb_substr((string)$s, 0, max(0, (int)$n), 'UTF-8');
    }, 2);
    $db->createFunction('RIGHT', function ($s, $n) {
        if ($s === null || $n === null) return null;
        $len = max(0, (int)$n);
        if ($len === 0) return '';
        return mb_substr((string)$s, -$len, null, 'UTF-8');
    }, 2);
    $db->createFunction('CHAR_LENGTH', fn($s) => $s === null ? null : mb_strlen((string)$s, 'UTF-8'), 1);
    $db->createFunction('CHARACTER_LENGTH', fn($s) => $s === null ? null : mb_strlen((string)$s, 'UTF-8'), 1);
    $db->createFunction('REVERSE', function ($s) {
        if ($s === null) return null;
        $chars = preg_split('//u', (string)$s, -1, PREG_SPLIT_NO_EMPTY);
        return $chars === false ? (string)$s : implode('', array_reverse($chars));
    }, 1);
    $db->createFunction('POW', fn($a, $b) => ($a === null || $b === null) ? null : pow((float)$a, (float)$b), 2);
    $db->createFunction('POWER', fn($a, $b) => ($a === null || $b === null) ? null : pow((float)$a, (float)$b), 2);
    $db->createFunction('MOD', function ($a, $b) {
        if ($a === null || $b === null || (float)$b == 0.0) return null;
        return fmod((float)$a, (float)$b);
    }, 2);
    $db->createFunction('FLOOR', fn($a) => $a === null ? null : floor((float)$a), 1);
    $db->createFunction('CEIL', fn($a) => $a === null ? null : ceil((float)$a), 1);
    $db->createFunction('CEILING', fn($a) => $a === null ? null : ceil((float)$a), 1);
    $db->createFunction('SQRT', fn($a) => ($a === null || (float)$a < 0) ? null : sqrt((float)$a), 1);
    $db->createFunction('PI', fn() => M_PI, 0);
    $db->createFunction('RAND', fn() => mt_rand() / mt_getrandmax(), 0);
    $db->createFunction('MD5', fn($s) => $s === null ? null : md5((string)$s), 1);
    $db->createFunction('SHA1', fn($s) => $s === null ? null : sha1((string)$s), 1);
    $db->createFunction('FORMAT', function ($num, $dec = 0) {
        if ($num === null) return null;
        return number_format((float)$num, max(0, (int)$dec), '.', ',');
    });
    $db->createFunction('LPAD', function ($s, $len, $pad) {
        if ($s === null || $len === null || $pad === null) return null;
        $str = (string)$s;
        $target = max(0, (int)$len);
        $p = (string)$pad;
        if ($p === '') return mb_substr($str, 0, $target, 'UTF-8');
        while (mb_strlen($str, 'UTF-8') < $target) $str = $p . $str;
        return mb_substr($str, -$target, null, 'UTF-8');
    }, 3);
    $db->createFunction('RPAD', function ($s, $len, $pad) {
        if ($s === null || $len === null || $pad === null) return null;
        $str = (string)$s;
        $target = max(0, (int)$len);
        $p = (string)$pad;
        if ($p === '') return mb_substr($str, 0, $target, 'UTF-8');
        while (mb_strlen($str, 'UTF-8') < $target) $str .= $p;
        return mb_substr($str, 0, $target, 'UTF-8');
    }, 3);
    $db->createFunction('LOCATE', function ($sub, $str, $pos = 1) {
        if ($sub === null || $str === null) return null;
        $idx = mb_strpos((string)$str, (string)$sub, max(0, (int)$pos - 1), 'UTF-8');
        return $idx === false ? 0 : $idx + 1;
    });
    $db->createFunction('REGEXP', function ($pattern, $value) {
        if ($pattern === null || $value === null) return 0;
        $delim = '/';
        $escaped = str_replace($delim, '\\' . $delim, (string)$pattern);
        return @preg_match($delim . $escaped . $delim . 'iu', (string)$value) === 1 ? 1 : 0;
    }, 2);
}

/**
 * Zamienia ucieczki backslashowe MySQL (\', \", \\, \n, \r, \t) w literałach
 * stringowych na składnię SQLite ('' wewnątrz pojedynczych cudzysłowów).
 */
function _tebby_convert_string_escapes(string $sql): string {
    $out = '';
    $len = strlen($sql);
    $inSingle = false;
    $inDouble = false;
    $inBacktick = false;
    for ($i = 0; $i < $len; $i++) {
        $ch = $sql[$i];
        $next = $i + 1 < $len ? $sql[$i + 1] : '';
        if ($inSingle) {
            if ($ch === '\\' && $next !== '') {
                if ($next === "'") $out .= "''";
                elseif ($next === '\\') $out .= '\\';
                elseif ($next === 'n') $out .= "\n";
                elseif ($next === 'r') $out .= "\r";
                elseif ($next === 't') $out .= "\t";
                elseif ($next === '"') $out .= '"';
                else $out .= $next;
                $i++;
                continue;
            }
            if ($ch === "'" && $next === "'") {
                $out .= "''";
                $i++;
                continue;
            }
            if ($ch === "'") $inSingle = false;
            $out .= $ch;
            continue;
        }
        if ($inDouble) {
            if ($ch === '\\' && $next !== '') {
                if ($next === '"') $out .= '""';
                elseif ($next === '\\') $out .= '\\';
                elseif ($next === 'n') $out .= "\n";
                elseif ($next === 'r') $out .= "\r";
                elseif ($next === 't') $out .= "\t";
                else $out .= $next;
                $i++;
                continue;
            }
            if ($ch === '"') $inDouble = false;
            $out .= $ch;
            continue;
        }
        if ($inBacktick) {
            if ($ch === chr(96)) $inBacktick = false;
            $out .= $ch;
            continue;
        }
        if ($ch === "'") $inSingle = true;
        elseif ($ch === '"') $inDouble = true;
        elseif ($ch === chr(96)) $inBacktick = true;
        $out .= $ch;
    }
    return $out;
}

/**
 * Lekki translator zapytań MySQL/MariaDB wykonywanych przez mysqli_query na SQLite.
 * Zwraca ['noop' => true] dla instrukcji administracyjnych/sesyjnych (SET NAMES, USE itp.).
 */
function _tebby_translate_mysql(string $rawSql): array {
    $sql = trim($rawSql);
    $sql = rtrim($sql, "; \t\n\r\0\x0B");
    if ($sql === '') {
        return ['noop' => true, 'sql' => ''];
    }

    // Instrukcje sesyjne i administracyjne bez odpowiednika w SQLite
    if (preg_match('/^(SET\s+(NAMES|CHARACTER\s+SET|SQL_MODE|TIME_ZONE|AUTOCOMMIT|FOREIGN_KEY_CHECKS)|USE\s+|LOCK\s+TABLES|UNLOCK\s+TABLES|CREATE\s+DATABASE|DROP\s+DATABASE)/i', $sql)) {
        return ['noop' => true, 'sql' => $sql];
    }

    // SHOW TABLES
    if (preg_match('/^SHOW\s+(FULL\s+)?TABLES\b/i', $sql)) {
        return [
            'noop' => false,
            'sql' => "SELECT name AS Tables_in_baza FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name",
        ];
    }

    // DESCRIBE / DESC / SHOW COLUMNS FROM tabela
    if (preg_match('/^(?:DESCRIBE|DESC|SHOW\s+COLUMNS\s+FROM)\s+\x60?([A-Za-z0-9_]+)\x60?/i', $sql, $m)) {
        return ['noop' => false, 'sql' => 'PRAGMA table_info("' . $m[1] . '")'];
    }

    $sql = _tebby_convert_string_escapes($sql);

    // INSERT IGNORE → INSERT OR IGNORE
    $sql = preg_replace('/\bINSERT\s+IGNORE\s+INTO\b/i', 'INSERT OR IGNORE INTO', $sql) ?? $sql;

    // ORDER BY RAND() → ORDER BY RANDOM()
    $sql = preg_replace('/\bRAND\s*\(\s*\)/i', 'RANDOM()', $sql) ?? $sql;

    // LIMIT offset, count → LIMIT count OFFSET offset (na końcu zapytania)
    $sql = preg_replace('/\bLIMIT\s+(\d+)\s*,\s*(\d+)\s*$/i', 'LIMIT $2 OFFSET $1', $sql) ?? $sql;

    // Usuń opcje tabel/kolumn przy CREATE TABLE z poziomu PHP
    if (preg_match('/^CREATE\s+TABLE\b/i', $sql)) {
        $sql = preg_replace('/\b(?:TINY|SMALL|MEDIUM|BIG)?INT(?:\s*\(\s*\d+\s*\))?\s*(?:UNSIGNED\s*)?(?:NOT\s+NULL\s*)?AUTO_INCREMENT\b/i', 'INTEGER PRIMARY KEY AUTOINCREMENT', $sql) ?? $sql;
        $sql = preg_replace('/\bUNSIGNED\b/i', '', $sql) ?? $sql;
        $sql = preg_replace('/\bCHARACTER\s+SET\s+[A-Za-z0-9_]+/i', '', $sql) ?? $sql;
        $sql = preg_replace('/\bCOLLATE\s+[A-Za-z0-9_]+/i', '', $sql) ?? $sql;
        $sql = preg_replace('/\)\s*(?:ENGINE|DEFAULT\s+CHARSET|CHARSET|COLLATE|AUTO_INCREMENT)[^;]*$/i', ')', $sql) ?? $sql;
    }

    // W SQLite nazwy kolumn typu COLLATE utf8mb4_polish_ci w ORDER BY/WHERE
    $sql = preg_replace('/\bCOLLATE\s+utf8[a-z0-9_]*/i', 'COLLATE NOCASE', $sql) ?? $sql;

    return ['noop' => false, 'sql' => $sql];
}
`;

/**
 * Pełny plik ładowany przez auto_prepend_file przed każdym skryptem ucznia.
 */
export const PHP_MYSQLI_SHIM = String.raw`<?php
// TEBBY — warstwa zgodności mysqli nad SQLite3 dla praktyki INF.03 (PHP 8.3 WASM).
if (!defined('TEBBY_MYSQLI_SHIM_LOADED')) {
define('TEBBY_MYSQLI_SHIM_LOADED', true);

date_default_timezone_set('Europe/Warsaw');
if (is_dir('${PHP_WORKSPACE_DIR}')) {
    @chdir('${PHP_WORKSPACE_DIR}');
}
if (is_dir('${PHP_SESSIONS_DIR}')) {
    @session_save_path('${PHP_SESSIONS_DIR}');
}
// Uporządkowanie PHP_SELF (bez query stringa, jak na Apache/CGI)
if (isset($_SERVER['PHP_SELF']) && str_contains($_SERVER['PHP_SELF'], '?')) {
    $_SERVER['PHP_SELF'] = explode('?', $_SERVER['PHP_SELF'], 2)[0];
}
if (!isset($_SERVER['SCRIPT_NAME']) && isset($_SERVER['PHP_SELF'])) {
    $_SERVER['SCRIPT_NAME'] = $_SERVER['PHP_SELF'];
}

${PHP_MYSQL_FUNCTIONS_AND_TRANSLATOR}

if (!defined('MYSQLI_ASSOC')) define('MYSQLI_ASSOC', 1);
if (!defined('MYSQLI_NUM')) define('MYSQLI_NUM', 2);
if (!defined('MYSQLI_BOTH')) define('MYSQLI_BOTH', 3);
if (!defined('MYSQLI_STORE_RESULT')) define('MYSQLI_STORE_RESULT', 0);
if (!defined('MYSQLI_USE_RESULT')) define('MYSQLI_USE_RESULT', 1);
if (!defined('MYSQLI_REPORT_OFF')) define('MYSQLI_REPORT_OFF', 0);
if (!defined('MYSQLI_REPORT_ERROR')) define('MYSQLI_REPORT_ERROR', 1);
if (!defined('MYSQLI_REPORT_STRICT')) define('MYSQLI_REPORT_STRICT', 2);
if (!defined('MYSQLI_REPORT_INDEX')) define('MYSQLI_REPORT_INDEX', 4);
if (!defined('MYSQLI_REPORT_ALL')) define('MYSQLI_REPORT_ALL', 255);

$GLOBALS['_tebby_mysqli_report_mode'] = MYSQLI_REPORT_OFF;
$GLOBALS['_tebby_mysqli_connect_errno'] = 0;
$GLOBALS['_tebby_mysqli_connect_error'] = '';

if (!class_exists('mysqli_sql_exception')) {
    class mysqli_sql_exception extends RuntimeException {
        protected string $sqlstate = 'HY000';
        public function getSqlState(): string {
            return $this->sqlstate;
        }
    }
}

if (!class_exists('mysqli_result')) {
    class mysqli_result implements IteratorAggregate {
        /** @var array<int, array<int, mixed>> */
        private array $rowsNum = [];
        /** @var array<int, array<string, mixed>> */
        private array $rowsAssoc = [];
        /** @var array<int, string> */
        private array $columns = [];
        private int $cursor = 0;
        public int $num_rows = 0;
        public int $field_count = 0;
        public int $current_field = 0;

        /**
         * @param array<int, string> $columns
         * @param array<int, array<int, mixed>> $rowsNum
         * @param array<int, array<string, mixed>> $rowsAssoc
         */
        public function __construct(array $columns, array $rowsNum, array $rowsAssoc) {
            $this->columns = $columns;
            $this->rowsNum = $rowsNum;
            $this->rowsAssoc = $rowsAssoc;
            $this->num_rows = count($rowsNum);
            $this->field_count = count($columns);
        }

        public function fetch_assoc(): ?array {
            if ($this->cursor >= $this->num_rows) return null;
            return $this->rowsAssoc[$this->cursor++];
        }

        public function fetch_row(): ?array {
            if ($this->cursor >= $this->num_rows) return null;
            return $this->rowsNum[$this->cursor++];
        }

        public function fetch_array(int $mode = MYSQLI_BOTH): ?array {
            if ($this->cursor >= $this->num_rows) return null;
            $idx = $this->cursor++;
            if ($mode === MYSQLI_ASSOC) return $this->rowsAssoc[$idx];
            if ($mode === MYSQLI_NUM) return $this->rowsNum[$idx];
            $both = [];
            foreach ($this->rowsNum[$idx] as $i => $val) {
                $both[$i] = $val;
                $col = $this->columns[$i] ?? (string)$i;
                $both[$col] = $val;
            }
            return $both;
        }

        public function fetch_all(int $mode = MYSQLI_NUM): array {
            $out = [];
            while (($row = $this->fetch_array($mode)) !== null) {
                $out[] = $row;
            }
            return $out;
        }

        public function fetch_object(string $class = 'stdClass', array $constructor_args = []): ?object {
            $assoc = $this->fetch_assoc();
            if ($assoc === null) return null;
            if ($class === 'stdClass') return (object)$assoc;
            $ref = new ReflectionClass($class);
            $obj = $ref->newInstanceArgs($constructor_args);
            foreach ($assoc as $k => $v) {
                $obj->$k = $v;
            }
            return $obj;
        }

        public function fetch_column(int $column = 0): mixed {
            $row = $this->fetch_row();
            if ($row === null) return false;
            return $row[$column] ?? false;
        }

        public function fetch_field(): object|false {
            if ($this->current_field >= $this->field_count) return false;
            $name = $this->columns[$this->current_field++];
            return (object)['name' => $name, 'orgname' => $name, 'table' => '', 'orgtable' => '', 'type' => 253];
        }

        public function fetch_fields(): array {
            $list = [];
            foreach ($this->columns as $name) {
                $list[] = (object)['name' => $name, 'orgname' => $name, 'table' => '', 'orgtable' => '', 'type' => 253];
            }
            return $list;
        }

        public function data_seek(int $offset): bool {
            if ($offset < 0 || ($this->num_rows > 0 && $offset >= $this->num_rows) || ($this->num_rows === 0 && $offset > 0)) {
                return false;
            }
            $this->cursor = $offset;
            return true;
        }

        public function free(): void {
            $this->rowsNum = [];
            $this->rowsAssoc = [];
            $this->cursor = 0;
            $this->num_rows = 0;
        }

        public function free_result(): void { $this->free(); }
        public function close(): void { $this->free(); }

        public function getIterator(): Traversable {
            $start = $this->cursor;
            for ($i = $start; $i < $this->num_rows; $i++) {
                yield $this->rowsAssoc[$i];
            }
        }
    }
}

if (!class_exists('mysqli_stmt')) {
    class mysqli_stmt {
        private mysqli $conn;
        private string $sql;
        private string $types = '';
        /** @var array<int, mixed> */
        private array $boundVars = [];
        /** @var array<int, mixed> */
        private array $boundResultVars = [];
        private ?mysqli_result $lastResult = null;
        public int $affected_rows = -1;
        public int|string $insert_id = 0;
        public int $num_rows = 0;
        public int $errno = 0;
        public string $error = '';

        public function __construct(mysqli $conn, string $sql) {
            $this->conn = $conn;
            $this->sql = $sql;
        }

        public function bind_param(string $types, mixed &...$vars): bool {
            $this->types = $types;
            $this->boundVars = [];
            foreach ($vars as $k => &$v) {
                $this->boundVars[$k] = &$v;
            }
            return true;
        }

        public function bind_result(mixed &...$vars): bool {
            $this->boundResultVars = [];
            foreach ($vars as $k => &$v) {
                $this->boundResultVars[$k] = &$v;
            }
            return true;
        }

        public function execute(?array $params = null): bool {
            $values = [];
            if ($params !== null) {
                $values = array_values($params);
            } else {
                foreach ($this->boundVars as $i => $val) {
                    $t = $this->types[$i] ?? 's';
                    if ($val === null) $values[] = null;
                    elseif ($t === 'i') $values[] = (int)$val;
                    elseif ($t === 'd') $values[] = (float)$val;
                    else $values[] = (string)$val;
                }
            }

            $res = $this->conn->_tebbyExecutePrepared($this->sql, $values);
            $this->errno = $this->conn->errno;
            $this->error = $this->conn->error;
            if ($res === false) {
                $this->lastResult = null;
                $this->affected_rows = -1;
                $this->num_rows = 0;
                return false;
            }
            if ($res instanceof mysqli_result) {
                $this->lastResult = $res;
                $this->num_rows = $res->num_rows;
                $this->affected_rows = $res->num_rows;
            } else {
                $this->lastResult = null;
                $this->num_rows = 0;
                $this->affected_rows = $this->conn->affected_rows;
                $this->insert_id = $this->conn->insert_id;
            }
            return true;
        }

        public function get_result(): mysqli_result|false {
            return $this->lastResult ?? false;
        }

        public function store_result(): bool {
            return true;
        }

        public function fetch(): ?bool {
            if ($this->lastResult === null) return false;
            $row = $this->lastResult->fetch_row();
            if ($row === null) return null;
            foreach ($this->boundResultVars as $i => &$ref) {
                $ref = $row[$i] ?? null;
            }
            return true;
        }

        public function free_result(): void {
            if ($this->lastResult !== null) {
                $this->lastResult->free();
                $this->lastResult = null;
            }
        }

        public function close(): bool {
            $this->free_result();
            return true;
        }
    }
}

if (!class_exists('mysqli')) {
    class mysqli {
        private ?SQLite3 $db = null;
        private bool $closed = false;
        private string $database = '';
        public int $connect_errno = 0;
        public ?string $connect_error = null;
        public int $errno = 0;
        public string $error = '';
        public string $sqlstate = '00000';
        public int $affected_rows = 0;
        public int|string $insert_id = 0;
        public int $field_count = 0;

        public function __construct(
            ?string $hostname = null,
            ?string $username = null,
            ?string $password = null,
            ?string $database = null,
            ?int $port = null,
            ?string $socket = null
        ) {
            if ($hostname !== null || $username !== null || $password !== null || $database !== null) {
                $this->real_connect($hostname, $username, $password, $database, $port, $socket);
            }
        }

        public function real_connect(
            ?string $hostname = null,
            ?string $username = null,
            ?string $password = null,
            ?string $database = null,
            ?int $port = null,
            ?string $socket = null
        ): bool {
            try {
                $this->database = $database ?? '';
                $this->db = new SQLite3('${PHP_DB_PATH}', SQLITE3_OPEN_READWRITE | SQLITE3_OPEN_CREATE);
                $this->db->busyTimeout(2000);
                @$this->db->exec('PRAGMA foreign_keys = OFF');
                _tebby_register_mysql_functions($this->db);
                $this->closed = false;
                $this->connect_errno = 0;
                $this->connect_error = null;
                $GLOBALS['_tebby_mysqli_connect_errno'] = 0;
                $GLOBALS['_tebby_mysqli_connect_error'] = '';
                return true;
            } catch (Throwable $e) {
                $this->connect_errno = 2002;
                $this->connect_error = $e->getMessage();
                $GLOBALS['_tebby_mysqli_connect_errno'] = 2002;
                $GLOBALS['_tebby_mysqli_connect_error'] = $e->getMessage();
                if (($GLOBALS['_tebby_mysqli_report_mode'] & MYSQLI_REPORT_STRICT) !== 0) {
                    throw new mysqli_sql_exception($e->getMessage(), 2002);
                }
                return false;
            }
        }

        private function ensureOpen(): ?SQLite3 {
            if ($this->closed || $this->db === null) {
                $this->setError(2006, 'Połączenie z bazą danych zostało już zamknięte.');
                return null;
            }
            return $this->db;
        }

        private function setError(int $code, string $message): void {
            $this->errno = $code;
            $this->error = $message;
            $this->sqlstate = $code === 0 ? '00000' : '42000';
            if ($code !== 0) {
                $mode = $GLOBALS['_tebby_mysqli_report_mode'] ?? MYSQLI_REPORT_OFF;
                if (($mode & MYSQLI_REPORT_STRICT) !== 0) {
                    throw new mysqli_sql_exception($message, $code);
                }
                if (($mode & MYSQLI_REPORT_ERROR) !== 0) {
                    trigger_error('mysqli: ' . $message, E_USER_WARNING);
                }
            }
        }

        private function clearError(): void {
            $this->errno = 0;
            $this->error = '';
            $this->sqlstate = '00000';
        }

        private function buildResult(SQLite3Result $res): mysqli_result {
            $numCols = $res->numColumns();
            $columns = [];
            for ($i = 0; $i < $numCols; $i++) {
                $columns[] = (string)$res->columnName($i);
            }
            $rowsNum = [];
            $rowsAssoc = [];
            $limit = 2000;
            $count = 0;
            while (($row = $res->fetchArray(SQLITE3_NUM)) !== false) {
                $rowsNum[] = $row;
                $assoc = [];
                foreach ($columns as $i => $colName) {
                    $assoc[$colName] = $row[$i] ?? null;
                }
                $rowsAssoc[] = $assoc;
                $count++;
                if ($count >= $limit) break;
            }
            $res->finalize();
            $this->field_count = $numCols;
            $this->affected_rows = $count;
            return new mysqli_result($columns, $rowsNum, $rowsAssoc);
        }

        private function looksLikeResultQuery(string $sql): bool {
            return (bool)preg_match('/^(?:SELECT|WITH|PRAGMA|EXPLAIN|VALUES)\b/i', ltrim($sql));
        }

        public function query(string $query, int $result_mode = MYSQLI_STORE_RESULT): mysqli_result|bool {
            $db = $this->ensureOpen();
            if ($db === null) return false;
            $this->clearError();

            $translated = _tebby_translate_mysql($query);
            if ($translated['noop']) {
                $this->affected_rows = 0;
                $this->field_count = 0;
                return true;
            }
            $sql = $translated['sql'];

            if ($this->looksLikeResultQuery($sql)) {
                $res = @$db->query($sql);
                if ($res === false) {
                    $this->setError($db->lastErrorCode() ?: 1064, $db->lastErrorMsg());
                    return false;
                }
                return $this->buildResult($res);
            }

            $ok = @$db->exec($sql);
            if ($ok === false) {
                $this->setError($db->lastErrorCode() ?: 1064, $db->lastErrorMsg());
                return false;
            }
            $this->field_count = 0;
            $this->affected_rows = $db->changes();
            if (preg_match('/^INSERT\b/i', $sql)) {
                $this->insert_id = $db->lastInsertRowID();
            }
            return true;
        }

        /** @internal */
        public function _tebbyExecutePrepared(string $rawSql, array $values): mysqli_result|bool {
            $db = $this->ensureOpen();
            if ($db === null) return false;
            $this->clearError();

            $translated = _tebby_translate_mysql($rawSql);
            if ($translated['noop']) {
                $this->affected_rows = 0;
                return true;
            }
            $sql = $translated['sql'];

            $stmt = @$db->prepare($sql);
            if ($stmt === false) {
                $this->setError($db->lastErrorCode() ?: 1064, $db->lastErrorMsg());
                return false;
            }
            foreach ($values as $idx => $val) {
                $paramIdx = $idx + 1;
                if ($val === null) $stmt->bindValue($paramIdx, null, SQLITE3_NULL);
                elseif (is_int($val)) $stmt->bindValue($paramIdx, $val, SQLITE3_INTEGER);
                elseif (is_float($val)) $stmt->bindValue($paramIdx, $val, SQLITE3_FLOAT);
                else $stmt->bindValue($paramIdx, (string)$val, SQLITE3_TEXT);
            }

            $res = @$stmt->execute();
            if ($res === false) {
                $stmt->close();
                $this->setError($db->lastErrorCode() ?: 1064, $db->lastErrorMsg());
                return false;
            }

            if ($this->looksLikeResultQuery($sql) || $res->numColumns() > 0) {
                $out = $this->buildResult($res);
                $stmt->close();
                return $out;
            }

            $res->finalize();
            $stmt->close();
            $this->field_count = 0;
            $this->affected_rows = $db->changes();
            if (preg_match('/^INSERT\b/i', $sql)) {
                $this->insert_id = $db->lastInsertRowID();
            }
            return true;
        }

        public function execute_query(string $query, ?array $params = null): mysqli_result|bool {
            if ($params === null) return $this->query($query);
            return $this->_tebbyExecutePrepared($query, array_values($params));
        }

        public function multi_query(string $query): bool {
            $parts = array_filter(array_map('trim', explode(';', $query)), fn($s) => $s !== '');
            foreach ($parts as $part) {
                if ($this->query($part) === false) return false;
            }
            return true;
        }

        public function prepare(string $query): mysqli_stmt|false {
            if ($this->ensureOpen() === null) return false;
            $this->clearError();
            return new mysqli_stmt($this, $query);
        }

        public function real_escape_string(string $string): string {
            // Kompatybilne z naszym translatorem (_tebby_convert_string_escapes zamienia \' na '')
            return str_replace(
                ["\\", "\x00", "\n", "\r", "'", '"', "\x1a"],
                ["\\\\", "\\0", "\\n", "\\r", "\\'", '\\"', "\\Z"],
                $string
            );
        }

        public function escape_string(string $string): string {
            return $this->real_escape_string($string);
        }

        public function set_charset(string $charset): bool {
            return $this->ensureOpen() !== null;
        }

        public function select_db(string $database): bool {
            $this->database = $database;
            return $this->ensureOpen() !== null;
        }

        public function begin_transaction(int $flags = 0, ?string $name = null): bool {
            return $this->query('BEGIN TRANSACTION') !== false;
        }

        public function commit(int $flags = 0, ?string $name = null): bool {
            return $this->query('COMMIT') !== false;
        }

        public function rollback(int $flags = 0, ?string $name = null): bool {
            return $this->query('ROLLBACK') !== false;
        }

        public function autocommit(bool $enable): bool {
            return true;
        }

        public function ping(): bool {
            return !$this->closed && $this->db !== null;
        }

        public function close(): bool {
            if (!$this->closed && $this->db !== null) {
                $this->db->close();
                $this->db = null;
                $this->closed = true;
            }
            return true;
        }
    }
}

// --- Funkcje proceduralne mysqli_* (standard egzaminu INF.03) ----------------

if (!function_exists('mysqli_report')) {
    function mysqli_report(int $flags): bool {
        $GLOBALS['_tebby_mysqli_report_mode'] = $flags;
        return true;
    }
}
if (!function_exists('mysqli_init')) {
    function mysqli_init(): mysqli {
        return new mysqli();
    }
}
if (!function_exists('mysqli_connect')) {
    function mysqli_connect(?string $host = null, ?string $user = null, ?string $pass = null, ?string $db = null, ?int $port = null, ?string $socket = null): mysqli|false {
        $conn = new mysqli($host ?? 'localhost', $user ?? 'root', $pass ?? '', $db ?? '', $port, $socket);
        return $conn->connect_errno === 0 ? $conn : false;
    }
}
if (!function_exists('mysqli_real_connect')) {
    function mysqli_real_connect(mysqli $mysql, ?string $host = null, ?string $user = null, ?string $pass = null, ?string $db = null, ?int $port = null, ?string $socket = null): bool {
        return $mysql->real_connect($host, $user, $pass, $db, $port, $socket);
    }
}
if (!function_exists('mysqli_connect_errno')) {
    function mysqli_connect_errno(): int {
        return (int)($GLOBALS['_tebby_mysqli_connect_errno'] ?? 0);
    }
}
if (!function_exists('mysqli_connect_error')) {
    function mysqli_connect_error(): ?string {
        $err = $GLOBALS['_tebby_mysqli_connect_error'] ?? '';
        return $err === '' ? null : $err;
    }
}
if (!function_exists('mysqli_set_charset')) {
    function mysqli_set_charset(mysqli $mysql, string $charset): bool {
        return $mysql->set_charset($charset);
    }
}
if (!function_exists('mysqli_select_db')) {
    function mysqli_select_db(mysqli $mysql, string $database): bool {
        return $mysql->select_db($database);
    }
}
if (!function_exists('mysqli_query')) {
    function mysqli_query(mysqli $mysql, string $query, int $result_mode = MYSQLI_STORE_RESULT): mysqli_result|bool {
        return $mysql->query($query, $result_mode);
    }
}
if (!function_exists('mysqli_multi_query')) {
    function mysqli_multi_query(mysqli $mysql, string $query): bool {
        return $mysql->multi_query($query);
    }
}
if (!function_exists('mysqli_execute_query')) {
    function mysqli_execute_query(mysqli $mysql, string $query, ?array $params = null): mysqli_result|bool {
        return $mysql->execute_query($query, $params);
    }
}
if (!function_exists('mysqli_prepare')) {
    function mysqli_prepare(mysqli $mysql, string $query): mysqli_stmt|false {
        return $mysql->prepare($query);
    }
}
if (!function_exists('mysqli_stmt_bind_param')) {
    function mysqli_stmt_bind_param(mysqli_stmt $stmt, string $types, mixed &...$vars): bool {
        return $stmt->bind_param($types, ...$vars);
    }
}
if (!function_exists('mysqli_stmt_bind_result')) {
    function mysqli_stmt_bind_result(mysqli_stmt $stmt, mixed &...$vars): bool {
        return $stmt->bind_result(...$vars);
    }
}
if (!function_exists('mysqli_stmt_execute')) {
    function mysqli_stmt_execute(mysqli_stmt $stmt, ?array $params = null): bool {
        return $stmt->execute($params);
    }
}
if (!function_exists('mysqli_stmt_get_result')) {
    function mysqli_stmt_get_result(mysqli_stmt $stmt): mysqli_result|false {
        return $stmt->get_result();
    }
}
if (!function_exists('mysqli_stmt_store_result')) {
    function mysqli_stmt_store_result(mysqli_stmt $stmt): bool {
        return $stmt->store_result();
    }
}
if (!function_exists('mysqli_stmt_fetch')) {
    function mysqli_stmt_fetch(mysqli_stmt $stmt): ?bool {
        return $stmt->fetch();
    }
}
if (!function_exists('mysqli_stmt_num_rows')) {
    function mysqli_stmt_num_rows(mysqli_stmt $stmt): int {
        return $stmt->num_rows;
    }
}
if (!function_exists('mysqli_stmt_affected_rows')) {
    function mysqli_stmt_affected_rows(mysqli_stmt $stmt): int {
        return $stmt->affected_rows;
    }
}
if (!function_exists('mysqli_stmt_insert_id')) {
    function mysqli_stmt_insert_id(mysqli_stmt $stmt): int|string {
        return $stmt->insert_id;
    }
}
if (!function_exists('mysqli_stmt_error')) {
    function mysqli_stmt_error(mysqli_stmt $stmt): string {
        return $stmt->error;
    }
}
if (!function_exists('mysqli_stmt_close')) {
    function mysqli_stmt_close(mysqli_stmt $stmt): bool {
        return $stmt->close();
    }
}
if (!function_exists('mysqli_fetch_array')) {
    function mysqli_fetch_array(mysqli_result $result, int $mode = MYSQLI_BOTH): ?array {
        return $result->fetch_array($mode);
    }
}
if (!function_exists('mysqli_fetch_assoc')) {
    function mysqli_fetch_assoc(mysqli_result $result): ?array {
        return $result->fetch_assoc();
    }
}
if (!function_exists('mysqli_fetch_row')) {
    function mysqli_fetch_row(mysqli_result $result): ?array {
        return $result->fetch_row();
    }
}
if (!function_exists('mysqli_fetch_all')) {
    function mysqli_fetch_all(mysqli_result $result, int $mode = MYSQLI_NUM): array {
        return $result->fetch_all($mode);
    }
}
if (!function_exists('mysqli_fetch_object')) {
    function mysqli_fetch_object(mysqli_result $result, string $class = 'stdClass', array $constructor_args = []): ?object {
        return $result->fetch_object($class, $constructor_args);
    }
}
if (!function_exists('mysqli_fetch_field')) {
    function mysqli_fetch_field(mysqli_result $result): object|false {
        return $result->fetch_field();
    }
}
if (!function_exists('mysqli_fetch_fields')) {
    function mysqli_fetch_fields(mysqli_result $result): array {
        return $result->fetch_fields();
    }
}
if (!function_exists('mysqli_num_rows')) {
    function mysqli_num_rows(mysqli_result $result): int {
        return $result->num_rows;
    }
}
if (!function_exists('mysqli_num_fields')) {
    function mysqli_num_fields(mysqli_result $result): int {
        return $result->field_count;
    }
}
if (!function_exists('mysqli_data_seek')) {
    function mysqli_data_seek(mysqli_result $result, int $offset): bool {
        return $result->data_seek($offset);
    }
}
if (!function_exists('mysqli_free_result')) {
    function mysqli_free_result(mysqli_result $result): void {
        $result->free();
    }
}
if (!function_exists('mysqli_affected_rows')) {
    function mysqli_affected_rows(mysqli $mysql): int {
        return $mysql->affected_rows;
    }
}
if (!function_exists('mysqli_insert_id')) {
    function mysqli_insert_id(mysqli $mysql): int|string {
        return $mysql->insert_id;
    }
}
if (!function_exists('mysqli_error')) {
    function mysqli_error(mysqli $mysql): string {
        return $mysql->error;
    }
}
if (!function_exists('mysqli_errno')) {
    function mysqli_errno(mysqli $mysql): int {
        return $mysql->errno;
    }
}
if (!function_exists('mysqli_real_escape_string')) {
    function mysqli_real_escape_string(mysqli $mysql, string $string): string {
        return $mysql->real_escape_string($string);
    }
}
if (!function_exists('mysqli_escape_string')) {
    function mysqli_escape_string(mysqli $mysql, string $string): string {
        return $mysql->real_escape_string($string);
    }
}
if (!function_exists('mysqli_begin_transaction')) {
    function mysqli_begin_transaction(mysqli $mysql, int $flags = 0, ?string $name = null): bool {
        return $mysql->begin_transaction($flags, $name);
    }
}
if (!function_exists('mysqli_commit')) {
    function mysqli_commit(mysqli $mysql, int $flags = 0, ?string $name = null): bool {
        return $mysql->commit($flags, $name);
    }
}
if (!function_exists('mysqli_rollback')) {
    function mysqli_rollback(mysqli $mysql, int $flags = 0, ?string $name = null): bool {
        return $mysql->rollback($flags, $name);
    }
}
if (!function_exists('mysqli_autocommit')) {
    function mysqli_autocommit(mysqli $mysql, bool $enable): bool {
        return $mysql->autocommit($enable);
    }
}
if (!function_exists('mysqli_close')) {
    function mysqli_close(mysqli $mysql): bool {
        return $mysql->close();
    }
}

}
`;

/**
 * Pomocniczy skrypt PHP inicjalizujący /tebby/db.sqlite z listy zapytań
 * przetłumaczonych wcześniej przez lib/practical/sqlDialect.ts (JSON w /tebby/schema_init.json).
 */
export const PHP_INIT_DB_SCRIPT = String.raw`<?php
header('Content-Type: application/json; charset=UTF-8');
$path = '${PHP_DB_PATH}';
if (file_exists($path)) {
    @unlink($path);
}
$raw = @file_get_contents('/tebby/schema_init.json');
$stmts = is_string($raw) ? json_decode($raw, true) : [];
if (!is_array($stmts)) $stmts = [];

try {
    $db = new SQLite3($path, SQLITE3_OPEN_READWRITE | SQLITE3_OPEN_CREATE);
    @$db->exec('PRAGMA foreign_keys = OFF');
    _tebby_register_mysql_functions($db);
    $db->exec('BEGIN TRANSACTION');
    foreach ($stmts as $i => $sql) {
        if (!is_string($sql) || trim($sql) === '') continue;
        $ok = @$db->exec($sql);
        if ($ok === false) {
            $err = $db->lastErrorMsg();
            $db->exec('ROLLBACK');
            $db->close();
            echo json_encode(['ok' => false, 'error' => 'Błąd w pliku bazy (zapytanie #' . ($i + 1) . '): ' . $err]);
            exit;
        }
    }
    $db->exec('COMMIT');
    $db->close();
    echo json_encode(['ok' => true]);
} catch (Throwable $e) {
    echo json_encode(['ok' => false, 'error' => $e->getMessage()]);
}
`;

/**
 * Pomocniczy skrypt PHP zwracający:
 * - aktualny schemat i przykładowe wiersze tabel (/tebby/db.sqlite),
 * - wynik opcjonalnego zapytania weryfikującego (verifySql).
 * Czyta żądanie z /tebby/inspect_req.json.
 */
export const PHP_INSPECT_DB_SCRIPT = String.raw`<?php
header('Content-Type: application/json; charset=UTF-8');
$reqRaw = @file_get_contents('/tebby/inspect_req.json');
$req = is_string($reqRaw) ? json_decode($reqRaw, true) : [];
if (!is_array($req)) $req = [];

$wantSchema = !empty($req['inspectSchema']);
$verifySql = isset($req['verifySql']) && is_string($req['verifySql']) ? trim($req['verifySql']) : '';
$verifyOriginal = isset($req['verifyOriginal']) && is_string($req['verifyOriginal']) ? $req['verifyOriginal'] : $verifySql;

$out = ['schema' => null, 'verify' => null];

if (!file_exists('${PHP_DB_PATH}')) {
    if ($wantSchema) $out['schema'] = [];
    if ($verifySql !== '') {
        $out['verify'] = ['index' => 1, 'sql' => $verifyOriginal, 'ok' => false, 'error' => 'Baza danych nie została utworzona.'];
    }
    echo json_encode($out);
    exit;
}

try {
    $db = new SQLite3('${PHP_DB_PATH}', SQLITE3_OPEN_READONLY);
    _tebby_register_mysql_functions($db);

    if ($wantSchema) {
        $tables = [];
        $tRes = @$db->query("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name");
        if ($tRes !== false) {
            while (($tRow = $tRes->fetchArray(SQLITE3_NUM)) !== false) {
                $name = (string)$tRow[0];
                $quoted = '"' . str_replace('"', '""', $name) . '"';
                $cols = [];
                $cRes = @$db->query("PRAGMA table_info($quoted)");
                if ($cRes !== false) {
                    while (($cRow = $cRes->fetchArray(SQLITE3_NUM)) !== false) {
                        $cols[] = [
                            'name' => (string)$cRow[1],
                            'type' => strtoupper((string)($cRow[2] ?: 'TEXT')),
                            'notNull' => ((int)$cRow[3]) === 1,
                            'pk' => ((int)$cRow[5]) > 0,
                        ];
                    }
                    $cRes->finalize();
                }
                $rowCount = (int)($db->querySingle("SELECT COUNT(*) FROM $quoted") ?? 0);
                $sampleRows = [];
                $sRes = @$db->query("SELECT * FROM $quoted LIMIT 5");
                if ($sRes !== false) {
                    while (($sRow = $sRes->fetchArray(SQLITE3_NUM)) !== false) {
                        $norm = [];
                        foreach ($sRow as $cell) {
                            $norm[] = ($cell === null || is_int($cell) || is_float($cell)) ? $cell : (string)$cell;
                        }
                        $sampleRows[] = $norm;
                    }
                    $sRes->finalize();
                }
                $tables[] = [
                    'name' => $name,
                    'columns' => $cols,
                    'rowCount' => $rowCount,
                    'sampleRows' => $sampleRows,
                ];
            }
            $tRes->finalize();
        }
        $out['schema'] = $tables;
    }

    if ($verifySql !== '') {
        $vRes = @$db->query($verifySql);
        if ($vRes === false) {
            $out['verify'] = [
                'index' => 1,
                'sql' => $verifyOriginal,
                'ok' => false,
                'error' => $db->lastErrorMsg(),
            ];
        } else {
            $numCols = $vRes->numColumns();
            $columns = [];
            for ($i = 0; $i < $numCols; $i++) $columns[] = (string)$vRes->columnName($i);
            $rows = [];
            while (($r = $vRes->fetchArray(SQLITE3_NUM)) !== false) {
                $norm = [];
                foreach ($r as $cell) {
                    $norm[] = ($cell === null || is_int($cell) || is_float($cell)) ? $cell : (string)$cell;
                }
                $rows[] = $norm;
                if (count($rows) >= 200) break;
            }
            $vRes->finalize();
            $out['verify'] = [
                'index' => 1,
                'sql' => $verifyOriginal,
                'ok' => true,
                'table' => ['columns' => $columns, 'rows' => $rows],
            ];
        }
    }

    $db->close();
} catch (Throwable $e) {
    if ($verifySql !== '' && $out['verify'] === null) {
        $out['verify'] = ['index' => 1, 'sql' => $verifyOriginal, 'ok' => false, 'error' => $e->getMessage()];
    }
}

echo json_encode($out);
`;
