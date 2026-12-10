SELECT
    EXTRACT(YEAR FROM order_date) AS order_year,
	EXTRACT(MONTH FROM order_date) AS order_month,
    SUM(sales_amount) AS total_sales,
	COUNT(DISTINCT customer_key) AS total_customers,
	sum(quantity) as total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY EXTRACT(YEAR FROM order_date),EXTRACT(MONTH FROM order_date)
ORDER BY order_year, order_month;

-- calculate monthly sales, unique customers, and total quantities

SELECT
    DATE_TRUNC('month', order_date) AS sales_month,
    EXTRACT(MONTH FROM order_date) AS order_month,
    SUM(sales_amount) AS total_sales,
    COUNT(DISTINCT customer_key) AS total_customers,
    SUM(quantity) AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATE_TRUNC('month', order_date),
         EXTRACT(MONTH FROM order_date)
ORDER BY sales_month;


-- Calculate Total sales per month
--and the running total sales over time:

select 
order_date, 
total_sales,
sum(total_sales) OVER(order by order_date) AS runing_total_sales,   --windows function
avg(Avg_price) OVER(order by order_date) AS AVG_total_sales
from
(
select 
DATE_TRUNC('MONTH',order_date) as order_date,
sum(sales_amount) as total_sales,
AVG(price) as Avg_price
from gold.fact_sales
where order_date is not null
group by DATE_TRUNC('MONTH',order_date)
)t;


/* Analyze the yearly performance of products by comparing their sales
to both average sales performance of the product and the pervious year's sales */


WITH yearly_product_sales AS (
    SELECT
        EXTRACT(YEAR FROM f.order_date) AS order_year,
        SUM(f.sales_amount) AS current_sales,
        p.product_name
    FROM gold.fact_sales f
    LEFT JOIN gold.dim_products p
        ON f.product_key = p.product_key
    WHERE f.order_date IS NOT NULL
    GROUP BY
        EXTRACT(YEAR FROM f.order_date),
        p.product_name
)
SELECT
    order_year,
    product_name,
    current_sales,
    ROUND(AVG(current_sales) OVER (PARTITION BY product_name),0) AS avg_sales,
	current_sales - ROUND(AVG(current_sales) OVER (PARTITION BY product_name),0) AS diff_avg,
	Case when current_sales - AVG(current_sales) OVER (PARTITION BY product_name) > 0 Then 'Above Average'
	     when current_sales - AVG(current_sales) OVER (PARTITION BY product_name) < 0 Then 'Below Average'
		 ELSE 'AVG'
	END Avg_change,
	--year over year analysis:
	lag(current_sales) over (partition by product_name order by order_year) as py_sales,
	current_sales -lag(current_sales) over (partition by product_name order by order_year) as diff_sales,
	Case when current_sales -lag(current_sales) over (partition by product_name order by order_year)> 0 Then 'Increases'
	     when current_sales -lag(current_sales) over (partition by product_name order by order_year) < 0 Then 'Decreases'
		 ELSE 'NO CHNAGE'
	END PY_change
FROM yearly_product_sales
ORDER BY product_name, order_year;



-- which categories contribute the most to overall sales?

with category_sales as
(
select 
category,
sum(sales_amount) as total_sales
from gold.fact_sales f
left join gold.dim_products p
ON p.product_key = f.product_key
group by category)

SELECT
    category,
    total_sales,
    SUM(total_sales) OVER() AS overall_sales,
    CONCAT(
        ROUND(
            (
                CAST(total_sales AS NUMERIC) /
                NULLIF(SUM(total_sales) OVER(), 0)
            ) * 100,
            2
        ),
        '%'
    ) AS percentage_total_sales
FROM category_sales
ORDER BY total_sales DESC;


/* Segment products into cost ranges  and 
count how many products fall into each segment*/

with product_segment AS (
select  
product_key,
product_name,
cost,
CASE when cost < 100 Then 'Below 100'
     when cost Between 100 AND 500 Then '100-500'
	 when cost Between 500 AND 1000 Then '500-1000'
	 Else 'above 1000'
end cost_range
from
gold.dim_products)

select
cost_range,
count(product_key) as total_product
from product_segment
group by cost_range
order by total_product desc;


/* Group customers into three segments based on their spending behavior:
  -VIP: customers with aleast 24 month of history and spending more than $5000.
  -Regular: customers with aleast 18 of history and spending but $5000 or less than.
  -New : customers with a lifespan less than 12 months.
AND find the total number of customers by each group. */

WITH customer_spending AS(
SELECT
    c.customer_key,
    SUM(f.sales_amount) AS total_sales,
    MIN(f.order_date) AS first_order,
    MAX(f.order_date) AS last_order,
    (
        (EXTRACT(YEAR FROM MAX(f.order_date)) -
         EXTRACT(YEAR FROM MIN(f.order_date))) * 12
        +
        EXTRACT(MONTH FROM MAX(f.order_date))-
        EXTRACT(MONTH FROM MIN(f.order_date))
    ) AS life_span_months
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
    ON f.customer_key = c.customer_key
GROUP BY c.customer_key
ORDER BY total_sales DESC)

select 
customer_segment,
count(customer_key) as total_customers
from(
 select 
  customer_key,
  total_sales,
  life_span_months,
   CASE when life_span_months >=24 AND Total_sales >= 5000 then 'VIP'
        when life_span_months >=18 AND Total_sales <= 5000 then 'Regular'
	    else 'NEW'
  end customer_segment
 from customer_spending) t
 group by customer_segment 
 order by total_customers desc;






