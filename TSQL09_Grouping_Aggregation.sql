-- ============================================================
-- FILE: TSQL09_Grouping_Aggregation.sql
-- MODULE: TSQL09 - Grouping and Aggregating Data
-- DATABASE: HealthDB
-- DEMOS: 3 Best Demos (Basic / Intermediate / Advanced)
-- ============================================================

USE HealthDB;
GO

-- ============================================================
-- TSQL09 DEMO 1 [BASIC]
-- User Story: As a Hospital Manager, I want to see the total
-- number of appointments and patients per department so that
-- I can allocate resources effectively.
-- ============================================================

-- Demo 1a: COUNT appointments per department
SELECT
    d.DeptName                      AS Department,
    COUNT(a.AppointmentID)          AS TotalAppointments
FROM Appointments a
JOIN Doctors doc ON a.DoctorID = doc.DoctorID
JOIN Departments d ON doc.DepartmentID = d.DepartmentID
GROUP BY d.DeptName
ORDER BY TotalAppointments DESC;
GO

-- Demo 1b: SUM, AVG, MIN, MAX billing per department
SELECT
    d.DeptName                      AS Department,
    COUNT(b.BillID)                 AS TotalBills,
    SUM(b.TotalAmount)              AS TotalRevenue,
    AVG(b.TotalAmount)              AS AvgBillAmount,
    MIN(b.TotalAmount)              AS MinBill,
    MAX(b.TotalAmount)              AS MaxBill
FROM Billing b
JOIN Appointments a  ON b.AppointmentID = a.AppointmentID
JOIN Doctors doc     ON a.DoctorID = doc.DoctorID
JOIN Departments d   ON doc.DepartmentID = d.DepartmentID
GROUP BY d.DeptName
ORDER BY TotalRevenue DESC;
GO

-- ============================================================
-- TSQL09 DEMO 2 [INTERMEDIATE]
-- User Story: As a Finance Officer, I want to filter departments
-- where total revenue exceeds £500 and also group by payment
-- status to identify revenue collection patterns.
-- ============================================================

-- Demo 2a: HAVING clause - departments with revenue > £500
SELECT
    d.DeptName                      AS Department,
    COUNT(b.BillID)                 AS TotalBills,
    SUM(b.TotalAmount)              AS TotalRevenue
FROM Billing b
JOIN Appointments a  ON b.AppointmentID = a.AppointmentID
JOIN Doctors doc     ON a.DoctorID = doc.DoctorID
JOIN Departments d   ON doc.DepartmentID = d.DepartmentID
GROUP BY d.DeptName
HAVING SUM(b.TotalAmount) > 500
ORDER BY TotalRevenue DESC;
GO

-- Demo 2b: GROUP BY multiple columns - Department + PaymentStatus
SELECT
    d.DeptName                      AS Department,
    b.PaymentStatus,
    COUNT(b.BillID)                 AS BillCount,
    SUM(b.TotalAmount)              AS TotalCharged,
    SUM(b.PaidAmount)               AS TotalCollected,
    SUM(b.TotalAmount - b.PaidAmount) AS OutstandingBalance
FROM Billing b
JOIN Appointments a  ON b.AppointmentID = a.AppointmentID
JOIN Doctors doc     ON a.DoctorID = doc.DoctorID
JOIN Departments d   ON doc.DepartmentID = d.DepartmentID
GROUP BY d.DeptName, b.PaymentStatus
ORDER BY d.DeptName, b.PaymentStatus;
GO

-- ============================================================
-- TSQL09 DEMO 3 [ADVANCED]
-- User Story: As a Data Analyst, I want multidimensional revenue
-- subtotals by Department and Payment Status using ROLLUP,
-- and full cross-tab totals using CUBE, so I can produce
-- comprehensive financial reports.
-- ============================================================

-- Demo 3a: ROLLUP - subtotals per department then grand total
SELECT
    ISNULL(d.DeptName, '** ALL DEPARTMENTS **') AS Department,
    ISNULL(b.PaymentStatus, '** ALL STATUSES **') AS PaymentStatus,
    COUNT(b.BillID)                              AS BillCount,
    SUM(b.TotalAmount)                           AS TotalAmount
FROM Billing b
JOIN Appointments a  ON b.AppointmentID = a.AppointmentID
JOIN Doctors doc     ON a.DoctorID = doc.DoctorID
JOIN Departments d   ON doc.DepartmentID = d.DepartmentID
GROUP BY ROLLUP(d.DeptName, b.PaymentStatus)
ORDER BY d.DeptName, b.PaymentStatus;
GO

-- Demo 3b: CUBE - all possible combinations of groupings
SELECT
    ISNULL(d.DeptName, '** ALL **')     AS Department,
    ISNULL(b.PaymentStatus, '** ALL **') AS PaymentStatus,
    SUM(b.TotalAmount)                   AS TotalAmount,
    GROUPING(d.DeptName)                 AS IsGroupedDept,
    GROUPING(b.PaymentStatus)            AS IsGroupedStatus
FROM Billing b
JOIN Appointments a  ON b.AppointmentID = a.AppointmentID
JOIN Doctors doc     ON a.DoctorID = doc.DoctorID
JOIN Departments d   ON doc.DepartmentID = d.DepartmentID
GROUP BY CUBE(d.DeptName, b.PaymentStatus)
ORDER BY IsGroupedDept DESC, IsGroupedStatus DESC;
GO
