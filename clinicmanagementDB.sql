-- Disable safety checks to allow updates and schema modifications
SET sql_safe_updates = 0;
SET FOREIGN_KEY_CHECKS = 0;

-- Rooms table: stores clinic rooms

CREATE TABLE rooms (
  room_id       INT AUTO_INCREMENT PRIMARY KEY,
  room_name     VARCHAR(50) NOT NULL,
  room_type     ENUM('CONSULT','SURGERY','LAB','PHARMACY','ADMIN') NOT NULL DEFAULT 'CONSULT',
  floor_number  INT NOT NULL DEFAULT 1,
  CONSTRAINT uq_rooms_room_name UNIQUE (room_name)
) ENGINE=InnoDB;

-- Specializations table: types of medical expertise

CREATE TABLE specializations (
  specialization_id INT AUTO_INCREMENT PRIMARY KEY,
  name              VARCHAR(80) NOT NULL,
  description       VARCHAR(255) NULL,
  CONSTRAINT uq_specializations_name UNIQUE (name)
) ENGINE=InnoDB;

-- Medications table: drugs stocked in the clinic

CREATE TABLE medications (
  medication_id INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(120) NOT NULL,
  unit_price    DECIMAL(10,2) NOT NULL,
  stock_units   INT NOT NULL DEFAULT 0,
  notes         VARCHAR(255) NULL,
  CONSTRAINT uq_medications_name UNIQUE (name),
  CONSTRAINT ck_medications_price CHECK (unit_price > 0),
  CONSTRAINT ck_medications_stock CHECK (stock_units >= 0)
) ENGINE=InnoDB;

-- Users table: system logins and their roles

CREATE TABLE users (
  user_id       INT AUTO_INCREMENT PRIMARY KEY,
  email         VARCHAR(120) NOT NULL,
  password_hash CHAR(60) NOT NULL,
  role          ENUM('ADMIN','RECEPTION','DOCTOR','PHARMACIST','ACCOUNTANT') NOT NULL,
  created_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT uq_users_email UNIQUE (email)
) ENGINE=InnoDB;

-- Patients table: stores basic patient information

CREATE TABLE patients (
  patient_id    INT AUTO_INCREMENT PRIMARY KEY,
  first_name    VARCHAR(60) NOT NULL,
  last_name     VARCHAR(60) NOT NULL,
  email         VARCHAR(120) NULL,
  phone         VARCHAR(30)  NULL,
  created_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT uq_patients_email UNIQUE (email),
  CONSTRAINT uq_patients_phone UNIQUE (phone)
) ENGINE=InnoDB;

-- Patient_profiles table: extended demographic and medical information

CREATE TABLE patient_profiles (
  patient_id               INT PRIMARY KEY,
  date_of_birth            DATE NULL,
  gender                   ENUM('MALE','FEMALE','OTHER','UNSPECIFIED') NOT NULL DEFAULT 'UNSPECIFIED',
  blood_type               ENUM('A+','A-','B+','B-','AB+','AB-','O+','O-','UNKNOWN') NOT NULL DEFAULT 'UNKNOWN',
  emergency_contact_name   VARCHAR(120) NULL,
  emergency_contact_phone  VARCHAR(30)  NULL,
  CONSTRAINT fk_profile_patient FOREIGN KEY (patient_id)
    REFERENCES patients(patient_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Doctors table: basic doctor information

CREATE TABLE doctors (
  doctor_id    INT AUTO_INCREMENT PRIMARY KEY,
  first_name   VARCHAR(60) NOT NULL,
  last_name    VARCHAR(60) NOT NULL,
  email        VARCHAR(120) NOT NULL,
  phone        VARCHAR(30)  NULL,
  hire_date    DATE NOT NULL,
  active       TINYINT(1) NOT NULL DEFAULT 1,
  CONSTRAINT uq_doctors_email UNIQUE (email)
) ENGINE=InnoDB;

-- Doctor_specializations table: many-to-many relationship

CREATE TABLE doctor_specializations (
  doctor_id         INT NOT NULL,
  specialization_id INT NOT NULL,
  PRIMARY KEY (doctor_id, specialization_id),
  CONSTRAINT fk_ds_doctor FOREIGN KEY (doctor_id)
    REFERENCES doctors(doctor_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_ds_specialization FOREIGN KEY (specialization_id)
    REFERENCES specializations(specialization_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Appointments table: links patients with doctors/rooms

CREATE TABLE appointments (
  appointment_id INT AUTO_INCREMENT PRIMARY KEY,
  patient_id     INT NOT NULL,
  doctor_id      INT NOT NULL,
  room_id        INT NULL,
  scheduled_at   DATETIME NOT NULL,
  status         ENUM('SCHEDULED','CHECKED_IN','COMPLETED','CANCELLED','NO_SHOW') NOT NULL DEFAULT 'SCHEDULED',
  notes          VARCHAR(500) NULL,
  created_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT uq_doctor_time UNIQUE (doctor_id, scheduled_at),
  INDEX idx_appt_patient (patient_id),
  INDEX idx_appt_doctor (doctor_id),
  INDEX idx_appt_room   (room_id),
  CONSTRAINT fk_appt_patient FOREIGN KEY (patient_id)
    REFERENCES patients(patient_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,
  CONSTRAINT fk_appt_doctor FOREIGN KEY (doctor_id)
    REFERENCES doctors(doctor_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,
  CONSTRAINT fk_appt_room FOREIGN KEY (room_id)
    REFERENCES rooms(room_id)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Prescriptions table: doctor-issued prescriptions

CREATE TABLE prescriptions (
  prescription_id INT AUTO_INCREMENT PRIMARY KEY,
  appointment_id  INT NOT NULL,
  issued_by       INT NOT NULL,
  issued_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  instructions    VARCHAR(500) NULL,
  INDEX idx_presc_appt (appointment_id),
  INDEX idx_presc_doctor (issued_by),
  CONSTRAINT fk_presc_appt FOREIGN KEY (appointment_id)
    REFERENCES appointments(appointment_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_presc_doctor FOREIGN KEY (issued_by)
    REFERENCES doctors(doctor_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Prescription_items table: drugs listed under a prescription (M-M)

CREATE TABLE prescription_items (
  prescription_id INT NOT NULL,
  medication_id   INT NOT NULL,
  dosage          VARCHAR(120) NOT NULL,
  frequency       VARCHAR(120) NOT NULL,
  quantity_units  INT NOT NULL,
  PRIMARY KEY (prescription_id, medication_id),
  CONSTRAINT ck_presc_items_qty CHECK (quantity_units > 0),
  CONSTRAINT fk_pi_presc FOREIGN KEY (prescription_id)
    REFERENCES prescriptions(prescription_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_pi_med FOREIGN KEY (medication_id)
    REFERENCES medications(medication_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Invoices table: billing for appointments

CREATE TABLE invoices (
  invoice_id     INT AUTO_INCREMENT PRIMARY KEY,
  appointment_id INT NOT NULL,
  subtotal       DECIMAL(10,2) NOT NULL,
  tax            DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  total_amount   DECIMAL(10,2) GENERATED ALWAYS AS (subtotal + tax) STORED,
  status         ENUM('PENDING','PARTIALLY_PAID','PAID','VOID') NOT NULL DEFAULT 'PENDING',
  issued_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT uq_invoices_appt UNIQUE (appointment_id),
  CONSTRAINT ck_invoices_subtotal CHECK (subtotal >= 0),
  CONSTRAINT ck_invoices_tax CHECK (tax >= 0),
  CONSTRAINT fk_inv_appt FOREIGN KEY (appointment_id)
    REFERENCES appointments(appointment_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Payments table: tracks payments for invoices

CREATE TABLE payments (
  payment_id   INT AUTO_INCREMENT PRIMARY KEY,
  invoice_id   INT NOT NULL,
  amount       DECIMAL(10,2) NOT NULL,
  method       ENUM('CASH','CARD','MPESA','INSURANCE') NOT NULL,
  paid_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  reference    VARCHAR(120) NULL,
  CONSTRAINT ck_payments_amount CHECK (amount > 0),
  INDEX idx_payments_invoice (invoice_id),
  CONSTRAINT fk_payment_invoice FOREIGN KEY (invoice_id)
    REFERENCES invoices(invoice_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- View: shows invoice balances and payments

CREATE OR REPLACE VIEW v_invoice_balance AS
SELECT 
  i.invoice_id,
  i.appointment_id,
  i.total_amount,
  COALESCE(SUM(p.amount), 0) AS total_paid,
  (i.total_amount - COALESCE(SUM(p.amount), 0)) AS balance_due,
  i.status,
  i.issued_at
FROM invoices i
LEFT JOIN payments p ON p.invoice_id = i.invoice_id
GROUP BY i.invoice_id, i.appointment_id, i.total_amount, i.status, i.issued_at;

-- Re-enable foreign key checks
SET FOREIGN_KEY_CHECKS = 1;
