-- =============================================
-- 1.1 CREATE DATABASE
-- =============================================
CREATE DATABASE BankMasterPro;

-- Switch to the database
USE BankMasterPro;

-- Check current database
SELECT DATABASE();

-- =============================================
-- 1.2 DROP DATABASE (if needed)
-- =============================================
-- DROP DATABASE BankMasterPro;

-- =============================================
-- 1.3 BACKUP DATABASE (Command Line)
-- =============================================
-- mysqldump -u root -p BankMasterPro > BankMasterPro_Backup.sql
-- mysqldump -u root -p BankMasterPro | gzip > BankMasterPro_Backup.sql.gz

-- =========================================================================================================================================================================

-- =============================================
-- 2.1 BRANCHES TABLE
-- =============================================
CREATE TABLE Branches (
    BranchID INT PRIMARY KEY AUTO_INCREMENT,
    BranchName VARCHAR(100) NOT NULL,
    BranchCode VARCHAR(10) UNIQUE NOT NULL,
    Address VARCHAR(255) NOT NULL,
    City VARCHAR(50) NOT NULL DEFAULT 'Mumbai',
    State VARCHAR(50) NOT NULL,
    ZipCode VARCHAR(10) NOT NULL,
    Phone VARCHAR(15) NOT NULL UNIQUE,
    Email VARCHAR(100) UNIQUE,
    ManagerID INT,
    EstablishedDate DATE NOT NULL,
    Status ENUM('Active', 'Inactive') DEFAULT 'Active',
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- CHECK Constraints (No CURDATE())
    CONSTRAINT CHK_Phone_Format CHECK (Phone REGEXP '^[0-9+ -]+$'),
    CONSTRAINT CHK_ZipCode CHECK (ZipCode REGEXP '^[0-9]{6}$')
);

-- View table structure
DESC Branches;

-- =============================================
-- 2.2 EMPLOYEES TABLE
-- =============================================
CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY AUTO_INCREMENT,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    Phone VARCHAR(15) NOT NULL UNIQUE,
    Designation VARCHAR(50) NOT NULL,
    BranchID INT,
    HireDate DATE NOT NULL,
    Salary DECIMAL(10,2) NOT NULL,
    Address VARCHAR(255),
    City VARCHAR(50),
    State VARCHAR(50),
    ZipCode VARCHAR(10),
    Status ENUM('Active', 'OnLeave', 'Terminated') DEFAULT 'Active',
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign Key Constraint
    CONSTRAINT FK_Employee_Branch FOREIGN KEY (BranchID) 
        REFERENCES Branches(BranchID) ON DELETE SET NULL ON UPDATE CASCADE,
    
    -- Check Constraints (No CURDATE())
    CONSTRAINT CHK_Salary CHECK (Salary > 0),
    CONSTRAINT CHK_Email_Format CHECK (Email LIKE '%_@__%.__%')
);


-- View table structure
DESC Employees;

-- =============================================
-- 2.3 CUSTOMERS TABLE
-- =============================================
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY AUTO_INCREMENT,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    Phone VARCHAR(15) NOT NULL UNIQUE,
    DateOfBirth DATE NOT NULL,
    Gender ENUM('Male', 'Female', 'Other') NOT NULL,
    Address VARCHAR(255) NOT NULL,
    City VARCHAR(50) NOT NULL,
    State VARCHAR(50) NOT NULL,
    ZipCode VARCHAR(10) NOT NULL,
    Nationality VARCHAR(50) DEFAULT 'Indian',
    PANNumber VARCHAR(10) UNIQUE NOT NULL,
    AadharNumber VARCHAR(12) UNIQUE NOT NULL,
    Occupation VARCHAR(100),
    AnnualIncome DECIMAL(12,2),
    Status ENUM('Active', 'Inactive', 'Suspended') DEFAULT 'Active',
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Constraints with UNIQUE names (No CURDATE())
    CONSTRAINT CHK_Customer_PAN CHECK (PANNumber REGEXP '^[A-Z]{5}[0-9]{4}[A-Z]{1}$'),
    CONSTRAINT CHK_Customer_Aadhar CHECK (AadharNumber REGEXP '^[0-9]{12}$'),
    CONSTRAINT CHK_Customer_AnnualIncome CHECK (AnnualIncome >= 0),
    CONSTRAINT CHK_Customer_EmailFormat CHECK (Email REGEXP '^[A-Za-z0-9._%-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,4}$')
);

-- View table structure
DESC Customers;

-- =============================================
-- 2.4 ACCOUNTS TABLE
-- =============================================
CREATE TABLE Accounts (
    AccountID INT PRIMARY KEY AUTO_INCREMENT,
    AccountNumber VARCHAR(20) UNIQUE NOT NULL,
    CustomerID INT NOT NULL,
    BranchID INT NOT NULL,
    AccountType ENUM('Savings', 'Current', 'Fixed Deposit', 'Recurring') NOT NULL,
    Balance DECIMAL(15,2) DEFAULT 0.00,
    InterestRate DECIMAL(5,2) DEFAULT 4.00,
    OpeningDate DATE NOT NULL,
    ClosingDate DATE,
    Status ENUM('Active', 'Closed', 'Frozen') DEFAULT 'Active',
    MinimumBalance DECIMAL(10,2) DEFAULT 1000.00,
    LastTransactionDate DATE,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Foreign Keys
    CONSTRAINT FK_Account_Customer FOREIGN KEY (CustomerID) 
        REFERENCES Customers(CustomerID) ON DELETE CASCADE,
    CONSTRAINT FK_Account_Branch FOREIGN KEY (BranchID) 
        REFERENCES Branches(BranchID),
    
    -- Check Constraints (No CURDATE())
    CONSTRAINT CHK_Balance CHECK (Balance >= 0),
    CONSTRAINT CHK_MinimumBalance CHECK (MinimumBalance >= 0),
    CONSTRAINT CHK_InterestRate CHECK (InterestRate >= 0 AND InterestRate <= 15)
    -- Removed: CONSTRAINT CHK_OpeningDate CHECK (OpeningDate <= CURDATE())
);

-- Set Auto Increment Value
ALTER TABLE Accounts AUTO_INCREMENT = 1001;

-- View table structure
DESC Accounts;

-- =============================================
-- 2.5 TRANSACTIONS TABLE
-- =============================================
CREATE TABLE Transactions (
    TransactionID INT PRIMARY KEY AUTO_INCREMENT,
    TransactionNumber VARCHAR(30) UNIQUE NOT NULL,
    AccountID INT NOT NULL,
    TransactionType ENUM('Deposit', 'Withdrawal', 'Transfer', 'Interest', 'Fee', 'Loan Payment') NOT NULL,
    Amount DECIMAL(15,2) NOT NULL,
    TransactionDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Description VARCHAR(255),
    BalanceAfter DECIMAL(15,2) NOT NULL,
    RelatedAccountID INT,
    ChequeNumber VARCHAR(20),
    ReferenceNumber VARCHAR(50),
    Status ENUM('Pending', 'Completed', 'Failed', 'Reversed') DEFAULT 'Completed',
    ProcessedBy INT,
    
    -- Foreign Keys
    CONSTRAINT FK_Transaction_Account FOREIGN KEY (AccountID) 
        REFERENCES Accounts(AccountID) ON DELETE CASCADE,
    CONSTRAINT FK_Transaction_Related FOREIGN KEY (RelatedAccountID) 
        REFERENCES Accounts(AccountID) ON DELETE SET NULL,
    CONSTRAINT FK_Transaction_Employee FOREIGN KEY (ProcessedBy) 
        REFERENCES Employees(EmployeeID) ON DELETE SET NULL,
    
    -- Check Constraints
    CONSTRAINT CHK_Amount CHECK (Amount > 0),
    CONSTRAINT CHK_ChequeNumber CHECK (ChequeNumber IS NULL OR ChequeNumber REGEXP '^[0-9]{6}$')
);

-- View table structure
DESC Transactions;

-- =============================================
-- 2.6 LOANS TABLE
-- =============================================
CREATE TABLE Loans (
    LoanID INT PRIMARY KEY AUTO_INCREMENT,
    LoanNumber VARCHAR(20) UNIQUE NOT NULL,
    CustomerID INT NOT NULL,
    BranchID INT NOT NULL,
    LoanType ENUM('Home', 'Car', 'Education', 'Personal', 'Business') NOT NULL,
    PrincipalAmount DECIMAL(15,2) NOT NULL,
    InterestRate DECIMAL(5,2) NOT NULL,
    TermMonths INT NOT NULL,
    EMI DECIMAL(12,2),
    OutstandingBalance DECIMAL(15,2),
    LoanStartDate DATE NOT NULL,
    LoanEndDate DATE,
    Status ENUM('Active', 'Closed', 'Defaulted', 'Approved', 'Rejected') DEFAULT 'Approved',
    ApprovalDate DATE,
    DisbursementDate DATE,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign Keys
    CONSTRAINT FK_Loan_Customer FOREIGN KEY (CustomerID) 
        REFERENCES Customers(CustomerID),
    CONSTRAINT FK_Loan_Branch FOREIGN KEY (BranchID) 
        REFERENCES Branches(BranchID),
    
    -- Check Constraints (No CURDATE())
    CONSTRAINT CHK_Principal CHECK (PrincipalAmount > 0),
    CONSTRAINT CHK_InterestRate_Loan CHECK (InterestRate > 0 AND InterestRate <= 20),
    CONSTRAINT CHK_TermMonths CHECK (TermMonths BETWEEN 6 AND 360),
    CONSTRAINT CHK_OutstandingBalance CHECK (OutstandingBalance >= 0)
    -- Removed: CONSTRAINT CHK_LoanDates CHECK (LoanStartDate <= IFNULL(LoanEndDate, CURDATE()))
);

-- View table structure
DESC Loans;

-- =============================================
-- 2.7 LOAN PAYMENTS TABLE
-- =============================================
CREATE TABLE LoanPayments (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    PaymentNumber VARCHAR(20) UNIQUE NOT NULL,
    LoanID INT NOT NULL,
    PaymentDate DATE NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,
    PaymentMethod ENUM('Cash', 'Cheque', 'NEFT', 'RTGS', 'Account Transfer') NOT NULL,
    Status ENUM('Pending', 'Completed', 'Failed') DEFAULT 'Completed',
    ReceivedBy INT,
    ReferenceNumber VARCHAR(50),
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign Keys
    CONSTRAINT FK_LoanPayment_Loan FOREIGN KEY (LoanID) 
        REFERENCES Loans(LoanID) ON DELETE CASCADE,
    CONSTRAINT FK_LoanPayment_Employee FOREIGN KEY (ReceivedBy) 
        REFERENCES Employees(EmployeeID) ON DELETE SET NULL,
    
    -- Check Constraints (No CURDATE())
    CONSTRAINT CHK_PaymentAmount CHECK (Amount > 0)
    -- Removed: CONSTRAINT CHK_PaymentDate CHECK (PaymentDate <= CURDATE())
);

-- View table structure
DESC LoanPayments;

-- =============================================
-- 2.8 ALTER TABLE OPERATIONS
-- =============================================
ALTER TABLE Branches ADD COLUMN TotalEmployees INT DEFAULT 0;
ALTER TABLE Branches MODIFY COLUMN Phone VARCHAR(20) NOT NULL;
-- DROP INDEX idx_branch_code ON Branches;
ALTER TABLE Branches ADD INDEX idx_branch_city (City);

-- Verify ALTER operations
DESC Branches;

-- =========================================================================================================================================================================

-- =============================================
-- 3.1 INSERT BRANCHES
-- =============================================
INSERT INTO Branches (BranchName, BranchCode, Address, City, State, ZipCode, Phone, Email, EstablishedDate) VALUES
('Head Office', 'HOB001', '123 Main Street, CBD Area', 'Mumbai', 'Maharashtra', '400001', '022-23456789', 'ho.mumbai@bankmaster.com', '2000-01-15'),
('Andheri Branch', 'ANB002', '456 SV Road, Andheri West', 'Mumbai', 'Maharashtra', '400058', '022-34567890', 'andheri@bankmaster.com', '2005-06-20'),
('Bandra Branch', 'BNB003', '789 Linking Road, Bandra West', 'Mumbai', 'Maharashtra', '400050', '022-45678901', 'bandra@bankmaster.com', '2008-11-05'),
('Delhi Branch', 'DLB004', '321 Connaught Place', 'New Delhi', 'Delhi', '110001', '011-23456789', 'delhi@bankmaster.com', '2010-03-15'),
('Chennai Branch', 'CHB005', '654 Anna Salai', 'Chennai', 'Tamil Nadu', '600002', '044-23456789', 'chennai@bankmaster.com', '2012-07-22');

-- Verify insertion
SELECT * FROM Branches;

-- =============================================
-- 3.2 INSERT EMPLOYEES
-- =============================================
INSERT INTO Employees (FirstName, LastName, Email, Phone, Designation, BranchID, HireDate, Salary, Address, City, State, ZipCode) VALUES
('Raj', 'Sharma', 'raj.sharma@bankmaster.com', '9876543210', 'Branch Manager', 1, '2000-02-01', 85000.00, '10 ABC Colony', 'Mumbai', 'Maharashtra', '400001'),
('Priya', 'Patel', 'priya.patel@bankmaster.com', '9876543211', 'Branch Manager', 2, '2005-07-15', 75000.00, '20 XYZ Colony', 'Mumbai', 'Maharashtra', '400058'),
('Amit', 'Kumar', 'amit.kumar@bankmaster.com', '9876543212', 'Branch Manager', 3, '2008-12-10', 72000.00, '30 LMN Colony', 'Mumbai', 'Maharashtra', '400050'),
('Sunita', 'Reddy', 'sunita.reddy@bankmaster.com', '9876543213', 'Branch Manager', 4, '2010-04-01', 70000.00, '40 PQR Colony', 'New Delhi', 'Delhi', '110001'),
('Vikram', 'Singh', 'vikram.singh@bankmaster.com', '9876543214', 'Branch Manager', 5, '2012-08-15', 68000.00, '50 RST Colony', 'Chennai', 'Tamil Nadu', '600002');

-- Verify insertion
SELECT EmployeeID, FirstName, LastName, Email, Designation, BranchID, Salary FROM Employees;

-- =============================================
-- 3.3 INSERT CUSTOMERS
-- =============================================
INSERT INTO Customers (FirstName, LastName, Email, Phone, DateOfBirth, Gender, Address, City, State, ZipCode, PANNumber, AadharNumber, Occupation, AnnualIncome) VALUES
('Aarav', 'Sharma', 'aarav.sharma@gmail.com', '9876543001', '1985-03-15', 'Male', '101 Lake View, Andheri', 'Mumbai', 'Maharashtra', '400058', 'ABCDE1234F', '123456789012', 'Software Engineer', 1200000.00),
('Isha', 'Patel', 'isha.patel@gmail.com', '9876543002', '1990-07-22', 'Female', '202 Hill Road, Bandra', 'Mumbai', 'Maharashtra', '400050', 'BCDEF2345G', '234567890123', 'Doctor', 1800000.00),
('Rohan', 'Kumar', 'rohan.kumar@gmail.com', '9876543003', '1988-11-05', 'Male', '303 Park Street, South Delhi', 'New Delhi', 'Delhi', '110001', 'CDEFG3456H', '345678901234', 'Business Owner', 2500000.00),
('Sneha', 'Reddy', 'sneha.reddy@gmail.com', '9876543004', '1992-01-20', 'Female', '404 Temple Road, T Nagar', 'Chennai', 'Tamil Nadu', '600002', 'DEFGH4567I', '456789012345', 'Chartered Accountant', 900000.00),
('Vikram', 'Singh', 'vikram.singh@gmail.com', '9876543005', '1982-09-10', 'Male', '505 Golf Course, Gurgaon', 'Gurgaon', 'Haryana', '122001', 'EFGHI5678J', '567890123456', 'IT Consultant', 2200000.00),
('Priya', 'Mehta', 'priya.mehta@gmail.com', '9876543006', '1995-03-25', 'Female', '606 Lake View', 'Mumbai', 'Maharashtra', '400058', 'FGHIJ6789K', '678901234567', 'Marketing Manager', 1500000.00),
('Arjun', 'Verma', 'arjun.verma@gmail.com', '9876543007', '1987-08-14', 'Male', '707 Park Avenue', 'Delhi', 'Delhi', '110001', 'GHIJK7890L', '789012345678', 'Architect', 1700000.00),
('Neha', 'Gupta', 'neha.gupta@gmail.com', '9876543008', '1991-12-01', 'Female', '808 Lake Road', 'Chennai', 'Tamil Nadu', '600002', 'HIJKL8901M', '890123456789', 'Teacher', 800000.00);

-- Verify insertion
SELECT CustomerID, FirstName, LastName, Email, City, AnnualIncome FROM Customers;

-- =============================================
-- 3.4 INSERT ACCOUNTS
-- =============================================
INSERT INTO Accounts (AccountNumber, CustomerID, BranchID, AccountType, Balance, InterestRate, OpeningDate, MinimumBalance) VALUES
('ACC202400001', 1, 1, 'Savings', 250000.00, 4.5, '2020-01-15', 1000.00),
('ACC202400002', 2, 2, 'Current', 500000.00, NULL, '2020-02-20', 10000.00),
('ACC202400003', 3, 4, 'Savings', 175000.00, 4.5, '2020-03-10', 1000.00),
('ACC202400004', 4, 5, 'Fixed Deposit', 300000.00, 7.5, '2020-04-01', NULL),
('ACC202400005', 5, 5, 'Savings', 450000.00, 4.5, '2021-01-05', 1000.00),
('ACC202400006', 6, 2, 'Savings', 350000.00, 4.5, '2021-06-15', 1000.00),
('ACC202400007', 7, 4, 'Current', 600000.00, NULL, '2022-02-10', 10000.00),
('ACC202400008', 8, 5, 'Savings', 150000.00, 4.5, '2022-08-20', 1000.00);

-- Verify insertion
SELECT AccountID, AccountNumber, CustomerID, BranchID, AccountType, Balance, InterestRate FROM Accounts;

-- =============================================
-- 3.5 INSERT TRANSACTIONS
-- =============================================
INSERT INTO Transactions (TransactionNumber, AccountID, TransactionType, Amount, TransactionDate, Description, BalanceAfter, Status, ProcessedBy) VALUES
('TXN20240115001', 1001, 'Deposit', 50000.00, '2024-01-15 09:30:00', 'Cash Deposit', 300000.00, 'Completed', 1),
('TXN20240115002', 1001, 'Withdrawal', 10000.00, '2024-01-15 10:15:00', 'ATM Withdrawal', 290000.00, 'Completed', 1),
('TXN20240115003', 1002, 'Deposit', 100000.00, '2024-01-15 11:00:00', 'Cheque Deposit', 600000.00, 'Completed', 2),
('TXN20240115004', 1003, 'Withdrawal', 15000.00, '2024-01-15 11:30:00', 'ATM Withdrawal', 160000.00, 'Completed', 4),
('TXN20240115005', 1004, 'Deposit', 200000.00, '2024-01-15 12:00:00', 'Transfer from Savings', 500000.00, 'Completed', 5),
('TXN20240116001', 1001, 'Deposit', 25000.00, '2024-01-16 09:00:00', 'Salary Credit', 315000.00, 'Completed', 1),
('TXN20240116002', 1005, 'Withdrawal', 5000.00, '2024-01-16 10:00:00', 'ATM Withdrawal', 445000.00, 'Completed', 5),
('TXN20240116003', 1002, 'Transfer', 50000.00, '2024-01-16 11:00:00', 'Transfer to ACC202400001', 550000.00, 'Completed', 2),
('TXN20240117001', 1006, 'Deposit', 30000.00, '2024-01-17 09:30:00', 'Cash Deposit', 380000.00, 'Completed', 2),
('TXN20240117002', 1007, 'Withdrawal', 10000.00, '2024-01-17 10:45:00', 'ATM Withdrawal', 590000.00, 'Completed', 4),
('TXN20240118001', 1008, 'Deposit', 15000.00, '2024-01-18 09:15:00', 'Cash Deposit', 165000.00, 'Completed', 5),
('TXN20240118002', 1003, 'Deposit', 25000.00, '2024-01-18 10:30:00', 'Salary Credit', 185000.00, 'Completed', 4);

-- Verify insertion
SELECT TransactionID, TransactionNumber, AccountID, TransactionType, Amount, TransactionDate, BalanceAfter 
FROM Transactions 
ORDER BY TransactionDate DESC 
LIMIT 5;

-- =============================================
-- 3.6 INSERT LOANS
-- =============================================
INSERT INTO Loans (LoanNumber, CustomerID, BranchID, LoanType, PrincipalAmount, InterestRate, TermMonths, EMI, OutstandingBalance, LoanStartDate, Status, ApprovalDate, DisbursementDate) VALUES
('LNH2024001', 1, 1, 'Home', 5000000.00, 8.5, 240, 43400.00, 4500000.00, '2020-06-01', 'Active', '2020-05-25', '2020-06-01'),
('LNC2024001', 2, 2, 'Car', 1000000.00, 9.0, 60, 20758.00, 800000.00, '2021-03-15', 'Active', '2021-03-10', '2021-03-15'),
('LNE2024001', 3, 4, 'Education', 800000.00, 7.5, 84, 12000.00, 600000.00, '2021-07-01', 'Active', '2021-06-25', '2021-07-01'),
('LNP2024001', 4, 5, 'Personal', 300000.00, 12.0, 36, 9964.00, 200000.00, '2022-01-10', 'Active', '2022-01-05', '2022-01-10'),
('LNB2024001', 5, 5, 'Business', 2000000.00, 10.0, 120, 26400.00, 1800000.00, '2022-05-20', 'Active', '2022-05-15', '2022-05-20');

-- Verify insertion
SELECT LoanID, LoanNumber, CustomerID, LoanType, PrincipalAmount, InterestRate, OutstandingBalance, Status FROM Loans;

-- =============================================
-- 3.7 INSERT LOAN PAYMENTS
-- =============================================
INSERT INTO LoanPayments (PaymentNumber, LoanID, PaymentDate, Amount, PaymentMethod, Status, ReceivedBy) VALUES
('LPMT2024001', 1, '2024-01-01', 43400.00, 'NEFT', 'Completed', 1),
('LPMT2024002', 1, '2024-02-01', 43400.00, 'NEFT', 'Completed', 1),
('LPMT2024003', 2, '2024-01-15', 20758.00, 'Account Transfer', 'Completed', 2),
('LPMT2024004', 3, '2024-01-10', 12000.00, 'RTGS', 'Completed', 4),
('LPMT2024005', 4, '2024-01-20', 9964.00, 'Cash', 'Completed', 5),
('LPMT2024006', 5, '2024-01-05', 26400.00, 'NEFT', 'Completed', 5);

-- Verify insertion
SELECT PaymentID, PaymentNumber, LoanID, PaymentDate, Amount, PaymentMethod FROM LoanPayments;

-- =========================================================================================================================================================================

-- =============================================
-- 4.1 UPDATE STATEMENTS
-- =============================================

-- Update employee salary with 10% increment for managers hired before 2010
UPDATE Employees 
SET Salary = Salary * 1.10 
WHERE Designation = 'Branch Manager' AND YEAR(HireDate) < 2010;

SELECT EmployeeID, FirstName, LastName, Salary, HireDate FROM Employees;

-- Update branch manager details
UPDATE Branches SET ManagerID = 1 WHERE BranchID = 1;
UPDATE Branches SET ManagerID = 2 WHERE BranchID = 2;
UPDATE Branches SET ManagerID = 3 WHERE BranchID = 3;
UPDATE Branches SET ManagerID = 4 WHERE BranchID = 4;
UPDATE Branches SET ManagerID = 5 WHERE BranchID = 5;

SELECT BranchID, BranchName, ManagerID FROM Branches;

-- Update account status for frozen accounts
UPDATE Accounts 
SET Status = 'Frozen' 
WHERE Balance < MinimumBalance;

SELECT AccountID, AccountNumber, Balance, MinimumBalance, Status FROM Accounts;


-- =============================================
-- 4.2 DELETE STATEMENTS
-- =============================================

-- Soft delete - Update status instead of physical delete
UPDATE Customers SET Status = 'Inactive' 
WHERE DATEDIFF(CURDATE(), CreatedAt) > 365*5;

SELECT CustomerID, FirstName, LastName, Status FROM Customers;

-- =========================================================================================================================================================================

-- =============================================
-- 5.1 SELECT WITH WHERE CLAUSE
-- =============================================

-- Active customers in Mumbai
SELECT * FROM Customers 
WHERE City = 'Mumbai' AND Status = 'Active';

-- =============================================
-- 5.2 SELECT WITH ORDER BY
-- =============================================

-- Customers ordered by income descending
SELECT FirstName, LastName, AnnualIncome 
FROM Customers 
WHERE Status = 'Active' 
ORDER BY AnnualIncome DESC;

-- =============================================
-- 5.3 SELECT WITH LIMIT (TOP)
-- =============================================

-- Top 5 highest income customers
SELECT CustomerID, FirstName, LastName, AnnualIncome 
FROM Customers 
ORDER BY AnnualIncome DESC 
LIMIT 5;

-- =============================================
-- 5.4 SELECT DISTINCT
-- =============================================

-- Unique cities from customers
SELECT DISTINCT City FROM Customers;

-- Unique account types
SELECT DISTINCT AccountType FROM Accounts;

-- Unique loan types
SELECT DISTINCT LoanType FROM Loans;

-- =========================================================================================================================================================================

-- =============================================
-- 6.1 WHERE CLAUSE WITH MULTIPLE CONDITIONS
-- =============================================

-- AND operator
SELECT * FROM Accounts 
WHERE Balance > 100000 
AND AccountType = 'Savings' 
AND Status = 'Active';

-- OR operator
SELECT * FROM Customers 
WHERE City = 'Mumbai' 
OR City = 'Delhi' 
OR City = 'Chennai';

-- NOT operator
SELECT * FROM Employees WHERE NOT Status = 'Active';

-- =============================================
-- 6.2 LIKE AND WILDCARDS
-- =============================================

-- Customers with first name starting with 'A'
SELECT * FROM Customers 
WHERE FirstName LIKE 'A%';

-- Emails ending with @gmail.com
SELECT FirstName, LastName, Email FROM Customers 
WHERE Email LIKE '%@gmail.com';


-- =============================================
-- 6.3 IN OPERATOR
-- =============================================

-- Accounts with specific types
SELECT * FROM Accounts 
WHERE AccountType IN ('Savings', 'Current');

-- Subquery with IN
SELECT * FROM Accounts 
WHERE BranchID IN (
    SELECT BranchID FROM Branches WHERE City = 'Mumbai'
);

-- =============================================
-- 6.4 BETWEEN OPERATOR
-- =============================================

-- Accounts with balance between 100,000 and 500,000
SELECT * FROM Accounts 
WHERE Balance BETWEEN 100000 AND 500000;

-- =============================================
-- 6.5 IS NULL / IS NOT NULL
-- =============================================

-- Accounts with NULL Interest Rate
SELECT AccountNumber, AccountType, InterestRate 
FROM Accounts 
WHERE InterestRate IS NULL;

-- Accounts with NULL Minimum Balance
SELECT AccountNumber, AccountType, MinimumBalance 
FROM Accounts 
WHERE MinimumBalance IS NULL;

-- Using IFNULL to handle NULL values
SELECT 
    AccountNumber,
    IFNULL(InterestRate, 0) as InterestRate,
    IFNULL(MinimumBalance, 0) as MinimumBalance
FROM Accounts;


-- =============================================
-- 6.6 ALIASES
-- =============================================

-- Column Aliases
SELECT 
    CONCAT(FirstName, ' ', LastName) AS FullName,
    AnnualIncome AS 'Yearly Income',
    TIMESTAMPDIFF(YEAR, DateOfBirth, CURDATE()) AS Age
FROM Customers;

-- =========================================================================================================================================================================

-- =============================================
-- 7.1 INNER JOIN
-- =============================================

-- Customers with their accounts
SELECT 
    c.CustomerID,
    c.FirstName,
    c.LastName,
    a.AccountNumber,
    a.AccountType,
    a.Balance
FROM Customers c
INNER JOIN Accounts a ON c.CustomerID = a.CustomerID
WHERE a.Status = 'Active';


-- Multiple INNER JOINs
SELECT 
    t.TransactionID,
    a.AccountNumber,
    c.FirstName,
    c.LastName,
    t.TransactionType,
    t.Amount,
    t.TransactionDate
FROM Transactions t
INNER JOIN Accounts a ON t.AccountID = a.AccountID
INNER JOIN Customers c ON a.CustomerID = c.CustomerID
ORDER BY t.TransactionDate DESC;

-- =============================================
-- 7.2 LEFT JOIN
-- =============================================

-- All customers and their accounts (including those without accounts)
SELECT 
    c.CustomerID,
    c.FirstName,
    c.LastName,
    a.AccountNumber,
    a.Balance
FROM Customers c
LEFT JOIN Accounts a ON c.CustomerID = a.CustomerID;

-- Customers with no accounts
SELECT 
    c.CustomerID,
    c.FirstName,
    c.LastName,
    c.Email
FROM Customers c
LEFT JOIN Accounts a ON c.CustomerID = a.CustomerID
WHERE a.AccountID IS NULL;


-- =============================================
-- 7.3 RIGHT JOIN
-- =============================================

-- All accounts with customer details
SELECT 
    a.AccountNumber,
    a.AccountType,
    a.Balance,
    c.FirstName,
    c.LastName
FROM Customers c
RIGHT JOIN Accounts a ON c.CustomerID = a.CustomerID;


-- =============================================
-- 7.4 FULL JOIN (Emulated in MySQL)
-- =============================================

-- Full outer join using UNION
SELECT 
    c.CustomerID,
    c.FirstName,
    c.LastName,
    a.AccountNumber,
    a.Balance
FROM Customers c
LEFT JOIN Accounts a ON c.CustomerID = a.CustomerID

UNION

SELECT 
    c.CustomerID,
    c.FirstName,
    c.LastName,
    a.AccountNumber,
    a.Balance
FROM Customers c
RIGHT JOIN Accounts a ON c.CustomerID = a.CustomerID;

-- =============================================
-- 7.5 SELF JOIN
-- =============================================

-- Customers with similar income
SELECT 
    c1.CustomerID,
    c1.FirstName,
    c1.AnnualIncome,
    c2.CustomerID AS SimilarCustomerID,
    c2.FirstName AS SimilarCustomer,
    c2.AnnualIncome AS SimilarIncome
FROM Customers c1
JOIN Customers c2 ON c1.AnnualIncome = c2.AnnualIncome
WHERE c1.CustomerID < c2.CustomerID;

-- =========================================================================================================================================================================

-- =============================================
-- 8.1 COUNT, SUM, AVG, MIN, MAX
-- =============================================

-- Basic aggregate queries
SELECT 
    COUNT(*) AS TotalCustomers,
    COUNT(DISTINCT City) AS UniqueCities,
    SUM(AnnualIncome) AS TotalIncome,
    AVG(AnnualIncome) AS AverageIncome,
    MIN(AnnualIncome) AS MinimumIncome,
    MAX(AnnualIncome) AS MaximumIncome
FROM Customers;

-- Account aggregates
SELECT 
    COUNT(AccountID) AS ActiveAccounts,
    SUM(Balance) AS TotalDeposits,
    AVG(Balance) AS AverageBalance,
    MIN(Balance) AS MinimumBalance,
    MAX(Balance) AS MaximumBalance
FROM Accounts 
WHERE Status = 'Active';


-- =============================================
-- 8.2 GROUP BY WITH AGGREGATE FUNCTIONS
-- =============================================

-- Branch-wise account summary
SELECT 
    b.BranchName,
    COUNT(a.AccountID) AS NumberOfAccounts,
    SUM(a.Balance) AS TotalBalance,
    AVG(a.Balance) AS AvgBalance
FROM Branches b
JOIN Accounts a ON b.BranchID = a.BranchID
GROUP BY b.BranchName
ORDER BY TotalBalance DESC;

-- Account type summary
SELECT 
    AccountType,
    COUNT(*) AS AccountCount,
    SUM(Balance) AS TotalBalance,
    AVG(Balance) AS AvgBalance,
    MIN(Balance) AS MinBalance,
    MAX(Balance) AS MaxBalance
FROM Accounts
GROUP BY AccountType;


-- =============================================
-- 8.3 HAVING CLAUSE
-- =============================================

-- Branches with more than 1 account and total balance > 500,000
SELECT 
    b.BranchName,
    COUNT(a.AccountID) AS AccountCount,
    SUM(a.Balance) AS TotalBalance
FROM Branches b
JOIN Accounts a ON b.BranchID = a.BranchID
GROUP BY b.BranchName
HAVING AccountCount > 1 AND TotalBalance > 500000;

-- Account types with average balance > 200,000
SELECT 
    AccountType,
    AVG(Balance) AS AvgBalance
FROM Accounts
GROUP BY AccountType
HAVING AvgBalance > 200000;

-- =========================================================================================================================================================================

-- =============================================
-- 9.1 Subquery with WHERE
-- =============================================

-- Customers with above average balance
SELECT 
    c.CustomerID,
    c.FirstName,
    c.LastName,
    a.AccountNumber,
    a.Balance
FROM Customers c
JOIN Accounts a ON c.CustomerID = a.CustomerID
WHERE a.Balance > (SELECT AVG(Balance) FROM Accounts);


-- =============================================
-- 9.2 Subquery with IN
-- =============================================

-- Customers with accounts in Mumbai
SELECT * FROM Customers 
WHERE CustomerID IN (
    SELECT CustomerID 
    FROM Accounts 
    WHERE BranchID IN (
        SELECT BranchID 
        FROM Branches 
        WHERE City = 'Mumbai'
    )
);


-- =============================================
-- 9.3 EXISTS Operator
-- =============================================

-- Customers who have at least one account
SELECT * FROM Customers c
WHERE EXISTS (
    SELECT 1 FROM Accounts a 
    WHERE a.CustomerID = c.CustomerID
);

-- =========================================================================================================================================================================

-- =============================================
-- 10.1 Simple CASE
-- =============================================

-- Customer Age Groups
SELECT 
    FirstName,
    LastName,
    TIMESTAMPDIFF(YEAR, DateOfBirth, CURDATE()) AS Age,
    CASE 
        WHEN TIMESTAMPDIFF(YEAR, DateOfBirth, CURDATE()) < 30 THEN 'Young'
        WHEN TIMESTAMPDIFF(YEAR, DateOfBirth, CURDATE()) BETWEEN 30 AND 50 THEN 'Middle Aged'
        ELSE 'Senior'
    END AS AgeGroup
FROM Customers;


-- Account Balance Categories
SELECT 
    AccountNumber,
    Balance,
    CASE 
        WHEN Balance < 10000 THEN 'Low Balance'
        WHEN Balance BETWEEN 10000 AND 100000 THEN 'Medium Balance'
        WHEN Balance BETWEEN 100001 AND 1000000 THEN 'High Balance'
        ELSE 'Very High Balance'
    END AS BalanceCategory
FROM Accounts;


-- =============================================
-- 10.2 CASE in Aggregation
-- =============================================

-- Account type distribution by branch
SELECT 
    b.BranchName,
    COUNT(CASE WHEN a.AccountType = 'Savings' THEN 1 END) AS SavingsCount,
    COUNT(CASE WHEN a.AccountType = 'Current' THEN 1 END) AS CurrentCount,
    COUNT(CASE WHEN a.AccountType = 'Fixed Deposit' THEN 1 END) AS FDCount,
    COUNT(CASE WHEN a.AccountType = 'Recurring' THEN 1 END) AS RDCount
FROM Branches b
LEFT JOIN Accounts a ON b.BranchID = a.BranchID
GROUP BY b.BranchName;


-- =============================================
-- 10.3 CASE in ORDER BY
-- =============================================

-- Order by account priority
SELECT AccountNumber, AccountType, Balance
FROM Accounts
ORDER BY 
    CASE AccountType 
        WHEN 'Savings' THEN 1
        WHEN 'Current' THEN 2
        WHEN 'Fixed Deposit' THEN 3
        ELSE 4
    END;

-- =========================================================================================================================================================================

-- =============================================
-- 11.1 UNION (Remove Duplicates)
-- =============================================

-- List all cities from customers and branches
SELECT City FROM Customers
UNION
SELECT City FROM Branches
ORDER BY City;

-- Account holders and loan holders
SELECT 
    CustomerID,
    'Account Holder' AS Type
FROM Accounts
UNION
SELECT 
    CustomerID,
    'Loan Holder' AS Type
FROM Loans;

-- =============================================
-- 11.2 UNION ALL (Include Duplicates)
-- =============================================

-- All transactions from accounts
SELECT 
    'Account Transaction' AS TransactionSource,
    TransactionNumber,
    TransactionType,
    Amount,
    TransactionDate
FROM Transactions
UNION ALL
SELECT 
    'Loan Payment' AS TransactionSource,
    PaymentNumber,
    'Payment' AS TransactionType,
    Amount,
    PaymentDate AS TransactionDate
FROM LoanPayments
ORDER BY TransactionDate DESC;

-- =========================================================================================================================================================================

-- =============================================
-- 12.1 Simple Views
-- =============================================

-- Create View for Customer Summary
CREATE VIEW vw_CustomerSummary AS
SELECT 
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS FullName,
    c.Email,
    c.Phone,
    c.City,
    c.AnnualIncome,
    COUNT(a.AccountID) AS TotalAccounts,
    SUM(a.Balance) AS TotalBalance,
    GROUP_CONCAT(DISTINCT a.AccountType) AS AccountTypes
FROM Customers c
LEFT JOIN Accounts a ON c.CustomerID = a.CustomerID
WHERE c.Status = 'Active'
GROUP BY c.CustomerID, c.FirstName, c.LastName, c.Email, c.Phone, c.City, c.AnnualIncome;

-- Query the view
SELECT * FROM vw_CustomerSummary;


-- Create View for Branch Performance
CREATE VIEW vw_BranchPerformance AS
SELECT 
    b.BranchID,
    b.BranchName,
    b.City,
    COUNT(DISTINCT e.EmployeeID) AS EmployeeCount,
    COUNT(DISTINCT a.CustomerID) AS CustomerCount,
    COUNT(a.AccountID) AS AccountCount,
    SUM(a.Balance) AS TotalDeposits,
    AVG(a.Balance) AS AvgBalance
FROM Branches b
LEFT JOIN Employees e ON b.BranchID = e.BranchID AND e.Status = 'Active'
LEFT JOIN Accounts a ON b.BranchID = a.BranchID AND a.Status = 'Active'
GROUP BY b.BranchID, b.BranchName, b.City;

-- Query the view
SELECT * FROM vw_BranchPerformance;

-- =========================================================================================================================================================================

-- =============================================
-- 13.1 Procedure with Parameters
-- =============================================

DELIMITER //

-- Get Customer Account Summary
CREATE PROCEDURE GetCustomerAccountSummary(IN p_CustomerID INT)
BEGIN
    SELECT 
        c.CustomerID,
        CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
        a.AccountID,
        a.AccountNumber,
        a.AccountType,
        a.Balance,
        a.OpeningDate,
        b.BranchName
    FROM Customers c
    LEFT JOIN Accounts a ON c.CustomerID = a.CustomerID
    LEFT JOIN Branches b ON a.BranchID = b.BranchID
    WHERE c.CustomerID = p_CustomerID;
END //

DELIMITER ;

-- Call procedure
CALL GetCustomerAccountSummary(1);


-- =============================================
-- 13.2 Procedure with INOUT Parameters
-- =============================================

DELIMITER //

CREATE PROCEDURE GetBranchTotalDeposits(
    IN p_BranchID INT,
    OUT p_TotalDeposits DECIMAL(15,2),
    OUT p_AccountCount INT
)
BEGIN
    SELECT 
        SUM(Balance),
        COUNT(*)
    INTO 
        p_TotalDeposits,
        p_AccountCount
    FROM Accounts
    WHERE BranchID = p_BranchID AND Status = 'Active';
END //

DELIMITER ;

-- Call procedure with OUT parameters
CALL GetBranchTotalDeposits(1, @TotalDeposits, @AccountCount);
SELECT @TotalDeposits AS TotalDeposits, @AccountCount AS AccountCount;

-- =========================================================================================================================================================================

-- =============================================
-- 14.1 BEFORE INSERT Trigger
-- =============================================

DELIMITER //

-- Auto-generate account number
CREATE TRIGGER trg_BeforeInsertAccount
BEFORE INSERT ON Accounts
FOR EACH ROW
BEGIN
    IF NEW.AccountNumber IS NULL OR NEW.AccountNumber = '' THEN
        SET NEW.AccountNumber = CONCAT(
            'ACC',
            DATE_FORMAT(NOW(), '%Y'),
            LPAD(FLOOR(RAND() * 99999), 5, '0')
        );
    END IF;
    
    IF NEW.OpeningDate IS NULL THEN
        SET NEW.OpeningDate = CURDATE();
    END IF;
    
    IF NEW.MinimumBalance IS NULL THEN
        SET NEW.MinimumBalance = CASE 
            WHEN NEW.AccountType = 'Savings' THEN 1000
            WHEN NEW.AccountType = 'Current' THEN 10000
            ELSE 0
        END;
    END IF;
END //

DELIMITER ;

-- Test the trigger
INSERT INTO Accounts (CustomerID, BranchID, AccountType, Balance, InterestRate) 
VALUES (1, 1, 'Savings', 100000, 4.5);

SELECT AccountNumber, CustomerID, AccountType, Balance, OpeningDate, MinimumBalance 
FROM Accounts WHERE AccountID = LAST_INSERT_ID();


-- =============================================
-- 14.2 AFTER INSERT Trigger
-- =============================================

-- Create Audit Log table
CREATE TABLE AuditLog (
    LogID INT PRIMARY KEY AUTO_INCREMENT,
    TableName VARCHAR(50),
    Action VARCHAR(20),
    RecordID INT,
    UserID VARCHAR(50),
    ActionDate DATETIME,
    OldData TEXT,
    NewData TEXT
);

DELIMITER //

CREATE TRIGGER trg_AfterInsertCustomer
AFTER INSERT ON Customers
FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (TableName, Action, RecordID, UserID, ActionDate, OldData, NewData)
    VALUES (
        'Customers',
        'INSERT',
        NEW.CustomerID,
        USER(),
        NOW(),
        NULL,
        CONCAT('First Name: ', NEW.FirstName, ', Last Name: ', NEW.LastName)
    );
END //

DELIMITER ;

-- Test the trigger
INSERT INTO Customers (FirstName, LastName, Email, Phone, DateOfBirth, Gender, Address, City, State, ZipCode, PANNumber, AadharNumber) 
VALUES ('Test', 'User', 'test.user@gmail.com', '9876543099', '1990-01-01', 'Male', 'Test Address', 'Test City', 'Test State', '123456', 'ABCDE1234G', '987654321012');

SELECT * FROM AuditLog ORDER BY LogID DESC LIMIT 1;

-- =========================================================================================================================================================================

-- =============================================
-- 15.1 Creating Indexes
-- =============================================

-- Simple Index
CREATE INDEX idx_customers_email ON Customers(Email);

-- Unique Index
-- CREATE UNIQUE INDEX idx_accounts_accountnumber ON Accounts(AccountNumber);

-- Composite Index
CREATE INDEX idx_transactions_account_date ON Transactions(AccountID, TransactionDate);

-- Full-text Index
-- CREATE FULLTEXT INDEX idx_employees_name ON Employees(FirstName, LastName);

-- Descending Index
CREATE INDEX idx_accounts_balance_desc ON Accounts(Balance DESC);

-- Show indexes
SHOW INDEX FROM Customers;
SHOW INDEX FROM Accounts;
SHOW INDEX FROM Transactions;
SHOW INDEX FROM Employees;


-- =============================================
-- 15.2 Dropping Indexes
-- =============================================

-- Drop Index
DROP INDEX idx_customers_email ON Customers;

-- Drop Index using ALTER TABLE
ALTER TABLE Accounts DROP INDEX idx_accounts_balance_desc;

-- Verify indexes after dropping
SHOW INDEX FROM Customers;
SHOW INDEX FROM Accounts;

-- =========================================================================================================================================================================

-- =============================================
-- 16.1 Query Analysis with EXPLAIN
-- =============================================

EXPLAIN SELECT * FROM Accounts WHERE AccountType = 'Savings' AND Balance > 100000;

-- =============================================
-- 16.2 ANALYZE and OPTIMIZE
-- =============================================

-- ANALYZE TABLE
ANALYZE TABLE Accounts;
ANALYZE TABLE Customers;
ANALYZE TABLE Transactions;

-- OPTIMIZE TABLE
OPTIMIZE TABLE Accounts;
OPTIMIZE TABLE Transactions;

-- =========================================================================================================================================================================

-- =============================================
-- 17.1 Create Users
-- =============================================

-- Create different user roles
CREATE USER 'admin_user'@'localhost' IDENTIFIED BY 'AdminPassword123!';
CREATE USER 'manager_user'@'%' IDENTIFIED BY 'ManagerPassword123!';
CREATE USER 'teller_user'@'localhost' IDENTIFIED BY 'TellerPassword123!';
CREATE USER 'readonly_user'@'%' IDENTIFIED BY 'ReadOnlyPassword123!';

-- Show users
SELECT User, Host FROM mysql.user WHERE User IN ('admin_user', 'manager_user', 'teller_user', 'readonly_user');

-- =============================================
-- 17.2 Grant Permissions
-- =============================================

-- Admin - Full permissions
GRANT ALL PRIVILEGES ON BankMasterPro.* TO 'admin_user'@'localhost';

-- Manager - Read/Write
GRANT SELECT, INSERT, UPDATE, DELETE ON BankMasterPro.* TO 'manager_user'@'%';

-- Teller - Limited permissions
GRANT SELECT ON BankMasterPro.Customers TO 'teller_user'@'localhost';
GRANT SELECT, INSERT ON BankMasterPro.Transactions TO 'teller_user'@'localhost';
GRANT UPDATE ON BankMasterPro.Accounts TO 'teller_user'@'localhost';

-- Readonly - View only
GRANT SELECT ON BankMasterPro.* TO 'readonly_user'@'%';

FLUSH PRIVILEGES;

-- Show grants
SHOW GRANTS FOR 'admin_user'@'localhost';
SHOW GRANTS FOR 'teller_user'@'localhost';


-- =============================================
-- 17.3 Revoke Permissions
-- =============================================

REVOKE INSERT ON BankMasterPro.Transactions FROM 'teller_user'@'localhost';
REVOKE ALL PRIVILEGES ON BankMasterPro.* FROM 'readonly_user'@'%';

FLUSH PRIVILEGES;

-- Verify revokes
SHOW GRANTS FOR 'teller_user'@'localhost';

-- =========================================================================================================================================================================

-- =============================================
-- 18.1 Explicit Transactions
-- =============================================

START TRANSACTION;

-- Multiple operations
INSERT INTO Transactions (TransactionNumber, AccountID, TransactionType, Amount, Description, BalanceAfter, Status) 
VALUES ('TXN20240119001', 1001, 'Deposit', 50000.00, 'Cash Deposit', 300000.00, 'Completed');

UPDATE Accounts SET Balance = Balance + 50000.00 WHERE AccountID = 1001;

-- Check the changes
SELECT AccountNumber, Balance FROM Accounts WHERE AccountID = 1001;

-- Commit or Rollback
COMMIT;
-- ROLLBACK;


-- =============================================
-- 18.2 Savepoints
-- =============================================

START TRANSACTION;

INSERT INTO Customers (FirstName, LastName, Email, Phone, DateOfBirth, Gender, Address, City, State, ZipCode, PANNumber, AadharNumber) 
VALUES ('Savepoint', 'Test', 'savepoint.test@gmail.com', '9876543098', '1990-01-01', 'Male', 'Savepoint Address', 'Savepoint City', 'Savepoint State', '123457', 'ABCDE1234H', '987654321013');

SAVEPOINT customer_saved;

INSERT INTO Accounts (CustomerID, BranchID, AccountType, Balance, OpeningDate) 
VALUES (LAST_INSERT_ID(), 1, 'Savings', 50000, CURDATE());

SAVEPOINT account_saved;

-- Rollback to savepoint (will rollback account but keep customer)
ROLLBACK TO customer_saved;

-- Commit the transaction
COMMIT;

-- Verify only customer was inserted
SELECT CustomerID, FirstName, LastName FROM Customers WHERE FirstName = 'Savepoint';


-- =========================================================================================================================================================================

-- =============================================
-- 19.1 Current Date/Time
-- =============================================

SELECT 
    NOW() AS CurrentDateTime,
    CURDATE() AS CurrentDate,
    CURTIME() AS CurrentTime,
    CURRENT_TIMESTAMP() AS CurrentTimestamp;
    
    
-- Date parts extraction
SELECT 
    TransactionDate,
    YEAR(TransactionDate) AS Year,
    MONTH(TransactionDate) AS Month,
    DAY(TransactionDate) AS Day,
    DAYNAME(TransactionDate) AS DayName,
    MONTHNAME(TransactionDate) AS MonthName,
    WEEKDAY(TransactionDate) AS WeekDay
FROM Transactions
LIMIT 3;


-- =============================================
-- 19.2 Date Arithmetic
-- =============================================

SELECT 
    OpeningDate,
    DATE_ADD(OpeningDate, INTERVAL 1 YEAR) AS OneYearLater,
    DATE_ADD(OpeningDate, INTERVAL 1 MONTH) AS OneMonthLater,
    DATE_ADD(OpeningDate, INTERVAL 7 DAY) AS OneWeekLater,
    DATEDIFF(CURDATE(), OpeningDate) AS DaysSinceOpening
FROM Accounts
LIMIT 3;

-- =============================================
-- 19.3 Date Formatting
-- =============================================

SELECT 
    OpeningDate,
    DATE_FORMAT(OpeningDate, '%d/%m/%Y') AS DD_MM_YYYY,
    DATE_FORMAT(OpeningDate, '%W, %d %M %Y') AS FullDate,
    DATE_FORMAT(OpeningDate, '%Y-%m-%d') AS YYYY_MM_DD,
    DATE_FORMAT(OpeningDate, '%M %e, %Y') AS Month_Day_Year
FROM Accounts
LIMIT 3;

-- =========================================================================================================================================================================

-- =============================================
-- 20.1 Basic String Functions
-- =============================================

-- CONCAT and CONCAT_WS
SELECT 
    CONCAT(FirstName, ' ', LastName) AS FullName,
    CONCAT_WS(', ', LastName, FirstName) AS LastFirst,
    CONCAT(FirstName, ' ', LEFT(LastName, 1)) AS FirstAndInitial
FROM Customers
LIMIT 3;


-- UPPER, LOWER, LENGTH
SELECT 
    FirstName,
    UPPER(FirstName) AS UpperCase,
    LOWER(LastName) AS LowerCase,
    LENGTH(FirstName) AS NameLength
FROM Customers
LIMIT 3;

-- SUBSTRING, REPLACE, TRIM
SELECT 
    Email,
    SUBSTRING(Email, 1, LOCATE('@', Email) - 1) AS Username,
    SUBSTRING(Email, LOCATE('@', Email) + 1) AS Domain,
    REPLACE(Email, '@gmail.com', '@yahoo.com') AS NewEmail
FROM Customers
LIMIT 3;

-- =========================================================================================================================================================================

-- =============================================
-- 21.1 Basic Numeric Functions
-- =============================================

-- ABS, ROUND, CEIL, FLOOR
SELECT 
    Balance,
    ROUND(Balance, 2) AS RoundedToTwo,
    ROUND(Balance, 0) AS RoundedToZero,
    CEIL(Balance) AS CeilingValue,
    FLOOR(Balance) AS FloorValue
FROM Accounts
WHERE Balance > 100000
LIMIT 3;


-- MOD, POWER, SQRT, RAND
SELECT 
    LoanID,
    PrincipalAmount,
    MOD(PrincipalAmount, 1000) AS RemainderAfterThousands,
    POWER(PrincipalAmount, 2) AS Squared,
    SQRT(PrincipalAmount) AS SquareRoot,
    FLOOR(RAND() * 100) AS RandomNumber
FROM Loans
LIMIT 3;

-- =========================================================================================================================================================================

-- =============================================
-- 22.1 Pivot Table with CASE
-- =============================================

-- Pivot: Account types by branch
SELECT 
    b.BranchName,
    COUNT(CASE WHEN a.AccountType = 'Savings' THEN 1 END) AS Savings,
    COUNT(CASE WHEN a.AccountType = 'Current' THEN 1 END) AS Current,
    COUNT(CASE WHEN a.AccountType = 'Fixed Deposit' THEN 1 END) AS FixedDeposit,
    COUNT(CASE WHEN a.AccountType = 'Recurring' THEN 1 END) AS Recurring
FROM Branches b
LEFT JOIN Accounts a ON b.BranchID = a.BranchID
GROUP BY b.BranchName;

-- =============================================
-- 22.2 Ranking and Window Functions
-- =============================================

-- ROW_NUMBER, RANK, DENSE_RANK
SELECT 
    AccountNumber,
    Balance,
    ROW_NUMBER() OVER (ORDER BY Balance DESC) AS RowNum,
    RANK() OVER (ORDER BY Balance DESC) AS RankNum,
    DENSE_RANK() OVER (ORDER BY Balance DESC) AS DenseRankNum
FROM Accounts;

-- NTILE (Quartiles)
SELECT 
    AccountNumber,
    Balance,
    NTILE(4) OVER (ORDER BY Balance DESC) AS Quartile
FROM Accounts;

-- =========================================================================================================================================================================

-- =============================================
-- 23.1 Create JSON from table data
-- =============================================

-- JSON Object
SELECT 
    JSON_OBJECT(
        'CustomerID', CustomerID,
        'Name', CONCAT(FirstName, ' ', LastName),
        'Email', Email,
        'City', City,
        'Income', AnnualIncome
    ) AS CustomerJSON
FROM Customers
WHERE CustomerID = 1;


-- JSON Array
SELECT 
    JSON_ARRAY(
        FirstName,
        LastName,
        Email,
        Phone
    ) AS CustomerArray
FROM Customers
WHERE CustomerID = 1;


-- JSON Aggregation
SELECT 
    b.BranchName,
    JSON_ARRAYAGG(
        JSON_OBJECT(
            'AccountNumber', a.AccountNumber,
            'Balance', a.Balance
        )
    ) AS AccountsJSON
FROM Branches b
JOIN Accounts a ON b.BranchID = a.BranchID
GROUP BY b.BranchID;

-- =========================================================================================================================================================================

-- =============================================
-- 24.1 Enable Event Scheduler
-- =============================================

SET GLOBAL event_scheduler = ON;

-- Check event scheduler status
SHOW VARIABLES LIKE 'event_scheduler';

-- =============================================
-- 24.2 Create Events
-- =============================================

-- Create Daily Audit Table
CREATE TABLE DailyAudit (
    AuditID INT PRIMARY KEY AUTO_INCREMENT,
    BackupDate DATE,
    TableName VARCHAR(50),
    RowCount INT,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create event for daily backup
DELIMITER //

CREATE EVENT DailyBackup
ON SCHEDULE EVERY 1 DAY
STARTS CURDATE() + INTERVAL 1 DAY
DO
BEGIN
    INSERT INTO DailyAudit (BackupDate, TableName, RowCount)
    SELECT CURDATE(), 'Accounts', COUNT(*) FROM Accounts;
    
    INSERT INTO DailyAudit (BackupDate, TableName, RowCount)
    SELECT CURDATE(), 'Customers', COUNT(*) FROM Customers;
    
    INSERT INTO DailyAudit (BackupDate, TableName, RowCount)
    SELECT CURDATE(), 'Transactions', COUNT(*) FROM Transactions;
END //

-- Reset delimiter to default
DELIMITER ;

-- Show events
SHOW EVENTS;

-- =============================================
-- 24.3 Drop Event
-- =============================================

DROP EVENT IF EXISTS DailyBackup;

-- Verify event dropped
SHOW EVENTS;

-- =========================================================================================================================================================================

-- =============================================
-- 25.1 Employee Hierarchy with CTE
-- =============================================

-- =============================================
-- RECURSIVE CTE: Branch with Employees
-- =============================================

WITH RECURSIVE BranchHierarchy AS (
    -- Start with Branches
    SELECT 
        BranchID,
        BranchName,
        City,
        1 AS Level,
        CAST(BranchName AS CHAR(200)) AS HierarchyPath
    FROM Branches
    
    UNION ALL
    
    -- Get employees for each branch
    SELECT 
        e.EmployeeID,
        CONCAT(e.FirstName, ' ', e.LastName) AS BranchName,
        e.Designation AS City,
        bh.Level + 1,
        CONCAT(bh.HierarchyPath, ' -> ', e.FirstName, ' ', e.LastName) AS HierarchyPath
    FROM Employees e
    INNER JOIN BranchHierarchy bh ON e.BranchID = bh.BranchID
    WHERE bh.Level = 1  -- Only direct employees
)
SELECT 
    BranchID AS ID,
    BranchName AS Name,
    City,
    Level,
    HierarchyPath
FROM BranchHierarchy
ORDER BY Level, BranchID, Name;


-- =============================================
-- 25.2 Number Series with CTE
-- =============================================

-- Generate number series 1 to 10
WITH RECURSIVE NumberSeries AS (
    SELECT 1 AS Number
    UNION ALL
    SELECT Number + 1 FROM NumberSeries WHERE Number < 10
)
SELECT * FROM NumberSeries;

-- =========================================================================================================================================================================

-- =============================================
-- 26.1 Cleanup Scripts
-- =============================================

-- Drop views
DROP VIEW IF EXISTS vw_CustomerSummary;
DROP VIEW IF EXISTS vw_BranchPerformance;
DROP VIEW IF EXISTS vw_DailyTransactionSummary;
DROP VIEW IF EXISTS vw_LoanPortfolio;
DROP VIEW IF EXISTS vw_ActiveCustomers;

-- Drop procedures
DROP PROCEDURE IF EXISTS GetCustomerAccountSummary;
DROP PROCEDURE IF EXISTS GetBranchTotalDeposits;
DROP PROCEDURE IF EXISTS ProcessTransaction;
DROP PROCEDURE IF EXISTS SafeTransferMoney;
DROP PROCEDURE IF EXISTS ProcessMonthlyInterest;

-- Drop triggers
DROP TRIGGER IF EXISTS trg_BeforeInsertAccount;
DROP TRIGGER IF EXISTS trg_AfterInsertCustomer;
DROP TRIGGER IF EXISTS trg_BeforeUpdateCustomer;
DROP TRIGGER IF EXISTS trg_AfterDeleteAccount;

-- Drop events
DROP EVENT IF EXISTS DailyBackup;
DROP EVENT IF EXISTS MonthlyInterestCalculation;

-- Drop tables (in correct order due to foreign keys)
DROP TABLE IF EXISTS LoanPayments;
DROP TABLE IF EXISTS Loans;
DROP TABLE IF EXISTS Transactions;
DROP TABLE IF EXISTS Accounts;
DROP TABLE IF EXISTS Customers;
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Branches;

-- Drop database
-- DROP DATABASE BankMasterPro;

-- Show remaining tables
SHOW TABLES;

-- =========================================================================================================================================================================

-- =============================================
-- QUICK REFERENCE
-- =============================================

-- 1. Get all active customers
SELECT * FROM Customers WHERE Status = 'Active';

-- 2. Get account summary for a customer
SELECT * FROM vw_CustomerSummary WHERE CustomerID = 1;

-- 3. Get branch performance
SELECT * FROM vw_BranchPerformance;

-- 4. Get top 5 customers by balance
SELECT 
    c.FirstName,
    c.LastName,
    a.Balance
FROM Customers c
JOIN Accounts a ON c.CustomerID = a.CustomerID
ORDER BY a.Balance DESC
LIMIT 5;

-- 5. Get total deposits by branch
SELECT 
    b.BranchName,
    SUM(a.Balance) AS TotalDeposits
FROM Branches b
JOIN Accounts a ON b.BranchID = a.BranchID
GROUP BY b.BranchName;

-- 6. Get customer loan summary
SELECT 
    c.FirstName,
    c.LastName,
    l.LoanType,
    l.PrincipalAmount,
    l.OutstandingBalance
FROM Customers c
JOIN Loans l ON c.CustomerID = l.CustomerID
WHERE l.Status = 'Active';

-- 7. Get daily transaction summary
SELECT 
    DATE(TransactionDate) AS Date,
    COUNT(*) AS TransactionCount,
    SUM(Amount) AS TotalAmount
FROM Transactions
GROUP BY DATE(TransactionDate)
ORDER BY Date DESC;

-- 8. Call stored procedure
CALL GetCustomerAccountSummary(1);

-- 9. Process a transaction
CALL ProcessTransaction(1001, 'Deposit', 50000.00, 'Cash Deposit', 1);

-- 10. Transfer money
CALL SafeTransferMoney(1001, 1002, 10000.00);



