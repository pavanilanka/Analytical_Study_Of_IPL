
USE amazon_sales;

DROP TABLE IF EXISTS amazon_sales;

CREATE TABLE amazon_sales (
    invoice_id VARCHAR(30) NOT NULL PRIMARY KEY,
    branch VARCHAR(5) NOT NULL,
    city VARCHAR(30) NOT NULL,
    customer_type VARCHAR(30) NOT NULL,
    gender VARCHAR(10) NOT NULL,
    product_line VARCHAR(100) NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    quantity INT NOT NULL,
    VAT FLOAT NOT NULL,
    total DECIMAL(10, 2) NOT NULL,
    date DATE NOT NULL,
    time TIME NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    cogs DECIMAL(10, 2) NOT NULL,
    gross_margin_percentage FLOAT NOT NULL,
    gross_income DECIMAL(10, 2) NOT NULL,
    rating FLOAT NOT NULL
);

INSERT INTO amazon_sales VALUES
('INV-1001', 'A', 'Yangon', 'Member', 'Male', 'Electronic accessories', 75.50, 2, 7.5500, 158.55, '2025-06-15', '10:45:00', 'Cash', 151.00, 5.0, 7.55, 9.1),
('INV-1002', 'B', 'Mandalay', 'Normal', 'Female', 'Food and beverages', 15.25, 5, 3.8125, 80.01, '2025-06-16', '14:30:00', 'Ewallet', 76.20, 5.0, 3.81, 8.3),
('INV-1003', 'C', 'Naypyitaw', 'Member', 'Male', 'Health and beauty', 50.00, 3, 7.5000, 157.50, '2025-06-17', '19:00:00', 'Credit card', 150.00, 5.0, 7.50, 7.0),
('INV-1004', 'A', 'Yangon', 'Normal', 'Female', 'Sports and travel', 22.00, 4, 4.4000, 92.40, '2025-06-18', '09:15:00', 'Cash', 88.00, 5.0, 4.40, 6.8),
('INV-1005', 'B', 'Mandalay', 'Member', 'Male', 'Fashion accessories', 35.00, 2, 3.5000, 73.50, '2025-06-19', '12:00:00', 'Ewallet', 70.00, 5.0, 3.50, 8.5),
('INV-1006', 'C', 'Naypyitaw', 'Normal', 'Female', 'Electronic accessories', 80.00, 1, 4.0000, 84.00, '2025-06-20', '16:30:00', 'Credit card', 80.00, 5.0, 4.00, 9.0),
('INV-1007', 'A', 'Yangon', 'Member', 'Female', 'Health and beauty', 65.00, 2, 6.5000, 136.50, '2025-06-21', '11:00:00', 'Cash', 130.00, 5.0, 6.50, 9.2),
('INV-1008', 'B', 'Mandalay', 'Normal', 'Male', 'Food and beverages', 12.50, 6, 3.7500, 78.75, '2025-06-22', '13:45:00', 'Ewallet', 75.00, 5.0, 3.75, 6.9),
('INV-1009', 'C', 'Naypyitaw', 'Member', 'Female', 'Fashion accessories', 40.00, 1, 2.0000, 42.00, '2025-06-23', '15:15:00', 'Cash', 40.00, 5.0, 2.00, 7.8),
('INV-1010', 'A', 'Yangon', 'Normal', 'Male', 'Sports and travel', 30.00, 3, 4.5000, 94.50, '2025-06-24', '17:30:00', 'Credit card', 90.00, 5.0, 4.50, 8.0);



ALTER TABLE amazon_sales
ADD COLUMN timeofday VARCHAR(20),
ADD COLUMN dayname VARCHAR(10),
ADD COLUMN monthname VARCHAR(10);



SET SQL_SAFE_UPDATES = 0;

UPDATE amazon_sales
SET
  timeofday = CASE
                WHEN HOUR(time) BETWEEN 6 AND 11 THEN 'Morning'
                WHEN HOUR(time) BETWEEN 12 AND 17 THEN 'Afternoon'
                WHEN HOUR(time) BETWEEN 18 AND 23 THEN 'Evening'
                ELSE 'Night'
              END,
  dayname = DAYNAME(date),
    monthname = MONTHNAME(date);
        

#1. Count of distinct cities
SELECT COUNT(DISTINCT city) AS distinct_cities FROM amazon_sales;

#2. Corresponding city for each branch
SELECT branch, city FROM amazon_sales GROUP BY branch, city;

#3. Count of distinct product lines
SELECT COUNT(DISTINCT product_line) AS distinct_product_lines FROM amazon_sales;

#4. Most frequent payment method
SELECT payment_method, COUNT(*) AS frequency 
FROM amazon_sales 
GROUP BY payment_method 
ORDER BY frequency DESC 
LIMIT 1;

#5. Product line with highest sales (quantity)
SELECT product_line, SUM(quantity) AS total_quantity 
FROM amazon_sales 
GROUP BY product_line 
ORDER BY total_quantity DESC 
LIMIT 1;

#6. Revenue generated each month
SELECT monthname, SUM(total) AS revenue 
FROM amazon_sales 
GROUP BY monthname 
ORDER BY FIELD(monthname, 'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December');

#7. Month with peak cost of goods sold (cogs)
SELECT monthname, SUM(cogs) AS total_cogs 
FROM amazon_sales 
GROUP BY monthname 
ORDER BY total_cogs DESC 
LIMIT 1;

#8. Product line with highest revenue
SELECT product_line, SUM(total) AS revenue 
FROM amazon_sales 
GROUP BY product_line 
ORDER BY revenue DESC 
LIMIT 1;

#9. City with highest revenue
SELECT city, SUM(total) AS revenue 
FROM amazon_sales 
GROUP BY city 
ORDER BY revenue DESC 
LIMIT 1;

#10. Product line with highest VAT
SELECT product_line, SUM(VAT) AS total_vat 
FROM amazon_sales 
GROUP BY product_line 
ORDER BY total_vat DESC 
LIMIT 1;

#11. Add "Good" or "Bad" sales status per product line (based on average sales)
-- Add a temporary table with average sales per product line
-- Step 1: Create a temporary table with total sales per product line
-- Step 1: Drop the temp table if it already exists
DROP TEMPORARY TABLE IF EXISTS temp_sales;

-- Step 2: Create temporary table with total sales per product line
CREATE TEMPORARY TABLE temp_sales AS
SELECT product_line, SUM(quantity) AS total_sales
FROM amazon_sales
GROUP BY product_line;

-- Step 3: Get the average of total sales into a variable
SELECT AVG(total_sales) INTO @avg_sales FROM temp_sales;

-- Step 4: Only add the 'sales_status' column if it doesn't already exist
-- This is a workaround since MySQL before 8.0.29 doesn't support IF NOT EXISTS directly
-- So we use a conditional prepared statement

SET @add_column_sql = (
    SELECT IF(
        EXISTS (
            SELECT 1 
            FROM INFORMATION_SCHEMA.COLUMNS 
            WHERE table_name = 'amazon_sales' 
              AND column_name = 'sales_status'
              AND table_schema = DATABASE()
        ),
        'SELECT "Column exists - no action taken.";',
        'ALTER TABLE amazon_sales ADD COLUMN sales_status VARCHAR(10);'
    )
);

PREPARE stmt FROM @add_column_sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- Step 5: Update the sales_status column based on the average
UPDATE amazon_sales a
JOIN temp_sales t ON a.product_line = t.product_line
SET a.sales_status = 
    CASE 
        WHEN t.total_sales >= @avg_sales THEN 'Good'
        ELSE 'Bad'
    END;

#12. Branch exceeding average products sold
SELECT branch, SUM(quantity) AS total_quantity
FROM amazon_sales
GROUP BY branch
HAVING total_quantity > (SELECT AVG(total_quantity) FROM (SELECT branch, SUM(quantity) AS total_quantity FROM amazon_sales GROUP BY branch) AS subquery);

#13. Product line most frequently associated with each gender
SELECT gender, product_line, COUNT(*) AS frequency
FROM amazon_sales
GROUP BY gender, product_line
ORDER BY gender, frequency DESC;

#14. Average rating per product line
SELECT product_line, AVG(rating) AS avg_rating
FROM amazon_sales
GROUP BY product_line;

#15. Sales count per time of day on each weekday
SELECT dayname, timeofday, COUNT(*) AS sales_count
FROM amazon_sales
GROUP BY dayname, timeofday
ORDER BY FIELD(dayname, 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'), timeofday;

#16. Customer type contributing highest revenue
SELECT customer_type, SUM(total) AS revenue
FROM amazon_sales
GROUP BY customer_type
ORDER BY revenue DESC
LIMIT 1;

#17. City with highest VAT percentage (VAT / total)
SELECT city, SUM(VAT) / SUM(total) * 100 AS vat_percentage
FROM amazon_sales
GROUP BY city
ORDER BY vat_percentage DESC
LIMIT 1;

#18. Customer type with highest VAT payments
SELECT customer_type, SUM(VAT) AS total_vat
FROM amazon_sales
GROUP BY customer_type
ORDER BY total_vat DESC
LIMIT 1;

#19. Count of distinct customer types
SELECT COUNT(DISTINCT customer_type) FROM amazon_sales;

#20. Count of distinct payment methods
SELECT COUNT(DISTINCT payment_method) FROM amazon_sales;

#21. Most frequent customer type
SELECT customer_type, COUNT(*) AS frequency
FROM amazon_sales
GROUP BY customer_type
ORDER BY frequency DESC
LIMIT 1;

#22. Customer type with highest purchase frequency
SELECT customer_type, COUNT(*) AS purchase_frequency
FROM amazon_sales
GROUP BY customer_type
ORDER BY purchase_frequency DESC
LIMIT 1;

#23. Predominant gender among customers
SELECT gender, COUNT(*) AS count_gender
FROM amazon_sales
GROUP BY gender
ORDER BY count_gender DESC
LIMIT 1;

#24. Gender distribution within each branch
SELECT branch, gender, COUNT(*) AS count_gender
FROM amazon_sales
GROUP BY branch, gender;

#25. Time of day with most customer ratings
SELECT timeofday, COUNT(rating) AS rating_count
FROM amazon_sales
GROUP BY timeofday
ORDER BY rating_count DESC
LIMIT 1;

#26. Time of day with highest ratings per branch
SELECT branch, timeofday, AVG(rating) AS avg_rating
FROM amazon_sales
GROUP BY branch, timeofday
ORDER BY branch, avg_rating DESC;

#27. Day of the week with highest average ratings
SELECT dayname, AVG(rating) AS avg_rating
FROM amazon_sales
GROUP BY dayname
ORDER BY avg_rating DESC
LIMIT 1;

#28. Day of the week with highest average ratings per branch
SELECT branch, dayname, AVG(rating) AS avg_rating
FROM amazon_sales
GROUP BY branch, dayname
ORDER BY branch, avg_rating DESC;



