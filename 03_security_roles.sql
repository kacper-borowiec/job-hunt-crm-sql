-- ============================================================================
-- SKRYPT 03: ZARZĄDZANIE UŻYTKOWNIKAMI, ROLAMI I UPRAWNIENIAMI (DCL - Data Control Language)
-- ============================================================================

USE job_hunt_crm;

-- 1. Tworzymy ROLE (czyli "szablony" uprawnień, które łatwo przypisać wielu osobom)
-- IF NOT EXISTS chroni przed błędem, jeśli uruchomisz skrypt drugi raz.
CREATE ROLE IF NOT EXISTS 
    'rola_wlasciciel', 
    'rola_rekruter_podglad', 
    'rola_backup';

-- 2. Nadajemy uprawnienia poszczególnym rolom (polecenie GRANT)

-- Rola właściciela: wszystkie operacje (SELECT, INSERT, UPDATE, DELETE, CREATE, DROP itd.), 
-- ale TYLKO na bazie job_hunt_crm (gwiazdka po kropce oznacza wszystkie tabele w tej bazie).
GRANT ALL PRIVILEGES ON job_hunt_crm.* TO 'rola_wlasciciel';

-- Rola rekrutera: tylko odczyt (SELECT) wybranych kolumn z tabeli 'firmy' oraz pełny odczyt ze słownika 'technologie'.
-- Zauważ: nie dajemy dostępu do kolumny 'notatki' w tabeli 'firmy' ani do tabeli 'aplikacje' (gdzie masz statusy odrzuceń i widełki)!
GRANT SELECT (id, nazwa, branza, strona_www) ON job_hunt_crm.firmy TO 'rola_rekruter_podglad';
GRANT SELECT ON job_hunt_crm.technologie TO 'rola_rekruter_podglad';

-- Rola backupowa: uprawnienia niezbędne do spójnego eksportu danych (np. przez util.dumpSchemas w MySQL Shell)
GRANT SELECT, SHOW VIEW, LOCK TABLES, TRIGGER ON job_hunt_crm.* TO 'rola_backup';

-- 3. Tworzymy konkretnych UŻYTKOWNIKÓW (@'localhost' oznacza, że mogą logować się tylko z tego komputera)
CREATE USER IF NOT EXISTS 'kacper_crm'@'localhost' IDENTIFIED BY 'KacperHaslo2026!';
CREATE USER IF NOT EXISTS 'rekruter_guest'@'localhost' IDENTIFIED BY 'Rekruter123!';
CREATE USER IF NOT EXISTS 'backup_operator'@'localhost' IDENTIFIED BY 'BackupPass99!';

-- 4. Przypisujemy role do użytkowników
GRANT 'rola_wlasciciel' TO 'kacper_crm'@'localhost';
GRANT 'rola_rekruter_podglad' TO 'rekruter_guest'@'localhost';
GRANT 'rola_backup' TO 'backup_operator'@'localhost';

-- 5. KLUCZOWE W MYSQL 8+: Aktywacja domyślnych ról!
-- Bez tego polecenia użytkownik po zalogowaniu ma uprawnienia z roli "uśpione" i musi je ręcznie włączać komendą SET ROLE.
SET DEFAULT ROLE ALL TO 
    'kacper_crm'@'localhost', 
    'rekruter_guest'@'localhost', 
    'backup_operator'@'localhost';

-- 6. Odświeżenie tablicy uprawnień w pamięci serwera
FLUSH PRIVILEGES;