-- 03_insert_data.sql
-- Sample data for the veterinary clinic database.
-- Run after 01_sequences.sql and 02_create_tables.sql.
-- IDs in GIVES / ASSIGN_TO / PROVIDES / VACCINATION / SURGERY are explicit (1..n),
-- so run this script on freshly created sequences (use 99_drop_all.sql to reset).

SET VERIFY OFF
ALTER SESSION SET NLS_LANGUAGE=American;

-- Inserting data into OWNER table
INSERT INTO OWNER VALUES (owner_id_seq.NEXTVAL, 'Alice Johnson', '1234567890', '123 Maple St.');
INSERT INTO OWNER VALUES (owner_id_seq.NEXTVAL, 'Bob Smith', '2345678901', '456 Oak St.');
INSERT INTO OWNER VALUES (owner_id_seq.NEXTVAL, 'Carol Williams', '3456789012', '789 Pine St.');
INSERT INTO OWNER VALUES (owner_id_seq.NEXTVAL, 'David Brown', '4567890123', '101 Cedar St.');
INSERT INTO OWNER VALUES (owner_id_seq.NEXTVAL, 'Eve Miller', '5678901234', '202 Birch St.');

-- Inserting data into PET table
INSERT INTO PET VALUES (pet_id_seq.NEXTVAL, 'Bella', 'Female', TO_DATE('2020-03-12', 'YYYY-MM-DD'), 'Dog', 'Golden Retriever', 1);
INSERT INTO PET VALUES (pet_id_seq.NEXTVAL, 'Charlie', 'Male', TO_DATE('2019-05-24', 'YYYY-MM-DD'), 'Cat', 'Siamese', 2);
INSERT INTO PET VALUES (pet_id_seq.NEXTVAL, 'Lucy', 'Female', TO_DATE('2018-11-30', 'YYYY-MM-DD'), 'Rabbit', 'Angora', 3);
INSERT INTO PET VALUES (pet_id_seq.NEXTVAL, 'Max', 'Male', TO_DATE('2021-07-14', 'YYYY-MM-DD'), 'Bird', 'Parrot', 4);
INSERT INTO PET VALUES (pet_id_seq.NEXTVAL, 'Daisy', 'Female', TO_DATE('2022-01-10', 'YYYY-MM-DD'), 'Dog', 'Beagle', 5);

-- Inserting data into RECEPTIONIST table
INSERT INTO RECEPTIONIST VALUES (receptionist_id_seq.NEXTVAL, 'Jessica Davis');
INSERT INTO RECEPTIONIST VALUES (receptionist_id_seq.NEXTVAL, 'Michael Evans');
INSERT INTO RECEPTIONIST VALUES (receptionist_id_seq.NEXTVAL, 'Olivia Taylor');
INSERT INTO RECEPTIONIST VALUES (receptionist_id_seq.NEXTVAL, 'Liam Martinez');
INSERT INTO RECEPTIONIST VALUES (receptionist_id_seq.NEXTVAL, 'Emma Harris');

-- Inserting data into VET table
INSERT INTO VET VALUES (vet_id_seq.NEXTVAL, 'Dr. John Smith', 'General Practitioner');
INSERT INTO VET VALUES (vet_id_seq.NEXTVAL, 'Dr. Mark Brown', 'Dentistry');
INSERT INTO VET VALUES (vet_id_seq.NEXTVAL, 'Dr. Nancy Green', 'Dermatology');
INSERT INTO VET VALUES (vet_id_seq.NEXTVAL, 'Dr. Sarah Lee', 'Surgery Specialist');
INSERT INTO VET VALUES (vet_id_seq.NEXTVAL, 'Dr. Emily White', 'Orthopedics');
INSERT INTO VET VALUES (vet_id_seq.NEXTVAL, 'Dr. Laura Martinez', 'Preventive Care (Vaccination)');

-- Inserting data into APPOINTMENT table
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Routine Checkup', TO_DATE('2023-05-15', 'YYYY-MM-DD'), TO_DATE('2023-05-15 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2023-05-15 09:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'Completed', 1, 1);
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Dental Cleaning', TO_DATE('2023-06-01', 'YYYY-MM-DD'), TO_DATE('2023-06-01 10:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2023-06-01 10:15:00', 'YYYY-MM-DD HH24:MI:SS'), 'Completed', 1, 2);
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Skin Treatment', TO_DATE('2023-07-12', 'YYYY-MM-DD'), TO_DATE('2023-07-12 11:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2023-07-12 11:45:00', 'YYYY-MM-DD HH24:MI:SS'), 'Completed', 2, 3);
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Exotic Pet Treatment', TO_DATE('2023-08-05', 'YYYY-MM-DD'), TO_DATE('2023-08-05 14:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2023-08-05 14:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'Completed', 2, 4);
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Ear Treatment', TO_DATE('2023-09-10', 'YYYY-MM-DD'), TO_DATE('2023-09-10 13:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2023-09-10 14:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Scheduled', 3, 5);
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Diet Plan', TO_DATE('2023-10-20', 'YYYY-MM-DD'), TO_DATE('2023-10-20 15:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2023-10-20 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'Completed', 3, 2);
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Eye Treatment', TO_DATE('2023-11-15', 'YYYY-MM-DD'), TO_DATE('2023-11-15 09:30:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2023-11-15 10:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'Scheduled', 4, 3);
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Skin Allergy Treatment', TO_DATE('2023-12-05', 'YYYY-MM-DD'), TO_DATE('2023-12-05 10:45:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2023-12-05 11:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Scheduled', 5, 1);
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Behavioral Therapy', TO_DATE('2024-01-15', 'YYYY-MM-DD'), TO_DATE('2024-01-15 11:30:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2024-01-15 12:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Completed', 4, 4);
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Eye Surgery', TO_DATE('2024-02-20', 'YYYY-MM-DD'), TO_DATE('2024-02-20 14:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2024-02-20 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'Scheduled', 5, 5);
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Orthopedic Surgery', TO_DATE('2024-03-05', 'YYYY-MM-DD'), TO_DATE('2024-03-05 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2024-03-05 09:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'Completed', 1, 3);
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Minor Tumor Removal', TO_DATE('2024-03-12', 'YYYY-MM-DD'), TO_DATE('2024-03-12 10:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2024-03-12 10:45:00', 'YYYY-MM-DD HH24:MI:SS'), 'Scheduled', 2, 4);
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Stitching Wounds', TO_DATE('2024-03-20', 'YYYY-MM-DD'), TO_DATE('2024-03-20 11:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2024-03-20 11:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'Completed', 3, 2);
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Foreign Object Removal', TO_DATE('2024-04-01', 'YYYY-MM-DD'), TO_DATE('2024-04-01 12:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2024-04-01 12:15:00', 'YYYY-MM-DD HH24:MI:SS'), 'Completed', 4, 1);
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Fracture Fixation', TO_DATE('2024-04-10', 'YYYY-MM-DD'), TO_DATE('2024-04-10 13:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2024-04-10 13:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'Scheduled', 5, 2);
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Rabies Vaccination', TO_DATE('2023-11-01', 'YYYY-MM-DD'), TO_DATE('2023-11-01 10:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2023-11-01 10:15:00', 'YYYY-MM-DD HH24:MI:SS'), 'Completed', 4, 3);
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Distemper Vaccination', TO_DATE('2023-12-15', 'YYYY-MM-DD'), TO_DATE('2023-12-15 11:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2023-12-15 11:15:00', 'YYYY-MM-DD HH24:MI:SS'), 'Scheduled', 5, 1);
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Parvovirus Vaccination', TO_DATE('2024-01-10', 'YYYY-MM-DD'), TO_DATE('2024-01-10 12:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2024-01-10 12:15:00', 'YYYY-MM-DD HH24:MI:SS'), 'Completed', 4, 4);
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Leptospirosis Vaccination', TO_DATE('2024-02-20', 'YYYY-MM-DD'), TO_DATE('2024-02-20 16:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2024-02-20 16:15:00', 'YYYY-MM-DD HH24:MI:SS'), 'Scheduled', 5, 5);
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Canine Influenza Vaccination', TO_DATE('2024-03-05', 'YYYY-MM-DD'), TO_DATE('2024-03-05 10:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2024-03-05 10:15:00', 'YYYY-MM-DD HH24:MI:SS'), 'Completed', 1, 3);
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Flea Treatment', TO_DATE('2024-05-20', 'YYYY-MM-DD'), TO_DATE('2024-05-20 10:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2024-05-20 10:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'Canceled', 2, 4);
INSERT INTO APPOINTMENT VALUES (appointment_id_seq.NEXTVAL, 'Obesity Consultation', TO_DATE('2024-06-18', 'YYYY-MM-DD'), TO_DATE('2024-06-18 11:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_DATE('2024-06-18 11:45:00', 'YYYY-MM-DD HH24:MI:SS'), 'Canceled', 3, 2);

-- Inserting data into CONSULTATION table
INSERT INTO CONSULTATION VALUES (consultation_id_seq.NEXTVAL, 20, 1);
INSERT INTO CONSULTATION VALUES (consultation_id_seq.NEXTVAL, 20, 2);
INSERT INTO CONSULTATION VALUES (consultation_id_seq.NEXTVAL, 20, 3);
INSERT INTO CONSULTATION VALUES (consultation_id_seq.NEXTVAL, 20, 4);
INSERT INTO CONSULTATION VALUES (consultation_id_seq.NEXTVAL, 20, 5);
INSERT INTO CONSULTATION VALUES (consultation_id_seq.NEXTVAL, 20, 6);
INSERT INTO CONSULTATION VALUES (consultation_id_seq.NEXTVAL, 20, 7);
INSERT INTO CONSULTATION VALUES (consultation_id_seq.NEXTVAL, 20, 8);
INSERT INTO CONSULTATION VALUES (consultation_id_seq.NEXTVAL, 20, 9);
INSERT INTO CONSULTATION VALUES (consultation_id_seq.NEXTVAL, 25, 10);
INSERT INTO CONSULTATION VALUES (consultation_id_seq.NEXTVAL, 25, 11);
INSERT INTO CONSULTATION VALUES (consultation_id_seq.NEXTVAL, 25, 12);
INSERT INTO CONSULTATION VALUES (consultation_id_seq.NEXTVAL, 25, 13);
INSERT INTO CONSULTATION VALUES (consultation_id_seq.NEXTVAL, 25, 14);
INSERT INTO CONSULTATION VALUES (consultation_id_seq.NEXTVAL, 25, 15);
INSERT INTO CONSULTATION VALUES (consultation_id_seq.NEXTVAL, 5, 16);
INSERT INTO CONSULTATION VALUES (consultation_id_seq.NEXTVAL, 5, 17);
INSERT INTO CONSULTATION VALUES (consultation_id_seq.NEXTVAL, 5, 18);
INSERT INTO CONSULTATION VALUES (consultation_id_seq.NEXTVAL, 5, 19);
INSERT INTO CONSULTATION VALUES (consultation_id_seq.NEXTVAL, 5, 20);

-- Inserting data into TREATMENT table
INSERT INTO TREATMENT VALUES (treatment_id_seq.NEXTVAL, NULL, 'Routine Checkup Treatment', 50, TO_DATE('2023-05-15', 'YYYY-MM-DD'), TO_DATE('2023-05-15', 'YYYY-MM-DD'), 'Give multivitamins for 5 days', 1);
INSERT INTO TREATMENT VALUES (treatment_id_seq.NEXTVAL, NULL, 'Dental Cleaning Treatment', 120, TO_DATE('2023-06-01', 'YYYY-MM-DD'), TO_DATE('2023-06-01', 'YYYY-MM-DD'), 'Soft food only for 3 days', 2);
INSERT INTO TREATMENT VALUES (treatment_id_seq.NEXTVAL, NULL, 'Skin Treatment', 75, TO_DATE('2023-07-12', 'YYYY-MM-DD'), TO_DATE('2023-07-12', 'YYYY-MM-DD'), 'Apply skin cream twice daily', 3);
INSERT INTO TREATMENT VALUES (treatment_id_seq.NEXTVAL, NULL, 'Exotic Pet Treatment', 130, TO_DATE('2023-08-05', 'YYYY-MM-DD'), TO_DATE('2023-08-05', 'YYYY-MM-DD'), 'Use powder once daily', 4);
INSERT INTO TREATMENT VALUES (treatment_id_seq.NEXTVAL, NULL, 'Ear Treatment', 65, TO_DATE('2023-09-10', 'YYYY-MM-DD'), TO_DATE('2023-09-10', 'YYYY-MM-DD'), 'Clean ears and apply drops', 5);
INSERT INTO TREATMENT VALUES (treatment_id_seq.NEXTVAL, NULL, 'Diet Plan', 90, TO_DATE('2023-10-20', 'YYYY-MM-DD'), TO_DATE('2023-10-20', 'YYYY-MM-DD'), 'Follow weight management food plan', 6);
INSERT INTO TREATMENT VALUES (treatment_id_seq.NEXTVAL, NULL, 'Eye Treatment', 85, TO_DATE('2023-11-15', 'YYYY-MM-DD'), TO_DATE('2023-11-15', 'YYYY-MM-DD'), 'Apply eye cream every 6 hours', 7);
INSERT INTO TREATMENT VALUES (treatment_id_seq.NEXTVAL, NULL, 'Skin Allergy Treatment', 100, TO_DATE('2023-12-05', 'YYYY-MM-DD'), TO_DATE('2023-12-05', 'YYYY-MM-DD'), 'Avoid allergen food and use cream daily', 8);
INSERT INTO TREATMENT VALUES (treatment_id_seq.NEXTVAL, NULL, 'Behavioral Therapy', 110, TO_DATE('2024-01-15', 'YYYY-MM-DD'), TO_DATE('2024-01-20', 'YYYY-MM-DD'), 'Daily training and treats for positive reinforcement', 9);
INSERT INTO TREATMENT VALUES (treatment_id_seq.NEXTVAL, 'Surgery', 'Eye Surgery', 250, TO_DATE('2024-02-20', 'YYYY-MM-DD'), TO_DATE('2024-02-20', 'YYYY-MM-DD'), 'Apply eye cream and monitor vision', 10);
INSERT INTO TREATMENT VALUES (treatment_id_seq.NEXTVAL, 'Surgery', 'Orthopedic Surgery', 400, TO_DATE('2024-03-05', 'YYYY-MM-DD'), TO_DATE('2024-03-05', 'YYYY-MM-DD'), 'Limit movement and monitor healing', 11);
INSERT INTO TREATMENT VALUES (treatment_id_seq.NEXTVAL, 'Surgery', 'Minor Tumor Removal', 300, TO_DATE('2024-03-12', 'YYYY-MM-DD'), TO_DATE('2024-03-12', 'YYYY-MM-DD'), 'Keep incision site clean and dry', 12);
INSERT INTO TREATMENT VALUES (treatment_id_seq.NEXTVAL, 'Surgery', 'Stitching Wounds', 150, TO_DATE('2024-03-20', 'YYYY-MM-DD'), TO_DATE('2024-03-20', 'YYYY-MM-DD'), 'Apply wound healing cream and monitor healing', 13);
INSERT INTO TREATMENT VALUES (treatment_id_seq.NEXTVAL, 'Surgery', 'Foreign Object Removal', 320, TO_DATE('2024-04-01', 'YYYY-MM-DD'), TO_DATE('2024-04-01', 'YYYY-MM-DD'), 'Monitor digestion and behavior', 14);
INSERT INTO TREATMENT VALUES (treatment_id_seq.NEXTVAL, 'Surgery', 'Fracture Fixation', 500, TO_DATE('2024-04-10', 'YYYY-MM-DD'), TO_DATE('2024-04-10', 'YYYY-MM-DD'), 'Keep pet calm and use disinfection as needed', 15);
INSERT INTO TREATMENT VALUES (treatment_id_seq.NEXTVAL, 'Vaccination', 'Rabies Vaccination', 40, TO_DATE('2023-11-01', 'YYYY-MM-DD'), TO_DATE('2023-11-01', 'YYYY-MM-DD'), 'Observe for side effects post shot', 16);
INSERT INTO TREATMENT VALUES (treatment_id_seq.NEXTVAL, 'Vaccination', 'Distemper Vaccination', 35, TO_DATE('2023-12-15', 'YYYY-MM-DD'), TO_DATE('2023-12-15', 'YYYY-MM-DD'), 'No food 1 hour before/after vaccine', 17);
INSERT INTO TREATMENT VALUES (treatment_id_seq.NEXTVAL, 'Vaccination', 'Parvovirus Vaccination', 45, TO_DATE('2024-01-10', 'YYYY-MM-DD'), TO_DATE('2024-01-10', 'YYYY-MM-DD'), 'Keep warm and avoid interaction with other pets', 18);
INSERT INTO TREATMENT VALUES (treatment_id_seq.NEXTVAL, 'Vaccination', 'Leptospirosis Vaccination', 38, TO_DATE('2024-02-20', 'YYYY-MM-DD'), TO_DATE('2024-02-20', 'YYYY-MM-DD'), 'Hydrate well and monitor temperature', 19);
INSERT INTO TREATMENT VALUES (treatment_id_seq.NEXTVAL, 'Vaccination', 'Canine Influenza Vaccination', 42, TO_DATE('2024-03-05', 'YYYY-MM-DD'), TO_DATE('2024-03-05', 'YYYY-MM-DD'), 'Isolate pet for 24 hours post vaccine', 20);

-- Inserting data into VACCINATION table
INSERT INTO VACCINATION VALUES (16, 'Rabies');
INSERT INTO VACCINATION VALUES (17, 'Distemper');
INSERT INTO VACCINATION VALUES (18, 'Parvovirus');
INSERT INTO VACCINATION VALUES (19, 'Leptospirosis');
INSERT INTO VACCINATION VALUES (20, 'Canine Influenza');

-- Inserting data into SURGERY table
INSERT INTO SURGERY VALUES (10, 'Minor Surgery');
INSERT INTO SURGERY VALUES (11, 'Major Surgery');
INSERT INTO SURGERY VALUES (12, 'Minor Surgery');
INSERT INTO SURGERY VALUES (13, 'Minor Surgery');
INSERT INTO SURGERY VALUES (14, 'Major Surgery');
INSERT INTO SURGERY VALUES (15, 'Major Surgery');

-- Inserting data into MEDICINE table
INSERT INTO MEDICINE VALUES (medicine_id_seq.NEXTVAL, 'Multivitamin Syrup', 'Liquid', TO_DATE('2027-12-31', 'YYYY-MM-DD'), 20.00, 50);
INSERT INTO MEDICINE VALUES (medicine_id_seq.NEXTVAL, 'Probiotic Powder', 'Powder', TO_DATE('2027-08-10', 'YYYY-MM-DD'), 15.00, 15);
INSERT INTO MEDICINE VALUES (medicine_id_seq.NEXTVAL, 'Skin Ointment', 'Cream', TO_DATE('2024-03-15', 'YYYY-MM-DD'), 14.00, 50);
INSERT INTO MEDICINE VALUES (medicine_id_seq.NEXTVAL, 'Digestive Enzyme Support', 'Powder', TO_DATE('2027-09-10', 'YYYY-MM-DD'), 19.00, 25);
INSERT INTO MEDICINE VALUES (medicine_id_seq.NEXTVAL, 'Antiseptic Spray', 'Spray', TO_DATE('2027-03-10', 'YYYY-MM-DD'), 10.00, 25);
INSERT INTO MEDICINE VALUES (medicine_id_seq.NEXTVAL, 'Digestive Tablets', 'Tablet', TO_DATE('2027-10-15', 'YYYY-MM-DD'), 10.00, 20);
INSERT INTO MEDICINE VALUES (medicine_id_seq.NEXTVAL, 'Hydrocortisone Cream', 'Cream', TO_DATE('2027-12-05', 'YYYY-MM-DD'), 12.00, 10);
INSERT INTO MEDICINE VALUES (medicine_id_seq.NEXTVAL, 'Anti-Allergy Cream', 'Cream', TO_DATE('2027-02-10', 'YYYY-MM-DD'), 18.00, 20);
INSERT INTO MEDICINE VALUES (medicine_id_seq.NEXTVAL, 'Calming Supplement', 'Tablet', TO_DATE('2024-06-30', 'YYYY-MM-DD'), 18.00, 25);
INSERT INTO MEDICINE VALUES (medicine_id_seq.NEXTVAL, 'Disinfectant Solution', 'Liquid', TO_DATE('2027-07-15', 'YYYY-MM-DD'), 18.00, 30);
INSERT INTO MEDICINE VALUES (medicine_id_seq.NEXTVAL, 'Wound Healing Cream', 'Cream', TO_DATE('2024-09-10', 'YYYY-MM-DD'), 16.00, 35);
INSERT INTO MEDICINE VALUES (medicine_id_seq.NEXTVAL, 'Rabies Vaccine', 'Injection', TO_DATE('2027-12-01', 'YYYY-MM-DD'), 18.00, 20);
INSERT INTO MEDICINE VALUES (medicine_id_seq.NEXTVAL, 'Distemper Vaccine', 'Injection', TO_DATE('2027-03-15', 'YYYY-MM-DD'), 19.00, 20);
INSERT INTO MEDICINE VALUES (medicine_id_seq.NEXTVAL, 'Parvovirus Vaccine', 'Injection', TO_DATE('2027-02-28', 'YYYY-MM-DD'), 20.00, 15);
INSERT INTO MEDICINE VALUES (medicine_id_seq.NEXTVAL, 'Leptospirosis Vaccine', 'Injection', TO_DATE('2027-06-01', 'YYYY-MM-DD'), 21.00, 25);
INSERT INTO MEDICINE VALUES (medicine_id_seq.NEXTVAL, 'Canine Influenza Vaccine', 'Injection', TO_DATE('2027-05-10', 'YYYY-MM-DD'), 22.00, 30);

-- Inserting data into SUPPLIER table
INSERT INTO SUPPLIER VALUES (supplier_id_seq.NEXTVAL, 'Pet Health Supplies Co.', '9876543210', '45 Park Ave.');
INSERT INTO SUPPLIER VALUES (supplier_id_seq.NEXTVAL, 'Animal Care Products Ltd.', '8765432109', '12 Green Rd.');
INSERT INTO SUPPLIER VALUES (supplier_id_seq.NEXTVAL, 'Vet Essentials Inc.', '7654321098', '67 Hill St.');
INSERT INTO SUPPLIER VALUES (supplier_id_seq.NEXTVAL, 'Happy Paws Distributors', '6543210987', '89 River St.');
INSERT INTO SUPPLIER VALUES (supplier_id_seq.NEXTVAL, 'Nature''s Pet Remedies', '5432109876', '101 Forest Rd.');

-- Inserting data into GIVES table
INSERT INTO GIVES VALUES (1, 1);
INSERT INTO GIVES VALUES (2, 2);
INSERT INTO GIVES VALUES (3, 3);
INSERT INTO GIVES VALUES (4, 2);
INSERT INTO GIVES VALUES (5, 1);
INSERT INTO GIVES VALUES (6, 1);
INSERT INTO GIVES VALUES (7, 1);
INSERT INTO GIVES VALUES (8, 3);
INSERT INTO GIVES VALUES (9, 3);
INSERT INTO GIVES VALUES (10, 4);
INSERT INTO GIVES VALUES (11, 5);
INSERT INTO GIVES VALUES (12, 4);
INSERT INTO GIVES VALUES (13, 4);
INSERT INTO GIVES VALUES (14, 4);
INSERT INTO GIVES VALUES (15, 5);
INSERT INTO GIVES VALUES (16, 6);
INSERT INTO GIVES VALUES (17, 6);
INSERT INTO GIVES VALUES (18, 6);
INSERT INTO GIVES VALUES (19, 6);
INSERT INTO GIVES VALUES (20, 6);

-- Inserting data into ASSIGN_TO table
INSERT INTO ASSIGN_TO VALUES (1, 1);
INSERT INTO ASSIGN_TO VALUES (2, 2);
INSERT INTO ASSIGN_TO VALUES (3, 3);
INSERT INTO ASSIGN_TO VALUES (4, 4);
INSERT INTO ASSIGN_TO VALUES (5, 5);
INSERT INTO ASSIGN_TO VALUES (6, 6);
INSERT INTO ASSIGN_TO VALUES (7, 7);
INSERT INTO ASSIGN_TO VALUES (8, 8);
INSERT INTO ASSIGN_TO VALUES (9, 9);
INSERT INTO ASSIGN_TO VALUES (10, 7);
INSERT INTO ASSIGN_TO VALUES (11, 10);
INSERT INTO ASSIGN_TO VALUES (12, 5);
INSERT INTO ASSIGN_TO VALUES (13, 11);
INSERT INTO ASSIGN_TO VALUES (14, 9);
INSERT INTO ASSIGN_TO VALUES (15, 10);
INSERT INTO ASSIGN_TO VALUES (16, 12);
INSERT INTO ASSIGN_TO VALUES (17, 13);
INSERT INTO ASSIGN_TO VALUES (18, 14);
INSERT INTO ASSIGN_TO VALUES (19, 15);
INSERT INTO ASSIGN_TO VALUES (20, 16);

-- Inserting data into PROVIDES table
INSERT INTO PROVIDES VALUES (1, 1);
INSERT INTO PROVIDES VALUES (2, 1);
INSERT INTO PROVIDES VALUES (3, 2);
INSERT INTO PROVIDES VALUES (4, 1);
INSERT INTO PROVIDES VALUES (5, 4);
INSERT INTO PROVIDES VALUES (6, 1);
INSERT INTO PROVIDES VALUES (7, 2);
INSERT INTO PROVIDES VALUES (8, 2);
INSERT INTO PROVIDES VALUES (9, 2);
INSERT INTO PROVIDES VALUES (10, 4);
INSERT INTO PROVIDES VALUES (11, 2);
INSERT INTO PROVIDES VALUES (12, 3);
INSERT INTO PROVIDES VALUES (13, 3);
INSERT INTO PROVIDES VALUES (14, 3);
INSERT INTO PROVIDES VALUES (15, 5);
INSERT INTO PROVIDES VALUES (16, 5);

COMMIT;
