-- ============================================================
-- FILE: TSQL12_Set_Operators.sql
-- MODULE: TSQL12 - Using Set Operators
-- DATABASE: HealthDB
-- DEMOS: 3 Best Demos (Basic / Intermediate / Advanced)
-- ============================================================

USE HealthDB;
GO

-- ============================================================
-- TSQL12 DEMO 1 [BASIC]
-- User Story: As a Patient Services Manager, I want to combine
-- contact lists from both patients and staff into one directory
-- using UNION and UNION ALL so I can send out hospital-wide
-- notifications.
-- ============================================================

-- Demo 1a: UNION - combine unique contacts from Patients and Staff
SELECT FirstName, LastName, Phone, 'Patient' AS Role
FROM Patients
UNION
SELECT FirstName, LastName, Phone, 'Staff'
FROM Staff
ORDER BY LastName, FirstName;
GO

-- Demo 1b: UNION ALL - include all records including duplicates
-- (useful for logging/auditing every record)
SELECT FirstName, LastName, 'Patient' AS Source
FROM Patients
UNION ALL
SELECT FirstName, LastName, 'Staff'
FROM Staff
ORDER BY LastName;
GO

-- ============================================================
-- TSQL12 DEMO 2 [INTERMEDIATE]
-- User Story: As a Compliance Officer, I want to identify
-- patients who appear in BOTH the billing records AND the
-- lab results (INTERSECT), and find patients who have
-- appointments but NO billing yet (EXCEPT).
-- ============================================================

-- Demo 2a: INTERSECT - Patients with both billing AND lab test records
SELECT p.PatientID, p.FirstName + ' ' + p.LastName AS PatientName
FROM Patients p
JOIN Appointments a ON p.PatientID = a.PatientID
JOIN Billing b ON a.AppointmentID = b.AppointmentID

INTERSECT

SELECT p.PatientID, p.FirstName + ' ' + p.LastName
FROM Patients p
JOIN LabResults lr ON p.PatientID = lr.PatientID;
GO

-- Demo 2b: EXCEPT - Patients who have appointments but NO bill generated
SELECT DISTINCT p.PatientID, p.FirstName + ' ' + p.LastName AS PatientName
FROM Patients p
JOIN Appointments a ON p.PatientID = a.PatientID

EXCEPT

SELECT DISTINCT p.PatientID, p.FirstName + ' ' + p.LastName
FROM Patients p
JOIN Appointments a ON p.PatientID = a.PatientID
JOIN Billing b ON a.AppointmentID = b.AppointmentID;
GO

-- Demo 2c: Handling NULLs in Set Operations
-- UNION treats NULL = NULL (they are treated as equal in set ops)
SELECT PatientID, BloodGroup
FROM Patients
WHERE BloodGroup IS NULL

UNION

SELECT PatientID, BloodGroup
FROM Patients
WHERE BloodGroup IS NOT NULL
ORDER BY PatientID;
GO

-- ============================================================
-- TSQL12 DEMO 3 [ADVANCED]
-- User Story: As a Business Analyst, I want to combine multiple
-- set operators in one query to produce a comprehensive
-- patient classification report, and use set operators with
-- aggregated data for trend analysis.
-- ============================================================

-- Demo 3a: Combined Set Operators in one query
-- Classify patients: high billing + critical labs vs normal patients

-- Patients with HIGH billing (above average)
SELECT
    p.FirstName + ' ' + p.LastName AS PatientName,
    'High Billing'                 AS Category
FROM Patients p
JOIN Appointments a ON p.PatientID = a.PatientID
JOIN Billing b ON a.AppointmentID = b.AppointmentID
WHERE b.TotalAmount > (SELECT AVG(TotalAmount) FROM Billing)

UNION

-- Patients with CRITICAL lab results
SELECT
    p.FirstName + ' ' + p.LastName,
    'Critical Lab Result'
FROM Patients p
JOIN LabResults lr ON p.PatientID = lr.PatientID
WHERE lr.ResultStatus = 'Critical'

UNION

-- Patients with OVERDUE payments
SELECT
    p.FirstName + ' ' + p.LastName,
    'Overdue Payment'
FROM Patients p
JOIN Appointments a ON p.PatientID = a.PatientID
JOIN Billing b ON a.AppointmentID = b.AppointmentID
WHERE b.PaymentStatus = 'Overdue'

ORDER BY Category, PatientName;
GO

-- Demo 3b: Set Operators with Aggregated Data + GROUP BY
-- Doctors with above-average appointments vs below-average
SELECT
    doc.FirstName + ' ' + doc.LastName AS DoctorName,
    d.DeptName,
    COUNT(a.AppointmentID)             AS AppointmentCount,
    'Above Average'                    AS Workload
FROM Doctors doc
JOIN Departments d ON doc.DepartmentID = d.DepartmentID
JOIN Appointments a ON doc.DoctorID = a.DoctorID
GROUP BY doc.DoctorID, doc.FirstName, doc.LastName, d.DeptName
HAVING COUNT(a.AppointmentID) >= (
    SELECT AVG(cnt)
    FROM (SELECT COUNT(AppointmentID) AS cnt FROM Appointments GROUP BY DoctorID) AS sub
)

UNION ALL

SELECT
    doc.FirstName + ' ' + doc.LastName,
    d.DeptName,
    COUNT(a.AppointmentID),
    'Below Average'
FROM Doctors doc
JOIN Departments d ON doc.DepartmentID = d.DepartmentID
LEFT JOIN Appointments a ON doc.DoctorID = a.DoctorID
GROUP BY doc.DoctorID, doc.FirstName, doc.LastName, d.DeptName
HAVING COUNT(a.AppointmentID) < (
    SELECT AVG(cnt)
    FROM (SELECT COUNT(AppointmentID) AS cnt FROM Appointments GROUP BY DoctorID) AS sub
)

ORDER BY Workload, AppointmentCount DESC;
GO
