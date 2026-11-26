# 🐾 Veterinary Clinic Database

A relational database for a veterinary clinic, designed and implemented in **Oracle SQL**. The project covers the full lifecycle: requirements → ER model → relational schema → normalization (1NF–5NF) → implementation → complex queries → views → query optimization.

## What this project demonstrates

- Conceptual modeling (ER diagram, cardinalities, supertype/subtype design)
- Normalization up to 5NF, plus a justified denormalization
- Oracle DDL with sequences, constraints (PK, FK, CHECK, UNIQUE, DEFAULT)
- Advanced SQL: correlated subqueries, inline views, `HAVING` with subqueries, `WITH` (CTE), outer joins, relational division, top-N analysis, `DECODE`/`NVL`/`CASE`
- DML with subqueries, updatable vs. non-updatable views
- Query optimization with relational algebra (selection/projection push-down)

## Domain

Pet owners register their pets. Receptionists schedule appointments. Each appointment leads to a consultation handled by a vet, who prescribes treatments (general, vaccination, or surgery). Treatments use medicines, which are supplied by suppliers.

## Entity-Relationship Diagram
<img width="2912" height="8191" alt="ER_Diagram" src="https://github.com/user-attachments/assets/296de518-95f8-407c-9fc2-fe24ad500cae" />

## Conceptual Diagram

```mermaid
erDiagram
    OWNER ||--o{ PET : owns
    PET ||--o{ APPOINTMENT : takes
    RECEPTIONIST ||--o{ APPOINTMENT : schedules
    APPOINTMENT ||--o| CONSULTATION : "leads to"
    CONSULTATION ||--|{ TREATMENT : "results in"
    CONSULTATION ||--|{ GIVES : "performed via"
    VET ||--o{ GIVES : performs
    TREATMENT ||--o| VACCINATION : "is a"
    TREATMENT ||--o| SURGERY : "is a"
    TREATMENT ||--|{ ASSIGN_TO : uses
    MEDICINE ||--o{ ASSIGN_TO : "used in"
    MEDICINE ||--o{ PROVIDES : "supplied via"
    SUPPLIER ||--o{ PROVIDES : supplies

    OWNER {
        int owner_id PK
        string owner_name
        string phone_number UK
        string address
    }
    PET {
        int pet_id PK
        string pet_name
        string gender
        date birthdate
        string species
        string breed
        int owner_id FK
    }
    RECEPTIONIST {
        int receptionist_id PK
        string name
    }
    VET {
        int vet_id PK
        string name
        string specialization
    }
    APPOINTMENT {
        int appointment_id PK
        string reason
        date appointment_date
        date start_time
        date end_time
        string status
        int receptionist_id FK
        int pet_id FK
    }
    CONSULTATION {
        int consultation_id PK
        decimal consultation_cost
        int appointment_id FK
    }
    TREATMENT {
        int treatment_id PK
        string treatment_type
        string treatment_name
        decimal treatment_cost
        date start_date
        date end_date
        string prescription
        int consultation_id FK
    }
    VACCINATION {
        int vaccination_id PK, FK
        string disease
    }
    SURGERY {
        int surgery_id PK, FK
        string surgery_type
    }
    MEDICINE {
        int medicine_id PK
        string medicine_name
        string medicine_type
        date expiry_date
        decimal price
        int quantity
    }
    SUPPLIER {
        int supplier_id PK
        string supplier_name
        string phone_number
        string address
    }
    GIVES {
        int consultation_id PK, FK
        int vet_id PK, FK
    }
    ASSIGN_TO {
        int treatment_id PK, FK
        int medicine_id PK, FK
    }
    PROVIDES {
        int medicine_id PK, FK
        int supplier_id PK, FK
    }
```

### Relational schema

```
OWNER(owner_id#, owner_name, phone_number, address)
PET(pet_id#, pet_name, gender, birthdate, species, breed, #owner_id)
RECEPTIONIST(receptionist_id#, name)
VET(vet_id#, name, specialization)
APPOINTMENT(appointment_id#, reason, appointment_date, start_time, end_time, status, #receptionist_id, #pet_id)
CONSULTATION(consultation_id#, consultation_cost, #appointment_id)
TREATMENT(treatment_id#, treatment_type, treatment_name, treatment_cost, start_date, end_date, prescription, #consultation_id)
VACCINATION(#vaccination_id#, disease)        -- subtype of TREATMENT
SURGERY(#surgery_id#, surgery_type)           -- subtype of TREATMENT
MEDICINE(medicine_id#, medicine_name, medicine_type, expiry_date, price, quantity)
SUPPLIER(supplier_id#, supplier_name, phone_number, address)
GIVES(#consultation_id#, #vet_id#)
ASSIGN_TO(#treatment_id#, #medicine_id#)
PROVIDES(#medicine_id#, #supplier_id#)
```

`#` after a name = primary key, `#` before a name = foreign key.

## Business rules

- A pet has one owner; an owner can have many pets.
- An appointment is for one pet and is scheduled by one receptionist.
- A consultation belongs to one appointment.
- A treatment results from one consultation. It is a **surgery**, a **vaccination**, or a **general** treatment (`treatment_type IS NULL`).
- Treatments and medicines are many-to-many (`ASSIGN_TO`); medicines and suppliers are many-to-many (`PROVIDES`).
- `gender IN ('Male','Female')`, `status IN ('Scheduled','Completed','Canceled')`.

## Showcase queries

Full list with explanations: [`docs/queries.md`](docs/queries.md).

### 1. Pets that received both a vaccination and a surgery

Combines a correlated scalar subquery, an inline view with conditional aggregation, and joins across five tables.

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
WHERE aux.has_vacc > 0 AND aux.has_surgery > 0
ORDER BY formatted_pet_name;
```

| FORMATTED_PET_NAME | FORMATTED_OWNER_NAME | TOTAL_TREATMENT_COST |
|---|---|---:|
| Bella | Alice Johnson | 505 |
| Daisy | Eve Miller | 353 |
| Lucy | Carol Williams | 642 |
| Max | David Brown | 585 |

### 2. Average surgery cost per species (CTE)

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

### 3. Vets with more than two completed consultations (`HAVING` + subquery)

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

