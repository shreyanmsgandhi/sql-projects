# Bank Loan Analysis (SQL Server)

## Project Overview
This project analyzes bank loan data using SQL Server. It explores loan status, customer income, interest rates and default risk across states.

## Tools Used
- SQL Server

## Dataset
39,717 loans issued from 2007 to 2011, in two files joined on the `id` column:
- `Finance_1.csv`, imported as `finance1`
- `Finance_2.csv`, imported as `finance2`

## What I Did
- Performed exploratory data analysis (loan counts, averages, top states)
- Analyzed default rates by state and interest rates by grade
- Created stored procedures, including one using dynamic SQL
- Built a view that ranks states by default risk using `DENSE_RANK()`

## Business Insights
- 14.2% of loans (5,627) were charged off.
- Default rate rises with grade risk, from 6.0% (A) to 32.0% (G).
- 60-month loans default at 22.6%, compared with 11.1% for 36-month loans.
- Small business loans have the highest default rate by purpose (26.0%).
- Debt consolidation is the most common purpose (18,641 loans).
- California has the most loans (7,099).

## SQL Queries

### 1. Data Overview

```sql
SELECT * FROM finance1;
SELECT * FROM finance2;

EXEC sp_help 'finance1';
EXEC sp_help 'finance2';
```

### 2. Exploratory Data Analysis (EDA)

#### 2.1 Total number of loans

```sql
SELECT
    COUNT(*) AS Total_Loans
FROM finance1;
```

#### 2.2 Total number of customers

```sql
SELECT
    COUNT(DISTINCT member_id) AS Total_Customers
FROM finance1;
```

#### 2.3 Total states and state names

```sql
SELECT
    COUNT(*) AS Total_States,
    STRING_AGG(CAST(addr_state AS VARCHAR(MAX)), ', ')
        WITHIN GROUP (ORDER BY addr_state) AS State_Names
FROM (
    SELECT DISTINCT addr_state
    FROM finance1
    WHERE addr_state IS NOT NULL
) AS States;
```

#### 2.4 Loan count by grade

```sql
SELECT
    grade,
    COUNT(*) AS Total_Loans
FROM finance1
GROUP BY grade
ORDER BY Total_Loans DESC;
```

#### 2.5 Loan count by purpose

```sql
SELECT
    purpose,
    COUNT(*) AS Total_Loans
FROM finance1
GROUP BY purpose
ORDER BY Total_Loans DESC;
```

#### 2.6 Average loan amount

```sql
SELECT
    CAST(AVG(CAST(loan_amnt AS DECIMAL(18, 2))) AS DECIMAL(18, 2)) AS Avg_Loan_Amount
FROM finance1;
```

#### 2.7 Customers with the highest annual income

```sql
SELECT
    id,
    member_id,
    emp_title,
    purpose,
    [desc]
FROM finance1
WHERE annual_inc = (SELECT MAX(annual_inc) FROM finance1);
```

#### 2.8 Loan count by status

```sql
SELECT
    loan_status,
    COUNT(*) AS Total_Loans
FROM finance1
GROUP BY loan_status
ORDER BY Total_Loans DESC;
```

#### 2.9 Top 10 states by loan amount

```sql
SELECT TOP (10)
    addr_state,
    SUM(CAST(loan_amnt AS BIGINT)) AS Total_Loan_Amount
FROM finance1
GROUP BY addr_state
ORDER BY Total_Loan_Amount DESC;
```

#### 2.10 Average interest rate

```sql
SELECT
    CAST(AVG(TRY_CAST(REPLACE(int_rate, '%', '') AS DECIMAL(10, 4))) AS DECIMAL(10, 3)) AS Avg_Interest_Rate
FROM finance1;
```

### 3. Customer And Financial Analysis

#### 3.1 Average loan amount by grade

```sql
SELECT
    grade,
    CAST(AVG(CAST(loan_amnt AS DECIMAL(18, 2))) AS DECIMAL(18, 2)) AS Avg_Loan_Amount
FROM finance1
GROUP BY grade
ORDER BY Avg_Loan_Amount DESC;
```

#### 3.2 Loan default rate by state

```sql
SELECT
    addr_state,
    COUNT(*) AS Total_Loans,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) AS Default_Count,
    CAST(SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) * 100.0
         / COUNT(*) AS DECIMAL(5, 2)) AS Default_Rate_Pct
FROM finance1
GROUP BY addr_state
ORDER BY Default_Rate_Pct DESC;
```

#### 3.3 Average income by home ownership

```sql
SELECT
    home_ownership,
    CAST(AVG(CAST(annual_inc AS DECIMAL(18, 2))) AS DECIMAL(18, 2)) AS Avg_Income,
    COUNT(*) AS Total_Customers
FROM finance1
GROUP BY home_ownership
ORDER BY Avg_Income DESC;
```

#### 3.4 Average interest rate by grade

```sql
SELECT
    grade,
    CAST(AVG(TRY_CAST(REPLACE(int_rate, '%', '') AS DECIMAL(10, 4))) AS DECIMAL(10, 2)) AS Avg_Interest_Rate
FROM finance1
GROUP BY grade
ORDER BY Avg_Interest_Rate DESC;
```

#### 3.5 Top 10 loan purposes by funded amount

```sql
SELECT TOP (10)
    purpose,
    SUM(CAST(funded_amnt AS DECIMAL(18, 2))) AS Total_Funded_Amount
FROM finance1
GROUP BY purpose
ORDER BY Total_Funded_Amount DESC;
```

#### 3.6 Verified vs non-verified customers

```sql
SELECT
    verification_status,
    COUNT(*) AS Total_Customers,
    CAST(AVG(CAST(loan_amnt AS DECIMAL(18, 2))) AS DECIMAL(18, 2)) AS Avg_Loan,
    CAST(AVG(CAST(annual_inc AS DECIMAL(18, 2))) AS DECIMAL(18, 2)) AS Avg_Income
FROM finance1
GROUP BY verification_status;
```

#### 3.7 Top 10 customers by debt-to-income (DTI) ratio

```sql
SELECT TOP (10)
    id,
    member_id,
    dti,
    annual_inc,
    loan_amnt
FROM finance1
ORDER BY TRY_CAST(dti AS DECIMAL(10, 2)) DESC;
```

#### 3.8 Fully paid vs charged off loans

```sql
SELECT
    loan_status,
    COUNT(*) AS Total_Loans,
    CAST(AVG(CAST(loan_amnt AS DECIMAL(18, 2))) AS DECIMAL(18, 2)) AS Avg_Loan,
    CAST(AVG(CAST(annual_inc AS DECIMAL(18, 2))) AS DECIMAL(18, 2)) AS Avg_Income,
    CAST(AVG(CAST(dti AS DECIMAL(18, 2))) AS DECIMAL(18, 2)) AS Avg_DTI
FROM finance1
WHERE loan_status IN ('Fully Paid', 'Charged Off')
GROUP BY loan_status;
```

#### 3.9 Average income by state

```sql
SELECT
    addr_state,
    CAST(AVG(CAST(annual_inc AS DECIMAL(18, 2))) AS DECIMAL(18, 2)) AS Avg_Income,
    COUNT(*) AS Total_Customers
FROM finance1
GROUP BY addr_state
ORDER BY Avg_Income DESC;
```

#### 3.10 Monthly installment trend

```sql
-- Note: if issue_d is stored as text (e.g. Dec-11), it sorts alphabetically, not by date.
SELECT
    issue_d,
    COUNT(*) AS Total_Loans,
    CAST(AVG(CAST(installment AS DECIMAL(18, 2))) AS DECIMAL(18, 2)) AS Avg_Installment
FROM finance1
GROUP BY issue_d
ORDER BY issue_d;
```

### 4. Stored Procedures

#### 4.1 State-wise rate for a given loan status

```sql
CREATE OR ALTER PROCEDURE Loan_Status
    @p_status VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        addr_state,
        COUNT(*) AS Total_Loans,
        SUM(CASE WHEN loan_status = @p_status THEN 1 ELSE 0 END) AS Status_Count,
        CAST(SUM(CASE WHEN loan_status = @p_status THEN 1 ELSE 0 END) * 100.0
             / COUNT(*) AS DECIMAL(5, 2)) AS Status_Rate_Pct
    FROM finance1
    GROUP BY addr_state
    ORDER BY Status_Rate_Pct DESC;
END;
GO

EXEC Loan_Status @p_status = 'Fully Paid';
```

#### 4.2 Loan profile by ID

```sql
CREATE OR ALTER PROCEDURE Loan_Profile
    @p_id INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT *
    FROM finance1 AS a
    INNER JOIN finance2 AS b
        ON a.id = b.id
    WHERE a.id = @p_id;
END;
GO

EXEC Loan_Profile @p_id = 54734;
```

#### 4.3 Grade analysis

```sql
CREATE OR ALTER PROCEDURE GradeAnalysis
    @p_grade VARCHAR(5)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        grade,
        COUNT(*) AS Total_Loans,
        CAST(AVG(CAST(loan_amnt AS DECIMAL(18, 2))) AS DECIMAL(18, 2)) AS Avg_Loan,
        CAST(AVG(CAST(annual_inc AS DECIMAL(18, 2))) AS DECIMAL(18, 2)) AS Avg_Income,
        CAST(AVG(TRY_CAST(REPLACE(int_rate, '%', '') AS DECIMAL(10, 4))) AS DECIMAL(10, 2)) AS Avg_Interest_Rate
    FROM finance1
    WHERE grade = @p_grade
    GROUP BY grade;
END;
GO

EXEC GradeAnalysis @p_grade = 'A';
EXEC GradeAnalysis @p_grade = 'C';
```

#### 4.4 Loan analyzer (dynamic SQL)

```sql
CREATE OR ALTER PROCEDURE LoanAnalyzer
    @p_column SYSNAME,
    @p_value  NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    IF COL_LENGTH('finance1', @p_column) IS NULL
        THROW 50001, 'Invalid column name.', 1;

    DECLARE @sql NVARCHAR(MAX) = N'
        SELECT
            COUNT(*) AS Total_Loans,
            CAST(AVG(CAST(loan_amnt AS DECIMAL(18, 2))) AS DECIMAL(18, 2)) AS Avg_Loan,
            CAST(AVG(CAST(annual_inc AS DECIMAL(18, 2))) AS DECIMAL(18, 2)) AS Avg_Income,
            CAST(AVG(CAST(dti AS DECIMAL(18, 2))) AS DECIMAL(18, 2)) AS Avg_DTI
        FROM finance1
        WHERE ' + QUOTENAME(@p_column) + N' = @val;';

    EXEC sp_executesql @sql, N'@val NVARCHAR(100)', @val = @p_value;
END;
GO

EXEC LoanAnalyzer @p_column = 'loan_status', @p_value = 'Charged Off';
EXEC LoanAnalyzer @p_column = 'grade',       @p_value = 'A';
EXEC LoanAnalyzer @p_column = 'addr_state',  @p_value = 'CA';
```

#### 4.5 Master procedure: returns four result tables for one state

```sql
CREATE OR ALTER PROCEDURE Master_SP
    @p_state VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;

    -- Output 1: State KPIs
    SELECT
        addr_state,
        COUNT(*) AS Total_Loans,
        SUM(CAST(funded_amnt AS DECIMAL(18, 2))) AS Total_Funded,
        CAST(AVG(CAST(loan_amnt AS DECIMAL(18, 2))) AS DECIMAL(18, 2)) AS Avg_Loan,
        CAST(AVG(CAST(annual_inc AS DECIMAL(18, 2))) AS DECIMAL(18, 2)) AS Avg_Income
    FROM finance1
    WHERE addr_state = @p_state
    GROUP BY addr_state;

    -- Output 2: Grade distribution
    SELECT
        grade,
        COUNT(*) AS Total_Loans
    FROM finance1
    WHERE addr_state = @p_state
    GROUP BY grade
    ORDER BY Total_Loans DESC;

    -- Output 3: Top 5 loan purposes
    SELECT TOP (5)
        purpose,
        COUNT(*) AS Total_Loans
    FROM finance1
    WHERE addr_state = @p_state
    GROUP BY purpose
    ORDER BY Total_Loans DESC;

    -- Output 4: Loan status summary
    SELECT
        loan_status,
        COUNT(*) AS Total_Loans
    FROM finance1
    WHERE addr_state = @p_state
    GROUP BY loan_status
    ORDER BY Total_Loans DESC;
END;
GO

EXEC Master_SP @p_state = 'CA';
```

### 5. Views

#### 5.1 State risk ranking

```sql
CREATE OR ALTER VIEW StateRanking
AS
SELECT
    addr_state,
    COUNT(*) AS Total_Loans,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) AS Default_Count,
    CAST(SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) * 100.0
         / COUNT(*) AS DECIMAL(5, 2)) AS Default_Rate_Pct,
    DENSE_RANK() OVER (
        ORDER BY SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) * 100.0
                 / COUNT(*) DESC
    ) AS Risk_Rank
FROM finance1
GROUP BY addr_state;
GO

SELECT *
FROM StateRanking
ORDER BY Risk_Rank;
```

## How to Run
1. Create a database named `BankLoanAnalysis`.
2. Import the `finance1` and `finance2` tables.
3. Open `Bank_Loan_Analysis.sql` in SSMS and run it.
