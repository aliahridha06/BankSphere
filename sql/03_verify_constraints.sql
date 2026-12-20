USE BankSphereDB;
GO

-- ===== VALID rows (these should work: "1 row affected") =====
INSERT INTO Customer (FirstName, LastName, Email, NationalID)
VALUES ('Test', 'User', 'test.user@example.com', 'NID9999999999');

INSERT INTO Account (AccountNumber, CustomerID, BranchID, AccountType, Balance, OpenedDate)
VALUES ('BS9999999991', 1, 1, 'Savings', 1000.00, '2026-12-15');

INSERT INTO [Transaction] (AccountID, TransactionType, Amount, TransactionDate, Description)
VALUES (1, 'Deposit', 500.00, '2026-12-15 10:00:00', 'Test deposit');

INSERT INTO Card (AccountID, CardNumberMasked, ExpiryDate, Status)
VALUES (1, '**** **** 0001', '2028-01-01', 'Active');

INSERT INTO FraudFlag (TransactionID, Reason, FlaggedOn)
VALUES (1, 'Test flag', '2026-12-15 10:00:00');


-- DEFAULT check: Status should show Active, Reviewed should show 0
SELECT AccountNumber, Status FROM Account WHERE AccountNumber = 'BS9999999991';
SELECT Reason, Reviewed FROM FraudFlag WHERE Reason = 'Test flag';




-- INVALID rows (each one should give a red error) 

-- UNIQUE: duplicate email
INSERT INTO Customer (FirstName, LastName, Email, NationalID)
VALUES ('Test', 'Two', 'test.user@example.com', 'NID8888888888');

-- UNIQUE: duplicate national ID
INSERT INTO Customer (FirstName, LastName, Email, NationalID)
VALUES ('Test', 'Three', 'test.three@example.com', 'NID9999999999');

-- UNIQUE: duplicate account number
INSERT INTO Account (AccountNumber, CustomerID, BranchID, AccountType, Balance, OpenedDate)
VALUES ('BS9999999991', 1, 1, 'Savings', 500.00, '2026-12-15');

-- CHECK: negative balance
INSERT INTO Account (AccountNumber, CustomerID, BranchID, AccountType, Balance, OpenedDate)
VALUES ('BS9999999992', 1, 1, 'Savings', -500.00, '2026-12-15');

-- CHECK: wrong account type
INSERT INTO Account (AccountNumber, CustomerID, BranchID, AccountType, Balance, OpenedDate)
VALUES ('BS9999999993', 1, 1, 'Current', 500.00, '2026-12-15');

-- CHECK: wrong status (typo)
INSERT INTO Account (AccountNumber, CustomerID, BranchID, AccountType, Balance, OpenedDate, Status)
VALUES ('BS9999999994', 1, 1, 'Savings', 500.00, '2026-12-15', 'Actve');

-- CHECK: interest rate above 1
INSERT INTO Account (AccountNumber, CustomerID, BranchID, AccountType, Balance, OpenedDate, InterestRate)
VALUES ('BS9999999997', 1, 1, 'Savings', 500.00, '2026-12-15', 1.5);

-- CHECK: negative overdraft limit
INSERT INTO Account (AccountNumber, CustomerID, BranchID, AccountType, Balance, OpenedDate, OverdraftLimit)
VALUES ('BS9999999998', 1, 1, 'Checking', 500.00, '2026-12-15', -100);

-- CHECK: transaction amount zero
INSERT INTO [Transaction] (AccountID, TransactionType, Amount, TransactionDate)
VALUES (1, 'Deposit', 0, '2026-12-15 10:00:00');

-- CHECK: wrong transaction type
INSERT INTO [Transaction] (AccountID, TransactionType, Amount, TransactionDate)
VALUES (1, 'Refund', 500.00, '2026-12-15 10:00:00');

-- CHECK: wrong card status
INSERT INTO Card (AccountID, CardNumberMasked, ExpiryDate, Status)
VALUES (1, '**** **** 0002', '2028-01-01', 'Lost');

-- FOREIGN KEY: customer 999 does not exist
INSERT INTO Account (AccountNumber, CustomerID, BranchID, AccountType, Balance, OpenedDate)
VALUES ('BS9999999995', 999, 1, 'Savings', 1000.00, '2026-12-15');

-- FOREIGN KEY: branch 999 does not exist
INSERT INTO Account (AccountNumber, CustomerID, BranchID, AccountType, Balance, OpenedDate)
VALUES ('BS9999999996', 1, 999, 'Savings', 1000.00, '2026-12-15');

-- FOREIGN KEY: account 999 does not exist (Transaction)
INSERT INTO [Transaction] (AccountID, TransactionType, Amount, TransactionDate)
VALUES (999, 'Deposit', 500.00, '2026-12-15 10:00:00');

-- FOREIGN KEY: account 999 does not exist (Card)
INSERT INTO Card (AccountID, CardNumberMasked, ExpiryDate, Status)
VALUES (999, '**** **** 0000', '2028-01-01', 'Active');

-- FOREIGN KEY: transaction 999 does not exist
INSERT INTO FraudFlag (TransactionID, Reason, FlaggedOn)
VALUES (999, 'Test', '2026-12-15 10:00:00');

-- ===== CLEAN UP the 5 valid test rows =====
DELETE FROM FraudFlag     WHERE Reason = 'Test flag';
DELETE FROM Card          WHERE CardNumberMasked = '**** **** 0001';
DELETE FROM [Transaction] WHERE Description = 'Test deposit';
DELETE FROM Account       WHERE AccountNumber = 'BS9999999991';
DELETE FROM Customer      WHERE Email = 'test.user@example.com';
GO