-- ------------------------------------------------------------
-- 2.1 Raise prices of low-stock medicines
-- ------------------------------------------------------------
UPDATE medicine
SET price = price * 1.15
WHERE quantity < (SELECT AVG(quantity) FROM medicine);

-- ------------------------------------------------------------
-- 2.2 Raise the cost of rabies vaccinations that have already started
-- ------------------------------------------------------------
UPDATE treatment
SET treatment_cost = treatment_cost * 1.05
WHERE treatment_id IN (
        SELECT vaccination_id
        FROM vaccination
        WHERE LOWER(disease) = 'rabies')
  AND SYSDATE > start_date;

-- ------------------------------------------------------------
-- 2.3 Delete canceled appointments of male pets
-- ------------------------------------------------------------
DELETE FROM appointment
WHERE status = 'Canceled'
  AND pet_id IN (SELECT pet_id
                 FROM pet
                 WHERE LOWER(gender) = 'male');

-- ------------------------------------------------------------
-- 3. Complex view
-- ------------------------------------------------------------
CREATE VIEW appointment_info AS
SELECT a.appointment_id,
       a.reason,
       a.status,
       a.appointment_date,
       r.name AS receptionist_name
FROM appointment a
JOIN receptionist r ON a.receptionist_id = r.receptionist_id;

-- ------------------------------------------------------------
-- 3. Complex view
-- ------------------------------------------------------------
UPDATE appointment_info
SET status = 'Completed'
WHERE appointment_id = 5;   -- was 'Scheduled', so the change is visible

ROLLBACK;
