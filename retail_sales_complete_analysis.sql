-- ==========================================
-- Task 1: Slice by Product Category (Electronics)
-- Fixing the product dimension at one category gives a slice of the cube.
-- ==========================================
SELECT
    t.month,
    p.product_name,
    s.store_name,
    SUM(fs.revenue) AS total_revenue
FROM
    sales_fact_table fs
JOIN
    product_dimension p ON fs.product_id = p.product_id
JOIN
    time_dimension t ON fs.time_id = t.time_id
JOIN
    store_dimension s ON fs.store_id = s.store_id
WHERE
    p.category = 'Electronics'
GROUP BY
    t.month, p.product_name, s.store_name
ORDER BY
    MIN(t.time_id), s.store_name, total_revenue DESC;

-- Slice summary: Electronics revenue by store
SELECT
    s.store_name,
    s.location,
    SUM(fs.units_sold) AS units_sold,
    SUM(fs.revenue) AS total_revenue
FROM
    sales_fact_table fs
JOIN
    product_dimension p ON fs.product_id = p.product_id
JOIN
    store_dimension s ON fs.store_id = s.store_id
WHERE
    p.category = 'Electronics'
GROUP BY
    s.store_name, s.location
ORDER BY
    total_revenue DESC;

-- ==========================================
-- Task 2: Drill-Down from Monthly to Daily Grain for Store 1
-- ==========================================

-- Level 1: monthly summary for Store 1
SELECT
    t.month,
    s.store_name,
    SUM(fs.revenue) AS monthly_revenue,
    SUM(fs.units_sold) AS monthly_units_sold
FROM
    sales_fact_table fs
JOIN
    time_dimension t ON fs.time_id = t.time_id
JOIN
    store_dimension s ON fs.store_id = s.store_id
WHERE
    s.store_name = 'Store 1'
GROUP BY
    t.month, s.store_name
ORDER BY
    MIN(t.time_id);

-- Level 2: daily sales for Store 1 in December, its busiest month
SELECT
    t.month,
    t.day,
    t.weekday,
    s.store_name,
    SUM(fs.revenue) AS daily_revenue,
    SUM(fs.units_sold) AS daily_units_sold
FROM
    sales_fact_table fs
JOIN
    time_dimension t ON fs.time_id = t.time_id
JOIN
    store_dimension s ON fs.store_id = s.store_id
WHERE
    s.store_name = 'Store 1'
    AND t.month = 'December'
GROUP BY
    t.month, t.day, t.weekday, s.store_name
ORDER BY
    t.day ASC;

-- ==========================================
-- Task 3: Roll-Up to Quarter-by-Quarter Sales
-- ROLLUP adds the full-year total as the last row.
-- ==========================================
SELECT
    t.year,
    COALESCE(t.quarter, 'All quarters') AS quarter,
    SUM(fs.revenue) AS total_quarterly_revenue,
    SUM(fs.units_sold) AS total_quarterly_units
FROM
    sales_fact_table fs
JOIN
    time_dimension t ON fs.time_id = t.time_id
GROUP BY
    t.year,
    ROLLUP (t.quarter)
ORDER BY
    t.year ASC,
    t.quarter ASC NULLS LAST;
