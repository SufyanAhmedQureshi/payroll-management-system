
USE PayrollManagementSystem;
GO

-- =============================================
-- 1. EMPLOYEE AGE FUNCTION
-- =============================================
CREATE OR ALTER FUNCTION dbo.fn_EmployeeAge
(
    @DOB DATE
)
RETURNS INT
AS
BEGIN
    DECLARE @Age INT;

    SET @Age = DATEDIFF(YEAR, @DOB, GETDATE())
        - CASE
            WHEN DATEADD(YEAR, DATEDIFF(YEAR, @DOB, GETDATE()), @DOB) > GETDATE()
            THEN 1 ELSE 0
          END;

    RETURN @Age;
END;
GO


-- =============================================
-- 2. EMPLOYEE SERVICE YEARS FUNCTION
-- =============================================
CREATE OR ALTER FUNCTION dbo.fn_EmployeeService
(
    @HireDate DATE
)
RETURNS INT
AS
BEGIN
    DECLARE @Years INT;

    SET @Years = DATEDIFF(YEAR, @HireDate, GETDATE())
        - CASE
            WHEN DATEADD(YEAR, DATEDIFF(YEAR, @HireDate, GETDATE()), @HireDate) > GETDATE()
            THEN 1 ELSE 0
          END;

    RETURN @Years;
END;
GO


-- =============================================
-- 3. ATTENDANCE WORKING HOURS FUNCTION
-- =============================================
CREATE OR ALTER FUNCTION dbo.fn_WorkingHours
(
    @CheckIn TIME,
    @CheckOut TIME
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @Hours DECIMAL(10,2);

    IF @CheckIn IS NULL OR @CheckOut IS NULL
        SET @Hours = 0;
    ELSE
        SET @Hours =
            CAST(DATEDIFF(MINUTE, @CheckIn, @CheckOut) / 60.0 AS DECIMAL(10,2));

    RETURN @Hours;
END;
GO


-- =============================================
-- 4. LEAVE DAYS FUNCTION
-- =============================================
CREATE OR ALTER FUNCTION dbo.fn_LeaveDays
(
    @StartDate DATE,
    @EndDate DATE
)
RETURNS INT
AS
BEGIN
    DECLARE @Days INT;

    SET @Days = DATEDIFF(DAY, @StartDate, @EndDate) + 1;

    RETURN @Days;
END;
GO


-- =============================================
-- 5. GET ALL DEPARTMENTS FUNCTION
-- =============================================
CREATE OR ALTER FUNCTION dbo.fn_GetDepartments()
RETURNS TABLE
AS
RETURN
(
    SELECT
        D.DeptID,
        D.DeptName,
        D.Location,
        D.ManagerID,
        E.Name AS ManagerName
    FROM DEPARTMENT D
    LEFT JOIN EMPLOYEE E
        ON D.ManagerID = E.EmpID
);
GO


-- =============================================
-- 6. GET ALL DESIGNATIONS FUNCTION
-- =============================================
CREATE OR ALTER FUNCTION dbo.fn_GetDesignations()
RETURNS TABLE
AS
RETURN
(
    SELECT
        DesignationID,
        Title,
        Grade,
        BaseSalary
    FROM DESIGNATION
);
GO


-- =============================================
-- 7. GET ALL EMPLOYEES FUNCTION
-- =============================================
CREATE OR ALTER FUNCTION dbo.fn_GetEmployees()
RETURNS TABLE
AS
RETURN
(
    SELECT
        E.EmpID,
        E.Name,
        E.DOB,
        E.Phone,
        E.Email,
        E.HireDate,
        E.DeptID,
        D.DeptName,
        E.DesignationID,
        G.Title AS Designation,
        G.BaseSalary,
        dbo.fn_EmployeeAge(E.DOB) AS Age,
        dbo.fn_EmployeeService(E.HireDate) AS ServiceYears
    FROM EMPLOYEE E
    LEFT JOIN DEPARTMENT D
        ON E.DeptID = D.DeptID
    LEFT JOIN DESIGNATION G
        ON E.DesignationID = G.DesignationID
);
GO


-- =============================================
-- 8. GET ATTENDANCE FUNCTION
-- =============================================
CREATE OR ALTER FUNCTION dbo.fn_GetAttendance
(
    @EmpID INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        A.AttendanceID,
        A.EmpID,
        E.Name AS EmployeeName,
        A.[Date],
        A.CheckIn,
        A.CheckOut,
        A.Status,
        dbo.fn_WorkingHours(A.CheckIn, A.CheckOut) AS WorkingHours
    FROM ATTENDANCE A
    INNER JOIN EMPLOYEE E
        ON A.EmpID = E.EmpID
    WHERE @EmpID IS NULL OR A.EmpID = @EmpID
);
GO


-- =============================================
-- 9. GET LEAVE REQUESTS FUNCTION
-- =============================================
CREATE OR ALTER FUNCTION dbo.fn_GetLeaveRequests
(
    @EmpID INT,
    @Status VARCHAR(20)
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        L.LeaveID,
        L.EmpID,
        E.Name AS EmployeeName,
        L.LeaveType,
        L.StartDate,
        L.EndDate,
        dbo.fn_LeaveDays(L.StartDate, L.EndDate) AS TotalLeaveDays,
        L.Status,
        L.Reason,
        L.AppliedOn
    FROM LEAVE_REQUEST L
    INNER JOIN EMPLOYEE E
        ON L.EmpID = E.EmpID
    WHERE
        (@EmpID IS NULL OR L.EmpID = @EmpID)
        AND (@Status IS NULL OR L.Status = @Status)
);
GO


-- =============================================
-- 10. GET PAYROLL FUNCTION
-- =============================================
CREATE OR ALTER FUNCTION dbo.fn_GetPayroll
(
    @EmpID INT,
    @PayrollMonth VARCHAR(20)
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        P.PayrollID,
        P.EmpID,
        E.Name AS EmployeeName,
        P.PayrollMonth,
        P.PayPeriodStart,
        P.PayPeriodEnd,
        P.NetPay,
        P.GeneratedOn,
        P.Status
    FROM PAYROLL P
    INNER JOIN EMPLOYEE E
        ON P.EmpID = E.EmpID
    WHERE
        (@EmpID IS NULL OR P.EmpID = @EmpID)
        AND (@PayrollMonth IS NULL OR P.PayrollMonth = @PayrollMonth)
);
GO


-- =============================================
-- 11. GET PAYROLL COMPONENTS FUNCTION
-- =============================================
CREATE OR ALTER FUNCTION dbo.fn_GetPayrollComponents()
RETURNS TABLE
AS
RETURN
(
    SELECT
        ComponentID,
        ComponentName,
        ComponentType
    FROM PAYROLL_COMPONENT
);
GO


-- =============================================
-- 12. GET PAYROLL DETAILS FUNCTION
-- =============================================
CREATE OR ALTER FUNCTION dbo.fn_GetPayrollDetails
(
    @PayrollID INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        PD.PayrollDetailID,
        PD.PayrollID,
        P.EmpID,
        E.Name AS EmployeeName,
        PD.ComponentID,
        PC.ComponentName,
        PC.ComponentType,
        PD.Amount
    FROM PAYROLL_DETAIL PD
    INNER JOIN PAYROLL P
        ON PD.PayrollID = P.PayrollID
    INNER JOIN EMPLOYEE E
        ON P.EmpID = E.EmpID
    INNER JOIN PAYROLL_COMPONENT PC
        ON PD.ComponentID = PC.ComponentID
    WHERE @PayrollID IS NULL OR PD.PayrollID = @PayrollID
);
GO


-- =============================================
-- 13. CALCULATE SALARY FUNCTION
-- =============================================
CREATE OR ALTER FUNCTION dbo.fn_CalculateSalary
(
    @PayrollID INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        P.PayrollID,
        P.EmpID,
        E.Name AS EmployeeName,

        ISNULL(SUM(
            CASE
                WHEN PC.ComponentType = 'Earning'
                THEN PD.Amount ELSE 0
            END
        ), 0) AS TotalEarnings,

        ISNULL(SUM(
            CASE
                WHEN PC.ComponentType = 'Deduction'
                THEN PD.Amount ELSE 0
            END
        ), 0) AS TotalDeductions,

        ISNULL(SUM(
            CASE
                WHEN PC.ComponentType = 'Earning'
                THEN PD.Amount
                WHEN PC.ComponentType = 'Deduction'
                THEN -PD.Amount
                ELSE 0
            END
        ), 0) AS CalculatedNetSalary

    FROM PAYROLL P
    INNER JOIN EMPLOYEE E
        ON P.EmpID = E.EmpID
    LEFT JOIN PAYROLL_DETAIL PD
        ON P.PayrollID = PD.PayrollID
    LEFT JOIN PAYROLL_COMPONENT PC
        ON PD.ComponentID = PC.ComponentID

    WHERE P.PayrollID = @PayrollID

    GROUP BY
        P.PayrollID,
        P.EmpID,
        E.Name
);
GO


-- =============================================
-- ALL FUNCTIONS CREATED SUCCESSFULLY
-- =============================================
PRINT 'All 13 Payroll Functions Created Successfully!';
GO


-- =============================================
-- TEST ALL FUNCTIONS
-- =============================================

SELECT * FROM dbo.fn_GetDepartments();

SELECT * FROM dbo.fn_GetDesignations();

SELECT * FROM dbo.fn_GetEmployees();

SELECT * FROM dbo.fn_GetAttendance(NULL);

SELECT * FROM dbo.fn_GetLeaveRequests(NULL, NULL);

SELECT * FROM dbo.fn_GetPayroll(NULL, NULL);

SELECT * FROM dbo.fn_GetPayrollComponents();

SELECT * FROM dbo.fn_GetPayrollDetails(NULL);

SELECT * FROM dbo.fn_CalculateSalary(1);

SELECT dbo.fn_EmployeeAge('1995-01-10') AS EmployeeAge;

SELECT dbo.fn_EmployeeService('2020-01-15') AS ServiceYears;

SELECT dbo.fn_WorkingHours('09:00', '17:00') AS WorkingHours;

SELECT dbo.fn_LeaveDays('2026-09-05', '2026-09-06') AS LeaveDays;
GO
