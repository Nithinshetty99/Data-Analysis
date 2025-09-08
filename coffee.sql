
SELECT * FROM coffee_shop_sales


-- Disable safe updates temporarily (needed to run UPDATE without WHERE clause)
SET SQL_SAFE_UPDATES = 0;

-- Convert existing transaction_date strings into proper DATE format
-- (Format is DD-MM-YYYY, e.g. '01-01-2023')
UPDATE coffee_shop_sales 
SET transaction_date = STR_TO_DATE(transaction_date, '%d/%m/%Y');

-- Re-enable safe updates
SET SQL_SAFE_UPDATES = 1;

-- Add a new column for storing proper DATE values (backup approach)
ALTER TABLE coffee_shop_sales 
ADD COLUMN transaction_date_new DATE;

-- Disable safe updates again
SET SQL_SAFE_UPDATES = 0;

-- Convert existing transaction_time strings into proper TIME format
-- (Format is HH:MM:SS, e.g. '14:35:10')
UPDATE coffee_shop_sales
SET transaction_time = STR_TO_DATE(transaction_time, '%H:%i:%s');

-- Re-enable safe updates
SET SQL_SAFE_UPDATES = 1;

-- Add a new column for storing proper TIME values
ALTER TABLE coffee_shop_sales 
ADD COLUMN transaction_time TIME;

-- Check table structure after changes
DESCRIBE coffee_shop_sales;

-- Change transaction_id column type to INT
ALTER TABLE coffee_shop_sales 
CHANGE COLUMN transaction_id transaction_id INT;

-- Calculate the total sales for May
-- Total sales = SUM of (unit_price * transaction_qty)
-- ROUND(..., 1) rounds the result to 1 decimal place

SELECT 
    ROUND(SUM(unit_price * transaction_qty), 1) AS Total_sales
FROM 
    coffee_shop_sales
WHERE 
    MONTH(transaction_date) = 5;   -- Filter only rows where month = May (5)


-- Selected Month / CM - May = 5
-- PM - April = 4

-- Calculate total sales per month and Month-over-Month (MoM) increase percentage
SELECT 
    MONTH(transaction_date) AS month,   -- Extract month number from date
    ROUND(SUM(unit_price * transaction_qty), 1) AS total_sales,  -- Total sales for the month

    -- Calculate difference from previous month using LAG window function
    (SUM(unit_price * transaction_qty) 
     - LAG(SUM(unit_price * transaction_qty), 1) 
       OVER (ORDER BY MONTH(transaction_date))) AS mom_difference,

    -- Calculate MoM percentage increase
    ROUND(
        (
            (SUM(unit_price * transaction_qty) 
             - LAG(SUM(unit_price * transaction_qty), 1) 
               OVER (ORDER BY MONTH(transaction_date)))
            / LAG(SUM(unit_price * transaction_qty), 1) 
              OVER (ORDER BY MONTH(transaction_date))
        ) * 100, 2
    ) AS mom_increase_percentage

FROM 
    coffee_shop_sales
WHERE 
    MONTH(transaction_date) IN (4, 5)   -- Filter for April (4) and May (5)
GROUP BY 
    MONTH(transaction_date)
ORDER BY 
    MONTH(transaction_date);
    
-- TOTAL QUANTITY SOLD
SELECT SUM(transaction_qty) as Total_Quantity_Sold
FROM coffee_shop_sales 
WHERE MONTH(transaction_date) = 5 -- for month of (CM-May)

-- Calculate total orders per month and Month-over-Month (MoM) increase percentage
SELECT 
    MONTH(transaction_date) AS month,   -- Extract month number
    COUNT(transaction_id) AS total_orders,  -- Count total transactions (orders) in the month

    -- Calculate MoM growth percentage
    ROUND(
        (
            (COUNT(transaction_id) 
             - LAG(COUNT(transaction_id), 1) 
               OVER (ORDER BY MONTH(transaction_date)))
            / LAG(COUNT(transaction_id), 1) 
              OVER (ORDER BY MONTH(transaction_date))
        ) * 100, 2
    ) AS mom_increase_percentage

FROM 
    coffee_shop_sales
WHERE 
    MONTH(transaction_date) IN (4, 5)   -- Only April (4) and May (5)
GROUP BY 
    MONTH(transaction_date)
ORDER BY 
    MONTH(transaction_date);
    
-- CALENDAR TABLE – DAILY SALES, QUANTITY and TOTAL ORDERS
SELECT
    SUM(unit_price * transaction_qty) AS total_sales,
    SUM(transaction_qty) AS total_quantity_sold,
    COUNT(transaction_id) AS total_orders
FROM 
    coffee_shop_sales
WHERE 
    transaction_date = '2023-05-18'; -- For 18 May 2023
    
-- SALES TREND OVER PERIOD
SELECT AVG(total_sales) AS average_sales
FROM (
    SELECT 
        SUM(unit_price * transaction_qty) AS total_sales
    FROM 
        coffee_shop_sales
	WHERE 
        MONTH(transaction_date) = 5  -- Filter for May
    GROUP BY 
        transaction_date
) AS internal_query;

-- DAILY SALES FOR MONTH SELECTED
SELECT 
    DAY(transaction_date) AS day_of_month,
    ROUND(SUM(unit_price * transaction_qty),1) AS total_sales
FROM 
    coffee_shop_sales
WHERE 
    MONTH(transaction_date) = 5  -- Filter for May
GROUP BY 
    DAY(transaction_date)
ORDER BY 
    DAY(transaction_date);
    
-- Classify each day in May as Above Average, Below Average, or Average based on sales
SELECT 
    day_of_month,
    total_sales,
    CASE 
        WHEN total_sales > avg_sales THEN 'Above Average'
        WHEN total_sales < avg_sales THEN 'Below Average'
        ELSE 'Average'
    END AS sales_status
FROM (
    -- Step 1: Get daily sales and compute average sales using window function
    SELECT 
        DAY(transaction_date) AS day_of_month,
        SUM(unit_price * transaction_qty) AS total_sales,
        AVG(SUM(unit_price * transaction_qty)) OVER () AS avg_sales
    FROM 
        coffee_shop_sales
    WHERE 
        MONTH(transaction_date) = 5   -- Filter for May
    GROUP BY 
        DAY(transaction_date)
) AS sales_data
ORDER BY 
    day_of_month;


-- SALES BY WEEKDAY / WEEKEND:
SELECT 
    CASE 
        WHEN DAYOFWEEK(transaction_date) IN (1, 7) THEN 'Weekends'
        ELSE 'Weekdays'
    END AS day_type,
    ROUND(SUM(unit_price * transaction_qty),2) AS total_sales
FROM 
    coffee_shop_sales
WHERE 
    MONTH(transaction_date) = 5  -- Filter for May
GROUP BY 
    CASE 
        WHEN DAYOFWEEK(transaction_date) IN (1, 7) THEN 'Weekends'
        ELSE 'Weekdays'
    END;
    
-- SALES BY STORE LOCATION
SELECT 
	store_location,
	SUM(unit_price * transaction_qty) as Total_Sales
FROM coffee_shop_sales
WHERE
	MONTH(transaction_date) =5 
GROUP BY store_location
ORDER BY 	SUM(unit_price * transaction_qty) DESC

-- SALES BY PRODUCT CATEGORY
SELECT 
	product_category,
	ROUND(SUM(unit_price * transaction_qty),1) as Total_Sales
FROM coffee_shop_sales
WHERE
	MONTH(transaction_date) = 5 
GROUP BY product_category
ORDER BY SUM(unit_price * transaction_qty) DESC

-- SALES BY PRODUCTS (TOP 10)
SELECT 
	product_type,
	ROUND(SUM(unit_price * transaction_qty),1) as Total_Sales
FROM coffee_shop_sales
WHERE
	MONTH(transaction_date) = 5 
GROUP BY product_type
ORDER BY SUM(unit_price * transaction_qty) DESC
LIMIT 10

-- SALES BY DAY | HOUR
SELECT 
    ROUND(SUM(unit_price * transaction_qty)) AS Total_Sales,
    SUM(transaction_qty) AS Total_Quantity,
    COUNT(*) AS Total_Orders
FROM 
    coffee_shop_sales
WHERE 
    DAYOFWEEK(transaction_date) = 3 -- Filter for Tuesday (1 is Sunday, 2 is Monday, ..., 7 is Saturday)
    AND HOUR(transaction_time) = 8 -- Filter for hour number 8
    AND MONTH(transaction_date) = 5; -- Filter for May (month number 5)

-- TO GET SALES FROM MONDAY TO SUNDAY FOR MONTH OF MAY
SELECT 
    CASE 
        WHEN DAYOFWEEK(transaction_date) = 2 THEN 'Monday'
        WHEN DAYOFWEEK(transaction_date) = 3 THEN 'Tuesday'
        WHEN DAYOFWEEK(transaction_date) = 4 THEN 'Wednesday'
        WHEN DAYOFWEEK(transaction_date) = 5 THEN 'Thursday'
        WHEN DAYOFWEEK(transaction_date) = 6 THEN 'Friday'
        WHEN DAYOFWEEK(transaction_date) = 7 THEN 'Saturday'
        ELSE 'Sunday'
    END AS Day_of_Week,
    ROUND(SUM(unit_price * transaction_qty)) AS Total_Sales
FROM 
    coffee_shop_sales
WHERE 
    MONTH(transaction_date) = 5 -- Filter for May (month number 5)
GROUP BY 
    CASE 
        WHEN DAYOFWEEK(transaction_date) = 2 THEN 'Monday'
        WHEN DAYOFWEEK(transaction_date) = 3 THEN 'Tuesday'
        WHEN DAYOFWEEK(transaction_date) = 4 THEN 'Wednesday'
        WHEN DAYOFWEEK(transaction_date) = 5 THEN 'Thursday'
        WHEN DAYOFWEEK(transaction_date) = 6 THEN 'Friday'
        WHEN DAYOFWEEK(transaction_date) = 7 THEN 'Saturday'
        ELSE 'Sunday'
    END;

-- TO GET SALES FOR ALL HOURS FOR MONTH OF MAY
SELECT 
    HOUR(transaction_time) AS Hour_of_Day,
    ROUND(SUM(unit_price * transaction_qty)) AS Total_Sales
FROM 
    coffee_shop_sales
WHERE 
    MONTH(transaction_date) = 5 -- Filter for May (month number 5)
GROUP BY 
    HOUR(transaction_time)
ORDER BY 
    HOUR(transaction_time);





















