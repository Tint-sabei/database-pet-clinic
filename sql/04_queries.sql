-- 04_queries.sql: complex SELECT queries (sections 1 and 4 of docs/queries.md)
-- Results on the sample data are documented in docs/queries.md.

-- ------------------------------------------------------------
-- 1.1 Pets with both a vaccination and a surgery
-- ------------------------------------------------------------
SELECT
    INITCAP(p.pet_name)   AS formatted_pet_name,
    INITCAP(o.owner_name) AS formatted_owner_name,
    (SELECT SUM(t.treatment_cost)
       FROM appointment a
       JOIN consultation c ON a.appointment_id = c.appointment_id
       JOIN treatment t    ON c.consultation_id = t.consultation_id
      WHERE a.pet_id = p.pet_id) AS total_treatment_cost
FROM pet p
JOIN owner o ON p.owner_id = o.owner_id
JOIN (
    SELECT a.pet_id,
           SUM(CASE WHEN t.treatment_type = 'Vaccination' THEN 1 ELSE 0 END) AS has_vacc,
           SUM(CASE WHEN t.treatment_type = 'Surgery'     THEN 1 ELSE 0 END) AS has_surgery
    FROM appointment a
    JOIN consultation c ON a.appointment_id = c.appointment_id
    JOIN treatment t    ON c.consultation_id = t.consultation_id
    GROUP BY a.pet_id
) aux ON p.pet_id = aux.pet_id
WHERE aux.has_vacc > 0
  AND aux.has_surgery > 0
ORDER BY formatted_pet_name;

-- ------------------------------------------------------------
-- 1.2 Vets with more than two completed consultations
-- ------------------------------------------------------------
SELECT v.name AS vet_name,
       COUNT(DISTINCT c.consultation_id) AS num_completed_consultations,
       ROUND(AVG(t.treatment_cost), 2)   AS avg_treatment_cost
FROM vet v
JOIN gives g        ON v.vet_id = g.vet_id
JOIN consultation c ON g.consultation_id = c.consultation_id
JOIN appointment a  ON c.appointment_id = a.appointment_id
JOIN treatment t    ON c.consultation_id = t.consultation_id
WHERE a.status = 'Completed'
GROUP BY v.vet_id, v.name
HAVING v.vet_id IN (
    SELECT g2.vet_id
    FROM gives g2
    JOIN consultation c2 ON g2.consultation_id = c2.consultation_id
    JOIN appointment a2  ON c2.appointment_id = a2.appointment_id
    WHERE a2.status = 'Completed'
    GROUP BY g2.vet_id
    HAVING COUNT(*) > 2
);

-- ------------------------------------------------------------
-- 1.3 Surgery categories with `DECODE` and `NVL`
-- ------------------------------------------------------------
SELECT
    DECODE(s.surgery_type,
           'Minor Surgery', 'Minor',
           'Major Surgery', 'Major',
           'Unspecified')                                 AS surgery_category,
    NVL(t.prescription, 'No prescription specified')       AS prescription,
    t.treatment_name,
    t.treatment_cost
FROM surgery s
JOIN treatment t ON s.surgery_id = t.treatment_id
ORDER BY t.treatment_cost DESC;

-- ------------------------------------------------------------
-- 1.4 Pet age classification
-- ------------------------------------------------------------
SELECT p.pet_name,
       UPPER(p.species)                                      AS species_upper,
       INITCAP(p.breed)                                      AS breed,
       TO_CHAR(p.birthdate, 'YYYY')                          AS birth_year,
       ADD_MONTHS(p.birthdate, 12)                           AS first_birthday,
       ROUND(MONTHS_BETWEEN(SYSDATE, p.birthdate) / 12, 1)   AS age_years,
       CASE
           WHEN MONTHS_BETWEEN(SYSDATE, p.birthdate) < 24 THEN 'Young'
           WHEN MONTHS_BETWEEN(SYSDATE, p.birthdate) <= 60 THEN 'Adult'
           ELSE 'Senior'
       END                                                   AS age_group
FROM pet p
ORDER BY p.birthdate;

-- ------------------------------------------------------------
-- 1.5 Average surgery cost per species (`WITH` clause)
-- ------------------------------------------------------------
WITH surgery_treatments AS (
    SELECT t.treatment_cost, a.pet_id
    FROM treatment t
    JOIN consultation c ON t.consultation_id = c.consultation_id
    JOIN appointment a  ON c.appointment_id = a.appointment_id
    WHERE t.treatment_id IN (SELECT surgery_id FROM surgery)
)
SELECT p.species, AVG(s.treatment_cost) AS avg_surgery_cost
FROM surgery_treatments s
JOIN pet p ON s.pet_id = p.pet_id
GROUP BY p.species
ORDER BY avg_surgery_cost DESC;

-- ------------------------------------------------------------
-- 4.1 Outer join on 4 tables
-- ------------------------------------------------------------
SELECT p.pet_name,
       o.owner_name,
       a.appointment_date,
       r.name AS receptionist_name
FROM pet p
LEFT OUTER JOIN owner o        ON p.owner_id = o.owner_id
LEFT OUTER JOIN appointment a  ON p.pet_id = a.pet_id
LEFT OUTER JOIN receptionist r ON a.receptionist_id = r.receptionist_id
ORDER BY p.pet_name, a.appointment_date;

-- ------------------------------------------------------------
-- 4.2 Relational division
-- ------------------------------------------------------------
SELECT DISTINCT a.medicine_id
FROM assign_to a
WHERE NOT EXISTS (
    SELECT 1
    FROM treatment t
    WHERE t.start_date = TO_DATE('2023-05-15', 'YYYY-MM-DD')
      AND NOT EXISTS (
          SELECT 1
          FROM assign_to a2
          WHERE a2.treatment_id = t.treatment_id
            AND a2.medicine_id  = a.medicine_id));

-- ------------------------------------------------------------
-- 4.3 Top-N analysis
-- ------------------------------------------------------------
SELECT *
FROM (SELECT treatment_name, treatment_cost
      FROM treatment
      ORDER BY treatment_cost DESC)
WHERE ROWNUM <= 3;

-- ------------------------------------------------------------
-- 4.3 Top-N analysis
-- ------------------------------------------------------------
SELECT treatment_name, treatment_cost
FROM treatment
ORDER BY treatment_cost DESC
FETCH FIRST 3 ROWS ONLY;

