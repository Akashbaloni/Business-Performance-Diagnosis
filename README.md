# Business Performance Diagnosis (SQL + Power BI)

A US retail company has healthy sales, but its profit margin is only 12.5% and about 1 in 5 order lines lose money.
I used SQL to find **where and why the company is losing profit**, and built a Power BI dashboard to show it.

> **Key insight:** Discounts above 20% caused a **135K loss**, about **47% of total profit**. The damage is concentrated in Furniture (especially Tables), the Central region (Texas) and a few high-priced tech products sold at 40-53% off.

![dashboard](images/dashboard.png)

## Business question
"Sales look healthy, so where and why is the company losing profit, and what should management do about it?"

## Tools
- **MySQL** (MySQL Workbench): loading, checking, cleaning and analysing the data
- **Power BI**: data model (star schema), DAX measures and the dashboard

## Dataset
Sample Superstore dataset (Kaggle). 9,994 order lines from 2014 to 2017, 21 columns: order and ship dates, customer, segment, region, state, product, category, sales, quantity, discount and profit.

One row is **one product inside an order**, not one order (9,994 rows = 5,009 orders, 793 customers, 1,862 products).

## Project structure
```
Business-Performance-Diagnosis/
├── data/       raw csv + clean tables exported from MySQL
├── SQL/        01_load_data, 02_data_check, 03_cleaning, 04_analysis, 05_powerbi_tables
├── powerbi/    business_performance_dashboard.pbix
├── images/     dashboard and data model screenshots
└── README.md
```

## Steps I followed

**1. Load the data (SQL)**
Created the database and an empty table with clean snake_case column names, then loaded the CSV with `LOAD DATA INFILE`. Checked that all 9,994 rows were loaded (0 skipped, 0 warnings).

**2. Check the data (SQL)**
- Grain: rows vs distinct orders, customers and products
- Duplicates: found **1 exact duplicate row** (row IDs 3406 and 3407, identical in every column)
- Ranges: sales 0.44 to 22,638, discount 0% to 80%, and **1,871 rows (about 19%) with negative profit**
- Category values: no spelling issues in region, category, segment or ship mode

**3. Clean the data (SQL)**
Created `orders_clean` from the raw table: converted text dates to real dates with `STR_TO_DATE`, removed the duplicate row, and added `row_id` as the primary key. Checked that no date failed to convert. The raw table was kept untouched.

**4. Answer 10 business questions (SQL)**
KPIs, yearly trend with growth (CTE + `LAG`), category and sub-category profit, discount bands (`CASE WHEN`), region and state, top and bottom products, customer segments, top customers (2 CTEs + `JOIN` + `RANK`), shipping days (`DATEDIFF`) and monthly seasonality.

**5. Build the dashboard (Power BI)**
- Created `customers` and `products` lookup tables in SQL and loaded them with `orders_clean` into Power BI
- Built a **star schema**: `orders_clean` as the fact table, and `customers`, `products` and a DAX date table as dimensions (one-to-many relationships)
- Wrote DAX measures: Total Sales, Total Profit, Profit Margin %, Total Orders, Avg Order Value, Avg Discount %
- Added a Discount Band column with `SWITCH(TRUE())`
- Dashboard: 5 KPI cards, 4 charts (loss bars in red), and Year, Region and Category slicers

![data model](images/data_model.png)

## Key findings

| # | Question | Finding |
|---|---|---|
| 1 | Overall | Sales 2.30M, profit 286K, **margin 12.5%** |
| 2 | Yearly trend | Sales grew 20% in 2017, but profit grew only 14%, so the margin fell from 13.4% to 12.7% |
| 3 | Category | **Furniture** made 32% of sales but only about 6% of profit (2.5% margin). **Tables lost 17.7K** |
| 4 | Discount | Up to 20% discount is still profitable. **Above 20%, margins turn negative** (-15% for 21-40%, -77% above 40%). These orders lost **135K = 47% of total profit** |
| 5 | Region | **Central** has the highest average discount (24%) and the lowest margin (7.9%). **West** has the lowest discount (10.9%) and the best margin (14.9%). Texas alone lost 25.7K |
| 6 | Products | One copier made 8.8% of all profit. The 5 worst products all had 28-53% average discounts |
| 7 | Segment | All segments have similar margins (11.5% to 14%), so customer type is not the problem |
| 8 | Customers | The **#1 customer by sales was loss-making**: 90% of his sales was one 22.6K order sold at 50% off |
| 9 | Shipping | Ship modes deliver as promised and have similar margins, so shipping is not a driver |
| 10 | Seasonality | **September, November and December bring about 43% of yearly sales** |

Two exceptions worth noting:
- **Binders** have a high average discount (37%) but are still profitable, because they are cheap, high-margin items.
- **Supplies** lose money with only a 7.7% average discount, so the problem there is pricing, not discounting.

## Recommendations
1. **Cap discounts at 20%.** Any discount above 20% should need manager approval.
2. **Fix Tables and the Central region.** Review Tables pricing, tighten the discount policy in Central (especially Texas and Illinois), and use the West region as the model. Also review Supplies pricing.
3. **Protect the best products and plan for the peak season.** Keep Copiers, Phones and Accessories in stock, prepare stock and staff for September to December, and run January-February promotions with discounts under 20%.

**Illustrative impact:** if the orders with discounts above 20% had only broken even instead of losing money, profit would have been about **421K instead of 286K (+47%)**. This is an upper estimate, because it assumes the same sales would happen at lower discounts.

## Challenges I solved
- The MySQL import wizard reported success but **silently skipped 300 rows** (product names with an inch symbol `"` inside). I caught it with a row count check and loaded the file with `LOAD DATA INFILE` instead.
- Power BI's MySQL connector needed an extra driver, so I exported the clean tables to CSV and loaded those.
- Power BI did not detect the header row in CSVs where every column was text, so I promoted the first row to headers in Power Query.

## Limitations
- This analysis shows correlation, not proof of cause.
- The data has no cost, competitor or customer feedback information, which could also explain the losses.
- The data covers 2014 to 2017 only.

## How to run
1. Run the SQL files in order (`01` to `05`) in MySQL. Update the file path in `01_load_data.sql` to your MySQL upload folder.
2. Open `powerbi/business_performance_dashboard.pbix` in Power BI Desktop. If the data path differs, update the CSV sources in Power Query.

---
Author: Akash
