-- ========================================
-- FINAL PROJECT: PANDEMIC DATA ANALYSIS
-- ========================================

-- TASK 1: CREATE SCHEMA AND IMPORT DATA
CREATE SCHEMA IF NOT EXISTS pandemic;
USE pandemic;

CREATE TABLE infectious_cases (
    Entity VARCHAR(255),
    Code VARCHAR(50),
    Year INT,
    Number_yaws VARCHAR(100),
    polio_cases VARCHAR(100),
    cases_guinea_worm VARCHAR(100),
    Number_rabies VARCHAR(100),
    Number_malaria VARCHAR(100),
    Number_hiv VARCHAR(100),
    Number_tuberculosis VARCHAR(100),
    Number_smallpox VARCHAR(100),
    Number_cholera_cases VARCHAR(100)
);

SET SQL_SAFE_UPDATES = 0;

UPDATE infectious_cases SET Number_yaws = NULL WHERE Number_yaws = '';
UPDATE infectious_cases SET polio_cases = NULL WHERE polio_cases = '';
UPDATE infectious_cases SET cases_guinea_worm = NULL WHERE cases_guinea_worm = '';
UPDATE infectious_cases SET Number_rabies = NULL WHERE Number_rabies = '';
UPDATE infectious_cases SET Number_malaria = NULL WHERE Number_malaria = '';
UPDATE infectious_cases SET Number_hiv = NULL WHERE Number_hiv = '';
UPDATE infectious_cases SET Number_tuberculosis = NULL WHERE Number_tuberculosis = '';
UPDATE infectious_cases SET Number_smallpox = NULL WHERE Number_smallpox = '';
UPDATE infectious_cases SET Number_cholera_cases = NULL WHERE Number_cholera_cases = '';

ALTER TABLE infectious_cases 
MODIFY COLUMN Number_yaws DOUBLE,
MODIFY COLUMN polio_cases DOUBLE,
MODIFY COLUMN cases_guinea_worm DOUBLE,
MODIFY COLUMN Number_rabies DOUBLE,
MODIFY COLUMN Number_malaria DOUBLE,
MODIFY COLUMN Number_hiv DOUBLE,
MODIFY COLUMN Number_tuberculosis DOUBLE,
MODIFY COLUMN Number_smallpox DOUBLE,
MODIFY COLUMN Number_cholera_cases DOUBLE;

SELECT COUNT(*) FROM infectious_cases;

-- TASK 2: NORMALIZATION TO 3NF
CREATE TABLE entities (
    id INT AUTO_INCREMENT PRIMARY KEY,
    entity VARCHAR(255) NOT NULL,
    code VARCHAR(50),
    UNIQUE KEY unique_entity_code (entity, code)
);

INSERT INTO entities (entity, code)
SELECT DISTINCT Entity, Code 
FROM infectious_cases
WHERE Entity IS NOT NULL;

CREATE TABLE infectious_cases_normalized (
    id INT AUTO_INCREMENT PRIMARY KEY,
    entity_id INT NOT NULL,
    year INT NOT NULL,
    number_yaws DOUBLE,
    polio_cases DOUBLE,
    cases_guinea_worm DOUBLE,
    number_rabies DOUBLE,
    number_malaria DOUBLE,
    number_hiv DOUBLE,
    number_tuberculosis DOUBLE,
    number_smallpox DOUBLE,
    number_cholera_cases DOUBLE,
    FOREIGN KEY (entity_id) REFERENCES entities(id),
    INDEX idx_entity_year (entity_id, year)
);

INSERT INTO infectious_cases_normalized (
    entity_id, year, number_yaws, polio_cases, cases_guinea_worm,
    number_rabies, number_malaria, number_hiv, number_tuberculosis,
    number_smallpox, number_cholera_cases
)
SELECT 
    e.id,
    ic.Year,
    ic.Number_yaws,
    ic.polio_cases,
    ic.cases_guinea_worm,
    ic.Number_rabies,
    ic.Number_malaria,
    ic.Number_hiv,
    ic.Number_tuberculosis,
    ic.Number_smallpox,
    ic.Number_cholera_cases
FROM infectious_cases ic
JOIN entities e ON ic.Entity = e.entity AND (ic.Code = e.code OR (ic.Code IS NULL AND e.code IS NULL));

SELECT COUNT(*) AS original_count FROM infectious_cases;
SELECT COUNT(*) AS normalized_count FROM infectious_cases_normalized;
SELECT COUNT(*) AS entities_count FROM entities;

-- TASK 3: RABIES DATA ANALYSIS
SELECT 
    Entity,
    Code,
    AVG(Number_rabies) AS avg_rabies,
    MIN(Number_rabies) AS min_rabies,
    MAX(Number_rabies) AS max_rabies,
    SUM(Number_rabies) AS sum_rabies
FROM infectious_cases
WHERE Number_rabies IS NOT NULL 
    AND Number_rabies != ''
    AND Number_rabies > 0
GROUP BY Entity, Code
ORDER BY avg_rabies DESC
LIMIT 10;

-- TASK 4: DATE CALCULATIONS
SELECT 
    Year,
    MAKEDATE(Year, 1) AS first_jan,
    CURDATE() AS today,
    TIMESTAMPDIFF(YEAR, MAKEDATE(Year, 1), CURDATE()) AS years_diff
FROM infectious_cases
WHERE Year IS NOT NULL
ORDER BY Year DESC
LIMIT 20;

-- TASK 5: CUSTOM FUNCTION
DROP FUNCTION IF EXISTS calculate_years_difference;

DELIMITER //

CREATE FUNCTION calculate_years_difference(input_year INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE year_date DATE;
    DECLARE years_diff INT;
    
    IF input_year IS NULL OR input_year < 1000 OR input_year > YEAR(CURDATE()) THEN
        RETURN NULL;
    END IF;
    
    SET year_date = STR_TO_DATE(CONCAT(input_year, '-01-01'), '%Y-%m-%d');
    SET years_diff = TIMESTAMPDIFF(YEAR, year_date, CURDATE());
    
    RETURN years_diff;
END//

DELIMITER ;

SELECT 
    Year,
    calculate_years_difference(Year) AS years_ago,
    Entity,
    Number_rabies
FROM infectious_cases
WHERE Year IS NOT NULL
LIMIT 20;

SET SQL_SAFE_UPDATES = 1;