
CREATE DATABASE HospitalDB;

USE HospitalDB;

CREATE TABLE Departments (
    dept_id INT AUTO_INCREMENT PRIMARY KEY,
    dept_name VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE Doctors (
    doctor_id INT AUTO_INCREMENT PRIMARY KEY,
    doctor_name VARCHAR(100) NOT NULL,
    dept_id INT NOT NULL,

    CONSTRAINT FK_Doctors_Dept
    FOREIGN KEY (dept_id)
    REFERENCES Departments(dept_id)
    ON DELETE RESTRICT
);

CREATE TABLE Patients (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_name VARCHAR(100) NOT NULL,
    address VARCHAR(150) NOT NULL
);

CREATE TABLE Visits (
    visit_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    visit_date DATE NOT NULL,
    diagnosis VARCHAR(150) NOT NULL,
    prescription VARCHAR(200) NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Open',

    CONSTRAINT FK_Visits_Patient
    FOREIGN KEY (patient_id)
    REFERENCES Patients(patient_id)
    ON DELETE RESTRICT,

    CONSTRAINT FK_Visits_Doctor
    FOREIGN KEY (doctor_id)
    REFERENCES Doctors(doctor_id)
    ON DELETE RESTRICT
);

CREATE TABLE Billing (
    bill_id INT AUTO_INCREMENT PRIMARY KEY,
    visit_id INT NOT NULL UNIQUE,
    bill_amount DECIMAL(10,2) NOT NULL,
    payment_status VARCHAR(20) NOT NULL DEFAULT 'Open',

    CONSTRAINT CK_NonNeg_Bill
    CHECK (bill_amount >= 0),

    CONSTRAINT FK_Billing_Visit
    FOREIGN KEY (visit_id)
    REFERENCES Visits(visit_id)
    ON DELETE CASCADE
);


-- Validate visit date before inserting

DELIMITER //

CREATE TRIGGER trg_check_visit_date_insert
BEFORE INSERT ON Visits
FOR EACH ROW
BEGIN
    IF NEW.visit_date > CURRENT_DATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Visit date cannot be in the future';
    END IF;
END//


-- Validate visit date before updating

CREATE TRIGGER trg_check_visit_date_update
BEFORE UPDATE ON Visits
FOR EACH ROW
BEGIN
    IF NEW.visit_date > CURRENT_DATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Visit date cannot be in the future';
    END IF;
END//

DELIMITER ;
