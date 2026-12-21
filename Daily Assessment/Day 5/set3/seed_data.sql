USE HospitalDB;

INSERT INTO Departments (dept_name) VALUES
('Cardiology'), ('Orthopedics'), ('Pediatrics');

INSERT INTO Doctors (doctor_name, dept_id) VALUES
('Dr. Anita Menon', 1),
('Dr. Rajesh Kumar', 1),
('Dr. Suresh Iyer', 2),
('Dr. Kavita Nair', 3);

INSERT INTO Patients (patient_name, address, insurance_id) VALUES
('Arjun Rao', '12 2nd Ave, Anna Nagar, Chennai', 'INS-1001'),
('Meera Krishnan', '45 Gandhi Rd, Adyar, Chennai', 'INS-1002'),
('Vikram Das', '78 Lake View, Velachery, Chennai', NULL),
('Divya Sharma', '9 Luz Church Rd, Mylapore, Chennai', 'INS-1004');

INSERT INTO Visits (patient_id, doctor_id, visit_date, diagnosis, prescription, status) VALUES
(1, 1, '2026-12-03', 'Hypertension', 'Amlodipine 5mg daily', 'Open'),
(2, 2, '2026-12-10', 'Arrhythmia', 'Metoprolol 25mg daily', 'Open'),
(3, 3, '2026-11-18', 'Sprained Ankle', 'Rest & Ibuprofen 400mg', 'Closed'),
(4, 4, '2026-12-15', 'Seasonal Flu', 'Paracetamol 500mg', 'Open');

INSERT INTO PatientBilling (visit_id, bill_amount, payment_status) VALUES
(1, 1500.00, 'Open'),
(2, 3200.00, 'Open'),
(3, 1800.00, 'Paid'),
(4, 900.00, 'Open');

-- BEFORE UPDATE
SELECT p.patient_id, p.patient_name, p.address, v.visit_id, v.status
FROM Patients p
JOIN Visits v ON p.patient_id = v.patient_id
WHERE p.patient_id = 1;

-- RUN UPDATE
UPDATE Patients
SET address = '99 Shanti Colony, Anna Nagar, Chennai'
WHERE patient_id = 1;

UPDATE Visits
SET status = 'Closed'
WHERE visit_id = 1;


-- AFTER UPDATE
SELECT p.patient_id, p.patient_name, p.address, v.visit_id, v.status
FROM Patients p
JOIN Visits v ON p.patient_id = v.patient_id
WHERE p.patient_id = 1;

-- BEFORE DELETE (shows visit_id = 3 exists in both Visits and PatientBilling)
SELECT v.visit_id, v.diagnosis, b.bill_id, b.bill_amount
FROM Visits v
JOIN PatientBilling b ON v.visit_id = b.visit_id
WHERE v.visit_id = 3;

-- RUN DELETE (cascades automatically to PatientBilling)
DELETE FROM Visits
WHERE visit_id = 3;

-- AFTER DELETE (shows visit_id = 3 is gone from both tables)
SELECT visit_id, diagnosis, status FROM Visits;
SELECT bill_id, visit_id, bill_amount FROM PatientBilling;



SELECT p.patient_id, p.patient_name, v.visit_date, v.diagnosis, v.status
FROM Patients p
JOIN Visits v ON p.patient_id = v.patient_id
WHERE v.visit_date BETWEEN '2026-12-01' AND '2026-12-31';

SELECT d.doctor_id, d.doctor_name, dep.dept_name
FROM Doctors d
JOIN Departments dep ON d.dept_id = dep.dept_id
WHERE dep.dept_name LIKE 'Cardio%';