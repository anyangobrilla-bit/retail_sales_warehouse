-- Drop existing tables if they exist to avoid errors
DROP TABLE IF EXISTS Sales_Fact_Table CASCADE;
DROP TABLE IF EXISTS Customer_Dimension CASCADE;
DROP TABLE IF EXISTS Product_Dimension CASCADE;
DROP TABLE IF EXISTS Time_Dimension CASCADE;
DROP TABLE IF EXISTS Store_Dimension CASCADE;

-- 1. Create Dimension Tables
CREATE TABLE Customer_Dimension (
    Customer_ID INT PRIMARY KEY,
    Name VARCHAR(100),
    Age_Group VARCHAR(25),
    Gender VARCHAR(20),
    Town VARCHAR(50),
    County VARCHAR(50)
);

CREATE TABLE Product_Dimension (
    Product_ID INT PRIMARY KEY,
    Product_Name VARCHAR(100),
    Category VARCHAR(50),
    Brand VARCHAR(50),
    Price NUMERIC(10, 2)
);

CREATE TABLE Time_Dimension (
    Time_ID INT PRIMARY KEY,
    Year INT,
    Quarter VARCHAR(10),
    Month VARCHAR(20),
    Day INT,
    Weekday VARCHAR(20)
);

CREATE TABLE Store_Dimension (
    Store_ID INT PRIMARY KEY,
    Store_Name VARCHAR(50),
    Location VARCHAR(50),
    Manager VARCHAR(50)
);

-- 2. Create Fact Table with Foreign Keys
CREATE TABLE Sales_Fact_Table (
    Transaction_ID INT PRIMARY KEY,
    Customer_ID INT REFERENCES Customer_Dimension(Customer_ID),
    Product_ID INT REFERENCES Product_Dimension(Product_ID),
    Time_ID INT REFERENCES Time_Dimension(Time_ID),
    Store_ID INT REFERENCES Store_Dimension(Store_ID),
    Revenue NUMERIC(10, 2),
    Units_Sold INT,
    Discount NUMERIC(4, 2)
);

-- 3. Insert Additional Data
INSERT INTO Customer_Dimension VALUES 
(1001, 'John Kamau', '25–34', 'Male', 'Naivasha', 'Nakuru'),
(1002, 'Jane Auma', '35–44', 'Female', 'Gilgil', 'Nakuru'),
(1003, 'Alice Makena', '45–54', 'Female', 'Chogoria', 'Tharaka Nithi'),
(1004, 'Brian Kiprono', '18–24', 'Male', 'Eldoret', 'Uasin Gishu'),
(1005, 'Fatuma Hassan', '35–44', 'Female', 'Mombasa Town', 'Mombasa');

INSERT INTO Product_Dimension VALUES 
(2001, 'Laptop A', 'Electronics', 'Brand X', 500.00),
(2002, 'Smartphone B', 'Electronics', 'Brand Y', 300.00),
(2003, 'Chair C', 'Furniture', 'Brand Z', 100.00),
(2004, 'Wireless Mouse', 'Electronics', 'Brand X', 25.00),
(2005, 'Office Desk', 'Furniture', 'Brand Z', 200.00);

INSERT INTO Time_Dimension VALUES 
(1, 2024, 'Q1', 'January', 15, 'Monday'),
(2, 2024, 'Q1', 'February', 10, 'Saturday'),
(3, 2024, 'Q1', 'March', 22, 'Friday'),
(4, 2024, 'Q2', 'April', 5, 'Friday');

INSERT INTO Store_Dimension VALUES 
(101, 'Store 1', 'Nakuru', 'Juma'),
(102, 'Store 2', 'Kisumu', 'Pamela'),
(103, 'Store 3', 'Meru', 'Alima');

INSERT INTO Sales_Fact_Table VALUES 
(1, 1001, 2001, 1, 101, 500.00, 10, 0.05),
(2, 1002, 2002, 1, 102, 300.00, 5, 0.10),
(3, 1003, 2003, 2, 103, 700.00, 7, 0.02),
(4, 1004, 2004, 3, 101, 75.00, 3, 0.00),
(5, 1005, 2005, 4, 102, 400.00, 2, 0.08);

-- 4. Sample Star Schema Join Query
SELECT 
    f.Transaction_ID,
    c.Name AS Customer_Name,
    p.Product_Name,
    s.Store_Name,
    t.Month,
    f.Revenue,
    f.Units_Sold
FROM Sales_Fact_Table f
JOIN Customer_Dimension c ON f.Customer_ID = c.Customer_ID
JOIN Product_Dimension p ON f.Product_ID = p.Product_ID
JOIN Store_Dimension s ON f.Store_ID = s.Store_ID
JOIN Time_Dimension t ON f.Time_ID = t.Time_ID;