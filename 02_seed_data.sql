-- ============================================================================
-- SKRYPT 02: WYPEŁNIANIE BAZY DANYMI STARTOWYMI (DML - Data Manipulation Language)
-- ============================================================================

-- Upewniamy się, że działamy na właściwej bazie danych
USE job_hunt_crm;

-- 1. Dodajemy słownik technologii (INSERT IGNORE pomija wpis, jeśli taka nazwa już istnieje, unikając błędu UNIQUE)
INSERT IGNORE INTO technologie (nazwa) VALUES 
    ('MySQL'),
    ('SQL'),
    ('Linux'),
    ('Git'),
    ('Python'),
    ('PostgreSQL'),
    ('Excel'),
    ('Docker');

-- 2. Dodajemy przykładowe firmy (otrzymają kolejno id: 1, 2, 3)
INSERT INTO firmy (nazwa, branza, strona_www, notatki) VALUES 
    ('FinTech Solutions Polska', 'Finanse / Bankowość', 'https://fintech-example.pl', 'Duży zespół bazodanowy, szukają studentów zaocznych na wsparcie.'),
    ('E-Commerce Group', 'Handel internetowy', 'https://ecommerce-example.pl', 'Praca z dużymi bazami MySQL, sklep ma kilkaset tysięcy klientów.'),
    ('Software House Alpha', 'IT / Oprogramowanie', 'https://alpha-dev.example.pl', 'Mniejszy zespół, dużo nauki z Linuxa i kontenerów.');

-- 3. Dodajemy konkretne aplikacje (oferty pracy), odwołując się do firma_id (1, 2 lub 3)
INSERT INTO aplikacje (firma_id, stanowisko, tryb_pracy, widelki_min, widelki_max, status, data_aplikacji, link_do_oferty) VALUES 
    (1, 'Junior SQL Support Specialist', 'Hybrydowa', 5500.00, 7000.00, 'Do wyslania', CURDATE(), 'https://justjoin.it/oferta-1'),
    (2, 'Stażysta w zespole Baz Danych (MySQL)', 'Zdalna', 4500.00, 5500.00, 'Wyslane', '2026-12-01', 'https://nofluffjobs.com/oferta-2'),
    (3, 'Junior Application & Database Administrator', 'Stacjonarna', 6000.00, 8000.00, 'Do wyslania', NULL, 'https://pracuj.pl/oferta-3');

-- 4. Łączymy oferty z wymaganymi technologiami (tabela wiele-do-wielu)
-- Zamiast zgadywać ID technologii, pobieramy je dynamicznie podzapytaniem SELECT id FROM technologie...
INSERT INTO wymagania_ofert (aplikacja_id, technologia_id, czy_wymagane) VALUES
    -- Oferta 1 (Junior SQL Support): wymaga SQL (TRUE) i Excel (TRUE), mile widziany Linux (FALSE)
    (1, (SELECT id FROM technologie WHERE nazwa = 'SQL'), TRUE),
    (1, (SELECT id FROM technologie WHERE nazwa = 'Excel'), TRUE),
    (1, (SELECT id FROM technologie WHERE nazwa = 'Linux'), FALSE),

    -- Oferta 2 (Stażysta MySQL): wymaga MySQL, SQL i Git
    (2, (SELECT id FROM technologie WHERE nazwa = 'MySQL'), TRUE),
    (2, (SELECT id FROM technologie WHERE nazwa = 'SQL'), TRUE),
    (2, (SELECT id FROM technologie WHERE nazwa = 'Git'), TRUE),

    -- Oferta 3 (Junior Admin): wymaga MySQL, Linux, Docker, mile widziany Python
    (3, (SELECT id FROM technologie WHERE nazwa = 'MySQL'), TRUE),
    (3, (SELECT id FROM technologie WHERE nazwa = 'Linux'), TRUE),
    (3, (SELECT id FROM technologie WHERE nazwa = 'Docker'), TRUE),
    (3, (SELECT id FROM technologie WHERE nazwa = 'Python'), FALSE);