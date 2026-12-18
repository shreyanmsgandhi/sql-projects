# Sales Store Analysis

## Project Overview
This project cleans raw sales data and analyses it with SQL to answer 10 business questions about products, customers, revenue and order status.

## Tools Used
- T-SQL
- SSMS

## Dataset
The data is loaded from `sales.csv`. Main columns:

- **Transaction:** transaction ID, purchase date, purchase time, status
- **Customer:** customer ID, name, age, gender
- **Product:** product ID, name, category
- **Sales:** quantity, price, payment mode

## Data Cleaning
1. Removed duplicate transactions
2. Corrected misspelled column names
3. Checked data types
4. Counted NULL values in every column
5. Removed or filled missing values
6. Standardised gender and payment mode values

## Business Questions
| No. | Question | Business Use |
|-----|----------|--------------|
| 1 | Top 5 products by quantity sold | Stock planning |
| 2 | Most cancelled products | Reduce lost sales |
| 3 | Busiest time of day | Staffing and offers |
| 4 | Top 5 highest-spending customers | Loyalty rewards |
| 5 | Revenue by product category | Inventory and marketing focus |
| 6 | Cancellation and return rates by category | Find product or delivery issues |
| 7 | Most used payment mode | Improve checkout |
| 8 | Spending by age group | Targeted marketing |
| 9 | Monthly sales trend | Seasonal planning |
| 10 | Category preference by gender | Campaign planning |

Sales, demand and revenue figures include delivered orders only.

## Key Insights
Based on 2,000 transactions after cleaning. Revenue figures cover the 477 delivered orders.

- **Order status:** Only 23.85% of orders are marked delivered. 27.00% are pending, 24.95% returned and 24.20% cancelled.
- **Revenue:** Delivered orders earned ₹1,52,36,254. Furniture leads with 21.15%, followed by Groceries (17.82%) and Books (17.72%).
- **Demand:** Wardrobe sold the most units (70), followed by Vegetables (69) and Sofa (66).
- **Cancellations:** Comics is the most cancelled product (24 orders). Books has the highest cancellation rate (26.20%).
- **Returns:** Accessories has the highest return rate (31.50%).
- **Peak time:** Orders are spread almost evenly. Evening (515) and Morning (514) are slightly ahead.
- **Payments:** Credit Card is the most used mode (32.4% of orders).
- **Age group:** Customers aged 36-50 spent the most (₹45,45,172). Ages 18-25 had the highest average order value (₹35,221).
- **Monthly trend:** September 2023 was the best month (₹17,91,014) and May 2023 the weakest (₹7,43,102). January 2024 has only one day of data.
- **Gender:** Men placed more delivered orders in Books, Accessories and Electronics. Women placed slightly more in Groceries, Furniture and Clothing.

## Screenshots

### Part 1: Create Table and Load Data

#### Create Table
![Create Table](Screenshots/p1_create_table.png)

#### Load Data
![Load Data](Screenshots/p1_load_data.png)

### Part 2: Data Cleaning

#### Duplicate Check
![Duplicate Check](Screenshots/p2_duplicates.png)

#### Renamed Columns
![Renamed Columns](Screenshots/p2_column_names.png)

#### Data Types
![Data Types](Screenshots/p2_data_types.png)

#### NULL Counts
![NULL Counts](Screenshots/p2_null_counts.png)

#### NULL Treatment
![NULL Treatment](Screenshots/p2_null_treatment.png)

#### Standardised Values
![Standardised Values](Screenshots/p2_standardised_values.png)

### Part 3: Business Analysis

#### Top 5 Products
![Top 5 Products](Screenshots/Top_5_Products.png)

#### Most Cancelled Products
![Most Cancelled Products](Screenshots/Most_Cancelled_Products.png)

#### Busiest Time of Day
![Busiest Time of Day](Screenshots/Busiest_Time_of_Day.png)

#### Top 5 Customers
![Top 5 Customers](Screenshots/Top_5_Customers.png)

#### Revenue by Category
![Revenue by Category](Screenshots/Revenue_by_Category.png)

#### Cancellation and Return Rates
![Cancellation and Return Rates](Screenshots/Cancellation_and_Return_Rates.png)

#### Payment Modes
![Payment Modes](Screenshots/Payment_Modes.png)

#### Spending by Age Group
![Spending by Age Group](Screenshots/Spending_by_Age_Group.png)

#### Monthly Sales Trend
![Monthly Sales Trend](Screenshots/Monthly_Sales_Trend.png)

#### Category Preference by Gender
![Category Preference by Gender](Screenshots/Category_Preference_by_Gender.png)

## SQL Concepts Used
- Aggregate functions and `GROUP BY`
- `CASE` expressions
- Common table expressions (CTEs)
- Window functions (`ROW_NUMBER`, `SUM() OVER`)
- Dynamic SQL
- `BULK INSERT`

## How to Run
1. Create a database named `SalesStoreAnalysis`.
2. Open `sales_store_analysis.sql` in SSMS.
3. Change the `sales.csv` file path in the `BULK INSERT` statement to match your computer.
4. Run the script once, from top to bottom.
