USE BankSphereDB;

SELECT OBJECT_NAME(parent_object_id) AS TableName, name, definition
FROM sys.check_constraints;

SELECT name AS ForeignKey,
       OBJECT_NAME(parent_object_id) AS ChildTable,
       OBJECT_NAME(referenced_object_id) AS ParentTable
FROM sys.foreign_keys;

USE BankSphereDB;
GO
SET NOCOUNT ON;

CREATE TABLE #R (
    ID INT IDENTITY(1,1),
    Test NVARCHAR(60),
    Expected NVARCHAR(20),
    Result NVARCHAR(30),
    Detail NVARCHAR(300)
);

-- ===== VALID inserts (should succeed) =====
BEGIN TRY
  INSERT INTO Customer (FirstName,LastName,Email,NationalID)
  VALUES ('Test','User','test.user@example.com','NID9999999999');
  INSERT INTO #R VALUES ('Customer valid insert','Success','PASS','1 row inserted');
END TRY
BEGIN CATCH
  INSERT INTO #R VALUES ('Customer valid insert','Success','FAIL',ERROR_MESSAGE());
END CATCH;

BEGIN TRY
  INSERT INTO Account (AccountNumber,CustomerID,BranchID,AccountType,Balance,OpenedDate)
  VALUES ('BS9999999991',1,1,'Savings',1000.00,'2026-12-15');
  INSERT INTO #R VALUES ('Account valid insert','Success','PASS','1 row inserted');
END TRY
BEGIN CATCH
  INSERT INTO #R VALUES ('Account valid insert','Success','FAIL',ERROR_MESSAGE());
END CATCH;

INSERT INTO #R
SELECT 'DEFAULT Account.Status','Active',
       CASE WHEN Status='Active' THEN 'PASS' ELSE 'FAIL' END,
       'Status = ' + Status
FROM Account WHERE AccountNumber='BS9999999991';

BEGIN TRY
  INSERT INTO [Transaction] (AccountID,TransactionType,Amount,TransactionDate,Description)
  VALUES (1,'Deposit',500.00,'2026-12-15 10:00:00','Test deposit');
  INSERT INTO #R VALUES ('Transaction valid insert','Success','PASS','1 row inserted');
END TRY
BEGIN CATCH
  INSERT INTO #R VALUES ('Transaction valid insert','Success','FAIL',ERROR_MESSAGE());
END CATCH;

BEGIN TRY
  INSERT INTO Card (AccountID,CardNumberMasked,ExpiryDate,Status)
  VALUES (1,'**** **** 0001','2028-01-01','Active');
  INSERT INTO #R VALUES ('Card valid insert','Success','PASS','1 row inserted');
END TRY
BEGIN CATCH
  INSERT INTO #R VALUES ('Card valid insert','Success','FAIL',ERROR_MESSAGE());
END CATCH;

BEGIN TRY
  INSERT INTO FraudFlag (TransactionID,Reason,FlaggedOn)
  VALUES (1,'Test flag','2026-12-15 10:00:00');
  INSERT INTO #R VALUES ('FraudFlag valid insert','Success','PASS','1 row inserted');
END TRY
BEGIN CATCH
  INSERT INTO #R VALUES ('FraudFlag valid insert','Success','FAIL',ERROR_MESSAGE());
END CATCH;

INSERT INTO #R
SELECT 'DEFAULT FraudFlag.Reviewed','0',
       CASE WHEN Reviewed=0 THEN 'PASS' ELSE 'FAIL' END,
       'Reviewed = ' + CAST(Reviewed AS NVARCHAR(5))
FROM FraudFlag WHERE Reason='Test flag';

-- ===== INVALID inserts (should be blocked) =====
BEGIN TRY
  INSERT INTO Customer (FirstName,LastName,Email,NationalID)
  VALUES ('Test','Two','test.user@example.com','NID8888888888');
  INSERT INTO #R VALUES ('UNIQUE Email (duplicate)','Blocked','FAIL','Row was accepted');
END TRY
BEGIN CATCH
  INSERT INTO #R VALUES ('UNIQUE Email (duplicate)','Blocked','PASS',ERROR_MESSAGE());
END CATCH;

BEGIN TRY
  INSERT INTO Customer (FirstName,LastName,Email,NationalID)
  VALUES ('Test','Three','test.three@example.com','NID9999999999');
  INSERT INTO #R VALUES ('UNIQUE NationalID (duplicate)','Blocked','FAIL','Row was accepted');
END TRY
BEGIN CATCH
  INSERT INTO #R VALUES ('UNIQUE NationalID (duplicate)','Blocked','PASS',ERROR_MESSAGE());
END CATCH;

BEGIN TRY
  INSERT INTO Account (AccountNumber,CustomerID,BranchID,AccountType,Balance,OpenedDate)
  VALUES ('BS9999999991',1,1,'Savings',500.00,'2026-12-15');
  INSERT INTO #R VALUES ('UNIQUE AccountNumber (duplicate)','Blocked','FAIL','Row was accepted');
END TRY
BEGIN CATCH
  INSERT INTO #R VALUES ('UNIQUE AccountNumber (duplicate)','Blocked','PASS',ERROR_MESSAGE());
END CATCH;

BEGIN TRY
  INSERT INTO Account (AccountNumber,CustomerID,BranchID,AccountType,Balance,OpenedDate)
  VALUES ('BS9999999992',1,1,'Savings',-500.00,'2026-12-15');
  INSERT INTO #R VALUES ('CHECK Balance >= 0 (negative)','Blocked','FAIL','Row was accepted');
END TRY
BEGIN CATCH
  INSERT INTO #R VALUES ('CHECK Balance >= 0 (negative)','Blocked','PASS',ERROR_MESSAGE());
END CATCH;

BEGIN TRY
  INSERT INTO Account (AccountNumber,CustomerID,BranchID,AccountType,Balance,OpenedDate)
  VALUES ('BS9999999993',1,1,'Current',500.00,'2026-12-15');
  INSERT INTO #R VALUES ('CHECK AccountType (Current)','Blocked','FAIL','Row was accepted');
END TRY
BEGIN CATCH
  INSERT INTO #R VALUES ('CHECK AccountType (Current)','Blocked','PASS',ERROR_MESSAGE());
END CATCH;

BEGIN TRY
  INSERT INTO Account (AccountNumber,CustomerID,BranchID,AccountType,Balance,OpenedDate,Status)
  VALUES ('BS9999999994',1,1,'Savings',500.00,'2026-12-15','Actve');
  INSERT INTO #R VALUES ('CHECK Account Status (typo)','Blocked','FAIL','Row was accepted');
END TRY
BEGIN CATCH
  INSERT INTO #R VALUES ('CHECK Account Status (typo)','Blocked','PASS',ERROR_MESSAGE());
END CATCH;

BEGIN TRY
  INSERT INTO [Transaction] (AccountID,TransactionType,Amount,TransactionDate)
  VALUES (1,'Deposit',0,'2026-12-15 10:00:00');
  INSERT INTO #R VALUES ('CHECK Amount > 0 (zero)','Blocked','FAIL','Row was accepted');
END TRY
BEGIN CATCH
  INSERT INTO #R VALUES ('CHECK Amount > 0 (zero)','Blocked','PASS',ERROR_MESSAGE());
END CATCH;

BEGIN TRY
  INSERT INTO [Transaction] (AccountID,TransactionType,Amount,TransactionDate)
  VALUES (1,'Refund',500.00,'2026-12-15 10:00:00');
  INSERT INTO #R VALUES ('CHECK TransactionType (Refund)','Blocked','FAIL','Row was accepted');
END TRY
BEGIN CATCH
  INSERT INTO #R VALUES ('CHECK TransactionType (Refund)','Blocked','PASS',ERROR_MESSAGE());
END CATCH;

BEGIN TRY
  INSERT INTO Card (AccountID,CardNumberMasked,ExpiryDate,Status)
  VALUES (1,'**** **** 0002','2028-01-01','Lost');
  INSERT INTO #R VALUES ('CHECK Card Status (Lost)','Blocked','FAIL','Row was accepted');
END TRY
BEGIN CATCH
  INSERT INTO #R VALUES ('CHECK Card Status (Lost)','Blocked','PASS',ERROR_MESSAGE());
END CATCH;

BEGIN TRY
  INSERT INTO Account (AccountNumber,CustomerID,BranchID,AccountType,Balance,OpenedDate)
  VALUES ('BS9999999995',999,1,'Savings',1000.00,'2026-12-15');
  INSERT INTO #R VALUES ('FK Account -> Customer (999)','Blocked','FAIL','Row was accepted');
END TRY
BEGIN CATCH
  INSERT INTO #R VALUES ('FK Account -> Customer (999)','Blocked','PASS',ERROR_MESSAGE());
END CATCH;

BEGIN TRY
  INSERT INTO Account (AccountNumber,CustomerID,BranchID,AccountType,Balance,OpenedDate)
  VALUES ('BS9999999996',1,999,'Savings',1000.00,'2026-12-15');
  INSERT INTO #R VALUES ('FK Account -> Branch (999)','Blocked','FAIL','Row was accepted');
END TRY
BEGIN CATCH
  INSERT INTO #R VALUES ('FK Account -> Branch (999)','Blocked','PASS',ERROR_MESSAGE());
END CATCH;

BEGIN TRY
  INSERT INTO [Transaction] (AccountID,TransactionType,Amount,TransactionDate)
  VALUES (999,'Deposit',500.00,'2026-12-15 10:00:00');
  INSERT INTO #R VALUES ('FK Transaction -> Account (999)','Blocked','FAIL','Row was accepted');
END TRY
BEGIN CATCH
  INSERT INTO #R VALUES ('FK Transaction -> Account (999)','Blocked','PASS',ERROR_MESSAGE());
END CATCH;

BEGIN TRY
  INSERT INTO Card (AccountID,CardNumberMasked,ExpiryDate,Status)
  VALUES (999,'**** **** 0000','2028-01-01','Active');
  INSERT INTO #R VALUES ('FK Card -> Account (999)','Blocked','FAIL','Row was accepted');
END TRY
BEGIN CATCH
  INSERT INTO #R VALUES ('FK Card -> Account (999)','Blocked','PASS',ERROR_MESSAGE());
END CATCH;

BEGIN TRY
  INSERT INTO FraudFlag (TransactionID,Reason,FlaggedOn)
  VALUES (999,'Test','2026-12-15 10:00:00');
  INSERT INTO #R VALUES ('FK FraudFlag -> Transaction (999)','Blocked','FAIL','Row was accepted');
END TRY
BEGIN CATCH
  INSERT INTO #R VALUES ('FK FraudFlag -> Transaction (999)','Blocked','PASS',ERROR_MESSAGE());
END CATCH;

-- ===== CLEAN UP the test rows =====
DELETE FROM FraudFlag     WHERE Reason = 'Test flag';
DELETE FROM Card          WHERE CardNumberMasked = '**** **** 0001';
DELETE FROM [Transaction] WHERE Description = 'Test deposit';
DELETE FROM Account       WHERE AccountNumber = 'BS9999999991';
DELETE FROM Customer      WHERE Email = 'test.user@example.com';

-- ===== FINAL RESULT (take your screenshot of this) =====
SELECT ID, Test, Expected, Result, Detail FROM #R ORDER BY ID;

DROP TABLE #R;