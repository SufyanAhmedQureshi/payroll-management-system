--1. Total Employees, Departments, Present Employees & Payroll Summary

CREATE OR ALTER PROCEDURE sp_DashboardSummary
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        (SELECT COUNT(*) FROM EMPLOYEE) AS TotalEmployees,
        (SELECT COUNT(*) FROM DEPARTMENT) AS TotalDepartments,
        (SELECT COUNT(*) FROM ATTENDANCE
         WHERE Status = 'Present'
         AND [Date] = CAST(GETDATE() AS DATE)) AS PresentToday,
        (SELECT ISNULL(SUM(NetPay), 0)
         FROM PAYROLL) AS TotalPayroll;
END;
GO


--Employees List

CREATE OR ALTER PROCEDURE sp_GetAllEmployees
AS
BEGIN
    SELECT
        E.EmpID,
        E.Name,
        E.DOB,
        E.Phone,
        E.Email,
        E.HireDate,
        D.DeptName,
        DS.Title AS Designation,
        DS.BaseSalary
    FROM EMPLOYEE E
    LEFT JOIN DEPARTMENT D
        ON E.DeptID = D.DeptID
    LEFT JOIN DESIGNATION DS
        ON E.DesignationID = DS.DesignationID
    ORDER BY E.EmpID;
END;
GO

--2. Employee Management Procedures
--3. Add Employee

CREATE OR ALTER PROCEDURE sp_AddEmployee
    @EmpID INT,
    @Name VARCHAR(100),
    @DOB DATE,
    @Phone VARCHAR(15),
    @Email VARCHAR(100),
    @HireDate DATE,
    @DeptID INT,
    @DesignationID INT
AS
BEGIN
    INSERT INTO EMPLOYEE
    (
        EmpID, Name, DOB, Phone,
        Email, HireDate, DeptID, DesignationID
    )
    VALUES
    (
        @EmpID, @Name, @DOB, @Phone,
        @Email, @HireDate, @DeptID, @DesignationID
    );
END;
GO

--Update Employee

CREATE OR ALTER PROCEDURE sp_UpdateEmployee
    @EmpID INT,
    @Name VARCHAR(100),
    @DOB DATE,
    @Phone VARCHAR(15),
    @Email VARCHAR(100),
    @HireDate DATE,
    @DeptID INT,
    @DesignationID INT
AS
BEGIN
    UPDATE EMPLOYEE
    SET
        Name = @Name,
        DOB = @DOB,
        Phone = @Phone,
        Email = @Email,
        HireDate = @HireDate,
        DeptID = @DeptID,
        DesignationID = @DesignationID
    WHERE EmpID = @EmpID;
END;
GO


--Delete Employee

CREATE OR ALTER PROCEDURE sp_DeleteEmployee
    @EmpID INT
AS
BEGIN
    DELETE FROM EMPLOYEE
    WHERE EmpID = @EmpID;
END;
GO

--Search Employee

CREATE OR ALTER PROCEDURE sp_SearchEmployee
    @Search VARCHAR(100)
AS
BEGIN
    SELECT
        E.EmpID,
        E.Name,
        E.Phone,
        E.Email,
        D.DeptName,
        DS.Title AS Designation,
        DS.BaseSalary
    FROM EMPLOYEE E
    LEFT JOIN DEPARTMENT D
        ON E.DeptID = D.DeptID
    LEFT JOIN DESIGNATION DS
        ON E.DesignationID = DS.DesignationID
    WHERE
        E.Name LIKE '%' + @Search + '%'
        OR CAST(E.EmpID AS VARCHAR) LIKE '%' + @Search + '%'
        OR E.Phone LIKE '%' + @Search + '%'
        OR E.Email LIKE '%' + @Search + '%'
    ORDER BY E.EmpID;
END;
GO

--Get Employee by ID

CREATE OR ALTER PROCEDURE sp_GetEmployeeByID
    @EmpID INT
AS
BEGIN
    SELECT *
    FROM EMPLOYEE
    WHERE EmpID = @EmpID;
END;
GO

--3. Department Management Procedures
--8. Get All Departments

CREATE OR ALTER PROCEDURE sp_GetAllDepartments
AS
BEGIN
    SELECT
        D.DeptID,
        D.DeptName,
        D.Location,
        D.ManagerID,
        E.Name AS ManagerName
    FROM DEPARTMENT D
    LEFT JOIN EMPLOYEE E
        ON D.ManagerID = E.EmpID
    ORDER BY D.DeptID;
END;
GO

--9. Add Department

CREATE OR ALTER PROCEDURE sp_AddDepartment
    @DeptID INT,
    @DeptName VARCHAR(100),
    @Location VARCHAR(100),
    @ManagerID INT = NULL
AS
BEGIN
    INSERT INTO DEPARTMENT
    (
        DeptID, DeptName, Location, ManagerID
    )
    VALUES
    (
        @DeptID, @DeptName, @Location, @ManagerID
    );
END;
GO

--10. Update Department

CREATE OR ALTER PROCEDURE sp_UpdateDepartment
    @DeptID INT,
    @DeptName VARCHAR(100),
    @Location VARCHAR(100),
    @ManagerID INT = NULL
AS
BEGIN
    UPDATE DEPARTMENT
    SET
        DeptName = @DeptName,
        Location = @Location,
        ManagerID = @ManagerID
    WHERE DeptID = @DeptID;
END;
GO

--11. Delete Department

CREATE OR ALTER PROCEDURE sp_DeleteDepartment
    @DeptID INT
AS
BEGIN
    DELETE FROM DEPARTMENT
    WHERE DeptID = @DeptID;
END;
GO

--4. Designation Management Procedures
--12. Get All Designations

CREATE OR ALTER PROCEDURE sp_GetAllDesignations
AS
BEGIN
    SELECT
        DesignationID,
        Title,
        Grade,
        BaseSalary
    FROM DESIGNATION
    ORDER BY DesignationID;
END;
GO

--13. Add Designation

CREATE OR ALTER PROCEDURE sp_AddDesignation
    @DesignationID INT,
    @Title VARCHAR(100),
    @Grade VARCHAR(20),
    @BaseSalary DECIMAL(12,2)
AS
BEGIN
    INSERT INTO DESIGNATION
    (
        DesignationID, Title, Grade, BaseSalary
    )
    VALUES
    (
        @DesignationID, @Title, @Grade, @BaseSalary
    );
END;
GO

--14. Update Designation

CREATE OR ALTER PROCEDURE sp_UpdateDesignation
    @DesignationID INT,
    @Title VARCHAR(100),
    @Grade VARCHAR(20),
    @BaseSalary DECIMAL(12,2)
AS
BEGIN
    UPDATE DESIGNATION
    SET
        Title = @Title,
        Grade = @Grade,
        BaseSalary = @BaseSalary
    WHERE DesignationID = @DesignationID;
END;
GO

--15. Delete Designation

CREATE OR ALTER PROCEDURE sp_DeleteDesignation
    @DesignationID INT
AS
BEGIN
    DELETE FROM DESIGNATION
    WHERE DesignationID = @DesignationID;
END;
GO

--5. Attendance Management Procedures
--16. Get All Attendance Records

CREATE OR ALTER PROCEDURE sp_GetAllAttendance
AS
BEGIN
    SELECT
        A.AttendanceID,
        A.EmpID,
        E.Name AS EmployeeName,
        A.[Date],
        A.CheckIn,
        A.CheckOut,
        A.Status
    FROM ATTENDANCE A
    INNER JOIN EMPLOYEE E
        ON A.EmpID = E.EmpID
    ORDER BY A.[Date] DESC, A.EmpID;
END;
GO

--17. Add Attendance

CREATE OR ALTER PROCEDURE sp_AddAttendance
    @AttendanceID INT,
    @EmpID INT,
    @Date DATE,
    @CheckIn TIME = NULL,
    @CheckOut TIME = NULL,
    @Status VARCHAR(20)
AS
BEGIN
    INSERT INTO ATTENDANCE
    (
        AttendanceID, EmpID, [Date],
        CheckIn, CheckOut, Status
    )
    VALUES
    (
        @AttendanceID, @EmpID, @Date,
        @CheckIn, @CheckOut, @Status
    );
END;
GO

--18. Update Attendance

CREATE OR ALTER PROCEDURE sp_UpdateAttendance
    @AttendanceID INT,
    @EmpID INT,
    @Date DATE,
    @CheckIn TIME = NULL,
    @CheckOut TIME = NULL,
    @Status VARCHAR(20)
AS
BEGIN
    UPDATE ATTENDANCE
    SET
        EmpID = @EmpID,
        [Date] = @Date,
        CheckIn = @CheckIn,
        CheckOut = @CheckOut,
        Status = @Status
    WHERE AttendanceID = @AttendanceID;
END;
GO

--19. Delete Attendance

CREATE OR ALTER PROCEDURE sp_DeleteAttendance
    @AttendanceID INT
AS
BEGIN
    DELETE FROM ATTENDANCE
    WHERE AttendanceID = @AttendanceID;
END;
GO

--20. Attendance by Date

CREATE OR ALTER PROCEDURE sp_AttendanceByDate
    @Date DATE
AS
BEGIN
    SELECT
        A.AttendanceID,
        E.EmpID,
        E.Name,
        A.[Date],
        A.CheckIn,
        A.CheckOut,
        A.Status
    FROM ATTENDANCE A
    INNER JOIN EMPLOYEE E
        ON A.EmpID = E.EmpID
    WHERE A.[Date] = @Date
    ORDER BY E.Name;
END;
GO

--21. Attendance by Employee

CREATE OR ALTER PROCEDURE sp_AttendanceByEmployee
    @EmpID INT
AS
BEGIN
    SELECT
        AttendanceID,
        EmpID,
        [Date],
        CheckIn,
        CheckOut,
        Status
    FROM ATTENDANCE
    WHERE EmpID = @EmpID
    ORDER BY [Date] DESC;
END;
GO

--6. Leave Management Procedures
--22. Get All Leave Requests

CREATE OR ALTER PROCEDURE sp_GetAllLeaves
AS
BEGIN
    SELECT
        L.LeaveID,
        L.EmpID,
        E.Name AS EmployeeName,
        L.LeaveType,
        L.StartDate,
        L.EndDate,
        L.Status,
        L.Reason,
        L.AppliedOn
    FROM LEAVE_REQUEST L
    INNER JOIN EMPLOYEE E
        ON L.EmpID = E.EmpID
    ORDER BY L.LeaveID DESC;
END;
GO

--23. Apply Leave

CREATE OR ALTER PROCEDURE sp_ApplyLeave
    @LeaveID INT,
    @EmpID INT,
    @LeaveType VARCHAR(50),
    @StartDate DATE,
    @EndDate DATE,
    @Reason VARCHAR(MAX)
AS
BEGIN
    INSERT INTO LEAVE_REQUEST
    (
        LeaveID,
        EmpID,
        LeaveType,
        StartDate,
        EndDate,
        Status,
        Reason,
        AppliedOn
    )
    VALUES
    (
        @LeaveID,
        @EmpID,
        @LeaveType,
        @StartDate,
        @EndDate,
        'Pending',
        @Reason,
        CAST(GETDATE() AS DATE)
    );
END;
GO

--24. Approve Leave

CREATE OR ALTER PROCEDURE sp_ApproveLeave
    @LeaveID INT
AS
BEGIN
    UPDATE LEAVE_REQUEST
    SET Status = 'Approved'
    WHERE LeaveID = @LeaveID;
END;
GO

--25. Reject Leave

CREATE OR ALTER PROCEDURE sp_RejectLeave
    @LeaveID INT
AS
BEGIN
    UPDATE LEAVE_REQUEST
    SET Status = 'Rejected'
    WHERE LeaveID = @LeaveID;
END;
GO

--26. Delete Leave Request

CREATE OR ALTER PROCEDURE sp_DeleteLeave
    @LeaveID INT
AS
BEGIN
    DELETE FROM LEAVE_REQUEST
    WHERE LeaveID = @LeaveID;
END;
GO

--27. Get Leaves by Employee

CREATE OR ALTER PROCEDURE sp_LeavesByEmployee
    @EmpID INT
AS
BEGIN
    SELECT *
    FROM LEAVE_REQUEST
    WHERE EmpID = @EmpID
    ORDER BY AppliedOn DESC;
END;
GO

--7. Payroll Component Procedures
--28. Get All Payroll Components

CREATE OR ALTER PROCEDURE sp_GetAllComponents
AS
BEGIN
    SELECT
        ComponentID,
        ComponentName,
        ComponentType
    FROM PAYROLL_COMPONENT
    ORDER BY ComponentID;
END;
GO

--29. Add Payroll Component

CREATE OR ALTER PROCEDURE sp_AddComponent
    @ComponentID INT,
    @ComponentName VARCHAR(50),
    @ComponentType VARCHAR(20)
AS
BEGIN
    INSERT INTO PAYROLL_COMPONENT
    (
        ComponentID, ComponentName, ComponentType
    )
    VALUES
    (
        @ComponentID, @ComponentName, @ComponentType
    );
END;
GO

--30. Update Payroll Component

CREATE OR ALTER PROCEDURE sp_UpdateComponent
    @ComponentID INT,
    @ComponentName VARCHAR(50),
    @ComponentType VARCHAR(20)
AS
BEGIN
    UPDATE PAYROLL_COMPONENT
    SET
        ComponentName = @ComponentName,
        ComponentType = @ComponentType
    WHERE ComponentID = @ComponentID;
END;
GO

--31. Delete Payroll Component

CREATE OR ALTER PROCEDURE sp_DeleteComponent
    @ComponentID INT
AS
BEGIN
    DELETE FROM PAYROLL_COMPONENT
    WHERE ComponentID = @ComponentID;
END;
GO

--8. Payroll Management Procedures
--32. Get All Payroll Records

CREATE OR ALTER PROCEDURE sp_GetAllPayroll
AS
BEGIN
    SELECT
        P.PayrollID,
        P.EmpID,
        E.Name AS EmployeeName,
        D.DeptName,
        DS.Title AS Designation,
        P.PayrollMonth,
        P.PayPeriodStart,
        P.PayPeriodEnd,
        P.NetPay,
        P.GeneratedOn,
        P.Status
    FROM PAYROLL P
    INNER JOIN EMPLOYEE E
        ON P.EmpID = E.EmpID
    LEFT JOIN DEPARTMENT D
        ON E.DeptID = D.DeptID
    LEFT JOIN DESIGNATION DS
        ON E.DesignationID = DS.DesignationID
    ORDER BY P.PayrollID DESC;
END;
GO

--33. Generate Monthly Payroll

CREATE OR ALTER PROCEDURE sp_GeneratePayroll
    @PayrollID INT,
    @EmpID INT,
    @PayrollMonth VARCHAR(20),
    @PayPeriodStart DATE,
    @PayPeriodEnd DATE,
    @HouseRent DECIMAL(12,2) = 0,
    @MedicalAllowance DECIMAL(12,2) = 0,
    @TransportAllowance DECIMAL(12,2) = 0,
    @Bonus DECIMAL(12,2) = 0,
    @IncomeTax DECIMAL(12,2) = 0,
    @ProvidentFund DECIMAL(12,2) = 0,
    @OtherDeduction DECIMAL(12,2) = 0
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @BasicSalary DECIMAL(12,2);
    DECLARE @TotalEarnings DECIMAL(12,2);
    DECLARE @TotalDeductions DECIMAL(12,2);
    DECLARE @NetPay DECIMAL(12,2);

    SELECT @BasicSalary = D.BaseSalary
    FROM EMPLOYEE E
    INNER JOIN DESIGNATION D
        ON E.DesignationID = D.DesignationID
    WHERE E.EmpID = @EmpID;

    IF @BasicSalary IS NULL
    BEGIN
        THROW 50001, 'Employee not found or salary not assigned.', 1;
    END;

    IF @PayPeriodEnd < @PayPeriodStart
    BEGIN
        THROW 50002, 'Invalid payroll period.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM PAYROLL
        WHERE EmpID = @EmpID
          AND PayrollMonth = @PayrollMonth
    )
    BEGIN
        THROW 50003, 'Payroll already exists for this employee and month.', 1;
    END;

    SET @TotalEarnings =
        @BasicSalary + @HouseRent + @MedicalAllowance
        + @TransportAllowance + @Bonus;

    SET @TotalDeductions =
        @IncomeTax + @ProvidentFund + @OtherDeduction;

    SET @NetPay = @TotalEarnings - @TotalDeductions;

    IF @NetPay < 0
    BEGIN
        THROW 50004, 'Net salary cannot be negative.', 1;
    END;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO PAYROLL
        (
            PayrollID,
            EmpID,
            PayrollMonth,
            PayPeriodStart,
            PayPeriodEnd,
            NetPay,
            Status
        )
        VALUES
        (
            @PayrollID,
            @EmpID,
            @PayrollMonth,
            @PayPeriodStart,
            @PayPeriodEnd,
            @NetPay,
            'Generated'
        );

        -- Basic Salary
        INSERT INTO PAYROLL_DETAIL
        (PayrollDetailID, PayrollID, ComponentID, Amount)
        SELECT
            @PayrollID * 100 + 1,
            @PayrollID,
            ComponentID,
            @BasicSalary
        FROM PAYROLL_COMPONENT
        WHERE ComponentName = 'Basic Salary'
          AND ComponentType = 'Earning';

        -- House Rent
        IF @HouseRent > 0
        BEGIN
            INSERT INTO PAYROLL_DETAIL
            (PayrollDetailID, PayrollID, ComponentID, Amount)
            SELECT
                @PayrollID * 100 + 2,
                @PayrollID,
                ComponentID,
                @HouseRent
            FROM PAYROLL_COMPONENT
            WHERE ComponentName = 'House Rent'
              AND ComponentType = 'Earning';
        END;

        -- Medical Allowance
        IF @MedicalAllowance > 0
        BEGIN
            INSERT INTO PAYROLL_DETAIL
            (PayrollDetailID, PayrollID, ComponentID, Amount)
            SELECT
                @PayrollID * 100 + 3,
                @PayrollID,
                ComponentID,
                @MedicalAllowance
            FROM PAYROLL_COMPONENT
            WHERE ComponentName = 'Medical Allowance'
              AND ComponentType = 'Earning';
        END;

        -- Transport Allowance
        IF @TransportAllowance > 0
        BEGIN
            INSERT INTO PAYROLL_DETAIL
            (PayrollDetailID, PayrollID, ComponentID, Amount)
            SELECT
                @PayrollID * 100 + 4,
                @PayrollID,
                ComponentID,
                @TransportAllowance
            FROM PAYROLL_COMPONENT
            WHERE ComponentName = 'Transport Allowance'
              AND ComponentType = 'Earning';
        END;

        -- Bonus
        IF @Bonus > 0
        BEGIN
            INSERT INTO PAYROLL_DETAIL
            (PayrollDetailID, PayrollID, ComponentID, Amount)
            SELECT
                @PayrollID * 100 + 5,
                @PayrollID,
                ComponentID,
                @Bonus
            FROM PAYROLL_COMPONENT
            WHERE ComponentName = 'Bonus'
              AND ComponentType = 'Earning';
        END;

        -- Income Tax
        IF @IncomeTax > 0
        BEGIN
            INSERT INTO PAYROLL_DETAIL
            (PayrollDetailID, PayrollID, ComponentID, Amount)
            SELECT
                @PayrollID * 100 + 6,
                @PayrollID,
                ComponentID,
                @IncomeTax
            FROM PAYROLL_COMPONENT
            WHERE ComponentName = 'Income Tax'
              AND ComponentType = 'Deduction';
        END;

        -- Provident Fund
        IF @ProvidentFund > 0
        BEGIN
            INSERT INTO PAYROLL_DETAIL
            (PayrollDetailID, PayrollID, ComponentID, Amount)
            SELECT
                @PayrollID * 100 + 7,
                @PayrollID,
                ComponentID,
                @ProvidentFund
            FROM PAYROLL_COMPONENT
            WHERE ComponentName = 'Provident Fund'
              AND ComponentType = 'Deduction';
        END;

        -- Other Deduction
        IF @OtherDeduction > 0
        BEGIN
            INSERT INTO PAYROLL_DETAIL
            (PayrollDetailID, PayrollID, ComponentID, Amount)
            SELECT
                @PayrollID * 100 + 8,
                @PayrollID,
                ComponentID,
                @OtherDeduction
            FROM PAYROLL_COMPONENT
            WHERE ComponentName = 'Other Deduction'
              AND ComponentType = 'Deduction';
        END;

        COMMIT TRANSACTION;

        SELECT
            @PayrollID AS PayrollID,
            @EmpID AS EmpID,
            @PayrollMonth AS PayrollMonth,
            @BasicSalary AS BasicSalary,
            @TotalEarnings AS TotalEarnings,
            @TotalDeductions AS TotalDeductions,
            @NetPay AS NetPay,
            'Payroll Generated Successfully' AS Message;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

--34. Search Payroll by Employee

CREATE OR ALTER PROCEDURE sp_PayrollByEmployee
    @EmpID INT
AS
BEGIN
    SELECT
        P.PayrollID,
        E.Name AS EmployeeName,
        P.PayrollMonth,
        P.PayPeriodStart,
        P.PayPeriodEnd,
        P.NetPay,
        P.Status
    FROM PAYROLL P
    INNER JOIN EMPLOYEE E
        ON P.EmpID = E.EmpID
    WHERE P.EmpID = @EmpID
    ORDER BY P.PayPeriodStart DESC;
END;
GO

--35. Search Payroll by Month

CREATE OR ALTER PROCEDURE sp_PayrollByMonth
    @PayrollMonth VARCHAR(20)
AS
BEGIN
    SELECT
        P.PayrollID,
        P.EmpID,
        E.Name AS EmployeeName,
        D.DeptName,
        P.PayrollMonth,
        P.NetPay,
        P.Status
    FROM PAYROLL P
    INNER JOIN EMPLOYEE E
        ON P.EmpID = E.EmpID
    LEFT JOIN DEPARTMENT D
        ON E.DeptID = D.DeptID
    WHERE P.PayrollMonth = @PayrollMonth
    ORDER BY E.Name;
END;
GO

--36. Delete Payroll

CREATE OR ALTER PROCEDURE sp_DeletePayroll
    @PayrollID INT
AS
BEGIN
    DELETE FROM PAYROLL
    WHERE PayrollID = @PayrollID;
END;
GO

--37. Get Payroll Details

CREATE OR ALTER PROCEDURE sp_GetPayrollDetails
    @PayrollID INT
AS
BEGIN
    SELECT
        PD.PayrollDetailID,
        PD.PayrollID,
        PC.ComponentName,
        PC.ComponentType,
        PD.Amount
    FROM PAYROLL_DETAIL PD
    INNER JOIN PAYROLL_COMPONENT PC
        ON PD.ComponentID = PC.ComponentID
    WHERE PD.PayrollID = @PayrollID
    ORDER BY PD.PayrollDetailID;
END;
GO

--38. Add Payroll Detail

CREATE OR ALTER PROCEDURE sp_AddPayrollDetail
    @PayrollDetailID INT,
    @PayrollID INT,
    @ComponentID INT,
    @Amount DECIMAL(12,2)
AS
BEGIN
    INSERT INTO PAYROLL_DETAIL
    (
        PayrollDetailID,
        PayrollID,
        ComponentID,
        Amount
    )
    VALUES
    (
        @PayrollDetailID,
        @PayrollID,
        @ComponentID,
        @Amount
    );
END;
GO

