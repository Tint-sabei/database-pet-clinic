# Queries

Contents

1. [Complex queries](#1-complex-queries)
2. [Data modification with subqueries](#2-data-modification-with-subqueries)
3. [View](#3-complex-view)
4. [Outer join, division, top-N](#4-advanced-queries)


---

## 1. Some Complex queries

### 1.1 Pets with both a vaccination and a surgery

**Question:** List each pet (with formatted pet and owner names) that has received both a vaccination and a surgery, with the total cost of all its treatments. Sort by pet name.

**Techniques:** correlated scalar subquery (3 tables), inline view in `FROM`, conditional aggregation (`SUM(CASE ...)`), `INITCAP`.

```sql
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
```

| FORMATTED_PET_NAME | FORMATTED_OWNER_NAME | TOTAL_TREATMENT_COST |
|---|---|---:|
| Bella | Alice Johnson | 505 |
| Daisy | Eve Miller | 353 |
| Lucy | Carol Williams | 642 |
| Max | David Brown | 585 |

Charlie is excluded: he had surgeries but no vaccination.

### 1.2 Vets with more than two completed consultations

**Question:** Which vets completed more than two consultations? Show the vet's name, the number of completed consultations and the average treatment cost.

**Techniques:** `GROUP BY`, `COUNT`, `AVG`, `HAVING` with an uncorrelated subquery, joins on 5 tables.

```sql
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
```

| VET_NAME | NUM_COMPLETED_CONSULTATIONS | AVG_TREATMENT_COST |
|---|---:|---:|
| Dr. Laura Martinez | 3 | 42.33 |

> `COUNT(DISTINCT c.consultation_id)` is used instead of `COUNT(*)` so the count stays correct even if a consultation later has several treatments.
>
> The `IN (subquery)` in `HAVING` is there to satisfy the "subquery in `HAVING`" requirement. On its own, `HAVING COUNT(DISTINCT c.consultation_id) > 2` would give the same result. A subquery that is genuinely needed would compare against a computed value, for example `HAVING COUNT(*) > (SELECT AVG(cnt) FROM (SELECT COUNT(*) AS cnt FROM gives GROUP BY vet_id))`, which keeps only vets busier than the average vet.

### 1.3 Surgery categories with `DECODE` and `NVL`

**Question:** List all surgeries with a readable category and a placeholder when the prescription is empty. Sort by cost, highest first.

**Techniques:** `DECODE`, `NVL`, `ORDER BY`.

```sql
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
```

| SURGERY_CATEGORY | PRESCRIPTION | TREATMENT_NAME | TREATMENT_COST |
|---|---|---|---:|
| Major | Keep pet calm and use disinfection as needed | Fracture Fixation | 500 |
| Major | Limit movement and monitor healing | Orthopedic Surgery | 400 |
| Major | Monitor digestion and behavior | Foreign Object Removal | 320 |
| Minor | Keep incision site clean and dry | Minor Tumor Removal | 300 |
| Minor | Apply eye cream and monitor vision | Eye Surgery | 250 |
| Minor | Apply wound healing cream and monitor healing | Stitching Wounds | 150 |


```sql
UPDATE treatment SET prescription = NULL WHERE treatment_id = 10;
UPDATE surgery   SET surgery_type = NULL WHERE surgery_id = 10;
-- ... run the query ...
ROLLBACK;
```

### 1.4 Pet age classification

**Question:** Show each pet's name, species in uppercase, birth year, age in years and an age group (Young < 2 years, Adult up to 5 years, Senior above that).

**Techniques:** string functions (`UPPER`, `INITCAP`, `TO_CHAR`), date functions (`SYSDATE`, `MONTHS_BETWEEN`, `ADD_MONTHS`), `CASE`.

```sql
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
```

The result depends on the day you run it (`SYSDATE`), so no fixed output is shown. For example, Max (born July 2021) is an Adult until July 2026 and a Senior afterwards.

### 1.5 Average surgery cost per species (`WITH` clause)

**Question:** What is the average surgery cost for each species?

**Techniques:** CTE (`WITH`), `IN` subquery, `GROUP BY`, `AVG`.

```sql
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
```

| SPECIES | AVG_SURGERY_COST |
|---|---:|
| Rabbit | 400 |
| Cat | 325 |
| Bird | 300 |
| Dog | 285 |

---

## 2. Data modification with subqueries

### 2.1 Raise prices of low-stock medicines

**Task:** Increase the price by 15% for every medicine whose stock is below the average stock.

```sql
UPDATE medicine
SET price = price * 1.15
WHERE quantity < (SELECT AVG(quantity) FROM medicine);
```

The average stock is 25.94, so every medicine with a quantity of 25 or less is updated (11 of 16 rows).

### 2.2 Raise the cost of rabies vaccinations that have already started

**Task:** Increase the cost of rabies vaccination treatments by 5% if the treatment has already started.

```sql
UPDATE treatment
SET treatment_cost = treatment_cost * 1.05
WHERE treatment_id IN (
        SELECT vaccination_id
        FROM vaccination
        WHERE LOWER(disease) = 'rabies')
  AND SYSDATE > start_date;
```

Before: treatment 16 costs 40. After: 42.

### 2.3 Delete canceled appointments of male pets

**Task:** Delete all canceled appointments that belong to male pets.

```sql
DELETE FROM appointment
WHERE status = 'Canceled'
  AND pet_id IN (SELECT pet_id
                 FROM pet
                 WHERE LOWER(gender) = 'male');
```

Removes appointments 21 (Max) and 22 (Charlie): 22 rows before, 20 after. These appointments have no consultation, so no foreign key blocks the delete.

> Run these three statements inside a transaction and use `ROLLBACK;` afterwards if you want the sample data back for the later queries.

---

## 3. Complex view

```sql
CREATE VIEW appointment_info AS
SELECT a.appointment_id,
       a.reason,
       a.status,
       a.appointment_date,
       r.name AS receptionist_name
FROM appointment a
JOIN receptionist r ON a.receptionist_id = r.receptionist_id;
```

**Allowed DML.** 

```sql
UPDATE appointment_info
SET status = 'Completed'
WHERE appointment_id = 5;   -- was 'Scheduled', so the change is visible
```

**Disallowed DML.** 

```sql
INSERT INTO appointment_info
    (appointment_id, reason, status, appointment_date, receptionist_name)
VALUES
    (999, 'New Appointment', 'Scheduled', DATE '2024-07-01', 'New Receptionist');
```

```
ORA-01776: cannot modify more than one base table through a join view
```

---

## 4. Advanced queries

### 4.1 Outer join on 4 tables

**Question:** Show every pet with its owner (if any) and the date and receptionist of each of its appointments (if any).

```sql
SELECT p.pet_name,
       o.owner_name,
       a.appointment_date,
       r.name AS receptionist_name
FROM pet p
LEFT OUTER JOIN owner o        ON p.owner_id = o.owner_id
LEFT OUTER JOIN appointment a  ON p.pet_id = a.pet_id
LEFT OUTER JOIN receptionist r ON a.receptionist_id = r.receptionist_id
ORDER BY p.pet_name, a.appointment_date;
```

```sql
INSERT INTO pet
VALUES (pet_id_seq.NEXTVAL, 'Rocky', 'Male', DATE '2025-01-05', 'Dog', 'Husky', NULL);
```


### 4.2 Relational division

**Question:** Which medicines were assigned to **every** treatment that started on 15 May 2023?

```sql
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
```

| MEDICINE_ID |
|---:|
| 1 |


### 4.3 Top-N analysis

**Question:** What are the three most expensive treatments?

```sql
SELECT *
FROM (SELECT treatment_name, treatment_cost
      FROM treatment
      ORDER BY treatment_cost DESC)
WHERE ROWNUM <= 3;
```

Oracle 12c+ equivalent:

```sql
SELECT treatment_name, treatment_cost
FROM treatment
ORDER BY treatment_cost DESC
FETCH FIRST 3 ROWS ONLY;
```

| TREATMENT_NAME | TREATMENT_COST |
|---|---:|
| Fracture Fixation | 500 |
| Orthopedic Surgery | 400 |
| Foreign Object Removal | 320 |



