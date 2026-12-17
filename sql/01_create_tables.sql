USE master;
GO
IF DB_ID('BankSphereDB') IS NOT NULL
BEGIN
    ALTER DATABASE BankSphereDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE BankSphereDB;
END
GO
CREATE DATABASE BankSphereDB;
GO
USE BankSphereDB;
GO

CREATE TABLE Customer (
    CustomerID  INT IDENTITY(1,1) PRIMARY KEY,
    FirstName   NVARCHAR(50)  NOT NULL,
    LastName    NVARCHAR(50)  NOT NULL,
    Email       NVARCHAR(100) NOT NULL UNIQUE,
    Phone       NVARCHAR(15)  NULL,
    NationalID  NVARCHAR(30)  NOT NULL UNIQUE
);

CREATE TABLE Branch (
    BranchID    INT IDENTITY(1,1) PRIMARY KEY,
    BranchName  NVARCHAR(100) NOT NULL,
    City        NVARCHAR(50)  NOT NULL
);

CREATE TABLE Account (
    AccountID       INT IDENTITY(1,1) PRIMARY KEY,
    AccountNumber   NVARCHAR(20) NOT NULL UNIQUE,
    CustomerID      INT NOT NULL,
    BranchID        INT NOT NULL,
    AccountType     NVARCHAR(20) NOT NULL CHECK (AccountType IN ('Savings','Checking')),
    Balance         DECIMAL(15,2) NOT NULL CHECK (Balance >= 0),
    OpenedDate      DATE NOT NULL,
    Status          NVARCHAR(20) NOT NULL DEFAULT 'Active'
                    CHECK (Status IN ('Active','Frozen','Closed')),
    InterestRate    DECIMAL(5,4) NULL CHECK (InterestRate BETWEEN 0 AND 1),
    OverdraftLimit  DECIMAL(15,2) NULL CHECK (OverdraftLimit >= 0),
    CONSTRAINT FK_Account_Customer FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
    CONSTRAINT FK_Account_Branch   FOREIGN KEY (BranchID)   REFERENCES Branch(BranchID)
);

CREATE TABLE [Transaction] (
    TransactionID    INT IDENTITY(1,1) PRIMARY KEY,
    AccountID        INT NOT NULL,
    TransactionType  NVARCHAR(20) NOT NULL
                     CHECK (TransactionType IN ('Deposit','Withdrawal','Transfer')),
    Amount           DECIMAL(15,2) NOT NULL CHECK (Amount > 0),
    TransactionDate  DATETIME2 NOT NULL,
    RelatedAccountID INT NULL,
    Description      NVARCHAR(200) NULL,
    CONSTRAINT FK_Transaction_Account FOREIGN KEY (AccountID) REFERENCES Account(AccountID)
);

CREATE TABLE Card (
    CardID            INT IDENTITY(1,1) PRIMARY KEY,
    AccountID         INT NOT NULL,
    CardNumberMasked  NVARCHAR(20) NOT NULL,
    ExpiryDate        DATE NOT NULL,
    Status            NVARCHAR(20) NOT NULL
                      CHECK (Status IN ('Active','Blocked','Expired')),
    CONSTRAINT FK_Card_Account FOREIGN KEY (AccountID) REFERENCES Account(AccountID)
);

CREATE TABLE FraudFlag (
    FlagID         INT IDENTITY(1,1) PRIMARY KEY,
    TransactionID  INT NOT NULL,
    Reason         NVARCHAR(200) NOT NULL,
    FlaggedOn      DATETIME2 NOT NULL,
    Reviewed       BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_FraudFlag_Transaction FOREIGN KEY (TransactionID) REFERENCES [Transaction](TransactionID)
);
GO


CREATE INDEX IX_Account_CustomerID      ON Account(CustomerID);
CREATE INDEX IX_Account_BranchID        ON Account(BranchID);
CREATE INDEX IX_Transaction_AccountID   ON [Transaction](AccountID);
CREATE INDEX IX_Transaction_Date        ON [Transaction](TransactionDate);
CREATE INDEX IX_Card_AccountID          ON Card(AccountID);
CREATE INDEX IX_FraudFlag_TransactionID ON FraudFlag(TransactionID);
GO