-- ============================================================
-- FILE: TSQL10_Subqueries.sql
-- MODULE: TSQL10 - Using Subqueries
-- DATABASE: HealthDB
-- DEMOS: 3 Best Demos (Basic / Intermediate / Advanced)
-- ============================================================

USE HealthDB;
GO

-- ============================================================
-- TSQL10 DEMO 1 [BASIC]
-- User Story: As a Clinical Admin, I want to find patients who
-- have billing amounts above the hospital average, and also
-- identify which patients have been assigned to the Cardiology
-- department, so I can prioritise billing follow-ups.
-- ============================================================

-- Demo 1a: Subquery in WHERE clause
-- Patients with bills above the average bill amount
SELECT
    p.FirstName + ' ' + p.LastName AS PatientName,
    b.TotalAmount,
    b.PaymentStatus
FROM Billing b
JOIN Appointments a ON b.AppointmentID = a.AppointmentID
JOIN Patients p     ON a.PatientID = p.PatientID
WHERE b.TotalAmount > (
    SELECT AVG(TotalAmount) FROM Billing
)
ORDER BY b.TotalAmount DESC;
GO

-- Demo 1b: Subquery in SELECT clause
-- Show each patient name with the hospital-wide average bill for comparison
SELECT
    p.FirstName + ' ' + p.LastName AS PatientName,
    b.TotalAmount                  AS PatientBill,
    (SELECT AVG(TotalAmount) FROM Billing) AS HospitalAvgBill,
    b.TotalAmount - (SELECT AVG(TotalAmount) FROM Billing) AS Difference
FROM Billing b
JOIN Appointments a ON b.AppointmentID = a.AppointmentID
JOIN Patients p     ON a.PatientID = p.PatientID;
GO

-- ============================================================
-- TSQL10 DEMO 2 [INTERMEDIATE]
-- User Story: As a Department Head, I want to identify patients
-- who have had abnormal lab results (High or Critical status),
-- and also use a derived table to report doctor appointment
-- counts joined with their department info.
-- ============================================================

-- Demo 2a: Correlated Subquery
-- Find patients whose latest lab result was abnormal
SELECT
    p.FirstName + ' ' + p.LastName AS PatientName,
    p.Phone,
    (
        SELECT TOP 1 rs.ResultStatus
        FROM LabResults rs
        WHERE rs.PatientID = p.PatientID
        ORDER BY rs.TestDate DESC
    ) AS LatestResultStatus
FROM Patients p
WHERE EXISTS (
    SELECT 1
    FROM LabResults lr
    WHERE lr.PatientID = p.PatientID
    AND lr.ResultStatus IN ('High', 'Critical')
);
GO

-- Demo 2b: Subquery in FROM clause (Derived Table)
-- Doctor workload summary joined with department
SELECT
    dept.DeptName,
    doc_summary.DoctorName,
    doc_summary.AppointmentCount
FROM (
    SELECT
        doc.DoctorID,
        doc.FirstName + ' ' + doc.LastName AS DoctorName,
        doc.DepartmentID,
        COUNT(a.AppointmentID) AS AppointmentCount
    FROM Doctors doc
    LEFT JOIN Appointments a ON doc.DoctorID = a.DoctorID
    GROUP BY doc.DoctorID, doc.FirstName, doc.LastName, doc.DepartmentID
) AS doc_summary
JOIN Departments dept ON doc_summary.DepartmentID = dept.DepartmentID
ORDER BY doc_summary.AppointmentCount DESC;
GO

-- Demo 2c: Subquery with aggregate - patients with more than avg lab tests
SELECT
    p.FirstName + ' ' + p.LastName AS PatientName,
    COUNT(lr.LabResultID) AS LabTestCount
FROM Patients p
JOIN LabResults lr ON p.PatientID = lr.PatientID
GROUP BY p.PatientID, p.FirstName, p.LastName
HAVING COUNT(lr.LabResultID) >= (
    SELECT AVG(LabCount)
    FROM (
        SELECT COUNT(LabResultID) AS LabCount
        FROM LabResults
        GROUP BY PatientID
    ) AS sub
);
GO

-- ============================================================
-- TSQL10 DEMO 3 [ADVANCED]
-- User Story: As a Quality Manager, I want to find doctors who
-- have NO completed appointments (EXISTS / NOT EXISTS), and
-- optimise queries by rewriting subqueries as JOINs where
-- possible for better performance.
-- ============================================================

-- Demo 3a: NOT EXISTS - Doctors with NO completed appointments
SELECT
    doc.FirstName + ' ' + doc.LastName AS DoctorName,
    d.DeptName
FROM Doctors doc
JOIN Departments d ON doc.DepartmentID = d.DepartmentID
WHERE NOT EXISTS (
    SELECT 1
    FROM Appointments a
    WHERE a.DoctorID = doc.DoctorID
    AND a.Status = 'Completed'
);
GO

-- Demo 3b: EXISTS - Patients who have at least one unpaid bill
SELECT
    p.FirstName + ' ' + p.LastName AS PatientName,
    p.Phone,
    p.Email
FROM Patients p
WHERE EXISTS (
    SELECT 1
    FROM Appointments a
    JOIN Billing b ON a.AppointmentID = b.AppointmentID
    WHERE a.PatientID = p.PatientID
    AND b.PaymentStatus IN ('Pending','Overdue')
);
GO

-- Demo 3c: Rewriting correlated subquery as a JOIN (performance optimisation)
-- Original approach (subquery) vs optimised (JOIN)
-- This version uses JOIN - more efficient for large datasets

SELECT
    p.FirstName + ' ' + p.LastName AS PatientName,
    MAX(lr.TestDate)               AS LastTestDate,
    MAX(lr.ResultStatus)           AS LastStatus
FROM Patients p
JOIN LabResults lr ON p.PatientID = lr.PatientID
WHERE lr.ResultStatus IN ('High', 'Critical')
GROUP BY p.PatientID, p.FirstName, p.LastName
ORDER BY LastTestDate DESC;
GO
