**W skrócie:** serwer bazy danych ma własne konta użytkowników. Konto tworzy się poleceniem `CREATE USER`, prawa nadaje `GRANT`, a odbiera `REVOKE`. Zasada: każdy dostaje **tylko te uprawnienia, których potrzebuje** (zasada najmniejszych uprawnień).

## Pojęcia

| Polecenie | Działanie |
|---|---|
| `CREATE USER 'jan'@'localhost' IDENTIFIED BY 'haslo'` | nowe konto |
| `GRANT prawa ON baza.tabela TO 'jan'@'localhost'` | nadanie uprawnień |
| `REVOKE prawa ON baza.tabela FROM 'jan'@'localhost'` | odebranie uprawnień |
| `SHOW GRANTS FOR 'jan'@'localhost'` | podgląd uprawnień konta |
| `ALTER USER 'jan'@'localhost' IDENTIFIED BY 'nowe'` | zmiana hasła |
| `RENAME USER 'jan'@'localhost' TO 'janek'@'localhost'` | zmiana nazwy konta |
| `DROP USER 'jan'@'localhost'` | usunięcie konta |

Konto to para **nazwa @ host**: `'jan'@'localhost'` łączy się tylko z tego samego komputera, `'jan'@'%'` — z dowolnego, `'jan'@'192.168.1.%'` — z sieci lokalnej.

## Uprawnienia i zakres

| Uprawnienie | Pozwala |
|---|---|
| `SELECT`, `INSERT`, `UPDATE`, `DELETE` | czytać i zmieniać dane |
| `CREATE`, `ALTER`, `DROP`, `INDEX` | zmieniać strukturę |
| `CREATE USER`, `GRANT OPTION` | zarządzać kontami i przekazywać prawa |
| `ALL PRIVILEGES` (`ALL`) | wszystko na danym poziomie |

| Zapis po `ON` | Zakres |
|---|---|
| `*.*` | cały serwer, wszystkie bazy |
| `sklep.*` | wszystkie tabele bazy `sklep` |
| `sklep.produkty` | jedna tabela |
| `SELECT (nazwa, cena) ON sklep.produkty` | wybrane kolumny |

## Przykłady

```sql
-- konto dla aplikacji sklepu: tylko odczyt i dopisywanie w jednej bazie
CREATE USER 'sklep_app'@'localhost' IDENTIFIED BY 'Tr0dne!Haslo';
GRANT SELECT, INSERT ON sklep.* TO 'sklep_app'@'localhost';

-- administrator bazy sklep z prawem przekazywania uprawnień
GRANT ALL PRIVILEGES ON sklep.* TO 'admin_sklep'@'localhost' WITH GRANT OPTION;

-- odebranie prawa do usuwania i zmieniania w tabeli klienci
REVOKE DELETE, UPDATE ON sklep.klienci FROM 'pracownik'@'localhost';

SHOW GRANTS FOR 'sklep_app'@'localhost';
```

**Role** (MySQL 8, MariaDB 10.0.5+) grupują uprawnienia:

```sql
CREATE ROLE 'ksiegowosc';
GRANT SELECT, UPDATE ON firma.faktury TO 'ksiegowosc';
GRANT 'ksiegowosc' TO 'anna'@'localhost';
```

`FLUSH PRIVILEGES` jest potrzebne tylko wtedy, gdy ktoś zmienia tabele uprawnień w bazie `mysql` ręcznie (`INSERT`/`UPDATE`). Po `GRANT`, `REVOKE` i `CREATE USER` zmiany działają od razu.

## Na egzaminie

- `GRANT … TO`, `REVOKE … FROM` — pomylenie `TO` i `FROM` to typowa pułapka w pytaniach.
- `WITH GRANT OPTION` pozwala użytkownikowi nadawać **swoje** uprawnienia innym.
- `root` bez hasła (domyślnie w XAMPP) jest dopuszczalny tylko lokalnie, na komputerze do nauki.
- W phpMyAdmin to samo robi się w zakładce **Konta użytkowników** (*User accounts*).

## Sprawdź się

1. Jak nadać użytkownikowi `'ola'@'localhost'` prawo tylko do odczytu wszystkich tabel bazy `biblioteka`?
2. Co oznacza host `'%'` w nazwie konta?
3. Jak odebrać temu samemu użytkownikowi prawo `SELECT`?

**Odpowiedzi:** 1. `GRANT SELECT ON biblioteka.* TO 'ola'@'localhost';` 2. Połączenie z dowolnego komputera. 3. `REVOKE SELECT ON biblioteka.* FROM 'ola'@'localhost';`
