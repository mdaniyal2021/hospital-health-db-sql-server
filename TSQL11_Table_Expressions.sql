-- ============================================================
-- FILE: TSQL11_Table_Expressions.sql
-- MODULE: TSQL11 - Using Table Expressions
-- DATABASE: HealthDB
-- DEMOS: 3 Best Demos (Basic / Intermediate / Advanced)
-- ============================================================

USE HealthDB;
GO

-- ============================================================
-- TSQL11 DEMO 1 [BASIC]
-- User Story: As a Ward Manager, I want a reusable view that
-- shows all completed appointments with patient and doctor
-- details so that nursing staff can quickly access records
-- without running complex joins each time.
-- ============================================================

-- Demo 1a: Create a View
IF OBJECT_ID('vw_CompletedAppointments', 'V') IS NOT NULL
    DROP VIEW vw_CompletedAppointments;
GO

CREATE VIEW vw_CompletedAppointments AS
SELECT
    a.AppointmentID,
    a.AppointmentDate,
    p.FirstName + ' ' + p.LastName  AS PatientName,
    p.Phone                          AS PatientPhone,
    doc.FirstName + ' ' + doc.LastName AS DoctorName,
    d.DeptName                       AS Department,
    a.Notes,
    b.TotalAmount,
    b.PaymentStatus
FROM Appointments a
JOIN Patients p    ON a.PatientID = p.PatientID
JOIN Doctors doc   ON a.DoctorID = doc.DoctorID
JOIN Departments d ON doc.DepartmentID = d.DepartmentID
LEFT JOIN Billing b ON a.AppointmentID = b.AppointmentID
WHERE a.Status = 'Completed';
GO

-- Query the view
SELECT * FROM vw_CompletedAppointments ORDER BY AppointmentDate;
GO

-- Demo 1b: View filtering in action
SELECT DoctorName, COUNT(*) AS CompletedCount
FROM vw_CompletedAppointments
GROUP BY DoctorName
ORDER BY CompletedCount DESC;
GO

-- ============================================================
-- TSQL11 DEMO 2 [INTERMEDIATE]
-- User Story: As a Data Scientist, I want reusable query
-- components - CTEs for high-risk patients, derived tables
-- for department summaries, and an inline TVF to filter
-- patients by blood group on demand.
-- ============================================================

-- Demo 2a: CTE - identify high-risk patients (Critical lab results)
WITH HighRiskPatients AS (
    SELECT DISTINCT
        p.PatientID,
        p.FirstName + ' ' + p.LastName AS PatientName,
        p.Phone,
        p.BloodGroup
    FROM Patients p
    JOIN LabResults lr ON p.PatientID = lr.PatientID
    WHERE lr.ResultStatus = 'Critical'
),
PatientBillingTotals AS (
    SELECT
        a.PatientID,
        SUM(b.TotalAmount) AS TotalBilled
    FROM Appointments a
    JOIN Billing b ON a.AppointmentID = b.AppointmentID
    GROUP BY a.PatientID
)
SELECT
    hrp.PatientName,
    hrp.Phone,
    hrp.BloodGroup,
    ISNULL(pbt.TotalBilled, 0) AS TotalBilled
FROM HighRiskPatients hrp
LEFT JOIN PatientBillingTotals pbt ON hrp.PatientID = pbt.PatientID;
GO

-- Demo 2b: Derived Table - department average billing
SELECT
    dept_summary.DeptName,
    dept_summary.AvgBill,
    dept_summary.TotalAppointments
FROM (
    SELECT
        d.DeptName,
        AVG(b.TotalAmount) AS AvgBill,
        COUNT(a.AppointmentID) AS TotalAppointments
    FROM Appointments a
    JOIN Doctors doc ON a.DoctorID = doc.DoctorID
    JOIN Departments d ON doc.DepartmentID = d.DepartmentID
    LEFT JOIN Billing b ON a.AppointmentID = b.AppointmentID
    GROUP BY d.DeptName
) AS dept_summary
WHERE dept_summary.AvgBill > 200
ORDER BY dept_summary.AvgBill DESC;
GO

-- Demo 2c: Inline Table-Valued Function (TVF)
IF OBJECT_ID('fn_PatientsByBloodGroup', 'IF') IS NOT NULL
    DROP FUNCTION fn_PatientsByBloodGroup;
GO

CREATE FUNCTION fn_PatientsByBloodGroup (@BloodGroup VARCHAR(5))
RETURNS TABLE
AS
RETURN (
    SELECT
        p.PatientID,
        p.FirstName + ' ' + p.LastName AS PatientName,
        p.DateOfBirth,
        p.Gender,
        p.BloodGroup,
        ins.ProviderName AS InsuranceProvider
    FROM Patients p
    LEFT JOIN Insurance ins ON p.InsuranceID = ins.InsuranceID
    WHERE p.BloodGroup = @BloodGroup
);
GO

-- Call the TVF
SELECT * FROM fn_PatientsByBloodGroup('A+');
GO
SELECT * FROM fn_PatientsByBloodGroup('O-');
GO

-- ============================================================
-- TSQL11 DEMO 3 [ADVANCED]
-- User Story: As a HR Manager, I want to explore recursive
-- relationships in staff data and combine multiple CTEs in
-- a single query to produce a comprehensive summary report
-- for management.
-- ============================================================

-- Demo 3a: Recursive CTE - Doctor seniority hierarchy within departments
-- (Uses YearsExperience to simulate a ranking chain)
WITH DoctorHierarchy AS (
    -- Anchor: most senior doctor per department
    SELECT
        doc.DoctorID,
        doc.FirstName + ' ' + doc.LastName AS DoctorName,
        doc.DepartmentID,
        doc.YearsExperience,
        1 AS Level,
        CAST(doc.FirstName + ' ' + doc.LastName AS VARCHAR(500)) AS HierarchyPath
    FROM Doctors doc
    WHERE doc.YearsExperience = (
        SELECT MAX(d2.YearsExperience)
        FROM Doctors d2
        WHERE d2.DepartmentID = doc.DepartmentID
    )

    UNION ALL

    -- Recursive: next doctor in same department with fewer years
    SELECT
        doc2.DoctorID,
        doc2.FirstName + ' ' + doc2.LastName,
        doc2.DepartmentID,
        doc2.YearsExperience,
        dh.Level + 1,
        CAST(dh.HierarchyPath + ' > ' + doc2.FirstName + ' ' + doc2.LastName AS VARCHAR(500))
    FROM Doctors doc2
    JOIN DoctorHierarchy dh ON doc2.DepartmentID = dh.DepartmentID
                           AND doc2.YearsExperience < dh.YearsExperience
                           AND doc2.DoctorID <> dh.DoctorID
)
SELECT
    DoctorName,
    DepartmentID,
    YearsExperience,
    Level,
    HierarchyPath
FROM DoctorHierarchy
WHERE Level <= 3
ORDER BY DepartmentID, Level;
GO

-- Demo 3b: Multiple CTEs combined in one query
-- Report: Department summary with billing + lab test counts
WITH DeptBilling AS (
    SELECT
        d.DeptName,
        SUM(b.TotalAmount)  AS TotalRevenue,
        COUNT(b.BillID)     AS BillCount
    FROM Departments d
    JOIN Doctors doc ON d.DepartmentID = doc.DepartmentID
    JOIN Appointments a ON doc.DoctorID = a.DoctorID
    LEFT JOIN Billing b ON a.AppointmentID = b.AppointmentID
    GROUP BY d.DeptName
),
DeptLabTests AS (
    SELECT
        d.DeptName,
        COUNT(lr.LabResultID) AS LabTestCount
    FROM Departments d
    JOIN Doctors doc ON d.DepartmentID = doc.DepartmentID
    LEFT JOIN LabResults lr ON doc.DoctorID = lr.DoctorID
    GROUP BY d.DeptName
),
DeptDoctorCount AS (
    SELECT
        d.DeptName,
        COUNT(doc.DoctorID) AS DoctorCount
    FROM Departments d
    JOIN Doctors doc ON d.DepartmentID = doc.DepartmentID
    GROUP BY d.DeptName
)
SELECT
    db.DeptName,
    ISNULL(ddc.DoctorCount, 0)   AS DoctorCount,
    ISNULL(db.BillCount, 0)      AS TotalBills,
    ISNULL(db.TotalRevenue, 0)   AS TotalRevenue,
    ISNULL(dlt.LabTestCount, 0)  AS LabTestCount
FROM DeptBilling db
LEFT JOIN DeptLabTests dlt    ON db.DeptName = dlt.DeptName
LEFT JOIN DeptDoctorCount ddc ON db.DeptName = ddc.DeptName
ORDER BY TotalRevenue DESC;
GO
