-- Run this whole script in SSMS. Safe to re-run: it drops and recreates everything (data is lost).
IF DB_ID('PayrollManagementSystem') IS NULL CREATE DATABASE PayrollManagementSystem;
GO
USE PayrollManagementSystem;
GO
-- ================= CLEAN UP (makes the script re-runnable) =================
DECLARE @sql NVARCHAR(MAX) = N'';
SELECT @sql += 'DROP PROCEDURE ' + QUOTENAME(name) + ';' FROM sys.procedures WHERE name LIKE 'sp[_]%';
EXEC sp_executesql @sql;
DROP TABLE IF EXISTS Payroll;
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Designations;
DROP TABLE IF EXISTS Departments;
GO
-- ================= TABLES =================
CREATE TABLE Departments (
    DeptID INT IDENTITY(1,1) PRIMARY KEY,
    DeptName NVARCHAR(100) NOT NULL UNIQUE);
CREATE TABLE Designations (
    DesignationID INT IDENTITY(1,1) PRIMARY KEY,
    Title NVARCHAR(100) NOT NULL UNIQUE,
    BaseSalary DECIMAL(12,2) NOT NULL CHECK (BaseSalary >= 0));
CREATE TABLE Employees (
    EmployeeID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100) NOT NULL UNIQUE,
    Phone NVARCHAR(30) NOT NULL,
    HireDate DATE NOT NULL,
    DeptID INT NOT NULL FOREIGN KEY REFERENCES Departments(DeptID),
    DesignationID INT NOT NULL FOREIGN KEY REFERENCES Designations(DesignationID));
CREATE TABLE Payroll (
    PayrollID INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeID INT NOT NULL FOREIGN KEY REFERENCES Employees(EmployeeID),
    PayMonth INT NOT NULL CHECK (PayMonth BETWEEN 1 AND 12),
    PayYear INT NOT NULL,
    BasicSalary DECIMAL(12,2) NOT NULL,
    Allowances DECIMAL(12,2) NOT NULL DEFAULT 0,
    Deductions DECIMAL(12,2) NOT NULL DEFAULT 0,
    NetSalary DECIMAL(12,2) NOT NULL,
    CONSTRAINT UQ_Payroll UNIQUE (EmployeeID, PayMonth, PayYear));
GO
-- NOTE: no SET NOCOUNT ON in modifying procedures, so C# receives affected-row counts.
-- ================= DASHBOARD =================
CREATE PROCEDURE sp_GetDashboardCounts AS
SELECT (SELECT COUNT(*) FROM Employees) AS TotalEmployees,
       (SELECT COUNT(*) FROM Departments) AS TotalDepartments,
       (SELECT COUNT(*) FROM Designations) AS TotalDesignations,
       (SELECT COUNT(*) FROM Payroll) AS TotalPayrolls;
GO
-- ================= DEPARTMENTS =================
CREATE PROCEDURE sp_InsertDepartment @DeptName NVARCHAR(100) AS
INSERT INTO Departments(DeptName) VALUES (@DeptName);
GO
CREATE PROCEDURE sp_GetDepartments AS
SELECT DeptID, DeptName FROM Departments ORDER BY DeptName;
GO
CREATE PROCEDURE sp_UpdateDepartment @DeptID INT, @DeptName NVARCHAR(100) AS
UPDATE Departments SET DeptName=@DeptName WHERE DeptID=@DeptID;
GO
CREATE PROCEDURE sp_DeleteDepartment @DeptID INT AS
DELETE FROM Departments WHERE DeptID=@DeptID;
GO
CREATE PROCEDURE sp_SearchDepartments @Keyword NVARCHAR(100) AS
SELECT DeptID, DeptName FROM Departments WHERE DeptName LIKE '%'+@Keyword+'%' ORDER BY DeptName;
GO
CREATE PROCEDURE sp_GetDepartmentDropdown AS
SELECT DeptID, DeptName FROM Departments ORDER BY DeptName;
GO
-- ================= DESIGNATIONS =================
CREATE PROCEDURE sp_InsertDesignation @Title NVARCHAR(100), @BaseSalary DECIMAL(12,2) AS
INSERT INTO Designations(Title, BaseSalary) VALUES (@Title, @BaseSalary);
GO
CREATE PROCEDURE sp_GetDesignations AS
SELECT DesignationID, Title, BaseSalary FROM Designations ORDER BY Title;
GO
CREATE PROCEDURE sp_UpdateDesignation @DesignationID INT, @Title NVARCHAR(100), @BaseSalary DECIMAL(12,2) AS
UPDATE Designations SET Title=@Title, BaseSalary=@BaseSalary WHERE DesignationID=@DesignationID;
GO
CREATE PROCEDURE sp_DeleteDesignation @DesignationID INT AS
DELETE FROM Designations WHERE DesignationID=@DesignationID;
GO
CREATE PROCEDURE sp_SearchDesignations @Keyword NVARCHAR(100) AS
SELECT DesignationID, Title, BaseSalary FROM Designations WHERE Title LIKE '%'+@Keyword+'%' ORDER BY Title;
GO
CREATE PROCEDURE sp_GetDesignationDropdown AS
SELECT DesignationID, Title FROM Designations ORDER BY Title;
GO
-- ================= EMPLOYEES =================
CREATE PROCEDURE sp_InsertEmployee @FullName NVARCHAR(100), @Email NVARCHAR(100), @Phone NVARCHAR(30),
    @HireDate DATE, @DeptID INT, @DesignationID INT AS
INSERT INTO Employees(FullName,Email,Phone,HireDate,DeptID,DesignationID)
VALUES (@FullName,@Email,@Phone,@HireDate,@DeptID,@DesignationID);
GO
CREATE PROCEDURE sp_GetEmployees AS
SELECT e.EmployeeID, e.FullName, e.Email, e.Phone, e.HireDate,
       e.DeptID, d.DeptName AS Department, e.DesignationID, g.Title AS Designation
FROM Employees e JOIN Departments d ON d.DeptID=e.DeptID
JOIN Designations g ON g.DesignationID=e.DesignationID ORDER BY e.FullName;
GO
CREATE PROCEDURE sp_UpdateEmployee @EmployeeID INT, @FullName NVARCHAR(100), @Email NVARCHAR(100),
    @Phone NVARCHAR(30), @HireDate DATE, @DeptID INT, @DesignationID INT AS
UPDATE Employees SET FullName=@FullName, Email=@Email, Phone=@Phone, HireDate=@HireDate,
    DeptID=@DeptID, DesignationID=@DesignationID WHERE EmployeeID=@EmployeeID;
GO
CREATE PROCEDURE sp_DeleteEmployee @EmployeeID INT AS
BEGIN
    DELETE FROM Payroll WHERE EmployeeID=@EmployeeID;   -- remove dependent payroll first
    DELETE FROM Employees WHERE EmployeeID=@EmployeeID;
END
GO
CREATE PROCEDURE sp_SearchEmployees @Keyword NVARCHAR(100) AS
SELECT e.EmployeeID, e.FullName, e.Email, e.Phone, e.HireDate,
       e.DeptID, d.DeptName AS Department, e.DesignationID, g.Title AS Designation
FROM Employees e JOIN Departments d ON d.DeptID=e.DeptID
JOIN Designations g ON g.DesignationID=e.DesignationID
WHERE e.FullName LIKE '%'+@Keyword+'%' OR e.Email LIKE '%'+@Keyword+'%'
   OR d.DeptName LIKE '%'+@Keyword+'%' OR g.Title LIKE '%'+@Keyword+'%'
ORDER BY e.FullName;
GO
CREATE PROCEDURE sp_GetEmployeeDropdown AS
SELECT e.EmployeeID, e.FullName, g.BaseSalary
FROM Employees e JOIN Designations g ON g.DesignationID=e.DesignationID ORDER BY e.FullName;
GO
-- ================= PAYROLL =================
CREATE PROCEDURE sp_InsertPayroll @EmployeeID INT, @PayMonth INT, @PayYear INT,
    @BasicSalary DECIMAL(12,2), @Allowances DECIMAL(12,2), @Deductions DECIMAL(12,2), @NetSalary DECIMAL(12,2) AS
BEGIN
    IF EXISTS (SELECT 1 FROM Payroll WHERE EmployeeID=@EmployeeID AND PayMonth=@PayMonth AND PayYear=@PayYear)
    BEGIN RAISERROR('Payroll for this employee, month and year already exists.',16,1); RETURN; END
    INSERT INTO Payroll(EmployeeID,PayMonth,PayYear,BasicSalary,Allowances,Deductions,NetSalary)
    VALUES (@EmployeeID,@PayMonth,@PayYear,@BasicSalary,@Allowances,@Deductions,@NetSalary);
END
GO
CREATE PROCEDURE sp_GetPayroll AS
SELECT p.PayrollID, p.EmployeeID, e.FullName AS Employee, p.PayMonth, p.PayYear,
       p.BasicSalary, p.Allowances, p.Deductions, p.NetSalary
FROM Payroll p JOIN Employees e ON e.EmployeeID=p.EmployeeID ORDER BY p.PayYear DESC, p.PayMonth DESC, e.FullName;
GO
CREATE PROCEDURE sp_UpdatePayroll @PayrollID INT, @EmployeeID INT, @PayMonth INT, @PayYear INT,
    @BasicSalary DECIMAL(12,2), @Allowances DECIMAL(12,2), @Deductions DECIMAL(12,2), @NetSalary DECIMAL(12,2) AS
BEGIN
    IF EXISTS (SELECT 1 FROM Payroll WHERE EmployeeID=@EmployeeID AND PayMonth=@PayMonth AND PayYear=@PayYear AND PayrollID<>@PayrollID)
    BEGIN RAISERROR('Payroll for this employee, month and year already exists.',16,1); RETURN; END
    UPDATE Payroll SET EmployeeID=@EmployeeID, PayMonth=@PayMonth, PayYear=@PayYear, BasicSalary=@BasicSalary,
        Allowances=@Allowances, Deductions=@Deductions, NetSalary=@NetSalary WHERE PayrollID=@PayrollID;
END
GO
CREATE PROCEDURE sp_DeletePayroll @PayrollID INT AS
DELETE FROM Payroll WHERE PayrollID=@PayrollID;
GO
CREATE PROCEDURE sp_SearchPayroll @Keyword NVARCHAR(100) AS
SELECT p.PayrollID, p.EmployeeID, e.FullName AS Employee, p.PayMonth, p.PayYear,
       p.BasicSalary, p.Allowances, p.Deductions, p.NetSalary
FROM Payroll p JOIN Employees e ON e.EmployeeID=p.EmployeeID
WHERE e.FullName LIKE '%'+@Keyword+'%' OR CAST(p.PayYear AS NVARCHAR(10)) = @Keyword
ORDER BY p.PayYear DESC, p.PayMonth DESC;
GO
