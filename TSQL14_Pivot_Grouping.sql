-- ============================================================
-- FILE: TSQL14_Pivot_Grouping.sql
-- MODULE: TSQL14 - Pivoting and Grouping Sets
-- DATABASE: HealthDB
-- DEMOS: 3 Best Demos (Basic / Intermediate / Advanced)
-- ============================================================

USE HealthDB;
GO

-- ============================================================
-- TSQL14 DEMO 1 [BASIC]
-- User Story: As a Finance Manager, I want to pivot appointment
-- counts by payment status (Paid, Pending, Overdue, Partial)
-- as columns per department so I can view a cross-tab report
-- at a glance. I also want to reverse it using UNPIVOT.
-- ============================================================

-- Demo 1a: PIVOT - appointments by payment status per department
SELECT
    DeptName,
    ISNULL([Paid], 0)    AS Paid,
    ISNULL([Pending], 0) AS Pending,
    ISNULL([Partial], 0) AS Partial,
    ISNULL([Overdue], 0) AS Overdue
FROM (
    SELECT
        d.DeptName,
        b.PaymentStatus,
        b.BillID
    FROM Billing b
    JOIN Appointments a ON b.AppointmentID = a.AppointmentID
    JOIN Doctors doc    ON a.DoctorID = doc.DoctorID
    JOIN Departments d  ON doc.DepartmentID = d.DepartmentID
) AS SourceData
PIVOT (
    COUNT(BillID)
    FOR PaymentStatus IN ([Paid],[Pending],[Partial],[Overdue])
) AS PivotResult
ORDER BY DeptName;
GO

-- Demo 1b: UNPIVOT - reverse the pivot to get rows back
SELECT DeptName, PaymentStatus, BillCount
FROM (
    SELECT
        DeptName,
        ISNULL([Paid], 0)    AS Paid,
        ISNULL([Pending], 0) AS Pending,
        ISNULL([Partial], 0) AS Partial,
        ISNULL([Overdue], 0) AS Overdue
    FROM (
        SELECT d.DeptName, b.PaymentStatus, b.BillID
        FROM Billing b
        JOIN Appointments a ON b.AppointmentID = a.AppointmentID
        JOIN Doctors doc    ON a.DoctorID = doc.DoctorID
        JOIN Departments d  ON doc.DepartmentID = d.DepartmentID
    ) AS SourceData
    PIVOT (
        COUNT(BillID)
        FOR PaymentStatus IN ([Paid],[Pending],[Partial],[Overdue])
    ) AS PivotResult
) AS PivotedData
UNPIVOT (
    BillCount FOR PaymentStatus IN ([Paid],[Pending],[Partial],[Overdue])
) AS UnpivotResult
ORDER BY DeptName, PaymentStatus;
GO

-- ============================================================
-- TSQL14 DEMO 2 [INTERMEDIATE]
-- User Story: As a Data Analyst, I want to use GROUPING SETS
-- to produce aggregated revenue reports at multiple levels
-- simultaneously - by Department, by PaymentStatus, and
-- combined - without running separate GROUP BY queries.
-- ============================================================

-- Demo 2a: GROUPING SETS
SELECT
    ISNULL(d.DeptName, '(All Departments)') AS Department,
    ISNULL(b.PaymentStatus, '(All Statuses)') AS PaymentStatus,
    COUNT(b.BillID)                           AS BillCount,
    SUM(b.TotalAmount)                        AS TotalAmount,
    SUM(b.PaidAmount)                         AS CollectedAmount
FROM Billing b
JOIN Appointments a ON b.AppointmentID = a.AppointmentID
JOIN Doctors doc    ON a.DoctorID = doc.DoctorID
JOIN Departments d  ON doc.DepartmentID = d.DepartmentID
GROUP BY GROUPING SETS (
    (d.DeptName, b.PaymentStatus),  -- grouped by both
    (d.DeptName),                   -- subtotal by dept only
    (b.PaymentStatus),              -- subtotal by status only
    ()                              -- grand total
)
ORDER BY
    GROUPING(d.DeptName),
    GROUPING(b.PaymentStatus),
    d.DeptName,
    b.PaymentStatus;
GO

-- Demo 2b: Handling NULLs in PIVOT - use ISNULL to clean result
SELECT
    DeptName,
    ISNULL([A+], 0)  AS [A_Pos],
    ISNULL([O+], 0)  AS [O_Pos],
    ISNULL([B+], 0)  AS [B_Pos],
    ISNULL([O-], 0)  AS [O_Neg],
    ISNULL([AB+], 0) AS [AB_Pos]
FROM (
    SELECT
        d.DeptName,
        p.BloodGroup,
        a.AppointmentID
    FROM Appointments a
    JOIN Patients p    ON a.PatientID = p.PatientID
    JOIN Doctors doc   ON a.DoctorID = doc.DoctorID
    JOIN Departments d ON doc.DepartmentID = d.DepartmentID
    WHERE p.BloodGroup IS NOT NULL
) AS src
PIVOT (
    COUNT(AppointmentID)
    FOR BloodGroup IN ([A+],[O+],[B+],[O-],[AB+])
) AS pvt
ORDER BY DeptName;
GO

-- ============================================================
-- TSQL14 DEMO 3 [ADVANCED]
-- User Story: As a Business Intelligence Developer, I want to
-- combine GROUPING SETS, ROLLUP, and CUBE in one advanced
-- report to provide executives with complete multidimensional
-- analysis of hospital billing trends.
-- ============================================================

-- Demo 3a: ROLLUP for hierarchical subtotals
SELECT
    ISNULL(d.DeptName, 'GRAND TOTAL')          AS Department,
    ISNULL(doc.FirstName + ' ' + doc.LastName, 'DEPT TOTAL') AS Doctor,
    SUM(b.TotalAmount)                          AS Revenue,
    COUNT(b.BillID)                             AS Bills,
    GROUPING(d.DeptName)                        AS IsGrandTotal,
    GROUPING(doc.FirstName + ' ' + doc.LastName) AS IsDeptSubtotal
FROM Billing b
JOIN Appointments a ON b.AppointmentID = a.AppointmentID
JOIN Doctors doc    ON a.DoctorID = doc.DoctorID
JOIN Departments d  ON doc.DepartmentID = d.DepartmentID
GROUP BY ROLLUP(d.DeptName, doc.FirstName + ' ' + doc.LastName)
ORDER BY IsGrandTotal, IsDeptSubtotal, d.DeptName, Revenue DESC;
GO

-- Demo 3b: CUBE for full cross-dimensional analysis
SELECT
    ISNULL(d.DeptName, '** ALL **')           AS Department,
    ISNULL(b.PaymentStatus, '** ALL **')       AS PaymentStatus,
    COUNT(b.BillID)                            AS TotalBills,
    SUM(b.TotalAmount)                         AS TotalCharged,
    SUM(b.PaidAmount)                          AS TotalPaid,
    SUM(b.TotalAmount - b.PaidAmount)          AS OutstandingBalance
FROM Billing b
JOIN Appointments a ON b.AppointmentID = a.AppointmentID
JOIN Doctors doc    ON a.DoctorID = doc.DoctorID
JOIN Departments d  ON doc.DepartmentID = d.DepartmentID
GROUP BY CUBE(d.DeptName, b.PaymentStatus)
ORDER BY
    GROUPING(d.DeptName) DESC,
    GROUPING(b.PaymentStatus) DESC,
    d.DeptName;
GO
