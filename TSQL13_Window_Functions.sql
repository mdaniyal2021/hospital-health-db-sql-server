-- ============================================================
-- FILE: TSQL13_Window_Functions.sql
-- MODULE: TSQL13 - Window Ranking, Offset and Aggregate Functions
-- DATABASE: HealthDB
-- DEMOS: 3 Best Demos (Basic / Intermediate / Advanced)
-- ============================================================

USE HealthDB;
GO

-- ============================================================
-- TSQL13 DEMO 1 [BASIC]
-- User Story: As a Department Head, I want to rank doctors by
-- their number of completed appointments using ROW_NUMBER,
-- RANK, and DENSE_RANK so I can identify top performers
-- within each department.
-- ============================================================

-- Demo 1a: ROW_NUMBER, RANK, DENSE_RANK
SELECT
    doc.FirstName + ' ' + doc.LastName  AS DoctorName,
    d.DeptName,
    COUNT(a.AppointmentID)              AS AppointmentCount,
    ROW_NUMBER() OVER (
        PARTITION BY d.DeptName
        ORDER BY COUNT(a.AppointmentID) DESC
    ) AS RowNum,
    RANK() OVER (
        PARTITION BY d.DeptName
        ORDER BY COUNT(a.AppointmentID) DESC
    ) AS RankNum,
    DENSE_RANK() OVER (
        PARTITION BY d.DeptName
        ORDER BY COUNT(a.AppointmentID) DESC
    ) AS DenseRankNum
FROM Doctors doc
JOIN Departments d ON doc.DepartmentID = d.DepartmentID
LEFT JOIN Appointments a ON doc.DoctorID = a.DoctorID
GROUP BY doc.DoctorID, doc.FirstName, doc.LastName, d.DeptName
ORDER BY d.DeptName, AppointmentCount DESC;
GO

-- ============================================================
-- TSQL13 DEMO 2 [INTERMEDIATE]
-- User Story: As a Finance Analyst, I want to use NTILE to
-- group patients into billing quartiles, and use LAG/LEAD
-- to compare each appointment's billing against the previous
-- and next appointment for trend analysis.
-- ============================================================

-- Demo 2a: NTILE - divide patients into 4 billing bands
SELECT
    p.FirstName + ' ' + p.LastName AS PatientName,
    SUM(b.TotalAmount)             AS TotalBilled,
    NTILE(4) OVER (
        ORDER BY SUM(b.TotalAmount) DESC
    ) AS BillingQuartile
FROM Patients p
JOIN Appointments a ON p.PatientID = a.PatientID
JOIN Billing b ON a.AppointmentID = b.AppointmentID
GROUP BY p.PatientID, p.FirstName, p.LastName
ORDER BY TotalBilled DESC;
GO

-- Demo 2b: LAG and LEAD - compare billing amounts sequentially
SELECT
    b.BillID,
    p.FirstName + ' ' + p.LastName AS PatientName,
    b.BillDate,
    b.TotalAmount                  AS CurrentBill,
    LAG(b.TotalAmount, 1, 0) OVER (
        ORDER BY b.BillDate
    )                              AS PreviousBill,
    LEAD(b.TotalAmount, 1, 0) OVER (
        ORDER BY b.BillDate
    )                              AS NextBill,
    b.TotalAmount - LAG(b.TotalAmount, 1, 0) OVER (
        ORDER BY b.BillDate
    )                              AS ChangeFromPrevious
FROM Billing b
JOIN Appointments a ON b.AppointmentID = a.AppointmentID
JOIN Patients p     ON a.PatientID = p.PatientID
ORDER BY b.BillDate;
GO

-- Demo 2c: OFFSET-FETCH for pagination (page 1 of results, 5 per page)
SELECT
    p.FirstName + ' ' + p.LastName AS PatientName,
    b.TotalAmount,
    b.PaymentStatus,
    b.BillDate
FROM Billing b
JOIN Appointments a ON b.AppointmentID = a.AppointmentID
JOIN Patients p     ON a.PatientID = p.PatientID
ORDER BY b.TotalAmount DESC
OFFSET 0 ROWS FETCH NEXT 5 ROWS ONLY;
GO

-- ============================================================
-- TSQL13 DEMO 3 [ADVANCED]
-- User Story: As a Data Analyst, I want running totals using
-- SUM OVER, department-level aggregates using PARTITION BY,
-- and FIRST_VALUE/LAST_VALUE per department to support
-- performance benchmarking reports.
-- ============================================================

-- Demo 3a: Running Total and Cumulative Average using OVER
SELECT
    b.BillDate,
    p.FirstName + ' ' + p.LastName  AS PatientName,
    b.TotalAmount,
    SUM(b.TotalAmount) OVER (
        ORDER BY b.BillDate
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS RunningTotal,
    AVG(b.TotalAmount) OVER (
        ORDER BY b.BillDate
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS CumulativeAvg
FROM Billing b
JOIN Appointments a ON b.AppointmentID = a.AppointmentID
JOIN Patients p     ON a.PatientID = p.PatientID
ORDER BY b.BillDate;
GO

-- Demo 3b: PARTITION BY with aggregate - compare each bill to dept average
SELECT
    d.DeptName,
    p.FirstName + ' ' + p.LastName  AS PatientName,
    b.TotalAmount,
    AVG(b.TotalAmount) OVER (
        PARTITION BY d.DeptName
    )                               AS DeptAvgBill,
    b.TotalAmount - AVG(b.TotalAmount) OVER (
        PARTITION BY d.DeptName
    )                               AS DiffFromDeptAvg,
    FIRST_VALUE(b.TotalAmount) OVER (
        PARTITION BY d.DeptName ORDER BY b.TotalAmount DESC
    )                               AS DeptHighestBill,
    LAST_VALUE(b.TotalAmount) OVER (
        PARTITION BY d.DeptName
        ORDER BY b.TotalAmount DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    )                               AS DeptLowestBill
FROM Billing b
JOIN Appointments a ON b.AppointmentID = a.AppointmentID
JOIN Patients p     ON a.PatientID = p.PatientID
JOIN Doctors doc    ON a.DoctorID = doc.DoctorID
JOIN Departments d  ON doc.DepartmentID = d.DepartmentID
ORDER BY d.DeptName, b.TotalAmount DESC;
GO
