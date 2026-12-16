# Tata 1mg SQL Project

Solving 8 business problems for a simulated online pharmacy, diagnostics and consultation business using MySQL.

> **Disclaimer:** The data is simulated for learning. This project is not affiliated with or endorsed by Tata 1mg.

## Dataset

- **Period:** 1 January 2025 to 31 October 2026
- **Database:** `tata1mg_db` (MySQL 8.0+)
- **Source:** @analyticswithayushi

| Table | Description |
|---|---|
| `cities` | City, state, region and express availability |
| `customers` | Customer details and city |
| `products` | Product catalogue, category and price |
| `orders` | Pharmacy orders, status and delivery times |
| `order_items` | Items in each order, including generic substitutions |
| `lab_tests` | Lab test catalogue |
| `phlebotomists` | Sample collection staff |
| `lab_bookings` | Lab test bookings and collection status |
| `consultations` | Doctor consultations |

## Business Questions

1. What were October 2026's total orders, delivered orders, revenue and average order value?
2. Which 10 cities bring the most orders?
3. What share of express orders in each city took more than 60 minutes?
4. How did Fever & Cold sales grow by region (Sep–Oct 2026 vs Sep–Oct 2025)?
5. Which weeks saw fever-panel bookings jump more than 50% in a city?
6. Which Fever & Cold products went out of stock, and where?
7. Who are the top 3 phlebotomists in each city?
8. How much did customers save by switching to generics?

## Key Insights

- **October 2026:** 1,800 orders, 1,658 delivered, ₹18,97,452 revenue and ₹1,144 AOV.
- **Top cities:** Delhi, Bengaluru and Mumbai bring about 45% of all orders.
- **Express delivery:** Pune misses the 60-minute mark on 28.22% of express orders, about 3.5 times the next city.
- **Fever & Cold:** North India grew 98.5% year on year, far ahead of other regions.
- **Fever-panel bookings:** Spikes moved from Delhi to Jaipur to Lucknow.
- **Stock-outs:** Delhi and Gurugram lead the affected orders.
- **Generics:** Customers saved ₹7,77,909, with the most in Diabetes.

## SQL Skills Used

Joins (including joining one table twice), aggregate functions, `GROUP BY` and `HAVING`, subqueries, CTEs, window functions (`LAG`, `DENSE_RANK`), date functions and `CASE`.

## Files

| File | Contents |
|---|---|
| `tata1mg_db.sql` | Creates the database and loads the data |
| `Project_solution.sql` | Queries for all 8 questions |
| `Tata_1mg_SQL_Project_PPT.pptx` | Problem statements, solutions and insights |

## How to Run

1. Install MySQL 8.0 or later and MySQL Workbench.
2. Run `tata1mg_db.sql`. **Warning:** it drops any existing database named `tata1mg_db`.
3. Open `Project_solution.sql` and run the queries one at a time.
