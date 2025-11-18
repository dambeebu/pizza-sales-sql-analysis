CREATE DATABASE pizza_sales_db;

USE pizza_sales_db;

select * 
from order_details;

SELECT COUNT(DISTINCT order_details_id) AS distinct_count
FROM order_details;

SELECT *
FROM orders;

SELECT COUNT(DISTINCT order_id)
FROM orders;

SELECT *
FROM pizzas;

SELECT COUNT(DISTINCT pizza_id)
FROM pizzas_distinct;

SELECT *
FROM pizza_types;

-- QUESTION 1.1: How many customers (orders) do we have each day?
-- Counts the number of distinct orders per day to understand daily volume.
SELECT
    date,
    COUNT(order_id) AS total_orders
FROM Orders GROUP BY date
ORDER BY date;


-- QUESTION 1.2: Are there any peak hours?
-- Extracts the hour of the day and counts orders to identify the busiest times.
-- Note: Uses MySQL/PostgreSQL syntax for HOUR(). Adjust if using a different SQL flavor (e.g., DATEPART(hour, time) for SQL Server).
SELECT
    HOUR(time) AS order_hour,
    COUNT(order_id) AS total_orders
FROM
    Orders
GROUP BY
    order_hour
ORDER BY
    total_orders DESC, order_hour;
    

-- QUESTION 2.1: How many pizzas are typically in an order? (Average Pizza Quantity per Order)
-- Calculates the average number of pizzas sold across all orders.
SELECT
    CAST(SUM(quantity) AS DECIMAL(10, 2)) / COUNT(DISTINCT order_id) AS avg_pizzas_per_order
FROM
    order_details;
    
-- QUESTION 2.2: Do we have any bestsellers? (Top 5 Pizza Types by Quantity)
-- Joins Order Details, Pizzas, and Pizza Types to rank pizza names by total quantity sold.
SELECT
    pt.name AS pizza_name,
    SUM(od.quantity) AS total_quantity_sold
FROM
    order_details AS od
INNER JOIN pizzas AS p ON od.pizza_id = p.pizza_id
INNER JOIN pizza_types AS pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY total_quantity_sold DESC
LIMIT 5;

-- QUESTION 3.1: How much money did we make this year? (Total Revenue)
-- Calculates the total revenue by multiplying quantity by price for every item in every order.
SELECT
    ROUND(SUM(od.quantity * p.price), 2) AS total_revenue
FROM
    order_details AS od
INNER JOIN
    pizzas AS p ON od.pizza_id = p.pizza_id;
    
-- QUESTION 3.2: Can we identify any seasonality in the sales? (Monthly Revenue Trend)
-- Joins all tables to calculate total revenue, grouping by month to observe seasonal trends.
-- Note: Uses MySQL/PostgreSQL syntax for MONTH(). Adjust if needed.
SELECT
    MONTH(o.date) AS order_month,
    ROUND(SUM(od.quantity * p.price), 2) AS monthly_revenue
FROM
    Orders AS o
INNER JOIN order_details AS od ON o.order_id = od.order_id
INNER JOIN pizzas AS p ON od.pizza_id = p.pizza_id
GROUP BY order_month
ORDER BY order_month;

-- QUESTION 4.1: Are there any pizzas we should take off the menu? (Bottom 5 Pizza Types by Revenue)
-- Identifies the least profitable pizzas to consider for removal or replacement.
SELECT
    pt.name AS pizza_name,
    ROUND(SUM(od.quantity * p.price), 2) AS total_revenue
FROM order_details AS od
INNER JOIN pizzas AS p ON od.pizza_id = p.pizza_id
INNER JOIN pizza_types AS pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY total_revenue ASC
LIMIT 5;

-- QUESTION 4.2: Are there any promotions we could leverage? (Revenue by Category and Day of Week)
-- Finds which pizza categories are most popular on specific days (e.g., weekdays vs. weekends).
-- Note: Uses MySQL/PostgreSQL syntax for DAYOFWEEK(). Adjust if needed.
SELECT
    pt.category,
    DAYNAME(o.date) AS day_of_week,
    ROUND(SUM(od.quantity * p.price), 2) AS revenue
FROM Orders AS o
INNER JOIN order_details AS od ON o.order_id = od.order_id
INNER JOIN pizzas AS p ON od.pizza_id = p.pizza_id
INNER JOIN pizza_types AS pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.category, day_of_week
ORDER BY pt.category, revenue DESC;

-- BONUS QUESTION 5.1: Which pizza size contributes the most to revenue?
-- This helps determine if focusing on larger, higher-priced pizzas is beneficial.
SELECT
    p.size,
    ROUND(SUM(od.quantity * p.price), 2) AS size_revenue,
    -- Calculate Percentage Contribution
    (ROUND(SUM(od.quantity * p.price), 2) * 100.0 / (SELECT ROUND(SUM(od2.quantity * p2.price), 2) 
    FROM order_details od2 JOIN pizzas p2 ON od2.pizza_id = p2.pizza_id)) AS percentage_contribution
FROM order_details AS od
INNER JOIN pizzas AS p ON od.pizza_id = p.pizza_id
GROUP BY p.size
ORDER BY size_revenue DESC;


-- BONUS QUESTION 5.2: What is the most ordered pizza type *per category*?
-- Identifies the winner within each category (Classic, Veggie, Supreme, etc.).
WITH RankedPizzas AS (
    SELECT
        pt.category,
        pt.name,
        SUM(od.quantity) AS total_quantity,
        -- Rank pizzas within each category based on quantity
        RANK() OVER (PARTITION BY pt.category ORDER BY SUM(od.quantity) DESC) as rank_within_category
    FROM
        order_details AS od
    INNER JOIN
        pizzas AS p ON od.pizza_id = p.pizza_id
    INNER JOIN
        pizza_types AS pt ON p.pizza_type_id = pt.pizza_type_id
    GROUP BY
        pt.category, pt.name
)
SELECT
    category, name, total_quantity
FROM RankedPizzas
WHERE rank_within_category = 1
ORDER BY category;


-- BONUS QUESTION 5.3: What is the average price of a pizza per category?
-- Provides insight into pricing strategy and potential price harmonization.
SELECT
    pt.category,
    ROUND(AVG(p.price), 2) AS average_pizza_price
FROM
    pizzas AS p
INNER JOIN
    pizza_types AS pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY
    pt.category
ORDER BY
    average_pizza_price DESC;
