CREATE DATABASE PayrollManagementSystem;
USE PayrollManagementSystem;

-- 1. DEPARTMENT Table
CREATE TABLE DEPARTMENT (
    DeptID INT PRIMARY KEY ,
    DeptName VARCHAR(100) NOT NULL,
    Location VARCHAR(100),
    ManagerID INT
);

-- 2. DESIGNATION Table
CREATE TABLE DESIGNATION (
    DesignationID INT PRIMARY KEY ,
    Title VARCHAR(100) NOT NULL,
    Grade VARCHAR(20),
    BaseSalary DECIMAL(12,2) NOT NULL
);

-- 3. EMPLOYEE Table (Center Table)
CREATE TABLE EMPLOYEE (
    EmpID INT PRIMARY KEY ,
    Name VARCHAR(100) NOT NULL,
    DOB DATE,
    Phone VARCHAR(15),
    Email VARCHAR(100) UNIQUE,
    HireDate DATE,
    DeptID INT,
    DesignationID INT,
    FOREIGN KEY (DeptID) REFERENCES DEPARTMENT(DeptID),
    FOREIGN KEY (DesignationID) REFERENCES DESIGNATION(DesignationID)
);

-- Ab DEPARTMENT ka ManagerID wala FK add karenge
ALTER TABLE DEPARTMENT
ADD FOREIGN KEY (ManagerID) REFERENCES EMPLOYEE(EmpID);

-- 4. ATTENDANCE Table
CREATE TABLE ATTENDANCE (
    AttendanceID INT PRIMARY KEY,
    EmpID INT NOT NULL,
    Date DATE NOT NULL,
    CheckIn TIME,
    CheckOut TIME,
    Status VARCHAR(20),
    FOREIGN KEY (EmpID) REFERENCES EMPLOYEE(EmpID) ON DELETE CASCADE
);

-- 5. LEAVE_REQUEST Table
CREATE TABLE LEAVE_REQUEST (
    LeaveID INT PRIMARY KEY ,
    EmpID INT NOT NULL,
    LeaveType VARCHAR(50),
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Status VARCHAR(20) DEFAULT 'Pending',
    Reason TEXT,
    AppliedOn DATE,
    FOREIGN KEY (EmpID) REFERENCES EMPLOYEE(EmpID) ON DELETE CASCADE
);

-- 6. PAYROLL Table
CREATE TABLE PAYROLL (
    PayrollID INT PRIMARY KEY,
    EmpID INT NOT NULL,
    PayrollMonth VARCHAR(20),
    PayPeriodStart DATE,
    PayPeriodEnd DATE,
    NetPay DECIMAL(12,2),
    GeneratedOn DATETIME DEFAULT CURRENT_TIMESTAMP,
    Status VARCHAR(20),
    FOREIGN KEY (EmpID) REFERENCES EMPLOYEE(EmpID) ON DELETE CASCADE
);

-- 7. PAYROLL_COMPONENT 
CREATE TABLE PAYROLL_COMPONENT (
    ComponentID INT PRIMARY KEY,
    ComponentName VARCHAR(50), -- e.g. Basic, HRA, Bonus, Tax
    ComponentType VARCHAR(20) -- Earning / Deduction
);

-- 8. PAYROLL_DETAIL Table
CREATE TABLE PAYROLL_DETAIL (
    PayrollDetailID INT PRIMARY KEY ,
    PayrollID INT NOT NULL,
    ComponentID INT NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (PayrollID) REFERENCES PAYROLL(PayrollID) ON DELETE CASCADE,
    FOREIGN KEY (ComponentID) REFERENCES PAYROLL_COMPONENT(ComponentID)
);


--TABLES DATA

USE PayrollManagementSystem;
GO

-- ============================================
-- 1. DEPARTMENT - 20 ROWS
-- ============================================

INSERT INTO DEPARTMENT (DeptID, DeptName, Location, ManagerID)
VALUES
(1, 'HR', 'Lahore', NULL),
(2, 'IT', 'Islamabad', NULL),
(3, 'Finance', 'Karachi', NULL),
(4, 'Marketing', 'Lahore', NULL),
(5, 'Sales', 'Karachi', NULL),
(6, 'Operations', 'Islamabad', NULL),
(7, 'Administration', 'Rawalpindi', NULL),
(8, 'Customer Support', 'Lahore', NULL),
(9, 'Procurement', 'Karachi', NULL),
(10, 'Legal', 'Islamabad', NULL),
(11, 'Research', 'Lahore', NULL),
(12, 'Quality Assurance', 'Karachi', NULL),
(13, 'Security', 'Rawalpindi', NULL),
(14, 'Training', 'Islamabad', NULL),
(15, 'Logistics', 'Karachi', NULL),
(16, 'Production', 'Lahore', NULL),
(17, 'Maintenance', 'Rawalpindi', NULL),
(18, 'IT Support', 'Islamabad', NULL),
(19, 'Public Relations', 'Karachi', NULL),
(20, 'Audit', 'Lahore', NULL);
GO


-- ============================================
-- 2. DESIGNATION - 20 ROWS
-- ============================================

INSERT INTO DESIGNATION
(DesignationID, Title, Grade, BaseSalary)
VALUES
(1, 'HR Officer', 'G1', 50000),
(2, 'Software Developer', 'G2', 80000),
(3, 'Accountant', 'G2', 70000),
(4, 'Marketing Officer', 'G1', 55000),
(5, 'Sales Executive', 'G1', 50000),
(6, 'Operations Officer', 'G2', 65000),
(7, 'Admin Officer', 'G1', 50000),
(8, 'Support Officer', 'G1', 45000),
(9, 'Procurement Officer', 'G2', 60000),
(10, 'Legal Officer', 'G3', 90000),
(11, 'Research Officer', 'G2', 75000),
(12, 'QA Engineer', 'G2', 80000),
(13, 'Security Officer', 'G1', 40000),
(14, 'Trainer', 'G2', 65000),
(15, 'Logistics Officer', 'G1', 55000),
(16, 'Production Officer', 'G2', 70000),
(17, 'Maintenance Officer', 'G1', 50000),
(18, 'IT Support Officer', 'G1', 55000),
(19, 'PR Officer', 'G2', 65000),
(20, 'Audit Officer', 'G3', 85000);
GO


-- ============================================
-- 3. EMPLOYEE - 20 ROWS
-- ============================================

INSERT INTO EMPLOYEE
(EmpID, Name, DOB, Phone, Email, HireDate, DeptID, DesignationID)
VALUES
(1, 'Ali Khan', '1995-01-10', '03001234567', 'ali@gmail.com', '2020-01-15', 1, 1),
(2, 'Ahmed Raza', '1993-03-12', '03011234567', 'ahmed@gmail.com', '2019-02-10', 2, 2),
(3, 'Usman Malik', '1994-05-20', '03021234567', 'usman@gmail.com', '2021-03-05', 3, 3),
(4, 'Hassan Ahmed', '1996-07-15', '03031234567', 'hassan@gmail.com', '2022-04-12', 4, 4),
(5, 'Bilal Shah', '1992-09-18', '03041234567', 'bilal@gmail.com', '2018-05-20', 5, 5),
(6, 'Hamza Iqbal', '1997-02-25', '03051234567', 'hamza@gmail.com', '2021-06-15', 6, 6),
(7, 'Saad Ali', '1995-11-11', '03061234567', 'saad@gmail.com', '2020-07-10', 7, 7),
(8, 'Zain Abbas', '1998-04-08', '03071234567', 'zain@gmail.com', '2022-08-01', 8, 8),
(9, 'Fahad Khan', '1991-06-14', '03081234567', 'fahad@gmail.com', '2017-09-18', 9, 9),
(10, 'Adeel Hussain', '1990-12-20', '03091234567', 'adeel@gmail.com', '2016-10-25', 10, 10),
(11, 'Usman Tariq', '1994-08-30', '03101234567', 'ustariq@gmail.com', '2020-11-12', 11, 11),
(12, 'Waqas Ahmed', '1996-10-05', '03111234567', 'waqas@gmail.com', '2021-12-01', 12, 12),
(13, 'Shahzaib Khan', '1993-01-22', '03121234567', 'shahzaib@gmail.com', '2019-01-10', 13, 13),
(14, 'Danish Ali', '1997-03-17', '03131234567', 'danish@gmail.com', '2022-02-15', 14, 14),
(15, 'Talha Riaz', '1995-05-25', '03141234567', 'talha@gmail.com', '2020-03-20', 15, 15),
(16, 'Arslan Ahmed', '1992-07-07', '03151234567', 'arslan@gmail.com', '2018-04-10', 16, 16),
(17, 'Noman Khan', '1994-09-09', '03161234567', 'noman@gmail.com', '2019-05-15', 17, 17),
(18, 'Rizwan Ali', '1996-11-19', '03171234567', 'rizwan@gmail.com', '2021-06-20', 18, 18),
(19, 'Junaid Ahmed', '1993-02-02', '03181234567', 'junaid@gmail.com', '2019-07-25', 19, 19),
(20, 'Kamran Shah', '1991-04-04', '03191234567', 'kamran@gmail.com', '2017-08-30', 20, 20);
GO


-- ============================================
-- 4. DEPARTMENT MANAGERS
-- ============================================

UPDATE DEPARTMENT SET ManagerID = 1 WHERE DeptID = 1;
UPDATE DEPARTMENT SET ManagerID = 2 WHERE DeptID = 2;
UPDATE DEPARTMENT SET ManagerID = 3 WHERE DeptID = 3;
UPDATE DEPARTMENT SET ManagerID = 4 WHERE DeptID = 4;
UPDATE DEPARTMENT SET ManagerID = 5 WHERE DeptID = 5;
UPDATE DEPARTMENT SET ManagerID = 6 WHERE DeptID = 6;
UPDATE DEPARTMENT SET ManagerID = 7 WHERE DeptID = 7;
UPDATE DEPARTMENT SET ManagerID = 8 WHERE DeptID = 8;
UPDATE DEPARTMENT SET ManagerID = 9 WHERE DeptID = 9;
UPDATE DEPARTMENT SET ManagerID = 10 WHERE DeptID = 10;
UPDATE DEPARTMENT SET ManagerID = 11 WHERE DeptID = 11;
UPDATE DEPARTMENT SET ManagerID = 12 WHERE DeptID = 12;
UPDATE DEPARTMENT SET ManagerID = 13 WHERE DeptID = 13;
UPDATE DEPARTMENT SET ManagerID = 14 WHERE DeptID = 14;
UPDATE DEPARTMENT SET ManagerID = 15 WHERE DeptID = 15;
UPDATE DEPARTMENT SET ManagerID = 16 WHERE DeptID = 16;
UPDATE DEPARTMENT SET ManagerID = 17 WHERE DeptID = 17;
UPDATE DEPARTMENT SET ManagerID = 18 WHERE DeptID = 18;
UPDATE DEPARTMENT SET ManagerID = 19 WHERE DeptID = 19;
UPDATE DEPARTMENT SET ManagerID = 20 WHERE DeptID = 20;
GO


-- ============================================
-- 5. ATTENDANCE - 20 ROWS
-- ============================================

INSERT INTO ATTENDANCE
(AttendanceID, EmpID, [Date], CheckIn, CheckOut, Status)
VALUES
(1, 1, '2026-09-01', '09:00:00', '17:00:00', 'Present'),
(2, 2, '2026-09-01', '09:10:00', '17:05:00', 'Late'),
(3, 3, '2026-09-01', '08:55:00', '17:00:00', 'Present'),
(4, 4, '2026-09-01', '09:00:00', '17:10:00', 'Present'),
(5, 5, '2026-09-01', '09:20:00', '17:00:00', 'Late'),
(6, 6, '2026-09-01', '09:00:00', '17:00:00', 'Present'),
(7, 7, '2026-09-01', NULL, NULL, 'Absent'),
(8, 8, '2026-09-01', '09:05:00', '17:00:00', 'Present'),
(9, 9, '2026-09-01', '08:50:00', '17:00:00', 'Present'),
(10, 10, '2026-09-01', '09:00:00', '17:00:00', 'Present'),
(11, 11, '2026-09-02', '09:15:00', '17:00:00', 'Late'),
(12, 12, '2026-09-02', '09:00:00', '17:00:00', 'Present'),
(13, 13, '2026-09-02', NULL, NULL, 'Absent'),
(14, 14, '2026-09-02', '08:55:00', '17:00:00', 'Present'),
(15, 15, '2026-09-02', '09:00:00', '17:05:00', 'Present'),
(16, 16, '2026-09-02', '09:10:00', '17:00:00', 'Late'),
(17, 17, '2026-09-02', '09:00:00', '17:00:00', 'Present'),
(18, 18, '2026-09-02', '08:50:00', '17:00:00', 'Present'),
(19, 19, '2026-09-02', '09:00:00', '17:00:00', 'Present'),
(20, 20, '2026-09-02', '09:30:00', '17:00:00', 'Late');
GO


-- ============================================
-- 6. LEAVE_REQUEST - 20 ROWS
-- ============================================

INSERT INTO LEAVE_REQUEST
(LeaveID, EmpID, LeaveType, StartDate, EndDate, Status, Reason, AppliedOn)
VALUES
(1, 1, 'Casual', '2026-09-05', '2026-09-06', 'Approved', 'Personal work', '2026-09-02'),
(2, 2, 'Sick', '2026-09-07', '2026-09-08', 'Approved', 'Fever', '2026-09-05'),
(3, 3, 'Casual', '2026-09-10', '2026-09-10', 'Pending', 'Family work', '2026-09-08'),
(4, 4, 'Annual', '2026-09-12', '2026-09-14', 'Approved', 'Vacation', '2026-09-05'),
(5, 5, 'Sick', '2026-09-15', '2026-09-15', 'Rejected', 'Not feeling well', '2026-09-12'),
(6, 6, 'Casual', '2026-09-16', '2026-09-17', 'Pending', 'Personal work', '2026-09-13'),
(7, 7, 'Annual', '2026-09-18', '2026-09-20', 'Approved', 'Trip', '2026-09-10'),
(8, 8, 'Sick', '2026-09-19', '2026-09-19', 'Approved', 'Flu', '2026-09-17'),
(9, 9, 'Casual', '2026-09-21', '2026-09-21', 'Pending', 'Home work', '2026-09-18'),
(10, 10, 'Annual', '2026-09-22', '2026-09-24', 'Approved', 'Family trip', '2026-09-15'),
(11, 11, 'Sick', '2026-09-05', '2026-09-05', 'Approved', 'Fever', '2026-09-03'),
(12, 12, 'Casual', '2026-09-06', '2026-09-07', 'Pending', 'Personal work', '2026-09-04'),
(13, 13, 'Annual', '2026-09-08', '2026-09-10', 'Approved', 'Vacation', '2026-09-01'),
(14, 14, 'Sick', '2026-09-11', '2026-09-11', 'Rejected', 'Illness', '2026-09-09'),
(15, 15, 'Casual', '2026-09-13', '2026-09-14', 'Approved', 'Family event', '2026-09-10'),
(16, 16, 'Annual', '2026-09-15', '2026-09-17', 'Pending', 'Vacation', '2026-09-12'),
(17, 17, 'Sick', '2026-09-18', '2026-09-18', 'Approved', 'Fever', '2026-09-16'),
(18, 18, 'Casual', '2026-09-20', '2026-09-21', 'Pending', 'Personal work', '2026-09-17'),
(19, 19, 'Annual', '2026-09-23', '2026-09-25', 'Approved', 'Trip', '2026-09-18'),
(20, 20, 'Sick', '2026-09-26', '2026-09-26', 'Approved', 'Flu', '2026-09-22');
GO


-- ============================================
-- 7. PAYROLL_COMPONENT - 20 ROWS
-- ============================================

INSERT INTO PAYROLL_COMPONENT
(ComponentID, ComponentName, ComponentType)
VALUES
(1, 'Basic Salary', 'Earning'),
(2, 'House Rent', 'Earning'),
(3, 'Medical Allowance', 'Earning'),
(4, 'Transport Allowance', 'Earning'),
(5, 'Food Allowance', 'Earning'),
(6, 'Bonus', 'Earning'),
(7, 'Overtime', 'Earning'),
(8, 'Performance Bonus', 'Earning'),
(9, 'Special Allowance', 'Earning'),
(10, 'Travel Allowance', 'Earning'),
(11, 'Income Tax', 'Deduction'),
(12, 'Provident Fund', 'Deduction'),
(13, 'Loan Deduction', 'Deduction'),
(14, 'Late Deduction', 'Deduction'),
(15, 'Absence Deduction', 'Deduction'),
(16, 'Insurance', 'Deduction'),
(17, 'Advance Salary', 'Deduction'),
(18, 'Other Deduction', 'Deduction'),
(19, 'Welfare Fund', 'Deduction'),
(20, 'Penalty', 'Deduction');
GO


-- ============================================
-- 8. PAYROLL - 20 ROWS
-- ============================================

INSERT INTO PAYROLL
(PayrollID, EmpID, PayrollMonth, PayPeriodStart, PayPeriodEnd, NetPay, Status)
VALUES
(1, 1, 'September 2026', '2026-09-01', '2026-09-30', 55000, 'Generated'),
(2, 2, 'September 2026', '2026-09-01', '2026-09-30', 85000, 'Generated'),
(3, 3, 'September 2026', '2026-09-01', '2026-09-30', 75000, 'Generated'),
(4, 4, 'September 2026', '2026-09-01', '2026-09-30', 58000, 'Generated'),
(5, 5, 'September 2026', '2026-09-01', '2026-09-30', 52000, 'Generated'),
(6, 6, 'September 2026', '2026-09-01', '2026-09-30', 68000, 'Generated'),
(7, 7, 'September 2026', '2026-09-01', '2026-09-30', 52000, 'Generated'),
(8, 8, 'September 2026', '2026-09-01', '2026-09-30', 47000, 'Generated'),
(9, 9, 'September 2026', '2026-09-01', '2026-09-30', 63000, 'Generated'),
(10, 10, 'September 2026', '2026-09-01', '2026-09-30', 92000, 'Generated'),
(11, 11, 'September 2026', '2026-09-01', '2026-09-30', 78000, 'Generated'),
(12, 12, 'September 2026', '2026-09-01', '2026-09-30', 83000, 'Generated'),
(13, 13, 'September 2026', '2026-09-01', '2026-09-30', 42000, 'Generated'),
(14, 14, 'September 2026', '2026-09-01', '2026-09-30', 68000, 'Generated'),
(15, 15, 'September 2026', '2026-09-01', '2026-09-30', 57000, 'Generated'),
(16, 16, 'September 2026', '2026-09-01', '2026-09-30', 73000, 'Generated'),
(17, 17, 'September 2026', '2026-09-01', '2026-09-30', 52000, 'Generated'),
(18, 18, 'September 2026', '2026-09-01', '2026-09-30', 57000, 'Generated'),
(19, 19, 'September 2026', '2026-09-01', '2026-09-30', 68000, 'Generated'),
(20, 20, 'September 2026', '2026-09-01', '2026-09-30', 88000, 'Generated');
GO


-- ============================================
-- 9. PAYROLL_DETAIL - 20 ROWS
-- ============================================

INSERT INTO PAYROLL_DETAIL
(PayrollDetailID, PayrollID, ComponentID, Amount)
VALUES
(1, 1, 1, 50000),
(2, 2, 1, 80000),
(3, 3, 1, 70000),
(4, 4, 1, 55000),
(5, 5, 1, 50000),
(6, 6, 1, 65000),
(7, 7, 1, 50000),
(8, 8, 1, 45000),
(9, 9, 1, 60000),
(10, 10, 1, 90000),
(11, 11, 1, 75000),
(12, 12, 1, 80000),
(13, 13, 1, 40000),
(14, 14, 1, 65000),
(15, 15, 1, 55000),
(16, 16, 1, 70000),
(17, 17, 1, 50000),
(18, 18, 1, 55000),
(19, 19, 1, 65000),
(20, 20, 1, 85000);
GO