# Normalization

Contents

1. [1NF](#1-first-normal-form-1nf)
2. [2NF](#2-second-normal-form-2nf)
3. [3NF](#3-third-normal-form-3nf)
4. [BCNF](#4-boyce-codd-normal-form-bcnf)
5. [4NF](#5-fourth-normal-form-4nf)
6. [5NF](#6-fifth-normal-form-5nf)
7. [Denormalization](#7-denormalization)

---

## 1. First Normal Form (1NF)

**Rule:** every attribute holds a single, atomic value. No lists or repeating groups in one cell.

### Problem

`TREATMENT_ASSIGNMENT(treatment_id, treatment_name, medicine_names)`

| treatment_id | treatment_name | medicine_names |
|---:|---|---|
| 1 | Routine Checkup | Multivitamin Syrup, Probiotic Powder |
| 2 | Skin Treatment | Skin Ointment |
| 3 | Allergy Management | Digestive Tablets, Anti-Allergy Cream |

`medicine_names` stores several values in one cell, so the relation is **not in 1NF**. It is impossible to search, join or count medicines reliably.

### Solution

Treatments and medicines are a many-to-many relationship, so split the data into three relations and link them through an associative table.

`TREATMENT(treatment_id#, treatment_name)`

| treatment_id | treatment_name |
|---:|---|
| 1 | Routine Checkup |
| 2 | Skin Treatment |
| 3 | Allergy Management |

`MEDICINE(medicine_id#, medicine_name)`

| medicine_id | medicine_name |
|---:|---|
| 1 | Multivitamin Syrup |
| 2 | Probiotic Powder |
| 3 | Skin Ointment |
| 4 | Digestive Tablets |
| 5 | Anti-Allergy Cream |

`ASSIGN_TO(treatment_id#, medicine_id#)`

| treatment_id | medicine_id |
|---:|---:|
| 1 | 1 |
| 1 | 2 |
| 2 | 3 |
| 3 | 4 |
| 3 | 5 |

```mermaid
flowchart LR
    A["TREATMENT_ASSIGNMENT<br/>(treatment_id, treatment_name, medicine_names)"]
    A --> B["TREATMENT<br/>(treatment_id#, treatment_name)"]
    A --> C["ASSIGN_TO<br/>(treatment_id#, medicine_id#)"]
    A --> D["MEDICINE<br/>(medicine_id#, medicine_name)"]
```

---

## 2. Second Normal Form (2NF)

**Rule:** the relation is in 1NF and every non-key attribute depends on the **whole** primary key (no partial dependencies). This only matters for composite keys.

### Problem

`ASSIGN_TO_DETAIL(treatment_id#, medicine_id#, medicine_name, medicine_type, dose_notes)`

| treatment_id | medicine_id | medicine_name | medicine_type | dose_notes |
|---:|---:|---|---|---|
| 1 | 1 | Multivitamin Syrup | Liquid | 5 ml daily |
| 3 | 5 | Anti-Allergy Cream | Cream | twice daily |
| 7 | 5 | Anti-Allergy Cream | Cream | every 6 hours |

Functional dependencies:

- `{treatment_id, medicine_id} → dose_notes` (depends on the full key)
- `{medicine_id} → medicine_name, medicine_type` (**partial dependency**: only part of the key)

`medicine_name` and `medicine_type` are repeated for every treatment that uses the medicine, which causes update anomalies (rename a medicine and you must change many rows).

### Solution

Move the partially dependent attributes to the relation of their own key.

`ASSIGN_TO(treatment_id#, medicine_id#, dose_notes)`

| treatment_id | medicine_id | dose_notes |
|---:|---:|---|
| 1 | 1 | 5 ml daily |
| 3 | 5 | twice daily |
| 7 | 5 | every 6 hours |

`MEDICINE(medicine_id#, medicine_name, medicine_type)`

| medicine_id | medicine_name | medicine_type |
|---:|---|---|
| 1 | Multivitamin Syrup | Liquid |
| 5 | Anti-Allergy Cream | Cream |

```mermaid
flowchart LR
    A["ASSIGN_TO_DETAIL<br/>(treatment_id#, medicine_id#, medicine_name, medicine_type, dose_notes)"]
    A --> B["ASSIGN_TO<br/>(treatment_id#, medicine_id#, dose_notes)"]
    A --> C["MEDICINE<br/>(medicine_id#, medicine_name, medicine_type)"]
```

---

## 3. Third Normal Form (3NF)

**Rule:** the relation is in 2NF and has no **transitive dependencies**: a non-key attribute must not depend on another non-key attribute.

### Problem

`PET_INFO(pet_id#, pet_name, species, owner_id, owner_name, owner_phone)`

| pet_id | pet_name | species | owner_id | owner_name | owner_phone |
|---:|---|---|---:|---|---|
| 1 | Bella | Dog | 1 | Alice Johnson | 1234567890 |
| 5 | Daisy | Dog | 5 | Eve Miller | 5678901234 |
| 6 | Milo | Cat | 1 | Alice Johnson | 1234567890 |

Functional dependencies:

- `{pet_id} → pet_name, species, owner_id`
- `{owner_id} → owner_name, owner_phone` (**transitive**: `pet_id → owner_id → owner_name`)

Alice's name and phone are stored once per pet. If she changes her phone number, every one of her pets' rows must be updated.

### Solution

`PET(pet_id#, pet_name, species, #owner_id)`

| pet_id | pet_name | species | owner_id |
|---:|---|---|---:|
| 1 | Bella | Dog | 1 |
| 5 | Daisy | Dog | 5 |
| 6 | Milo | Cat | 1 |

`OWNER(owner_id#, owner_name, owner_phone)`

| owner_id | owner_name | owner_phone |
|---:|---|---|
| 1 | Alice Johnson | 1234567890 |
| 5 | Eve Miller | 5678901234 |

This matches the `OWNER` / `PET` split in the project schema.

```mermaid
flowchart LR
    A["PET_INFO<br/>(pet_id#, pet_name, species, owner_id, owner_name, owner_phone)"]
    A --> B["PET<br/>(pet_id#, pet_name, species, #owner_id)"]
    A --> C["OWNER<br/>(owner_id#, owner_name, owner_phone)"]
```

---

## 4. Boyce-Codd Normal Form (BCNF)

**Rule:** for every non-trivial functional dependency `X → Y`, `X` must be a superkey.

BCNF is stricter than 3NF. A relation can be in 3NF but not in BCNF when a non-superkey determines part of a candidate key.

### Problem

Suppose the clinic records which vet a pet saw for each specialization. Each vet has exactly one specialization, and a pet sees at most one vet per specialization.

`PET_VET_SPECIALIZATION(pet_id, specialization, vet_id)`

| pet_id | specialization | vet_id |
|---:|---|---:|
| 1 | Dermatology | 3 |
| 1 | Dentistry | 2 |
| 2 | Dermatology | 3 |
| 3 | Dentistry | 2 |

Candidate keys: `{pet_id, specialization}` and `{pet_id, vet_id}`.

Functional dependencies:

- `{pet_id, specialization} → vet_id`
- `{pet_id, vet_id} → specialization`
- `vet_id → specialization` ← **violates BCNF**: `vet_id` is not a superkey

The relation is in 3NF (`specialization` is a prime attribute, being part of a candidate key), but the fact "vet 3 is a dermatologist" is stored again for every pet that vet has seen.

### Solution

`VET(vet_id#, specialization)`

| vet_id | specialization |
|---:|---|
| 2 | Dentistry |
| 3 | Dermatology |

`PET_VET(pet_id#, vet_id#)`

| pet_id | vet_id |
|---:|---:|
| 1 | 3 |
| 1 | 2 |
| 2 | 3 |
| 3 | 2 |

Both relations are in BCNF. The project schema already keeps the vet's specialization in `VET`, so this anomaly cannot occur there.

> **Trade-off:** this decomposition loses the dependency `{pet_id, specialization} → vet_id` (it can no longer be checked in a single table). BCNF decompositions are not always dependency-preserving. Here, the rule "one vet per specialization per pet" would need to be enforced with a trigger or a query-based check.

```mermaid
flowchart LR
    A["PET_VET_SPECIALIZATION<br/>(pet_id, specialization, vet_id)"]
    A --> B["VET<br/>(vet_id#, specialization)"]
    A --> C["PET_VET<br/>(pet_id#, vet_id#)"]
```

---

## 5. Fourth Normal Form (4NF)

**Rule:** the relation is in BCNF and has no non-trivial **multivalued dependencies** (MVDs) except those on a superkey.

An MVD `X →→ Y` appears when, for each value of `X`, the set of `Y` values is independent of all other attributes.

### Problem

`CONSULTATION_DETAIL(consultation_id, vet_id, medicine_id)`

| consultation_id | vet_id | medicine_id |
|---:|---:|---:|
| 1 | 1 | 5 |
| 1 | 1 | 6 |
| 1 | 2 | 5 |
| 1 | 2 | 6 |
| 2 | 3 | 7 |
| 2 | 4 | 7 |

Assumptions:

- A consultation may involve several vets (`GIVES`).
- A consultation may involve several medicines (through its treatments and `ASSIGN_TO`).
- Which vets were present has nothing to do with which medicines were used.

So there are two independent MVDs:

- `consultation_id →→ vet_id`
- `consultation_id →→ medicine_id`

Consultation 1 has 2 vets and 2 medicines, so it takes 2 × 2 = 4 rows to record 4 facts. Adding a third medicine would require one more row **per vet**.

### Solution

Store each independent fact in its own relation.

`GIVES(consultation_id#, vet_id#)`

| consultation_id | vet_id |
|---:|---:|
| 1 | 1 |
| 1 | 2 |
| 2 | 3 |
| 2 | 4 |

`CONSULTATION_MEDICINE(consultation_id#, medicine_id#)`

| consultation_id | medicine_id |
|---:|---:|
| 1 | 5 |
| 1 | 6 |
| 2 | 7 |

In the actual schema the medicine link goes through `TREATMENT` and `ASSIGN_TO` rather than directly from `CONSULTATION`, which is the same idea.

```mermaid
flowchart LR
    A["CONSULTATION_DETAIL<br/>(consultation_id, vet_id, medicine_id)"]
    A --> B["GIVES<br/>(consultation_id#, vet_id#)"]
    A --> C["CONSULTATION_MEDICINE<br/>(consultation_id#, medicine_id#)"]
```

---

## 6. Fifth Normal Form (5NF)

**Rule:** the relation is in 4NF and every **join dependency** is implied by its candidate keys. In other words, it cannot be split into smaller relations and rebuilt by joining them, unless the split is already implied by the keys.

5NF matters for relations that involve a cyclic business rule among three attributes.

### Problem (hypothetical extension)

Suppose the clinic adds a rule: *a supplier delivers a medicine for a treatment type only if all three of these hold:*

1. the supplier provides that medicine,
2. that medicine is used in that treatment type,
3. the supplier serves that treatment type.

`SUPPLY(supplier_id, medicine_id, treatment_type)`

| supplier_id | medicine_id | treatment_type |
|---:|---:|---|
| 1 | 1 | Surgery |
| 1 | 1 | Vaccination |
| 1 | 2 | Vaccination |
| 2 | 1 | Vaccination |

There is no MVD here (so it's already in 4NF): for supplier 1, the pairs `(medicine 1, Surgery)`, `(medicine 1, Vaccination)`, `(medicine 2, Vaccination)` cannot be recombined freely, because `(medicine 2, Surgery)` is not valid. But the relation **does** satisfy a join dependency:

`SUPPLY = SUPPLIER_MEDICINE ⋈ MEDICINE_TYPE ⋈ SUPPLIER_TYPE`

### Solution

Three binary projections:

`SUPPLIER_MEDICINE(supplier_id#, medicine_id#)`

| supplier_id | medicine_id |
|---:|---:|
| 1 | 1 |
| 1 | 2 |
| 2 | 1 |

`MEDICINE_TYPE(medicine_id#, treatment_type#)`

| medicine_id | treatment_type |
|---:|---|
| 1 | Surgery |
| 1 | Vaccination |
| 2 | Vaccination |

`SUPPLIER_TYPE(supplier_id#, treatment_type#)`

| supplier_id | treatment_type |
|---:|---|
| 1 | Surgery |
| 1 | Vaccination |
| 2 | Vaccination |

Joining the three relations returns exactly the four original rows and nothing extra, so the decomposition is lossless.

```mermaid
flowchart LR
    A["SUPPLY<br/>(supplier_id, medicine_id, treatment_type)"]
    A --> B["SUPPLIER_MEDICINE<br/>(supplier_id#, medicine_id#)"]
    A --> C["MEDICINE_TYPE<br/>(medicine_id#, treatment_type#)"]
    A --> D["SUPPLIER_TYPE<br/>(supplier_id#, treatment_type#)"]
```

> This rule is **not** part of the current project schema, where `PROVIDES(medicine_id, supplier_id)` is a plain binary relationship and is already in 5NF. The example shows when and how 5NF decomposition would apply.

---

## 7. Denormalization

The normalized schema is good for integrity but needs many joins for reporting. A typical dashboard report needs the pet name, appointment date, vet name, consultation cost and treatment name, which means joining `APPOINTMENT`, `PET`, `CONSULTATION`, `GIVES`, `VET` and `TREATMENT`.

### Proposed structure

A materialized view (stored, pre-joined data) that is refreshed on demand:

```sql
CREATE MATERIALIZED VIEW appointment_summary
BUILD IMMEDIATE
REFRESH COMPLETE ON DEMAND
AS
SELECT a.appointment_id,
       a.appointment_date,
       a.status,
       p.pet_name,
       v.name            AS vet_name,
       c.consultation_cost,
       t.treatment_name,
       t.treatment_cost
FROM appointment a
JOIN pet p          ON a.pet_id = p.pet_id
JOIN consultation c ON a.appointment_id = c.appointment_id
JOIN gives g        ON c.consultation_id = g.consultation_id
JOIN vet v          ON g.vet_id = v.vet_id
JOIN treatment t    ON c.consultation_id = t.consultation_id;
```

Refresh it when needed (for example nightly):

```sql
BEGIN
    DBMS_MVIEW.REFRESH('APPOINTMENT_SUMMARY');
END;
/
```

A plain `VIEW` only hides the joins; it does not store anything, so it does not speed up queries. A materialized view (or a summary table) is the actual denormalization.

### Justification

| Benefit | Why |
|---|---|
| Fewer joins | Reporting queries read one table instead of six |
| Faster dashboards | Pre-computed rows, no join cost at read time |
| Simpler SQL | Analysts query one object with the most relevant columns |

### Costs

- **Redundancy:** names and costs are duplicated across rows, and a consultation with several vets or treatments produces several rows.
- **Staleness:** data is only as fresh as the last refresh.
- **Storage:** extra space for the stored copy.



