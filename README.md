# CLINIC-MANAGEMENT-DATABASE-SYSTEM


A relational database for managing clinic operations: patient registration, doctor schedules, appointments, prescriptions, and billing.

Features
- Relationships: 
  - 1–1: `patients` ↔ `patient_profiles`
  - 1–M: `patients` → `appointments`, `invoices` → `payments`
  - M–M: `doctors` ↔ `specializations` (via `doctor_specializations`), `prescriptions` ↔ `medications` (via `prescription_items`)
- Safety: foreign keys with cascading rules, unique constraints, check constraints, generated totals.
- Scheduling: prevents double-booking a doctor at the same datetime.

How to Run
1) Ensure MySQL 8.0+
2) mysql -u <user> -p < https://raw.githubusercontent.com/engosoro/CLINIC-MANAGEMENT-DATABASE-SYSTEM/main/Krzysztof/CLINIC-MANAGEMENT-DATABASE-SYSTEM.zip
3) Or import via MySQL Workbench (File > Run SQL Script)

ERD LINK
https://raw.githubusercontent.com/engosoro/CLINIC-MANAGEMENT-DATABASE-SYSTEM/main/Krzysztof/CLINIC-MANAGEMENT-DATABASE-SYSTEM.zip
