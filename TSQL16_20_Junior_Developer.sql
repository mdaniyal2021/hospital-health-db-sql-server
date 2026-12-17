-- ============================================================
-- FILE: TSQL16_20_Junior_Developer.sql
-- MODULES: TSQL16 (T-SQL Programming), TSQL17 (Error Handling),
--          TSQL18 (Transactions), TSQL19 (Security),
--          TSQL20 (Triggers)
-- DATABASE: HealthDB
-- ============================================================

USE HealthDB;
GO

-- ============================================================
--  ████████╗███████╗ ██████╗ ██╗     ïĪ¬  16
-- ============================================================

-- TSQL16 DEMO 1: Aggregating data with GROUP BY inside a Stored Procedure
-- User Story: As a Sales Analyst, I need summarised revenue by department
-- with parameter-based filtering and validation.

IF OBJECT_ID('sp_DeptRevenueSummary', 'P') IS NOT NULL DROP PROC sp_DeptRevenueSummary;
GO
CREATE PROCEDURE sp_DeptRevenueSummary
    @DeptID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Validate if DeptID provided
    IF @DeptID IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM Departments WHERE DepartmentID = @DeptID
    )
    BEGIN
        RAISERROR('Invalid DepartmentID: %d. Please provide a valid ID.', 16, 1, @DeptID);
        RETURN;
    END

    SELECT
        d.DeptName,
        COUNT(DISTINCT a.PatientID)   AS UniquePatients,
        COUNT(a.AppointmentID)        AS TotalAppointments,
        SUM(b.TotalAmount)            AS TotalRevenue,
        AVG(b.TotalAmount)            AS AvgBillAmount
    FROM Departments d
    JOIN Doctors doc    ON d.DepartmentID = doc.DepartmentID
    JOIN Appointments a ON doc.DoctorID = a.DoctorID
    LEFT JOIN Billing b ON a.AppointmentID = b.AppointmentID
    WHERE @DeptID IS NULL OR d.DepartmentID = @DeptID
    GROUP BY d.DeptName
    ORDER BY TotalRevenue DESC;
END;
GO
EXEC sp_DeptRevenueSummary;
EXEC sp_DeptRevenueSummary @DeptID = 1;
EXEC sp_DeptRevenueSummary @DeptID = 9999; -- triggers error
GO

-- TSQL16 DEMO 2: Inline TVF for monthly appointment counts
IF OBJECT_ID('fn_MonthlyAppointments', 'IF') IS NOT NULL DROP FUNCTION fn_MonthlyAppointments;
GO
CREATE FUNCTION fn_MonthlyAppointments (@Year INT, @Month INT)
RETURNS TABLE
AS
RETURN (
    SELECT
        doc.FirstName + ' ' + doc.LastName AS DoctorName,
        d.DeptName,
        COUNT(a.AppointmentID)             AS AppointmentCount,
        SUM(b.TotalAmount)                 AS MonthlyRevenue
    FROM Appointments a
    JOIN Doctors doc    ON a.DoctorID = doc.DoctorID
    JOIN Departments d  ON doc.DepartmentID = d.DepartmentID
    LEFT JOIN Billing b ON a.AppointmentID = b.AppointmentID
    WHERE YEAR(a.AppointmentDate) = @Year
      AND MONTH(a.AppointmentDate) = @Month
    GROUP BY doc.DoctorID, doc.FirstName, doc.LastName, d.DeptName
);
GO
SELECT * FROM fn_MonthlyAppointments(2024, 1) ORDER BY AppointmentCount DESC;
GO

-- TSQL16 DEMO 3: Control-of-flow with window functions
IF OBJECT_ID('sp_PatientBillingRank', 'P') IS NOT NULL DROP PROC sp_PatientBillingRank;
GO
CREATE PROCEDURE sp_PatientBillingRank
    @PatientID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Patients WHERE PatientID = @PatientID)
    BEGIN
        PRINT 'Patient not found.';
        RETURN;
    END

    DECLARE @Count INT;
    SELECT @Count = COUNT(*) FROM Appointments WHERE PatientID = @PatientID;

    IF @Count = 0
        PRINT 'No appointments found for this patient.';
    ELSE
    BEGIN
        SELECT
            p.FirstName + ' ' + p.LastName AS PatientName,
            b.BillDate,
            b.TotalAmount,
            SUM(b.TotalAmount) OVER (
                PARTITION BY a.PatientID
                ORDER BY b.BillDate
            ) AS CumulativeSpend,
            RANK() OVER (ORDER BY b.TotalAmount DESC) AS BillRank
        FROM Billing b
        JOIN Appointments a ON b.AppointmentID = a.AppointmentID
        JOIN Patients p     ON a.PatientID = p.PatientID
        WHERE a.PatientID = @PatientID
        ORDER BY b.BillDate;
    END
END;
GO
EXEC sp_PatientBillingRank @PatientID = 1;
GO

-- TSQL16 DEMO 4: PIVOT inside Stored Procedure
IF OBJECT_ID('sp_DeptMonthlyPivot', 'P') IS NOT NULL DROP PROC sp_DeptMonthlyPivot;
GO
CREATE PROCEDURE sp_DeptMonthlyPivot
    @Year INT = 2024
AS
BEGIN
    SELECT DeptName,
        ISNULL([1], 0) AS Jan, ISNULL([2], 0) AS Feb,
        ISNULL([3], 0) AS Mar, ISNULL([4], 0) AS Apr
    FROM (
        SELECT
            d.DeptName,
            MONTH(a.AppointmentDate) AS ApptMonth,
            a.AppointmentID
        FROM Appointments a
        JOIN Doctors doc   ON a.DoctorID = doc.DoctorID
        JOIN Departments d ON doc.DepartmentID = d.DepartmentID
        WHERE YEAR(a.AppointmentDate) = @Year
    ) AS src
    PIVOT (COUNT(AppointmentID) FOR ApptMonth IN ([1],[2],[3],[4])) AS pvt
    ORDER BY DeptName;
END;
GO
EXEC sp_DeptMonthlyPivot @Year = 2024;
GO

-- ============================================================
-- TSQL17 - ERROR HANDLING
-- ============================================================

-- TSQL17 DEMO 1: Basic TRY...CATCH
BEGIN TRY
    INSERT INTO Patients (FirstName, LastName, DateOfBirth, Gender, Phone)
    VALUES ('Test', 'ErrorUser', '1990-01-01', 'Male', NULL); -- Phone is NOT NULL
END TRY
BEGIN CATCH
    PRINT 'Error caught in CATCH block:';
    PRINT 'Message: ' + ERROR_MESSAGE();
    PRINT 'Number: '  + CAST(ERROR_NUMBER() AS VARCHAR);
    PRINT 'Line: '    + CAST(ERROR_LINE() AS VARCHAR);
END CATCH;
GO

-- TSQL17 DEMO 2: THROW statement to re-throw
BEGIN TRY
    DECLARE @x INT = 0;
    DECLARE @y INT = 10 / @x;  -- divide by zero intentional
END TRY
BEGIN CATCH
    PRINT 'Caught error - re-throwing with THROW:';
    THROW;
END CATCH;
GO

-- TSQL17 DEMO 3: RAISERROR with custom message inside transaction
IF OBJECT_ID('sp_AddMedication', 'P') IS NOT NULL DROP PROC sp_AddMedication;
GO
CREATE PROCEDURE sp_AddMedication
    @MedName    VARCHAR(100),
    @UnitPrice  DECIMAL(8,2)
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;

        IF @UnitPrice < 0
            RAISERROR('Unit price cannot be negative. Provided: %f', 16, 1, @UnitPrice);

        INSERT INTO Medications (MedName, Dosage, Category, Manufacturer, UnitPrice)
        VALUES (@MedName, 'N/A', 'General', 'Unknown', @UnitPrice);

        COMMIT TRANSACTION;
        PRINT 'Medication added: ' + @MedName;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        PRINT 'Error: ' + ERROR_MESSAGE();
    END CATCH;
END;
GO
EXEC sp_AddMedication @MedName = 'TestMed', @UnitPrice = -5.00;  -- triggers error
EXEC sp_AddMedication @MedName = 'ValidMed', @UnitPrice = 12.50;  -- succeeds
DELETE FROM Medications WHERE MedName = 'ValidMed'; -- cleanup
GO

-- ============================================================
-- TSQL18 - TRANSACTIONS
-- ============================================================

-- TSQL18 DEMO 1: Basic BEGIN/COMMIT/ROLLBACK
BEGIN TRY
    BEGIN TRANSACTION;

    UPDATE Billing SET PaidAmount = TotalAmount WHERE BillID = 8;
    UPDATE Billing SET PaymentStatus = 'Paid' WHERE BillID = 8;

    COMMIT TRANSACTION;
    PRINT 'Transaction committed successfully.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'Transaction rolled back: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Verify change
SELECT BillID, TotalAmount, PaidAmount, PaymentStatus FROM Billing WHERE BillID = 8;
GO

-- TSQL18 DEMO 2: Savepoints for partial rollback
BEGIN TRANSACTION;

    -- Step 1: Update patient phone
    UPDATE Patients SET Phone = '07700-UPDATED' WHERE PatientID = 1;
    SAVE TRANSACTION SavePoint1;
    PRINT 'SavePoint1 set after patient update.';

    -- Step 2: Intentional bad billing update
    UPDATE Billing SET TotalAmount = -999 WHERE BillID = 1;  -- invalid negative
    PRINT 'Billing updated (invalid - will rollback to SavePoint1).';

    -- Detect invalid and rollback to savepoint
    IF EXISTS (SELECT 1 FROM Billing WHERE TotalAmount < 0)
    BEGIN
        ROLLBACK TRANSACTION SavePoint1;
        PRINT 'Rolled back to SavePoint1. Patient update preserved.';
    END

COMMIT TRANSACTION;
PRINT 'Transaction committed with partial rollback.';
GO

-- TSQL18 DEMO 3: Transaction in Stored Procedure
IF OBJECT_ID('sp_TransferPatient', 'P') IS NOT NULL DROP PROC sp_TransferPatient;
GO
CREATE PROCEDURE sp_TransferPatient
    @PatientID    INT,
    @NewDoctorID  INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM Patients WHERE PatientID = @PatientID)
            RAISERROR('Patient %d not found.', 16, 1, @PatientID);

        IF NOT EXISTS (SELECT 1 FROM Doctors WHERE DoctorID = @NewDoctorID)
            RAISERROR('Doctor %d not found.', 16, 1, @NewDoctorID);

        -- Update all scheduled appointments to new doctor
        UPDATE Appointments
        SET DoctorID = @NewDoctorID
        WHERE PatientID = @PatientID AND Status = 'Scheduled';

        DECLARE @Updated INT = @@ROWCOUNT;

        COMMIT TRANSACTION;
        SELECT @Updated AS AppointmentsTransferred, 'Transfer successful' AS Status;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT ERROR_MESSAGE() AS ErrorMessage, 'Transfer failed' AS Status;
    END CATCH;
END;
GO
EXEC sp_TransferPatient @PatientID = 25, @NewDoctorID = 4;
GO

-- ============================================================
-- TSQL19 - SECURITY
-- ============================================================

-- TSQL19 DEMO 1: Role-Based Access Control
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'NurseRole')
    CREATE ROLE NurseRole;
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'DoctorRole')
    CREATE ROLE DoctorRole;
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'AdminRole')
    CREATE ROLE AdminRole;
GO

GRANT SELECT ON Patients TO NurseRole;
GRANT SELECT ON Appointments TO NurseRole;
GRANT SELECT, INSERT, UPDATE ON Prescriptions TO DoctorRole;
GRANT SELECT, INSERT, UPDATE ON LabResults TO DoctorRole;
GRANT CONTROL ON DATABASE::HealthDB TO AdminRole;
GO

-- Verify role permissions
SELECT
    dp.name AS RoleName,
    perm.permission_name,
    obj.name AS ObjectName
FROM sys.database_permissions perm
JOIN sys.database_principals dp ON perm.grantee_principal_id = dp.principal_id
JOIN sys.objects obj ON perm.major_id = obj.object_id
WHERE dp.name IN ('NurseRole','DoctorRole')
ORDER BY dp.name, obj.name;
GO

-- TSQL19 DEMO 2: Data Encryption (symmetric key)
IF NOT EXISTS (SELECT * FROM sys.symmetric_keys WHERE name = 'HealthDBSymKey')
BEGIN
    IF NOT EXISTS (SELECT * FROM sys.certificates WHERE name = 'HealthDBCert')
        CREATE CERTIFICATE HealthDBCert WITH SUBJECT = 'HealthDB Data Encryption';

    CREATE SYMMETRIC KEY HealthDBSymKey
    WITH ALGORITHM = AES_256
    ENCRYPTION BY CERTIFICATE HealthDBCert;
END;
GO

-- Add encrypted column for demo
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('Patients') AND name = 'EncryptedPhone')
    ALTER TABLE Patients ADD EncryptedPhone VARBINARY(256);
GO

-- Encrypt a sample phone number
OPEN SYMMETRIC KEY HealthDBSymKey DECRYPTION BY CERTIFICATE HealthDBCert;
UPDATE Patients
SET EncryptedPhone = ENCRYPTBYKEY(KEY_GUID('HealthDBSymKey'), Phone)
WHERE PatientID = 1;
CLOSE SYMMETRIC KEY HealthDBSymKey;
GO

-- Decrypt to verify
OPEN SYMMETRIC KEY HealthDBSymKey DECRYPTION BY CERTIFICATE HealthDBCert;
SELECT
    PatientID,
    FirstName + ' ' + LastName AS PatientName,
    Phone AS OriginalPhone,
    CAST(DECRYPTBYKEY(EncryptedPhone) AS VARCHAR(20)) AS DecryptedPhone
FROM Patients
WHERE PatientID = 1;
CLOSE SYMMETRIC KEY HealthDBSymKey;
GO

-- TSQL19 DEMO 3: Dynamic Data Masking
ALTER TABLE Patients ALTER COLUMN Email
    ADD MASKED WITH (FUNCTION = 'email()');
GO
ALTER TABLE Patients ALTER COLUMN Phone
    ADD MASKED WITH (FUNCTION = 'partial(2,"XXXX",2)');
GO

-- Verify masking definitions
SELECT
    c.name AS ColumnName,
    c.masking_function AS MaskingRule
FROM sys.masked_columns c
JOIN sys.tables t ON c.object_id = t.object_id
WHERE t.name = 'Patients';
GO

-- ============================================================
-- TSQL20 - TRIGGERS
-- ============================================================

-- TSQL20 DEMO 1: INSTEAD OF Trigger
-- Intercept INSERT on Appointments - reject past-dated appointments
IF OBJECT_ID('tr_ValidateAppointmentDate', 'TR') IS NOT NULL
    DROP TRIGGER tr_ValidateAppointmentDate;
GO

CREATE TRIGGER tr_ValidateAppointmentDate
ON Appointments
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Check for past-dated appointments
    IF EXISTS (
        SELECT 1 FROM inserted
        WHERE AppointmentDate < GETDATE()
    )
    BEGIN
        RAISERROR('Cannot book an appointment in the past.', 16, 1);
        RETURN;
    END

    -- If valid, perform the actual insert
    INSERT INTO Appointments (PatientID, DoctorID, AppointmentDate, Status, Notes, RoomNumber)
    SELECT PatientID, DoctorID, AppointmentDate, Status, Notes, RoomNumber
    FROM inserted;

    PRINT 'Appointment successfully validated and inserted.';
END;
GO

-- Test trigger: try a past date
INSERT INTO Appointments (PatientID, DoctorID, AppointmentDate, Status)
VALUES (1, 1, '2020-01-01 09:00', 'Scheduled');  -- should fail
GO

-- Test trigger: valid future appointment
INSERT INTO Appointments (PatientID, DoctorID, AppointmentDate, Status)
VALUES (1, 1, '2025-12-01 10:00', 'Scheduled');  -- should succeed
GO

-- TSQL20 DEMO 2: DML Trigger for Audit Logging
-- Create audit table
IF OBJECT_ID('AuditLog_Billing', 'U') IS NOT NULL
    DROP TABLE AuditLog_Billing;
GO

CREATE TABLE AuditLog_Billing (
    AuditID       INT IDENTITY(1,1) PRIMARY KEY,
    ActionType    VARCHAR(10)  NOT NULL,
    BillID        INT,
    OldAmount     DECIMAL(10,2),
    NewAmount     DECIMAL(10,2),
    OldStatus     VARCHAR(20),
    NewStatus     VARCHAR(20),
    ChangedBy     VARCHAR(100) DEFAULT SYSTEM_USER,
    ChangeDate    DATETIME     DEFAULT GETDATE()
);
GO

-- Create DML Audit Trigger
IF OBJECT_ID('tr_AuditBilling', 'TR') IS NOT NULL
    DROP TRIGGER tr_AuditBilling;
GO

CREATE TRIGGER tr_AuditBilling
ON Billing
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- Log INSERTs
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO AuditLog_Billing (ActionType, BillID, NewAmount, NewStatus)
        SELECT 'INSERT', BillID, TotalAmount, PaymentStatus
        FROM inserted;
    END

    -- Log UPDATEs
    ELSE IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO AuditLog_Billing (ActionType, BillID, OldAmount, NewAmount, OldStatus, NewStatus)
        SELECT 'UPDATE', i.BillID, d.TotalAmount, i.TotalAmount, d.PaymentStatus, i.PaymentStatus
        FROM inserted i
        JOIN deleted d ON i.BillID = d.BillID;
    END

    -- Log DELETEs
    ELSE IF NOT EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO AuditLog_Billing (ActionType, BillID, OldAmount, OldStatus)
        SELECT 'DELETE', BillID, TotalAmount, PaymentStatus
        FROM deleted;
    END
END;
GO

-- Test the audit trigger: UPDATE a bill
UPDATE Billing SET PaymentStatus = 'Paid', PaidAmount = TotalAmount WHERE BillID = 14;
GO

-- View the audit log
SELECT * FROM AuditLog_Billing ORDER BY ChangeDate DESC;
GO

PRINT 'TSQL16-20 Junior Developer Portfolio complete.';
GO
