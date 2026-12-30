-- ============================================================================
-- SKRYPT 04: WIDOKI (VIEWS) DLA RAPORTOWANIA I OCHRONY DANYCH
-- ============================================================================

USE job_hunt_crm;

-- 1. Widok publiczny/rekrutacyjny: firmy i liczba aplikacji bez prywatnych notatek
CREATE OR REPLACE VIEW v_firmy_podglad AS
SELECT
    f.id,
    f.nazwa,
    f.branza,
    f.strona_www,
    COUNT(a.id) AS liczba_aplikacji
FROM firmy f
LEFT JOIN aplikacje a ON a.firma_id = f.id
GROUP BY f.id, f.nazwa, f.branza, f.strona_www;

-- 2. Widok analityczny: aplikacje z nazwą firmy i widełkami (bez linków/notatek z firm)
CREATE OR REPLACE VIEW v_pipeline_aplikacji AS
SELECT
    a.id AS aplikacja_id,
    f.nazwa AS firma,
    a.stanowisko,
    a.tryb_pracy,
    a.status,
    a.data_aplikacji,
    a.widelki_min,
    a.widelki_max
FROM aplikacje a
JOIN firmy f ON f.id = a.firma_id;