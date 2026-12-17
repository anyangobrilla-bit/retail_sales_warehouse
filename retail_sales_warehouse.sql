-- ============================================================
-- RETAIL SALES DATA WAREHOUSE (PostgreSQL)
-- Star schema: one fact table and four dimension tables.
-- Loads one year (2024) of sales for three stores, with prices in KSh.
-- ============================================================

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
    Price NUMERIC(10, 2)            -- KSh
);

CREATE TABLE Time_Dimension (
    Time_ID INT PRIMARY KEY,        -- day of the year, 1 = 1 January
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
    Revenue NUMERIC(12, 2),         -- KSh: Price x Units_Sold x (1 - Discount)
    Units_Sold INT,
    Discount NUMERIC(4, 2)
);

-- 3. Load the dimensions
INSERT INTO Customer_Dimension VALUES
(1001, 'John Kamau', '25-34', 'Male', 'Naivasha', 'Nakuru'),
(1002, 'Jane Auma', '35-44', 'Female', 'Gilgil', 'Nakuru'),
(1003, 'Alice Makena', '45-54', 'Female', 'Chogoria', 'Tharaka Nithi'),
(1004, 'Brian Kiprono', '18-24', 'Male', 'Eldoret', 'Uasin Gishu'),
(1005, 'Fatuma Hassan', '35-44', 'Female', 'Mombasa Town', 'Mombasa'),
(1006, 'Peter Otieno', '25-34', 'Male', 'Kisumu', 'Kisumu'),
(1007, 'Mercy Wanjiru', '18-24', 'Female', 'Nakuru Town', 'Nakuru'),
(1008, 'David Mutua', '45-54', 'Male', 'Meru Town', 'Meru'),
(1009, 'Grace Achieng', '25-34', 'Female', 'Kondele', 'Kisumu'),
(1010, 'Samuel Kirimi', '35-44', 'Male', 'Maua', 'Meru'),
(1011, 'Lucy Chebet', '25-34', 'Female', 'Molo', 'Nakuru'),
(1012, 'Kevin Odhiambo', '18-24', 'Male', 'Ahero', 'Kisumu'),
(1013, 'Esther Gakii', '55-64', 'Female', 'Nkubu', 'Meru'),
(1014, 'Joseph Langat', '35-44', 'Male', 'Njoro', 'Nakuru'),
(1015, 'Ann Atieno', '45-54', 'Female', 'Maseno', 'Kisumu');

INSERT INTO Product_Dimension VALUES
(2001, 'Laptop A', 'Electronics', 'Brand X', 65000.00),
(2002, 'Smartphone B', 'Electronics', 'Brand Y', 25000.00),
(2003, 'Chair C', 'Furniture', 'Brand Z', 6500.00),
(2004, 'Wireless Mouse', 'Electronics', 'Brand X', 1500.00),
(2005, 'Office Desk', 'Furniture', 'Brand Z', 18000.00),
(2006, 'Printer D', 'Electronics', 'Brand Y', 22000.00),
(2007, 'Bookshelf E', 'Furniture', 'Brand Z', 9500.00),
(2008, 'Headphones F', 'Electronics', 'Brand X', 3500.00);

INSERT INTO Store_Dimension VALUES
(101, 'Store 1', 'Nakuru', 'Juma'),
(102, 'Store 2', 'Kisumu', 'Pamela'),
(103, 'Store 3', 'Meru', 'Alima');

-- One row per day of 2024
INSERT INTO Time_Dimension
SELECT EXTRACT(DOY FROM d)::INT,
       EXTRACT(YEAR FROM d)::INT,
       'Q' || EXTRACT(QUARTER FROM d)::INT,
       TRIM(TO_CHAR(d, 'Month')),
       EXTRACT(DAY FROM d)::INT,
       TRIM(TO_CHAR(d, 'Day'))
FROM generate_series(DATE '2024-01-01', DATE '2024-12-31', INTERVAL '1 day') AS d;

-- 4. Load the fact table
-- Reproducible simulated sales: busier on Fridays and Saturdays, in
-- January (back to school) and in December; Nakuru is the largest store.
SELECT setseed(0.42);

INSERT INTO Sales_Fact_Table
WITH daily AS (
    SELECT t.Time_ID, s.Store_ID, gs.n
    FROM Time_Dimension t
    CROSS JOIN Store_Dimension s
    CROSS JOIN LATERAL generate_series(1,
        GREATEST(1, ROUND(
            (CASE s.Store_ID WHEN 101 THEN 7 WHEN 102 THEN 5 ELSE 4 END)
          * (CASE WHEN t.Weekday IN ('Friday', 'Saturday') THEN 1.5 ELSE 1 END)
          * (CASE t.Month WHEN 'December' THEN 1.6 WHEN 'January' THEN 1.3
                          WHEN 'February' THEN 0.8 ELSE 1 END)
          * (0.6 + random() * 0.8))::INT)) AS gs(n)
),
picked AS (
    SELECT d.Time_ID, d.Store_ID,
           1001 + FLOOR(random() * 15)::INT AS Customer_ID,
           -- cheaper items sell more often than laptops and desks
           (ARRAY[2004, 2004, 2004, 2008, 2008, 2003, 2003, 2002, 2002,
                  2007, 2006, 2005, 2001])[1 + FLOOR(random() * 13)::INT] AS Product_ID,
           1 + FLOOR(random() * 3)::INT AS Units_Sold,
           (ARRAY[0.00, 0.00, 0.00, 0.05, 0.10])[1 + FLOOR(random() * 5)::INT] AS Discount
    FROM daily d
)
SELECT ROW_NUMBER() OVER (ORDER BY p.Time_ID, p.Store_ID),
       p.Customer_ID, p.Product_ID, p.Time_ID, p.Store_ID,
       ROUND(pr.Price * p.Units_Sold * (1 - p.Discount), 2),
       p.Units_Sold, p.Discount
FROM picked p
JOIN Product_Dimension pr ON pr.Product_ID = p.Product_ID;

-- 5. Sample star schema join query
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
JOIN Time_Dimension t ON f.Time_ID = t.Time_ID
ORDER BY f.Transaction_ID
LIMIT 10;
