USE BankSphereDB;
GO

INSERT INTO Customer (FirstName, LastName, Email, Phone, NationalID) VALUES
('Aarav','Sharma','aarav.sharma@example.com','9840000001','NID1000000001'),
('Diya','Iyer','diya.iyer@example.com','9840000002','NID1000000002'),
('Karthik','Raman','karthik.raman@example.com','9840000003','NID1000000003'),
('Meera','Nair','meera.nair@example.com','9840000004','NID1000000004'),
('Rohan','Verma','rohan.verma@example.com','9840000005','NID1000000005'),
('Priya','Menon','priya.menon@example.com','9840000006','NID1000000006'),
('Aditya','Kumar','aditya.kumar@example.com','9840000007','NID1000000007'),
('Nisha','Reddy','nisha.reddy@example.com','9840000008','NID1000000008'),
('Farhan','Ali','farhan.ali@example.com','9840000009','NID1000000009'),
('Sneha','Pillai','sneha.pillai@example.com','9840000010','NID1000000010');

INSERT INTO Branch (BranchName, City) VALUES
('Anna Nagar Branch','Chennai'),
('T Nagar Branch','Chennai'),
('Adyar Branch','Chennai'),
('Velachery Branch','Chennai'),
('Koramangala Branch','Bengaluru'),
('Indiranagar Branch','Bengaluru'),
('Banjara Hills Branch','Hyderabad'),
('Andheri Branch','Mumbai'),
('Connaught Place Branch','Delhi'),
('Salt Lake Branch','Kolkata');

INSERT INTO Account (AccountNumber, CustomerID, BranchID, AccountType, Balance, OpenedDate, Status, InterestRate, OverdraftLimit) VALUES
('BS1000000001',1,1,'Savings',52000.00,'2024-01-15','Active',0.0400,NULL),
('BS1000000002',2,2,'Checking',18500.50,'2024-02-10','Active',NULL,5000.00),
('BS1000000003',3,1,'Savings',120000.00,'2023-11-05','Active',0.0450,NULL),
('BS1000000004',4,3,'Checking',7600.75,'2024-03-20','Active',NULL,3000.00),
('BS1000000005',5,4,'Savings',3400.00,'2024-04-12','Frozen',0.0400,NULL),
('BS1000000006',6,5,'Checking',25000.00,'2023-09-30','Active',NULL,10000.00),
('BS1000000007',7,6,'Savings',68000.25,'2024-05-18','Active',0.0500,NULL),
('BS1000000008',8,7,'Checking',0.00,'2023-12-01','Closed',NULL,2000.00),
('BS1000000009',9,8,'Savings',91000.00,'2024-06-25','Active',0.0450,NULL),
('BS1000000010',10,9,'Checking',15200.00,'2024-07-08','Active',NULL,5000.00);

INSERT INTO Card (AccountID, CardNumberMasked, ExpiryDate, Status) VALUES
(1,'**** **** 4821','2028-01-31','Active'),
(2,'**** **** 1093','2027-06-30','Active'),
(3,'**** **** 7745','2029-03-31','Active'),
(4,'**** **** 3320','2026-11-30','Expired'),
(5,'**** **** 5567','2027-09-30','Blocked'),
(6,'**** **** 9012','2028-08-31','Active'),
(7,'**** **** 2284','2026-10-31','Expired'),
(8,'**** **** 6651','2025-12-31','Expired'),
(9,'**** **** 8830','2029-05-31','Active'),
(10,'**** **** 4476','2028-12-31','Active');

INSERT INTO [Transaction] (AccountID, TransactionType, Amount, TransactionDate, RelatedAccountID, Description) VALUES
(1,'Deposit',10000.00,'2026-12-01 10:15:00',NULL,'Salary credit'),
(2,'Withdrawal',2500.00,'2026-12-01 11:30:00',NULL,'ATM cash withdrawal'),
(3,'Transfer',5000.00,'2026-12-02 09:45:00',1,'Rent payment'),
(1,'Transfer',1200.00,'2026-12-02 14:20:00',2,'Shared bill'),
(4,'Deposit',3000.00,'2026-12-03 16:05:00',NULL,'Cash deposit'),
(6,'Withdrawal',4000.00,'2026-12-04 12:10:00',NULL,'Shopping'),
(7,'Transfer',15000.00,'2026-12-05 13:40:00',9,'Business payment'),
(9,'Deposit',20000.00,'2026-12-06 10:00:00',NULL,'Cheque deposit'),
(10,'Withdrawal',800.00,'2026-12-07 18:25:00',NULL,'Grocery'),
(2,'Transfer',500.00,'2026-12-08 09:05:00',6,'Gift');

INSERT INTO FraudFlag (TransactionID, Reason, FlaggedOn, Reviewed) VALUES
(3,'Large transfer above threshold','2026-12-02 09:46:00',0),
(4,'Rapid repeated transfers from same account','2026-12-02 14:21:00',1),
(7,'Large transfer above threshold','2026-12-05 13:41:00',0),
(10,'Rapid repeated transfers from same account','2026-12-08 09:06:00',0),
(6,'Unusual withdrawal amount','2026-12-04 12:11:00',1),
(8,'Large deposit above threshold','2026-12-06 10:01:00',0),
(2,'Unusual withdrawal time','2026-12-01 11:31:00',1),
(9,'Possible card testing small withdrawal','2026-12-07 18:26:00',0),
(1,'Large deposit above threshold','2026-12-01 10:16:00',1),
(5,'Cash deposit pattern review','2026-12-03 16:06:00',0);
GO