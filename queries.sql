-- p1
create schema pandemic;
use pandemic;
select * from infectious_cases;

-- p2
select count(*) from infectious_cases;

CREATE TABLE countries (
    id INT AUTO_INCREMENT PRIMARY KEY,
    entity VARCHAR(100) NOT NULL,
    code VARCHAR(10) NOT NULL,
    UNIQUE (entity, code)
);

CREATE TABLE infectious_cases_normalized (
    id INT AUTO_INCREMENT PRIMARY KEY,
    country_id INT NOT NULL,
    year INT,
    number_yaws TEXT,
    polio_cases INT,
    cases_guinea_worm INT,
    number_rabies TEXT,
    number_malaria TEXT,
    number_hiv TEXT,
    number_tuberculosis TEXT,
    number_smallpox TEXT,
    number_cholera_cases TEXT,
    FOREIGN KEY (country_id) REFERENCES countries(id)
);

INSERT INTO countries (entity, code)
SELECT DISTINCT Entity, Code
FROM infectious_cases;

INSERT INTO infectious_cases_normalized (
    country_id,
    year,
    number_yaws,
    polio_cases,
    cases_guinea_worm,
    number_rabies,
    number_malaria,
    number_hiv,
    number_tuberculosis,
    number_smallpox,
    number_cholera_cases
)
SELECT
    c.id,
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
JOIN countries c
    ON ic.Entity = c.entity AND ic.Code = c.code;

-- p3
DROP FUNCTION IF EXISTS to_double_clean;
DELIMITER //

CREATE FUNCTION to_double_clean(val TEXT)
RETURNS DOUBLE
DETERMINISTIC
BEGIN
    RETURN CAST(NULLIF(TRIM(val), '') AS DOUBLE);
END//

DELIMITER ;

select
	avg(to_double_clean(Number_rabies)) as avg_Number_rabies,
    min(to_double_clean(Number_rabies)) as min_Number_rabies,
    max(to_double_clean(Number_rabies)) as max_Number_rabies,
    sum(to_double_clean(Number_rabies)) as sum_Number_rabies
from infectious_cases group by  Entity, Code
order by avg_Number_rabies desc
limit 10;

-- p4
select
	MAKEDATE(Year, 1) as year_dt,
    curdate() as current_dt,
    TIMESTAMPDIFF(YEAR, MAKEDATE(Year, 1), CURDATE()) as year_diff
from infectious_cases;

-- p5
DROP FUNCTION IF EXISTS year_diff;
DELIMITER //

CREATE FUNCTION year_diff(year INT)
RETURNS INT 
NO SQL
BEGIN
    DECLARE result INT;
    SET result = TIMESTAMPDIFF(YEAR, MAKEDATE(year, 1), CURDATE());
    RETURN result;
END //

DELIMITER ;
