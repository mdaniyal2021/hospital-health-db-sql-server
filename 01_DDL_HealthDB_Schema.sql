-- ============================================================
-- FILE: 01_DDL_HealthDB_Schema.sql
-- PROJECT: Hospital Health Management System
-- DESCRIPTION: Creates all 12 tables with PK, FK, UNIQUE, CHECK
--              constraints. Normalised to 3NF.
--              Run this FIRST before any other script.
-- ============================================================

-- Drop database if exists and recreate
IF EXISTS (SELECT name FROM sys.databases WHERE name = 'HealthDB')
    DROP DATABASE HealthDB;
GO

CREATE DATABASE HealthDB;
GO

USE HealthDB;
GO

-- ============================================================
-- TABLE 1: Insurance
-- ============================================================
CREATE TABLE Insurance (
    InsuranceID     INT IDENTITY(1,1) PRIMARY KEY,
    ProviderName    VARCHAR(100) NOT NULL,
    PolicyNumber    VARCHAR(50)  NOT NULL UNIQUE,
    ExpiryDate      DATE         NOT NULL,
    CoverageAmount  DECIMAL(10,2) NOT NULL CHECK (CoverageAmount > 0),
    ContactPhone    VARCHAR(20)
);
GO

-- ============================================================
-- TABLE 2: Departments
-- ============================================================
CREATE TABLE Departments (
    DepartmentID    INT IDENTITY(1,1) PRIMARY KEY,
    DeptName        VARCHAR(100) NOT NULL UNIQUE,
    Location        VARCHAR(100) NOT NULL,
    Phone           VARCHAR(20),
    HeadDoctorName  VARCHAR(100)
);
GO

-- ============================================================
-- TABLE 3: Patients
-- ============================================================
CREATE TABLE Patients (
    PatientID       INT IDENTITY(1,1) PRIMARY KEY,
    FirstName       VARCHAR(50)  NOT NULL,
    LastName        VARCHAR(50)  NOT NULL,
    DateOfBirth     DATE         NOT NULL CHECK (DateOfBirth < GETDATE()),
    Gender          VARCHAR(10)  NOT NULL CHECK (Gender IN ('Male','Female','Other')),
    Phone           VARCHAR(20)  NOT NULL UNIQUE,
    Email           VARCHAR(100),
    Address         VARCHAR(200),
    BloodGroup      VARCHAR(5),
    InsuranceID     INT          REFERENCES Insurance(InsuranceID)
);
GO

-- ============================================================
-- TABLE 4: Doctors
-- ============================================================
CREATE TABLE Doctors (
    DoctorID        INT IDENTITY(1,1) PRIMARY KEY,
    FirstName       VARCHAR(50)  NOT NULL,
    LastName        VARCHAR(50)  NOT NULL,
    DepartmentID    INT          NOT NULL REFERENCES Departments(DepartmentID),
    LicenseNumber   VARCHAR(50)  NOT NULL UNIQUE,
    Phone           VARCHAR(20),
    Email           VARCHAR(100),
    Specialization  VARCHAR(100),
    YearsExperience INT          CHECK (YearsExperience >= 0)
);
GO

-- ============================================================
-- TABLE 5: Staff (Non-doctor employees)
-- ============================================================
CREATE TABLE Staff (
    StaffID         INT IDENTITY(1,1) PRIMARY KEY,
    FirstName       VARCHAR(50)  NOT NULL,
    LastName        VARCHAR(50)  NOT NULL,
    Role            VARCHAR(50)  NOT NULL,
    DepartmentID    INT          NOT NULL REFERENCES Departments(DepartmentID),
    Phone           VARCHAR(20),
    HireDate        DATE         NOT NULL DEFAULT GETDATE(),
    Salary          DECIMAL(10,2) CHECK (Salary >= 0)
);
GO

-- ============================================================
-- TABLE 6: Appointments
-- ============================================================
CREATE TABLE Appointments (
    AppointmentID   INT IDENTITY(1,1) PRIMARY KEY,
    PatientID       INT          NOT NULL REFERENCES Patients(PatientID),
    DoctorID        INT          NOT NULL REFERENCES Doctors(DoctorID),
    AppointmentDate DATETIME     NOT NULL,
    Status          VARCHAR(20)  NOT NULL DEFAULT 'Scheduled'
                                 CHECK (Status IN ('Scheduled','Completed','Cancelled','No-Show')),
    Notes           VARCHAR(500),
    RoomNumber      VARCHAR(10)
);
GO

-- ============================================================
-- TABLE 7: Prescriptions
-- ============================================================
CREATE TABLE Prescriptions (
    PrescriptionID  INT IDENTITY(1,1) PRIMARY KEY,
    AppointmentID   INT          NOT NULL REFERENCES Appointments(AppointmentID),
    PrescriptionDate DATE        NOT NULL DEFAULT GETDATE(),
    Notes           VARCHAR(500),
    FollowUpDate    DATE
);
GO

-- ============================================================
-- TABLE 8: Medications
-- ============================================================
CREATE TABLE Medications (
    MedicationID    INT IDENTITY(1,1) PRIMARY KEY,
    MedName         VARCHAR(100) NOT NULL UNIQUE,
    Dosage          VARCHAR(50)  NOT NULL,
    Category        VARCHAR(50)  NOT NULL,
    Manufacturer    VARCHAR(100),
    UnitPrice       DECIMAL(8,2) NOT NULL CHECK (UnitPrice >= 0)
);
GO

-- ============================================================
-- TABLE 9: PrescriptionMedications (Junction - Many-to-Many)
-- ============================================================
CREATE TABLE PrescriptionMedications (
    PrescMedID      INT IDENTITY(1,1) PRIMARY KEY,
    PrescriptionID  INT          NOT NULL REFERENCES Prescriptions(PrescriptionID),
    MedicationID    INT          NOT NULL REFERENCES Medications(MedicationID),
    Quantity        INT          NOT NULL CHECK (Quantity > 0),
    DurationDays    INT          NOT NULL CHECK (DurationDays > 0),
    Instructions    VARCHAR(200),
    UNIQUE (PrescriptionID, MedicationID)
);
GO

-- ============================================================
-- TABLE 10: LabTests
-- ============================================================
CREATE TABLE LabTests (
    LabTestID       INT IDENTITY(1,1) PRIMARY KEY,
    TestName        VARCHAR(100) NOT NULL UNIQUE,
    TestCategory    VARCHAR(50)  NOT NULL,
    NormalRangeMin  DECIMAL(8,2),
    NormalRangeMax  DECIMAL(8,2),
    Unit            VARCHAR(20),
    TestCost        DECIMAL(8,2) NOT NULL CHECK (TestCost >= 0),
    CHECK (NormalRangeMin < NormalRangeMax)
);
GO

-- ============================================================
-- TABLE 11: LabResults (Junction - Many-to-Many: Patients x LabTests)
-- ============================================================
CREATE TABLE LabResults (
    LabResultID     INT IDENTITY(1,1) PRIMARY KEY,
    PatientID       INT          NOT NULL REFERENCES Patients(PatientID),
    LabTestID       INT          NOT NULL REFERENCES LabTests(LabTestID),
    DoctorID        INT          NOT NULL REFERENCES Doctors(DoctorID),
    TestDate        DATE         NOT NULL DEFAULT GETDATE(),
    ResultValue     DECIMAL(10,4),
    ResultStatus    VARCHAR(20)  CHECK (ResultStatus IN ('Normal','High','Low','Pending','Critical'))
);
GO

-- ============================================================
-- TABLE 12: Billing
-- ============================================================
CREATE TABLE Billing (
    BillID          INT IDENTITY(1,1) PRIMARY KEY,
    AppointmentID   INT          NOT NULL REFERENCES Appointments(AppointmentID),
    TotalAmount     DECIMAL(10,2) NOT NULL CHECK (TotalAmount >= 0),
    PaidAmount      DECIMAL(10,2) DEFAULT 0 CHECK (PaidAmount >= 0),
    PaymentStatus   VARCHAR(20)  NOT NULL DEFAULT 'Pending'
                                 CHECK (PaymentStatus IN ('Pending','Paid','Partial','Overdue')),
    BillDate        DATE         NOT NULL DEFAULT GETDATE(),
    DueDate         DATE
);
GO

PRINT 'HealthDB schema created successfully - 12 tables.';
GO
