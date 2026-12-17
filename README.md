# Retail sales data warehouse

A PostgreSQL star schema for three stores (Store 1 in Nakuru, Store 2 in Kisumu, Store 3 in Meru) with one year of sales (2024), prices in KSh.

| Table | Contents |
| --- | --- |
| `Sales_Fact_Table` | 7,075 sales: revenue, units sold, discount; revenue = price x units x (1 - discount) |
| `Time_Dimension` | One row per day of 2024: year, quarter, month, day, weekday |
| `Product_Dimension` | 8 products in two categories, Electronics and Furniture |
| `Store_Dimension` | 3 stores with location and manager |
| `Customer_Dimension` | 15 customers with age group, gender, town and county |

`retail_sales_warehouse.sql` creates and loads the warehouse (simulated sales with a fixed seed). `retail_sales_complete_analysis.sql` runs three OLAP operations:

1. Slice: Electronics only, by month, product and store.
2. Drill-down: Store 1 by month, then by day for December.
3. Roll-up: days to quarters, with a full-year total from `ROLLUP`.

```bash
createdb retail
psql -d retail -f retail_sales_warehouse.sql
psql -d retail -f retail_sales_complete_analysis.sql
```

## Results

- Electronics is 78.8% of revenue. Inside that slice, Store 1 (Nakuru) leads with KSh 68.1 million, ahead of Kisumu (KSh 49.9 million) and Meru (KSh 39.7 million). Laptops bring in the most revenue; wireless mice sell the most units.
- Store 1's revenue is lowest in February (KSh 5.5 million) and highest in December (KSh 10.9 million), with January second because of back-to-school buying. In December, Fridays and Saturdays average KSh 516,413 a day against KSh 293,950 on other days.
- Quarterly revenue: Q1 KSh 50.7 million, Q2 46.1 million, Q3 45.9 million, Q4 57.4 million (25.2% above Q3); KSh 200.1 million for the year.
