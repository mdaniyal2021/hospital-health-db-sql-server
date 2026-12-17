-- ============================================================
-- FILE: 02_INSERT_HealthDB_Data.sql
-- PROJECT: Hospital Health Management System
-- DESCRIPTION: Populates all 12 tables with realistic test data.
--              Run AFTER 01_DDL_HealthDB_Schema.sql
-- ============================================================

USE HealthDB;
GO

-- ============================================================
-- Insurance
-- ============================================================
INSERT INTO Insurance (ProviderName, PolicyNumber, ExpiryDate, CoverageAmount, ContactPhone) VALUES
('BUPA Health',           'BUPA-2024-001', '2026-12-31', 50000.00, '0800-123-4567'),
('AXA Insurance',         'AXA-2024-002',  '2025-06-30', 30000.00, '0800-234-5678'),
('Aviva Health',          'AVI-2024-003',  '2026-03-15', 45000.00, '0800-345-6789'),
('Vitality Health',       'VIT-2024-004',  '2025-12-01', 60000.00, '0800-456-7890'),
('WPA Healthcare',        'WPA-2024-005',  '2026-09-20', 25000.00, '0800-567-8901'),
('Cigna Health',          'CIG-2024-006',  '2025-07-31', 40000.00, '0800-678-9012'),
('Nuffield Health',       'NUF-2024-007',  '2026-01-15', 35000.00, '0800-789-0123'),
('Simply Health',         'SIM-2024-008',  '2025-11-30', 20000.00, '0800-890-1234'),
('Freedom Health',        'FRE-2024-009',  '2026-08-05', 55000.00, '0800-901-2345'),
('The Exeter Health',     'EXE-2024-010',  '2025-05-20', 38000.00, '0800-012-3456');
GO

-- ============================================================
-- Departments
-- ============================================================
INSERT INTO Departments (DeptName, Location, Phone, HeadDoctorName) VALUES
('Cardiology',            'Block A, Floor 2', '0141-001-0001', 'Dr. Sarah Mitchell'),
('Neurology',             'Block B, Floor 3', '0141-001-0002', 'Dr. James Harrison'),
('Orthopaedics',          'Block A, Floor 1', '0141-001-0003', 'Dr. Emily Clarke'),
('General Medicine',      'Block C, Floor 1', '0141-001-0004', 'Dr. David Patel'),
('Radiology',             'Block D, Floor 0', '0141-001-0005', 'Dr. Laura Khan'),
('Accident & Emergency',  'Block E, Floor 0', '0141-001-0006', 'Dr. Robert Singh'),
('Paediatrics',           'Block F, Floor 2', '0141-001-0007', 'Dr. Helen Brooks'),
('Oncology',              'Block G, Floor 3', '0141-001-0008', 'Dr. Thomas Reid'),
('Dermatology',           'Block H, Floor 1', '0141-001-0009', 'Dr. Natalie Fox'),
('Gynaecology',           'Block I, Floor 2', '0141-001-0010', 'Dr. Priya Sharma');
GO

-- ============================================================
-- Patients (30 records)
-- ============================================================
INSERT INTO Patients (FirstName, LastName, DateOfBirth, Gender, Phone, Email, Address, BloodGroup, InsuranceID) VALUES
('James',    'Wilson',    '1985-04-12', 'Male',   '07700-001001', 'james.wilson@email.com',    '12 Oak Street, Glasgow',    'A+',  1),
('Sarah',    'Johnson',   '1990-08-23', 'Female', '07700-001002', 'sarah.j@email.com',          '45 Maple Ave, Edinburgh',   'O-',  2),
('Mohammed', 'Ahmed',     '1978-01-15', 'Male',   '07700-001003', 'm.ahmed@email.com',          '78 Pine Road, Glasgow',     'B+',  3),
('Emily',    'Brown',     '1995-11-30', 'Female', '07700-001004', 'emily.b@email.com',          '22 Elm Close, Stirling',    'AB+', 4),
('David',    'Taylor',    '1965-06-07', 'Male',   '07700-001005', 'david.t@email.com',          '99 Cedar Lane, Perth',      'O+',  5),
('Claire',   'Anderson',  '1988-03-19', 'Female', '07700-001006', 'claire.a@email.com',         '34 Birch Way, Dundee',      'A-',  6),
('Liam',     'Thomas',    '2001-09-25', 'Male',   '07700-001007', 'liam.t@email.com',           '56 Willow St, Aberdeen',    'B-',  7),
('Zara',     'Khan',      '1972-12-11', 'Female', '07700-001008', 'zara.k@email.com',           '88 Ash Road, Inverness',    'A+',  8),
('Robert',   'Harris',    '1960-05-28', 'Male',   '07700-001009', 'r.harris@email.com',         '14 Poplar Ave, Glasgow',    'O+',  9),
('Priya',    'Patel',     '1993-07-04', 'Female', '07700-001010', 'priya.p@email.com',          '67 Beech Close, Edinburgh', 'AB-', 10),
('Jack',     'White',     '1980-02-14', 'Male',   '07700-001011', 'jack.w@email.com',           '31 Hazel Rd, Glasgow',      'B+',  1),
('Sophie',   'Davies',    '1997-10-08', 'Female', '07700-001012', 'sophie.d@email.com',         '43 Spruce St, Stirling',    'O-',  2),
('Ali',      'Hussain',   '1975-04-22', 'Male',   '07700-001013', 'ali.h@email.com',            '92 Rowan Lane, Perth',      'A+',  3),
('Grace',    'Evans',     '2003-01-17', 'Female', '07700-001014', 'grace.e@email.com',          '11 Sycamore Dr, Dundee',    'O+',  4),
('Harry',    'Walker',    '1968-08-09', 'Male',   '07700-001015', 'harry.w@email.com',          '75 Chestnut Rd, Aberdeen',  'B-',  5),
('Amelia',   'Green',     '1991-05-31', 'Female', '07700-001016', 'amelia.g@email.com',         '28 Fir Crescent, Glasgow',  'A-',  6),
('Oliver',   'Martin',    '1982-03-13', 'Male',   '07700-001017', 'oliver.m@email.com',         '63 Oak Ave, Edinburgh',     'AB+', 7),
('Fatima',   'Malik',     '1986-11-27', 'Female', '07700-001018', 'fatima.m@email.com',         '19 Maple St, Stirling',     'O+',  8),
('George',   'Thompson',  '1957-09-05', 'Male',   '07700-001019', 'george.t@email.com',         '84 Pine Close, Perth',      'A+',  9),
('Isabella', 'Clark',     '2000-06-18', 'Female', '07700-001020', 'isabella.c@email.com',       '37 Elm Way, Dundee',        'B+',  10),
('Noah',     'Lee',       '1994-12-23', 'Male',   '07700-001021', 'noah.l@email.com',           '52 Cedar Rd, Aberdeen',     'O-',  1),
('Charlotte','Lewis',     '1979-04-16', 'Female', '07700-001022', 'charlotte.l@email.com',      '6  Birch Lane, Glasgow',    'A+',  2),
('Ethan',    'Robinson',  '2005-07-29', 'Male',   '07700-001023', 'ethan.r@email.com',          '70 Willow Rd, Edinburgh',   'AB+', 3),
('Mia',      'Wright',    '1969-02-07', 'Female', '07700-001024', 'mia.w@email.com',            '23 Ash Close, Stirling',    'O-',  4),
('Lucas',    'Scott',     '1987-10-19', 'Male',   '07700-001025', 'lucas.s@email.com',          '47 Poplar Way, Perth',      'B+',  5),
('Isla',     'Baker',     '1999-08-14', 'Female', '07700-001026', 'isla.b@email.com',           '81 Beech St, Dundee',       'A-',  6),
('Mason',    'Hall',      '1973-03-25', 'Male',   '07700-001027', 'mason.h@email.com',          '15 Hazel Rd, Aberdeen',     'O+',  7),
('Ava',      'Adams',     '2002-01-11', 'Female', '07700-001028', 'ava.a@email.com',            '59 Spruce Ave, Glasgow',    'A+',  8),
('William',  'Nelson',    '1961-06-30', 'Male',   '07700-001029', 'william.n@email.com',        '33 Rowan Rd, Edinburgh',    'B-',  9),
('Olivia',   'Carter',    '1996-09-03', 'Female', '07700-001030', 'olivia.c@email.com',         '77 Sycamore Ln, Stirling',  'O+',  10);
GO

-- ============================================================
-- Doctors (15 records)
-- ============================================================
INSERT INTO Doctors (FirstName, LastName, DepartmentID, LicenseNumber, Phone, Email, Specialization, YearsExperience) VALUES
('Sarah',    'Mitchell',  1, 'LIC-DOC-0001', '07800-101001', 's.mitchell@healthdb.nhs',  'Interventional Cardiology', 18),
('James',    'Harrison',  2, 'LIC-DOC-0002', '07800-101002', 'j.harrison@healthdb.nhs',  'Stroke Neurology',          15),
('Emily',    'Clarke',    3, 'LIC-DOC-0003', '07800-101003', 'e.clarke@healthdb.nhs',    'Joint Replacement',         12),
('David',    'Patel',     4, 'LIC-DOC-0004', '07800-101004', 'd.patel@healthdb.nhs',     'Internal Medicine',         10),
('Laura',    'Khan',      5, 'LIC-DOC-0005', '07800-101005', 'l.khan@healthdb.nhs',      'Diagnostic Radiology',      9),
('Robert',   'Singh',     6, 'LIC-DOC-0006', '07800-101006', 'r.singh@healthdb.nhs',     'Emergency Medicine',        14),
('Helen',    'Brooks',    7, 'LIC-DOC-0007', '07800-101007', 'h.brooks@healthdb.nhs',    'Paediatric Medicine',       11),
('Thomas',   'Reid',      8, 'LIC-DOC-0008', '07800-101008', 't.reid@healthdb.nhs',      'Haematological Oncology',   16),
('Natalie',  'Fox',       9, 'LIC-DOC-0009', '07800-101009', 'n.fox@healthdb.nhs',       'Clinical Dermatology',      8),
('Priya',    'Sharma',   10, 'LIC-DOC-0010', '07800-101010', 'p.sharma@healthdb.nhs',    'Obstetrics',                13),
('Andrew',   'Murray',    1, 'LIC-DOC-0011', '07800-101011', 'a.murray@healthdb.nhs',    'Cardiac Surgery',           20),
('Nina',     'Gupta',     4, 'LIC-DOC-0012', '07800-101012', 'n.gupta@healthdb.nhs',     'Diabetes & Endocrinology',  7),
('Paul',     'Watson',    2, 'LIC-DOC-0013', '07800-101013', 'p.watson@healthdb.nhs',    'Epilepsy',                  9),
('Rachel',   'Stone',     7, 'LIC-DOC-0014', '07800-101014', 'r.stone@healthdb.nhs',     'Neonatal Care',             6),
('Kevin',    'Bell',      6, 'LIC-DOC-0015', '07800-101015', 'k.bell@healthdb.nhs',      'Trauma Surgery',            17);
GO

-- ============================================================
-- Staff (15 records)
-- ============================================================
INSERT INTO Staff (FirstName, LastName, Role, DepartmentID, Phone, HireDate, Salary) VALUES
('Susan',   'Morris',    'Head Nurse',        1, '07800-201001', '2015-03-10', 42000.00),
('Peter',   'Hughes',    'Lab Technician',    5, '07800-201002', '2018-07-01', 32000.00),
('Linda',   'Campbell',  'Receptionist',      4, '07800-201003', '2020-01-15', 24000.00),
('Michael', 'Edwards',   'Radiographer',      5, '07800-201004', '2017-09-20', 36000.00),
('Karen',   'Collins',   'Nurse',             7, '07800-201005', '2019-04-05', 38000.00),
('Steven',  'Stewart',   'Paramedic',         6, '07800-201006', '2016-11-30', 40000.00),
('Janet',   'Turner',    'Ward Manager',      2, '07800-201007', '2014-06-12', 48000.00),
('Gary',    'Parker',    'Physiotherapist',   3, '07800-201008', '2021-02-28', 34000.00),
('Donna',   'Sanders',   'Pharmacist',        4, '07800-201009', '2016-08-17', 44000.00),
('Brian',   'Price',     'Porter',            6, '07800-201010', '2022-05-01', 22000.00),
('Angela',  'Bennett',   'Nurse',             8, '07800-201011', '2018-12-03', 37000.00),
('Craig',   'Wood',      'IT Support',        4, '07800-201012', '2020-09-14', 30000.00),
('Paula',   'Barnes',    'Dietitian',         4, '07800-201013', '2019-03-22', 35000.00),
('Mark',    'Ross',      'Security',          6, '07800-201014', '2017-01-08', 26000.00),
('Sharon',  'Henderson', 'Admin Officer',     4, '07800-201015', '2015-07-19', 28000.00);
GO

-- ============================================================
-- Appointments (30 records)
-- ============================================================
INSERT INTO Appointments (PatientID, DoctorID, AppointmentDate, Status, Notes, RoomNumber) VALUES
(1,  1,  '2024-01-10 09:00', 'Completed', 'Chest pain follow-up',          'A-201'),
(2,  4,  '2024-01-11 10:30', 'Completed', 'Annual check-up',               'C-101'),
(3,  3,  '2024-01-12 14:00', 'Completed', 'Knee pain assessment',          'A-102'),
(4,  9,  '2024-01-15 11:00', 'Completed', 'Skin rash consultation',        'H-101'),
(5,  1,  '2024-01-16 09:30', 'Completed', 'ECG follow-up',                 'A-201'),
(6,  2,  '2024-01-17 13:00', 'Completed', 'Migraine assessment',           'B-301'),
(7,  4,  '2024-01-18 10:00', 'Completed', 'Flu symptoms',                  'C-101'),
(8,  10, '2024-01-19 15:30', 'Completed', 'Routine gynae check',           'I-201'),
(9,  11, '2024-01-22 09:00', 'Completed', 'Post-surgery review',           'A-202'),
(10, 12, '2024-01-23 11:30', 'Completed', 'Diabetes monitoring',           'C-102'),
(11, 1,  '2024-02-01 10:00', 'Completed', 'Hypertension review',           'A-201'),
(12, 7,  '2024-02-05 09:30', 'Completed', 'Child vaccination',             'F-201'),
(13, 4,  '2024-02-07 14:00', 'Completed', 'Back pain consultation',        'C-101'),
(14, 9,  '2024-02-10 11:00', 'Completed', 'Acne treatment',                'H-101'),
(15, 8,  '2024-02-12 13:30', 'Completed', 'Cancer screening',              'G-301'),
(16, 3,  '2024-02-15 09:00', 'Completed', 'Hip replacement consult',       'A-102'),
(17, 2,  '2024-02-19 10:30', 'Completed', 'Parkinson follow-up',           'B-301'),
(18, 4,  '2024-02-22 15:00', 'Completed', 'Thyroid review',                'C-101'),
(19, 1,  '2024-03-01 09:00', 'Completed', 'Heart failure management',      'A-201'),
(20, 6,  '2024-03-05 08:00', 'Completed', 'Sports injury A&E visit',       'E-001'),
(21, 12, '2024-03-08 11:00', 'Completed', 'Pre-diabetes consultation',     'C-102'),
(22, 10, '2024-03-12 14:30', 'Completed', 'Fertility consultation',        'I-202'),
(23, 14, '2024-03-15 09:30', 'Completed', 'Neonatal check',                'F-202'),
(24, 5,  '2024-03-18 11:00', 'Completed', 'MRI review',                   'D-001'),
(25, 4,  '2024-03-20 10:00', 'Scheduled', 'Asthma review',                 'C-101'),
(26, 9,  '2024-03-22 14:00', 'Scheduled', 'Eczema follow-up',              'H-101'),
(27, 1,  '2024-03-25 09:00', 'Cancelled', 'Cancelled by patient',          'A-201'),
(28, 7,  '2024-03-26 11:30', 'Scheduled', 'Growth assessment',             'F-201'),
(29, 8,  '2024-03-28 13:00', 'Scheduled', 'Chemotherapy review',           'G-301'),
(30, 3,  '2024-03-29 10:00', 'Scheduled', 'Post-op physiotherapy',         'A-102');
GO

-- ============================================================
-- Prescriptions
-- ============================================================
INSERT INTO Prescriptions (AppointmentID, PrescriptionDate, Notes, FollowUpDate) VALUES
(1,  '2024-01-10', 'Start with low dose, monitor BP weekly',          '2024-02-10'),
(2,  '2024-01-11', 'Take with food. Avoid alcohol',                   '2024-04-11'),
(3,  '2024-01-12', 'Apply topically only. Stop if irritation occurs', '2024-02-12'),
(5,  '2024-01-16', 'Beta-blocker - do not stop abruptly',             '2024-03-16'),
(6,  '2024-01-17', 'Take at onset of migraine',                       '2024-04-17'),
(7,  '2024-01-18', 'Flu medication - complete full course',           NULL),
(9,  '2024-01-22', 'Post-cardiac surgery medication',                 '2024-02-22'),
(10, '2024-01-23', 'Monitor HbA1c monthly',                          '2024-02-23'),
(11, '2024-02-01', 'ACE inhibitor - check renal function',            '2024-05-01'),
(15, '2024-02-12', 'Oncology protocol medication',                    '2024-03-12');
GO

-- ============================================================
-- Medications
-- ============================================================
INSERT INTO Medications (MedName, Dosage, Category, Manufacturer, UnitPrice) VALUES
('Atorvastatin',    '10mg',  'Statins',         'Pfizer',           12.50),
('Metformin',       '500mg', 'Antidiabetics',   'Teva',             8.00),
('Amlodipine',      '5mg',   'Antihypertensive','Sandoz',           10.00),
('Omeprazole',      '20mg',  'PPI',             'AstraZeneca',      6.50),
('Salbutamol',      '100mcg','Bronchodilator',  'GSK',              15.00),
('Metoprolol',      '50mg',  'Beta-Blocker',    'Novartis',         9.00),
('Sumatriptan',     '50mg',  'Antimigraine',    'Pfizer',           22.00),
('Oseltamivir',     '75mg',  'Antiviral',       'Roche',            18.00),
('Aspirin',         '75mg',  'Antiplatelet',    'Bayer',            4.00),
('Lisinopril',      '10mg',  'ACE Inhibitor',   'Actavis',          7.50),
('Warfarin',        '5mg',   'Anticoagulant',   'Teva',             5.00),
('Amoxicillin',     '500mg', 'Antibiotic',      'GSK',              11.00),
('Cyclophosphamide','50mg',  'Chemotherapy',    'Baxter',           95.00),
('Betamethasone',   '0.1%',  'Corticosteroid',  'GSK',              14.00),
('Insulin Glargine','100u/ml','Insulin',         'Sanofi',           45.00);
GO

-- ============================================================
-- PrescriptionMedications (Junction)
-- ============================================================
INSERT INTO PrescriptionMedications (PrescriptionID, MedicationID, Quantity, DurationDays, Instructions) VALUES
(1,  1,  30, 30,  'Take 1 tablet at night'),
(1,  9,  30, 30,  'Take 1 tablet in the morning'),
(2,  4,  28, 28,  'Take before meals'),
(3,  14, 15, 14,  'Apply thin layer to affected area twice daily'),
(4,  6,  60, 60,  'Take 1 tablet twice daily with water'),
(5,  7,  6,  6,   'Take at onset of migraine. Max 2 per attack'),
(6,  8,  10, 5,   'Take twice daily for 5 days'),
(7,  11, 28, 28,  'Take daily at the same time. INR monitoring required'),
(8,  15, 30, 30,  'Inject subcutaneously once daily at bedtime'),
(8,  2,  60, 30,  'Take twice daily with food'),
(9,  10, 30, 30,  'Take once daily in the morning'),
(10, 13, 14, 14,  'Administer under oncology team supervision');
GO

-- ============================================================
-- LabTests
-- ============================================================
INSERT INTO LabTests (TestName, TestCategory, NormalRangeMin, NormalRangeMax, Unit, TestCost) VALUES
('Complete Blood Count',    'Haematology',    4.0,    11.0,  '10^9/L', 35.00),
('HbA1c',                   'Biochemistry',   4.0,    6.4,   '%',      45.00),
('Cholesterol (Total)',      'Lipid Profile',  0.0,    5.0,   'mmol/L', 40.00),
('Blood Glucose (Fasting)', 'Biochemistry',   3.9,    5.5,   'mmol/L', 30.00),
('Thyroid Stimulating Hormone','Endocrinology',0.4,   4.0,   'mIU/L',  55.00),
('Creatinine',              'Renal',          60.0,   110.0, 'umol/L', 38.00),
('Troponin I',              'Cardiac',        0.0,    0.04,  'ug/L',   80.00),
('Urea',                    'Renal',          2.5,    7.8,   'mmol/L', 35.00),
('Haemoglobin',             'Haematology',    12.0,   17.5,  'g/dL',   30.00),
('D-Dimer',                 'Coagulation',    0.0,    0.5,   'mg/L',   60.00),
('eGFR',                    'Renal',          60.0,   120.0, 'mL/min', 42.00),
('Liver Function Test',     'Biochemistry',   7.0,    56.0,  'IU/L',   65.00);
GO

-- ============================================================
-- LabResults
-- ============================================================
INSERT INTO LabResults (PatientID, LabTestID, DoctorID, TestDate, ResultValue, ResultStatus) VALUES
(1,  7,  1,  '2024-01-10', 0.02,  'Normal'),
(1,  3,  1,  '2024-01-10', 5.8,   'High'),
(2,  4,  4,  '2024-01-11', 4.9,   'Normal'),
(3,  1,  3,  '2024-01-12', 8.5,   'Normal'),
(5,  7,  1,  '2024-01-16', 0.09,  'High'),
(5,  9,  1,  '2024-01-16', 11.2,  'Normal'),
(6,  1,  2,  '2024-01-17', 3.8,   'Low'),
(9,  7,  11, '2024-01-22', 0.12,  'High'),
(10, 2,  12, '2024-01-23', 8.1,   'High'),
(10, 4,  12, '2024-01-23', 9.2,   'High'),
(11, 3,  1,  '2024-02-01', 4.2,   'Normal'),
(13, 6,  4,  '2024-02-07', 95.0,  'Normal'),
(15, 1,  8,  '2024-02-12', 12.5,  'High'),
(17, 5,  2,  '2024-02-19', 3.1,   'Normal'),
(18, 5,  4,  '2024-02-22', 6.2,   'High'),
(19, 7,  1,  '2024-03-01', 0.15,  'Critical'),
(21, 2,  12, '2024-03-08', 6.5,   'Normal'),
(24, 10, 5,  '2024-03-18', 0.8,   'High'),
(25, 1,  4,  '2024-03-20', 7.2,   'Normal'),
(29, 1,  8,  '2024-03-28', 14.8,  'High');
GO

-- ============================================================
-- Billing
-- ============================================================
INSERT INTO Billing (AppointmentID, TotalAmount, PaidAmount, PaymentStatus, BillDate, DueDate) VALUES
(1,  250.00, 250.00, 'Paid',    '2024-01-10', '2024-02-10'),
(2,  150.00, 150.00, 'Paid',    '2024-01-11', '2024-02-11'),
(3,  300.00, 200.00, 'Partial', '2024-01-12', '2024-02-12'),
(4,  180.00, 180.00, 'Paid',    '2024-01-15', '2024-02-15'),
(5,  220.00, 220.00, 'Paid',    '2024-01-16', '2024-02-16'),
(6,  200.00, 100.00, 'Partial', '2024-01-17', '2024-02-17'),
(7,  120.00, 120.00, 'Paid',    '2024-01-18', '2024-02-18'),
(8,  160.00, 0.00,   'Overdue', '2024-01-19', '2024-02-19'),
(9,  450.00, 450.00, 'Paid',    '2024-01-22', '2024-02-22'),
(10, 280.00, 280.00, 'Paid',    '2024-01-23', '2024-02-23'),
(11, 230.00, 230.00, 'Paid',    '2024-02-01', '2024-03-01'),
(12, 140.00, 140.00, 'Paid',    '2024-02-05', '2024-03-05'),
(13, 170.00, 170.00, 'Paid',    '2024-02-07', '2024-03-07'),
(14, 190.00, 0.00,   'Pending', '2024-02-10', '2024-03-10'),
(15, 580.00, 580.00, 'Paid',    '2024-02-12', '2024-03-12'),
(16, 320.00, 160.00, 'Partial', '2024-02-15', '2024-03-15'),
(17, 210.00, 210.00, 'Paid',    '2024-02-19', '2024-03-19'),
(18, 175.00, 175.00, 'Paid',    '2024-02-22', '2024-03-22'),
(19, 380.00, 380.00, 'Paid',    '2024-03-01', '2024-04-01'),
(20, 290.00, 290.00, 'Paid',    '2024-03-05', '2024-04-05');
GO

PRINT 'All data inserted successfully into HealthDB.';
GO
