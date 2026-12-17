-- ============================================================
-- FILE: TSQL15_Stored_Procedures.sql
-- MODULE: TSQL15 - Executing Stored Procedures
-- DATABASE: HealthDB
-- DEMOS: 3 Best Demos (Basic / Intermediate / Advanced)
-- ============================================================

USE HealthDB;
GO

-- ============================================================
-- TSQL15 DEMO 1 [BASIC]
-- User Story: As a Receptionist, I want a simple stored
-- procedure to get all appointments for a given date,
-- and another to look up a patient by their phone number.
-- ============================================================

-- Demo 1a: Simple Stored Procedure - no parameters
IF OBJECT_ID('sp_GetAllDepartments', 'P') IS NOT NULL DROP PROC sp_GetAllDepartments;
GO
CREATE PROCEDURE sp_GetAllDepartments
AS
BEGIN
    SELECT DepartmentID, DeptName, Location, Phone, HeadDoctorName
    FROM Departments
    ORDER BY DeptName;
END;
GO

EXEC sp_GetAllDepartments;
GO

-- Demo 1b: Stored Procedure with Input Parameter
IF OBJECT_ID('sp_GetAppointmentsByDate', 'P') IS NOT NULL DROP PROC sp_GetAppointmentsByDate;
GO
CREATE PROCEDURE sp_GetAppointmentsByDate
    @AppointmentDate DATE
AS
BEGIN
    SELECT
        a.AppointmentID,
        CONVERT(VARCHAR(10), a.AppointmentDate, 103) AS AppDate,
        p.FirstName + ' ' + p.LastName               AS PatientName,
        doc.FirstName + ' ' + doc.LastName           AS DoctorName,
        d.DeptName,
        a.Status,
        a.RoomNumber
    FROM Appointments a
    JOIN Patients p    ON a.PatientID = p.PatientID
    JOIN Doctors doc   ON a.DoctorID = doc.DoctorID
    JOIN Departments d ON doc.DepartmentID = d.DepartmentID
    WHERE CAST(a.AppointmentDate AS DATE) = @AppointmentDate
    ORDER BY a.AppointmentDate;
END;
GO

EXEC sp_GetAppointmentsByDate @AppointmentDate = '2024-01-10';
EXEC sp_GetAppointmentsByDate @AppointmentDate = '2024-02-05';
GO

-- ============================================================
-- TSQL15 DEMO 2 [INTERMEDIATE]
-- User Story: As a Finance Officer, I want a stored procedure
-- with an OUTPUT parameter to return total revenue for a
-- department, and another with OPTIONAL parameters so I can
-- filter billing reports flexibly.
-- ============================================================

-- Demo 2a: Output Parameter
IF OBJECT_ID('sp_GetDeptRevenue', 'P') IS NOT NULL DROP PROC sp_GetDeptRevenue;
GO
CREATE PROCEDURE sp_GetDeptRevenue
    @DeptName      VARCHAR(100),
    @TotalRevenue  DECIMAL(12,2) OUTPUT,
    @BillCount     INT           OUTPUT
AS
BEGIN
    SELECT
        @TotalRevenue = SUM(b.TotalAmount),
        @BillCount    = COUNT(b.BillID)
    FROM Billing b
    JOIN Appointments a ON b.AppointmentID = a.AppointmentID
    JOIN Doctors doc    ON a.DoctorID = doc.DoctorID
    JOIN Departments d  ON doc.DepartmentID = d.DepartmentID
    WHERE d.DeptName = @DeptName;

    IF @TotalRevenue IS NULL
    BEGIN
        SET @TotalRevenue = 0;
        SET @BillCount    = 0;
        PRINT 'No records found for department: ' + @DeptName;
    END
END;
GO

-- Test output parameter
DECLARE @Revenue DECIMAL(12,2), @Count INT;
EXEC sp_GetDeptRevenue
    @DeptName     = 'Cardiology',
    @TotalRevenue = @Revenue OUTPUT,
    @BillCount    = @Count   OUTPUT;
SELECT @Revenue AS CardiologyRevenue, @Count AS BillCount;
GO

-- Demo 2b: Optional Parameters with defaults
IF OBJECT_ID('sp_GetBillingReport', 'P') IS NOT NULL DROP PROC sp_GetBillingReport;
GO
CREATE PROCEDURE sp_GetBillingReport
    @PaymentStatus  VARCHAR(20)   = NULL,   -- optional filter
    @MinAmount      DECIMAL(10,2) = 0,      -- optional minimum
    @DeptName       VARCHAR(100)  = NULL    -- optional department
AS
BEGIN
    SELECT
        p.FirstName + ' ' + p.LastName AS PatientName,
        d.DeptName,
        b.TotalAmount,
        b.PaidAmount,
        b.PaymentStatus,
        b.BillDate
    FROM Billing b
    JOIN Appointments a ON b.AppointmentID = a.AppointmentID
    JOIN Patients p     ON a.PatientID = p.PatientID
    JOIN Doctors doc    ON a.DoctorID = doc.DoctorID
    JOIN Departments d  ON doc.DepartmentID = d.DepartmentID
    WHERE
        (@PaymentStatus IS NULL OR b.PaymentStatus = @PaymentStatus)
        AND b.TotalAmount >= @MinAmount
        AND (@DeptName IS NULL OR d.DeptName = @DeptName)
    ORDER BY b.TotalAmount DESC;
END;
GO

-- Test with no filters
EXEC sp_GetBillingReport;
GO
-- Test with payment status filter only
EXEC sp_GetBillingReport @PaymentStatus = 'Paid';
GO
-- Test with all optional params
EXEC sp_GetBillingReport @PaymentStatus = 'Paid', @MinAmount = 200, @DeptName = 'Cardiology';
GO

-- ============================================================
-- TSQL15 DEMO 3 [ADVANCED]
-- User Story: As a DBA, I want a stored procedure with
-- TRY...CATCH error handling that safely registers a new
-- patient and their appointment in one atomic operation,
-- rolling back if anything fails.
-- ============================================================

IF OBJECT_ID('sp_RegisterPatientAppointment', 'P') IS NOT NULL DROP PROC sp_RegisterPatientAppointment;
GO
CREATE PROCEDURE sp_RegisterPatientAppointment
    @FirstName       VARCHAR(50),
    @LastName        VARCHAR(50),
    @DateOfBirth     DATE,
    @Gender          VARCHAR(10),
    @Phone           VARCHAR(20),
    @DoctorID        INT,
    @AppointmentDate DATETIME,
    @Notes           VARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Step 1: Insert new patient
        INSERT INTO Patients (FirstName, LastName, DateOfBirth, Gender, Phone)
        VALUES (@FirstName, @LastName, @DateOfBirth, @Gender, @Phone);

        DECLARE @NewPatientID INT = SCOPE_IDENTITY();

        -- Step 2: Validate doctor exists
        IF NOT EXISTS (SELECT 1 FROM Doctors WHERE DoctorID = @DoctorID)
        BEGIN
            RAISERROR ('DoctorID %d does not exist in the system.', 16, 1, @DoctorID);
        END

        -- Step 3: Create the appointment
        INSERT INTO Appointments (PatientID, DoctorID, AppointmentDate, Status, Notes)
        VALUES (@NewPatientID, @DoctorID, @AppointmentDate, 'Scheduled', @Notes);

        DECLARE @NewAppointmentID INT = SCOPE_IDENTITY();

        COMMIT TRANSACTION;

        -- Return confirmation
        SELECT
            @NewPatientID    AS NewPatientID,
            @NewAppointmentID AS NewAppointmentID,
            'Registration successful' AS Message;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

        SELECT
            ERROR_NUMBER()    AS ErrorNumber,
            ERROR_MESSAGE()   AS ErrorMessage,
            ERROR_LINE()      AS ErrorLine,
            'Registration failed - transaction rolled back' AS Message;
    END CATCH;
END;
GO

-- Test: successful registration
EXEC sp_RegisterPatientAppointment
    @FirstName       = 'Test',
    @LastName        = 'Patient',
    @DateOfBirth     = '1990-05-15',
    @Gender          = 'Male',
    @Phone           = '07999-999001',
    @DoctorID        = 1,
    @AppointmentDate = '2024-04-01 10:00',
    @Notes           = 'New patient - general check-up';
GO

-- Test: error case - invalid DoctorID
EXEC sp_RegisterPatientAppointment
    @FirstName       = 'Test',
    @LastName        = 'Patient2',
    @DateOfBirth     = '1985-03-20',
    @Gender          = 'Female',
    @Phone           = '07999-999002',
    @DoctorID        = 9999,       -- invalid doctor
    @AppointmentDate = '2024-04-02 11:00';
GO

-- Cleanup test records
DELETE FROM Patients WHERE Phone LIKE '07999-999%';
GO
