# Query Optimization with Relational Algebra

Notation: `π` = projection, `σ` = selection, `⋈` = join.

## The query

> **Question:** Which owners brought a dog to a completed appointment? Show the owner name, the pet name and the appointment date.

Relations used (sizes in the original sample data, before any `UPDATE`/`DELETE` from `queries.md`): `OWNER` (5 rows), `PET` (5 rows), `APPOINTMENT` (22 rows, 12 of them completed).

---

## 1. Before optimization

### SQL

```sql
SELECT o.owner_name, p.pet_name, a.appointment_date
FROM owner o
JOIN pet p         ON o.owner_id = p.owner_id
JOIN appointment a ON p.pet_id   = a.pet_id
WHERE a.status = 'Completed'
  AND p.species = 'Dog';
```

### Relational algebra (text)

```
R1     = OWNER ⋈ (o.owner_id = p.owner_id) PET
R2     = R1 ⋈ (p.pet_id = a.pet_id) APPOINTMENT
R3     = σ (a.status = 'Completed' AND p.species = 'Dog') (R2)
Result = π (o.owner_name, p.pet_name, a.appointment_date) (R3)
```

### Relational algebra (formula)

$$
\pi_{\text{owner\_name},\ \text{pet\_name},\ \text{appointment\_date}}
\Big(
\sigma_{\text{status} = \text{'Completed'}\ \wedge\ \text{species} = \text{'Dog'}}
\big(
(\text{OWNER} \bowtie_{\text{owner\_id}} \text{PET})
\bowtie_{\text{pet\_id}} \text{APPOINTMENT}
\big)
\Big)
$$

### Algebraic tree

Operators are applied bottom-up. All filtering happens **after** both joins.

```mermaid
flowchart BT
    OWNER["OWNER"]
    PET["PET"]
    APPT["APPOINTMENT"]
    J1["⋈ o.owner_id = p.owner_id"]
    J2["⋈ p.pet_id = a.pet_id"]
    S["σ a.status = 'Completed'<br/>AND p.species = 'Dog'"]
    P["π o.owner_name, p.pet_name,<br/>a.appointment_date"]
    R(["Result"])

    OWNER --> J1
    PET --> J1
    J1 --> J2
    APPT --> J2
    J2 --> S
    S --> P
    P --> R
```

### Intermediate sizes (sample data)

| Step | Rows | Columns carried |
|---|---:|---|
| `OWNER ⋈ PET` | 5 | all columns of both tables |
| `... ⋈ APPOINTMENT` | 22 | all columns of three tables |
| `σ status AND species` | 2 | all columns of three tables |
| `π` (result) | 2 | 3 |


---

## 2. Optimization rules applied

| # | Rule | Formula | Effect here |
|---|---|---|---|
| 1 | **Cascade of selections** | `σ_{c1 ∧ c2}(R) = σ_{c1}(σ_{c2}(R))` | Splits the combined condition into `species = 'Dog'` and `status = 'Completed'` |
| 2 | **Push selection through a join** | `σ_c(R ⋈ S) = σ_c(R) ⋈ S` when `c` uses only attributes of `R` | `species` is filtered on `PET` and `status` on `APPOINTMENT`, before any join |
| 3 | **Push projection down** | `π_A(R ⋈ S) = π_A(π_{A_R ∪ J}(R) ⋈ π_{A_S ∪ J}(S))`, where `A_R`, `A_S` = attributes of `A` that belong to `R`, `S`, and `J` = join attributes | Each branch keeps only the columns needed later, including the join keys |

Why it helps: selections reduce the **number of rows** early, and projections reduce the **width** of the rows, so the joins work on smaller inputs.

---

## 3. After optimization

### Relational algebra (text)

```
O' = π (owner_id, owner_name) (OWNER)
P' = π (owner_id, pet_id, pet_name) (σ species = 'Dog' (PET))
A' = π (pet_id, appointment_date) (σ status = 'Completed' (APPOINTMENT))

Result = π (owner_name, pet_name, appointment_date)
           ( (O' ⋈ (owner_id = owner_id) P') ⋈ (pet_id = pet_id) A' )
```

### Relational algebra (formula)

$$
\pi_{\text{owner\_name},\ \text{pet\_name},\ \text{appointment\_date}}
\Big(
\big(
\pi_{\text{owner\_id},\ \text{owner\_name}}(\text{OWNER})
\bowtie_{\text{owner\_id}}
\pi_{\text{owner\_id},\ \text{pet\_id},\ \text{pet\_name}}
\big(\sigma_{\text{species} = \text{'Dog'}}(\text{PET})\big)
\big)
\bowtie_{\text{pet\_id}}
\pi_{\text{pet\_id},\ \text{appointment\_date}}
\big(\sigma_{\text{status} = \text{'Completed'}}(\text{APPOINTMENT})\big)
\Big)
$$

### Algebraic tree

```mermaid
flowchart BT
    OWNER["OWNER"]
    PET["PET"]
    APPT["APPOINTMENT"]

    PO["π owner_id, owner_name"]
    SP["σ species = 'Dog'"]
    PP["π owner_id, pet_id, pet_name"]
    SA["σ status = 'Completed'"]
    PA["π pet_id, appointment_date"]

    J1["⋈ o.owner_id = p.owner_id"]
    J2["⋈ p.pet_id = a.pet_id"]
    P["π owner_name, pet_name,<br/>appointment_date"]
    R(["Result"])

    OWNER --> PO
    PET --> SP
    SP --> PP
    APPT --> SA
    SA --> PA

    PO --> J1
    PP --> J1
    J1 --> J2
    PA --> J2
    J2 --> P
    P --> R
```

### SQL

```sql
SELECT o.owner_name, p.pet_name, a.appointment_date
FROM (SELECT owner_id, owner_name
      FROM owner) o
JOIN (SELECT owner_id, pet_id, pet_name
      FROM pet
      WHERE species = 'Dog') p        ON o.owner_id = p.owner_id
JOIN (SELECT pet_id, appointment_date
      FROM appointment
      WHERE status = 'Completed') a   ON p.pet_id = a.pet_id;
```

### Intermediate sizes (sample data)

| Step | Rows | Columns carried |
|---|---:|---|
| `σ species = 'Dog'` on `PET` | 2 | 3 |
| `σ status = 'Completed'` on `APPOINTMENT` | 12 | 2 |
| `O' ⋈ P'` | 2 | 4 |
| `... ⋈ A'` (result) | 2 | 3 |


---

## 4. Comparison

| | Before | After |
|---|---|---|
| Filters applied | after both joins | before the joins |
| Largest intermediate result | 22 rows × all columns | 12 rows × 2 columns |
| Columns carried through joins | all | only needed ones |
| Result | `Alice Johnson, Bella, 15-05-2023` and `Alice Johnson, Bella, 01-04-2024` | identical |

| OWNER_NAME | PET_NAME | APPOINTMENT_DATE |
|---|---|---|
| Alice Johnson | Bella | 15-05-2023 |
| Alice Johnson | Bella | 01-04-2024 |

