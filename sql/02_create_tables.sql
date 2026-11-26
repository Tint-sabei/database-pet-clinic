-- OWNER
CREATE TABLE OWNER (
    owner_id          NUMBER          CONSTRAINT owner_id_pk PRIMARY KEY,
    owner_name        VARCHAR2(100)   NOT NULL,
    phone_number      VARCHAR2(15)    UNIQUE,
    address           VARCHAR2(200)
);

-- PET
CREATE TABLE PET (
    pet_id            NUMBER          CONSTRAINT pet_id_pk PRIMARY KEY,
    pet_name          VARCHAR2(50)    NOT NULL,
    gender            VARCHAR2(6)     CHECK (gender IN ('Male', 'Female')),
    birthdate         DATE,
    species           VARCHAR2(50)    NOT NULL,
    breed             VARCHAR2(50),
    owner_id          NUMBER          NOT NULL,
    CONSTRAINT fk_owner_p FOREIGN KEY (owner_id) REFERENCES OWNER (owner_id)
);

-- RECEPTIONIST
CREATE TABLE RECEPTIONIST (
    receptionist_id   NUMBER          CONSTRAINT receptionist_id_pk PRIMARY KEY,
    name              VARCHAR2(100)   NOT NULL
);

-- VET
CREATE TABLE VET (
    vet_id            NUMBER          CONSTRAINT vet_id_pk PRIMARY KEY,
    name              VARCHAR2(100)   NOT NULL,
    specialization    VARCHAR2(100)   NOT NULL
);

-- APPOINTMENT
CREATE TABLE APPOINTMENT (
    appointment_id    NUMBER          CONSTRAINT appointment_id_pk PRIMARY KEY,
    reason            VARCHAR2(200)   NOT NULL,
    appointment_date  DATE            NOT NULL,
    start_time        DATE,
    end_time          DATE,
    status            VARCHAR2(15)    DEFAULT 'Scheduled'
                                      CHECK (status IN ('Scheduled', 'Completed', 'Canceled')),
    receptionist_id   NUMBER          NOT NULL,
    pet_id            NUMBER          NOT NULL,
    CONSTRAINT fk_receptionist_appt FOREIGN KEY (receptionist_id) REFERENCES RECEPTIONIST (receptionist_id),
    CONSTRAINT fk_pet_appt          FOREIGN KEY (pet_id)          REFERENCES PET (pet_id),
    CONSTRAINT chk_appt_times       CHECK (end_time IS NULL OR start_time IS NULL OR end_time > start_time)
);

-- CONSULTATION (1:1 with APPOINTMENT, enforced by UNIQUE)
CREATE TABLE CONSULTATION (
    consultation_id   NUMBER          CONSTRAINT consultation_id_pk PRIMARY KEY,
    consultation_cost NUMBER(10,2)    DEFAULT 0.00,
    appointment_id    NUMBER          NOT NULL CONSTRAINT uq_consultation_appt UNIQUE,
    CONSTRAINT fk_appointment_cons FOREIGN KEY (appointment_id) REFERENCES APPOINTMENT (appointment_id)
);

-- TREATMENT (treatment_type NULL = general treatment)
CREATE TABLE TREATMENT (
    treatment_id      NUMBER          CONSTRAINT treatment_id_pk PRIMARY KEY,
    treatment_type    VARCHAR2(20)    CHECK (treatment_type IS NULL OR treatment_type IN ('Surgery', 'Vaccination')),
    treatment_name    VARCHAR2(100)   NOT NULL,
    treatment_cost    NUMBER(10,2)    DEFAULT 0.00,
    start_date        DATE,
    end_date          DATE,
    prescription      VARCHAR2(500),
    consultation_id   NUMBER          NOT NULL,
    CONSTRAINT fk_consultation_treat FOREIGN KEY (consultation_id) REFERENCES CONSULTATION (consultation_id)
);

-- VACCINATION (subtype of TREATMENT)
CREATE TABLE VACCINATION (
    vaccination_id    NUMBER(10)      CONSTRAINT vaccination_pk PRIMARY KEY,
    disease           VARCHAR2(30),
    CONSTRAINT fk_vaccination FOREIGN KEY (vaccination_id) REFERENCES TREATMENT (treatment_id)
);

-- SURGERY (subtype of TREATMENT)
CREATE TABLE SURGERY (
    surgery_id        NUMBER          CONSTRAINT surgery_pk PRIMARY KEY,
    surgery_type      VARCHAR2(50),
    CONSTRAINT fk_surgery FOREIGN KEY (surgery_id) REFERENCES TREATMENT (treatment_id)
);

-- MEDICINE
CREATE TABLE MEDICINE (
    medicine_id       NUMBER          CONSTRAINT medicine_id_pk PRIMARY KEY,
    medicine_name     VARCHAR2(100)   NOT NULL,
    medicine_type     VARCHAR2(50),
    expiry_date       DATE,
    price             NUMBER(10,2)    NOT NULL,
    quantity          NUMBER          DEFAULT 0
);

-- SUPPLIER
CREATE TABLE SUPPLIER (
    supplier_id       NUMBER          CONSTRAINT supplier_id_pk PRIMARY KEY,
    supplier_name     VARCHAR2(100)   NOT NULL,
    phone_number      VARCHAR2(15)    UNIQUE,
    address           VARCHAR2(200)
);

-- GIVES (CONSULTATION <-> VET)
CREATE TABLE GIVES (
    consultation_id   NUMBER,
    vet_id            NUMBER,
    CONSTRAINT pk_gives              PRIMARY KEY (consultation_id, vet_id),
    CONSTRAINT fk_gives_consultation FOREIGN KEY (consultation_id) REFERENCES CONSULTATION (consultation_id),
    CONSTRAINT fk_gives_vet          FOREIGN KEY (vet_id)          REFERENCES VET (vet_id)
);

-- ASSIGN_TO (TREATMENT <-> MEDICINE)
CREATE TABLE ASSIGN_TO (
    treatment_id      NUMBER,
    medicine_id       NUMBER,
    CONSTRAINT pk_assign_to          PRIMARY KEY (treatment_id, medicine_id),
    CONSTRAINT fk_assign_treatment   FOREIGN KEY (treatment_id) REFERENCES TREATMENT (treatment_id),
    CONSTRAINT fk_assign_medicine    FOREIGN KEY (medicine_id)  REFERENCES MEDICINE (medicine_id)
);

-- PROVIDES (MEDICINE <-> SUPPLIER)
CREATE TABLE PROVIDES (
    medicine_id       NUMBER,
    supplier_id       NUMBER,
    CONSTRAINT pk_provides           PRIMARY KEY (medicine_id, supplier_id),
    CONSTRAINT fk_provides_medicine  FOREIGN KEY (medicine_id) REFERENCES MEDICINE (medicine_id),
    CONSTRAINT fk_provides_supplier  FOREIGN KEY (supplier_id) REFERENCES SUPPLIER (supplier_id)
);
