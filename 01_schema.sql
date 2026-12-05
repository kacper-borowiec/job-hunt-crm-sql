-- ============================================================================
-- SKRYPT 01: TWORZENIE BAZY DANYCH I STRUKTURY TABEL (DDL - Data Definition Language)
-- ============================================================================

-- 1. Tworzymy bazę danych, o ile jeszcze nie istnieje (chroni przed błędem przy ponownym uruchomieniu).
-- CHARACTER SET utf8mb4: pełne wsparcie dla polskich znaków (ą, ć, ę, ł, ó, ś, ź, ż).
-- COLLATE utf8mb4_polish_ci: reguły sortowania i porównywania tekstów zgodne z polskim alfabetem (ci = Case Insensitive).
CREATE DATABASE IF NOT EXISTS job_hunt_crm 
    CHARACTER SET utf8mb4 
    COLLATE utf8mb4_polish_ci;

-- 2. Przełączamy kontekst pracy na naszą nową bazę. Wszystkie kolejne polecenia wykonają się wewnątrz niej.
USE job_hunt_crm;

-- 3. Tabela FIRMY: przechowuje informacje o pracodawcach (relacja 1 firma -> wiele aplikacji).
CREATE TABLE IF NOT EXISTS firmy (
    -- PRIMARY KEY: klucz główny, jednoznacznie identyfikuje każdy wiersz.
    -- AUTO_INCREMENT: MySQL sam nadaje kolejny numer (1, 2, 3...) przy dodawaniu firmy.
    id INT AUTO_INCREMENT PRIMARY KEY,
    
    -- NOT NULL: pole obowiązkowe, baza odrzuci zapis bez nazwy firmy.
    nazwa VARCHAR(100) NOT NULL,
    branza VARCHAR(100),
    strona_www VARCHAR(255),
    
    -- TEXT: typ do dłuższych opisów (do 65 535 znaków), idealny na luźne notatki o firmie.
    notatki TEXT
);

-- 4. Tabela APLIKACJE: konkretne ogłoszenia i procesy rekrutacyjne.
CREATE TABLE IF NOT EXISTS aplikacje (
    id INT AUTO_INCREMENT PRIMARY KEY,
    
    -- Klucz obcy (Foreign Key) wskazujący, której firmy dotyczy ta oferta.
    firma_id INT NOT NULL,
    stanowisko VARCHAR(100) NOT NULL,
    
    -- ENUM: typ wyliczeniowy. Ogranicza wpisane wartości wyłącznie do podanej listy (chroni przed literówkami).
    -- DEFAULT: wartość domyślna, jeśli przy dodawaniu nie podasz trybu pracy.
    tryb_pracy ENUM('Zdalna', 'Hybrydowa', 'Stacjonarna') DEFAULT 'Hybrydowa',
    
    -- DECIMAL(10, 2): dokładny typ liczbowy dla pieniędzy (10 cyfr łącznie, 2 po przecinku). Nigdy nie używamy FLOAT do kwot!
    widelki_min DECIMAL(10, 2),
    widelki_max DECIMAL(10, 2),
    
    status ENUM(
        'Do wyslania', 
        'Wyslane', 
        'Rozmowa HR', 
        'Zadanie techniczne', 
        'Rozmowa techniczna', 
        'Oferta', 
        'Odrzucone'
    ) DEFAULT 'Do wyslania',
    
    -- DATE: przechowuje samą datę w formacie RRRR-MM-DD.
    data_aplikacji DATE,
    link_do_oferty VARCHAR(255),
    
    -- Definicja więzów integralności (Foreign Key):
    -- Gwarantuje, że nie dodasz aplikacji dla firmy o ID, które nie istnieje w tabeli 'firmy'.
    -- ON DELETE CASCADE: jeśli usuniesz firmę z tabeli 'firmy', jej oferty usuną się automatycznie.
    CONSTRAINT fk_aplikacje_firma 
        FOREIGN KEY (firma_id) REFERENCES firmy(id) 
        ON DELETE CASCADE
);

-- 5. Tabela TECHNOLOGIE: słownik narzędzi i umiejętności (np. MySQL, Linux, Git).
CREATE TABLE IF NOT EXISTS technologie (
    id INT AUTO_INCREMENT PRIMARY KEY,
    
    -- UNIQUE: gwarantuje, że nie wpiszesz dwa razy tej samej technologii.
    nazwa VARCHAR(50) UNIQUE NOT NULL
);

-- 6. Tabela WYMAGANIA_OFERT: tabela łącząca (rozbija relację wiele-do-wielu między ofertami a technologiami).
CREATE TABLE IF NOT EXISTS wymagania_ofert (
    aplikacja_id INT NOT NULL,
    technologia_id INT NOT NULL,
    
    -- BOOLEAN: wartość prawda/fałsz (1 = wymagane w ogłoszeniu, 0 = mile widziane).
    czy_wymagane BOOLEAN DEFAULT TRUE,
    
    -- Złożony klucz główny (Composite Primary Key): para (id_oferty + id_technologii) musi być unikalna.
    PRIMARY KEY (aplikacja_id, technologia_id),
    
    CONSTRAINT fk_wymagania_aplikacja 
        FOREIGN KEY (aplikacja_id) REFERENCES aplikacje(id) 
        ON DELETE CASCADE,
    CONSTRAINT fk_wymagania_technologia 
        FOREIGN KEY (technologia_id) REFERENCES technologie(id) 
        ON DELETE CASCADE
);