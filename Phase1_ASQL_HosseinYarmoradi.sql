use [project_phase_one]

CREATE TABLE Activity_checking (
    Client_ID INT,
    Account_ID INT,
    Open_Date DATE,
    Assets INT,
    Status VARCHAR(10)
	PRIMARY KEY (Client_ID, Account_ID)
);

INSERT INTO Activity_checking (Client_ID, Account_ID, Open_Date, Assets, Status)
VALUES
    (1001, 20032, '2019-11-02', 7744, 'Active'),
    (1002, 20056, '2020-12-12', -12451, 'Inactive'),
    (1003, 20032, '2019-01-12', 1274, 'Active'),
    (1003, 20074, '2019-01-19', 7683, 'Active'),
    (1002, 20793, '2017-09-17', -591, 'Active'),
    (1004, 20142, '2017-02-16', 14144, 'Active'),
    (1005, 21943, '2016-10-24', 13981, 'Active'),
    (1006, 29371, '2008-06-09', 14049, 'Inactive'),
    (1002, 29081, '2018-04-05', 2092, 'Active');

select * from Activity_checking

CREATE TABLE Activity_creditcard (
    Client_ID INT,
    Account_ID INT,
    Open_Date DATE,
    Credit_Status VARCHAR(10),
    Assets int,
    PRIMARY KEY (Client_ID, Account_ID)  
);

INSERT INTO Activity_creditcard (Client_ID, Account_ID, Open_Date, Credit_Status, Assets)
VALUES
    (1003, 313058, '2015-12-17', 'Active', -4059),
    (1004, 339524, '2019-01-16', 'Active', -4327),
    (1002, 330572, '2019-09-26', 'Active', 15392),
    (1003, 396821, '2020-02-07', 'Inactive', -1359),
    (1004, 375271, '2018-03-15', 'Active', -1601),
    (1003, 373859, '2020-09-09', 'Active', 16515),
    (1006, 383733, '2017-11-08', 'Inactive', 5226),
    (1006, 353413, '2018-03-16', 'Inactive', 13741),
    (1005, 365605, '2017-06-25', 'Active', -4110);

select * from Activity_creditcard


--1. XYZ_Since_Date: The first date when the customer started a relationship with XYZ (earliest Open_Date from both datasets).

SELECT Client_ID, MIN(Open_Date) AS Since_Date
FROM (
   SELECT Client_ID, Open_Date FROM Activity_checking
   UNION ALL
   SELECT Client_ID, Open_Date FROM Activity_creditcard
) AS combined_data
GROUP BY Client_ID;


--2. Product1_Since_Date: The first date when the customer joined Product1 (checking accounts).

SELECT Client_ID, MIN(Open_Date) AS Product1_Since_Date
FROM Activity_checking
WHERE Status = 'Active'
GROUP BY Client_ID;



--3. Product2_Since_Date: The first date when the customer joined Product2 (credit card accounts).

SELECT Client_ID, MIN(Open_Date) AS Product2_Since_Date
FROM Activity_creditcard
WHERE Credit_Status = 'Active'
GROUP BY Client_ID;



--4. Total_Actives: The total number of active accounts under the customer.

SELECT Client_ID, COUNT(*) AS Total_Actives
FROM (
   SELECT Client_ID FROM Activity_checking WHERE Status = 'Active'
   UNION ALL
   SELECT Client_ID FROM Activity_creditcard WHERE Credit_Status = 'Active'
) AS active_accounts
GROUP BY Client_ID;



--5. Total_Assets: The total assets for each custome.

SELECT Client_ID, SUM(Assets) AS Total_Assets
FROM (
   SELECT Client_ID, Assets FROM Activity_checking WHERE Status = 'Active'
   UNION ALL
   SELECT Client_ID, Assets FROM Activity_creditcard WHERE Credit_Status = 'Active'
) AS active_assets
GROUP BY Client_ID;


--6. Explain how you would create and insert data into the tables provided for the XYZ activity datasets.
-- Answer in word file

--7. How would you track the first relationship date (XYZ_Since_Date) for a customer across both checking and credit card datasets?

SELECT Client_ID, 
       MIN(Open_Date) AS XYZ_Since_Date
FROM (
    SELECT Client_ID, Open_Date 
    FROM Activity_checking
    UNION ALL
    SELECT Client_ID, Open_Date 
    FROM Activity_creditcard
) AS combined
GROUP BY Client_ID
ORDER BY Client_ID;


--8. Describe the SQL query you would write to find the first date a customer joined Product1 (checking accounts).

SELECT Client_ID, 
       MIN(Open_Date) AS First_Date_Joined_Product1
FROM Activity_checking
GROUP BY Client_ID
ORDER BY Client_ID;



--9. How can you calculate the total number of active accounts for each client using data from both datasets?

SELECT ac.Client_ID,
    COUNT(DISTINCT ac.Account_ID) + COUNT(DISTINCT acd.Account_ID) AS Total_Active_Accounts
FROM Activity_checking ac
LEFT JOIN  Activity_creditcard acd ON ac.Client_ID = acd.Client_ID
WHERE ac.Status = 'Active' OR acd.Credit_Status = 'Active'
GROUP BY ac.Client_ID;



--10. What approach would you use to calculate the total assets for each client, considering both positive and negative asset values?

SELECT ac.Client_ID,
    SUM(ac.Assets) + SUM(acd.Assets) AS Total_Assets
FROM Activity_checking ac
LEFT JOIN Activity_creditcard acd ON ac.Client_ID = acd.Client_ID
GROUP BY ac.Client_ID;



--11. How would you optimize your SQL queries to handle large datasets efficiently?

CREATE INDEX idx_client_id ON Activity_checking (Client_ID);
CREATE INDEX idx_account_id ON Activity_creditcard (Account_ID);
CREATE INDEX idx_status ON Activity_checking (Status);


--12. What methods can you use to handle missing data or inconsistencies when generating reports from these datasets?
-- Answer in word file

--13. Describe how you can join multiple tables in SQL to create a consolidated report for customer metrics.
-- Answer in word file

--14. What indexing strategies would you recommend to improve query performance in this scenario?
-- Answer in word file

--15. How can SQL aggregate functions like SUM, MIN, and COUNT help in calculating the required KPIs?
-- Answer in word file

 
CREATE TABLE Product_Sales1 (
    product INT,
    no INT,
    q INT,
    price DECIMAL(10, 2)
);

INSERT INTO Product_Sales1 VALUES
(23, 3, 12, 250.00),
(23, 15, 24, 450.00),
(23, 25, 16, 346.00),
(46, 45, 25, 560.00);


CREATE TABLE Product_Sales2 (
    product INT,
    no INT,
    price DECIMAL(10, 2)
);

INSERT INTO Product_Sales2 VALUES
(46, 23, 250.00),
(27, 15, 450.00),
(37, 25, 36.00),
(46, 50, 700.00);


CREATE TABLE POS1 (
    date DATE,
    sales DECIMAL(10, 2),
    product INT,
    no INT
);

INSERT INTO POS1 VALUES
('2001-01-22', 250.00, 23, 3),
('2002-01-22', 300.00, 27, 15);


CREATE TABLE POS2 (
    date DATE,
    sales DECIMAL(10, 2),
    product INT,
    no INT
);

INSERT INTO POS2 VALUES
('2001-01-22', 280.00, 23, 3),
('2002-01-22', 150.00, 37, 25);

CREATE TABLE POS3 (
    date DATE,
    sales DECIMAL(10, 2),
    product INT,
    no INT
);

INSERT INTO POS3 VALUES
('2001-01-22', 280.00, 23, 3),
('2002-01-22', 400.00, 27, 15);


--1. Find Duplicates: Write a query to identify common products and records duplicated between Table 1 and Table 2.

SELECT p1.product, p1.no
FROM POS1 p1
JOIN POS2 p2 ON p1.product = p2.product AND p1.no = p2.no
UNION ALL
SELECT p1.product, p1.no
FROM POS1 p1
JOIN POS3 p3 ON p1.product = p3.product AND p1.no = p3.no
UNION ALL
SELECT p2.product, p2.no
FROM POS2 p2
JOIN POS3 p3 ON p2.product = p3.product AND p2.no = p3.no;


--2. Merge Tables: Write a query to merge the two product tables, including duplicate records, into a new table (Merged_Table).

CREATE TABLE Merged_Table (
    product INT,
    no INT,
    q INT NULL,
    price DECIMAL(10, 2)
);

INSERT INTO Merged_Table (product, no, q, price)
SELECT product, no, q, price FROM Product_Sales1
UNION ALL
SELECT product, no, NULL AS q, price FROM Product_Sales2;

select * from Merged_Table


--3. Remove Duplicates: Write a query to create a new table (Cleaned_Table) by removing duplicate records from Merged_Table.

CREATE TABLE Cleaned_Table (
    product INT,
    no INT,
    q INT NULL,
    price DECIMAL(10, 2)
);

INSERT INTO Cleaned_Table (product, no, q, price)
SELECT DISTINCT product, no, q, price 
FROM Merged_Table;

select * from Cleaned_Table


--4. Sales Summary: Create a temporary table to calculate the sum of sales for each product on each date using data from POS1, POS2, and POS3.

CREATE TABLE #Sales_Summary (
    date DATE,
    product INT,
    total_sales DECIMAL(10, 2)
);

INSERT INTO #Sales_Summary (date, product, total_sales)
SELECT date, product, SUM(sales) AS total_sales
FROM (
    SELECT date, product, sales FROM POS1
    UNION ALL
    SELECT date, product, sales FROM POS2
    UNION ALL
    SELECT date, product, sales FROM POS3
) AS combined_sales
GROUP BY date, product;

SELECT * FROM #Sales_Summary;


--5. Sales Aggregation: Write a query to calculate the total sales for each product across all dates using the temporary sales table created in the previous step.

SELECT product, SUM(total_sales) AS total_sales
FROM #Sales_Summary
GROUP BY product;


--6. Sales Report: Generate a report that lists each product along with:
--o Total sales (from all POS tables),
--o Total distinct transaction dates,
--o Average sales per transaction.


SELECT 
    product,
    SUM(sales) AS total_sales,                             
    COUNT(DISTINCT date) AS total_distinct_dates,          
    AVG(sales) AS avg_sales_per_transaction                
FROM 
    (SELECT product, sales, date FROM POS1
     UNION ALL
     SELECT product, sales, date FROM POS2
     UNION ALL
     SELECT product, sales, date FROM POS3) AS merged_sales
GROUP BY 
    product;


-- Create Txn_tbl table
CREATE TABLE Txn_tbl (
    customer_id INT,
    txn_id INT PRIMARY KEY,
    Txn_type_key INT,
    amount INT
);

INSERT INTO Txn_tbl (customer_id, txn_id, Txn_type_key, amount) 
VALUES 
(1, 1001, 3125, 100),
(1, 1002, 3124, 50),
(2, 1003, 3546, 200),
(1, 1004, 3543, 50),
(3, 1005, 14, 30),
(2, 1006, 3125, 20),
(2, 1007, 3600, 10),
(1, 1008, 1600, 20);

-- Create Account_tbl table
CREATE TABLE Account_tbl (
    customer_id INT,
    account_id INT PRIMARY KEY,
    create_date DATE
);

-- Insert data into Account_tbl
INSERT INTO Account_tbl (customer_id, account_id, create_date) 
VALUES 
(1, 101, '2022-09-01'),
(1, 102, '2023-11-15'),
(1, 103, '2025-01-01'),
(2, 104, '2018-10-22'),
(3, 105, '2020-09-18');


--1. Write a query to find the most recent account_id for each customer based on the create_date.

WITH RankedAccounts AS (
    SELECT customer_id, account_id, create_date,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY create_date DESC) AS row_num
    FROM Account_tbl
)
SELECT customer_id, account_id, create_date
FROM RankedAccounts
WHERE row_num = 1;


--2. Join Txn_tbl with Account_tbl and return the transaction details along with the most recent account_id for each customer.

SELECT t.customer_id, t.txn_id, t.Txn_type_key, t.amount, 
       a.account_id, a.create_date
FROM Txn_tbl t
JOIN (
    SELECT a.customer_id, a.account_id, a.create_date
    FROM Account_tbl a
    JOIN (
        SELECT customer_id, MAX(create_date) AS max_create_date
        FROM Account_tbl
        GROUP BY customer_id
    ) recent_accounts
    ON a.customer_id = recent_accounts.customer_id
    AND a.create_date = recent_accounts.max_create_date
) a ON t.customer_id = a.customer_id;


--3. How can you calculate the total transaction amount for each customer and display it alongside their most recent account information?*/

SELECT t.customer_id, 
       SUM(t.amount) AS total_transaction_amount, 
       a.account_id, 
       a.create_date
FROM Txn_tbl t
JOIN (
    SELECT a.customer_id, a.account_id, a.create_date
    FROM Account_tbl a
    JOIN (
        SELECT customer_id, MAX(create_date) AS max_create_date
        FROM Account_tbl
        GROUP BY customer_id
    ) recent_accounts
    ON a.customer_id = recent_accounts.customer_id
    AND a.create_date = recent_accounts.max_create_date
) a ON t.customer_id = a.customer_id
GROUP BY t.customer_id, a.account_id, a.create_date;

--4. Describe how you would handle cases where a customer has no account records in the Account_tbl.
-- Answer in word file


--5. Suggest an indexing strategy to optimize the query performance when joining the Txn_tbl and Account_tbl.

CREATE INDEX idx_customer_id_txn ON Txn_tbl (customer_id);
CREATE INDEX idx_customer_id_account ON Account_tbl (customer_id);
CREATE INDEX idx_create_date_account ON Account_tbl (create_date);
SELECT 
    t.customer_id, 
    t.txn_id, 
    t.Txn_type_key, 
    t.amount, 
    a.account_id, 
    a.create_date
FROM 
    Txn_tbl t
JOIN 
    (
        SELECT customer_id, account_id, create_date
        FROM Account_tbl a1
        WHERE a1.create_date = 
            (SELECT MAX(create_date)
             FROM Account_tbl a2
             WHERE a1.customer_id = a2.customer_id)
    ) a
ON t.customer_id = a.customer_id;


--6. Write a query that returns one row for each customer with:
--o A column for the number of credit transactions,
--o A column for the total amount of credit transactions,
--o A column for the number of debit transactions,
--o A column for the total amount of debit transactions.

SELECT 
    customer_id,
    COUNT(CASE WHEN Txn_type_key IN (3125, 3124, 3600, 4500, 6577, 8900) THEN txn_id END) AS credit_txn_count,
    SUM(CASE WHEN Txn_type_key IN (3125, 3124, 3600, 4500, 6577, 8900) THEN amount ELSE 0 END) AS credit_txn_total,
    COUNT(CASE WHEN Txn_type_key IN (3546, 3543, 14, 1600, 8700, 8888) THEN txn_id END) AS debit_txn_count,
    SUM(CASE WHEN Txn_type_key IN (3546, 3543, 14, 1600, 8700, 8888) THEN amount ELSE 0 END) AS debit_txn_total
FROM Txn_tbl
GROUP BY customer_id;