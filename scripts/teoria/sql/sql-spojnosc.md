**W skrócie:** spójność (integralność) bazy oznacza, że dane są **poprawne i zgodne ze sobą**: nie ma dwóch takich samych kluczy, zamówień nieistniejących klientów ani wieku równego −5. Pilnują tego ograniczenia w tabelach i transakcje, a gdy coś się zepsuje — narzędzia do sprawdzania i naprawy tabel.

## Rodzaje integralności

| Rodzaj | Co gwarantuje | Czym się ją zapewnia |
|---|---|---|
| encji | każdy wiersz da się jednoznacznie wskazać | `PRIMARY KEY`, `UNIQUE` |
| referencyjna | klucz obcy wskazuje istniejący wiersz | `FOREIGN KEY … REFERENCES` |
| dziedzinowa | wartość ma sens dla kolumny | typ danych, `NOT NULL`, `CHECK`, `ENUM`, `DEFAULT` |
| reguły biznesowe | zasady firmy, np. saldo nie może spaść poniżej zera | `CHECK`, wyzwalacze, logika aplikacji |

```sql
CREATE TABLE zamowienia (
  id        INT AUTO_INCREMENT PRIMARY KEY,
  klient_id INT NOT NULL,
  kwota     DECIMAL(10,2) NOT NULL CHECK (kwota > 0),
  status    ENUM('nowe', 'wyslane', 'zwrot') DEFAULT 'nowe',
  FOREIGN KEY (klient_id) REFERENCES klienci(id) ON DELETE RESTRICT
);
```

## Transakcje i ACID

Transakcja to grupa poleceń wykonywana **w całości albo wcale**:

```sql
START TRANSACTION;
UPDATE konta SET saldo = saldo - 200 WHERE id = 1;
UPDATE konta SET saldo = saldo + 200 WHERE id = 2;
COMMIT;      -- zatwierdź; przy błędzie: ROLLBACK;
```

| Litera | Cecha | Znaczenie |
|---|---|---|
| A | atomowość | wszystko albo nic |
| C | spójność | po transakcji baza spełnia wszystkie reguły |
| I | izolacja | równoległe transakcje sobie nie przeszkadzają |
| D | trwałość | zatwierdzone zmiany przetrwają awarię |

Transakcje obsługuje silnik **InnoDB**; stary MyISAM ich nie ma.

## Diagnostyka — wyszukiwanie złych danych

```sql
-- „sieroty”: zamówienia klientów, których już nie ma
SELECT z.*
FROM zamowienia z
LEFT JOIN klienci k ON z.klient_id = k.id
WHERE k.id IS NULL;

-- duplikaty adresów e-mail
SELECT email, COUNT(*) AS ile
FROM klienci
GROUP BY email
HAVING COUNT(*) > 1;

-- wartości spoza zakresu
SELECT * FROM uczniowie WHERE srednia NOT BETWEEN 1 AND 6;
```

## Sprawdzanie i naprawa tabel

| Polecenie | Działanie |
|---|---|
| `CHECK TABLE t` | sprawdza tabelę pod kątem błędów |
| `REPAIR TABLE t` | naprawia uszkodzoną tabelę (MyISAM, Aria, ARCHIVE, CSV — **nie** InnoDB) |
| `OPTIMIZE TABLE t` | porządkuje plik tabeli po wielu usunięciach |
| `ANALYZE TABLE t` | odświeża statystyki indeksów |
| `mysqlcheck -u root -p --all-databases` | to samo z wiersza poleceń dla wielu baz |

InnoDB naprawia się sam przy starcie serwera (dziennik transakcji). Gdy to nie wystarcza, ratunkiem jest **kopia zapasowa** — dlatego regularny `mysqldump` to część dbania o spójność. W phpMyAdmin te operacje są w zakładce **Operacje** tabeli oraz w liście tabel (*Zaznaczone: Sprawdź / Napraw / Optymalizuj*).

## Na egzaminie

- Klucz obcy = **integralność referencyjna**; klucz główny = **integralność encji**.
- `ROLLBACK` cofa niezatwierdzoną transakcję, `COMMIT` ją zatwierdza.
- ACID: atomowość, spójność, izolacja, trwałość.
- Szukanie wierszy bez pary: `LEFT JOIN … WHERE druga.id IS NULL`. Szukanie powtórzeń: `GROUP BY … HAVING COUNT(*) > 1`.

## Sprawdź się

1. Jakie ograniczenie zapobiega dopisaniu zamówienia dla nieistniejącego klienta?
2. Co się stanie z dwoma poleceniami `UPDATE` w transakcji, jeśli po nich wykonasz `ROLLBACK`?
3. Jak znaleźć powtarzające się numery PESEL w tabeli `osoby`?

**Odpowiedzi:** 1. Klucz obcy (`FOREIGN KEY klient_id REFERENCES klienci(id)`) — integralność referencyjna. 2. Obie zmiany zostaną cofnięte. 3. `SELECT pesel, COUNT(*) FROM osoby GROUP BY pesel HAVING COUNT(*) > 1;`
