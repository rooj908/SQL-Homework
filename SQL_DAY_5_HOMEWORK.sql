-- HOMEWORK: CLASS 5 - CTEs, PIVOT, EXPRESSIONS & WINDOW FUNCTIONS 

-- SECTION A: CASE Expressions 

-- Q1: Write a simple CASE that shows order_status as a word instead of number.
-- Show order_id, order_status (number), and status_description (word).

select
	order_id,
	order_status,

case
	when order_status = 1 then 'Pending'
	when order_status = 2 then 'Processing'
	when order_status = 3 then 'Reject'
	when order_status = 4 then 'Complete'
	end as status_description

from [sales].[orders];


-- Q2: Categorize products by price:
--     Under $500 = 'Budget'
--     $500 to $2000 = 'Standard' 
--     Over $2000 = 'Premium'
--     Show product_name, list_price, and price_category.

select 
	product_name,
	list_price,

case
	when list_price < 500 then 'Budget'
	when list_price between 500 and 2000 then 'Standard'
	when list_price > 2000 then 'Premium'
	end as price_category

from [production].[products];


-- Q3: Using CASE with COUNT, count how many orders have status = 4 (Completed) 
-- vs non-completed for each store. Show store_id, completed_count, not_completed_count.

select
	s.store_id,

	count(case
			when order_status = 4 then 1
			end ) as completed_count,

	count(case
			when order_status != 4 then 1
			end) as not_completed_count

from [sales].[stores] s
inner join [sales].[orders] o
	on s.store_id = o.store_id
group by s.store_id;

-- Q4: Create a column called "year_label" that shows:
--     If model_year = 2024: 'New'
--     If model_year = 2023: 'Recent'
--     Else: 'Older'
--     Show product_name, model_year, year_label.

select
	product_name,
	model_year,

case
	when model_year = 2024 then 'New'
	when model_year = 2023 then 'Recent' else 'Older' 
	end as year_label

from [production].[products];

-- Q5: For customers, show email and a column called "has_email" that says 'Yes' if email is not NULL, 'No' if NULL.

select
	email,

case 
	when email is not null then 'Yes'
	when email is null then 'No' 
	end as has_email

from [sales].[customers];


-- ================================================================================
-- SECTION B: CTEs (Common Table Expressions)
-- ================================================================================

-- Q6: Create a CTE called "high_value_products" that selects products with list_price > 3000.
--     Then SELECT from that CTE to show all those products.

with high_value_products
as
(
	select 
		product_name,
		list_price
	from [production].[products]
	where list_price > 3000
	)
 
 select *
 from high_value_products;


-- Q7: Write a CTE that calculates the average list_price of all products.
-- Then use it to find products that cost more than average.

with price_detail as
( 
	select 
		avg(list_price) as average_price
	from [production].[products]

	)

select *
from [production].[products] p
cross join price_detail d
where p.list_price > d.average_price


-- Q8: Create a CTE called "customer_order_counts" that counts how many orders each customer has.
-- Then use it to find customers with more than 5 orders.

with customer_order_counts as
(
	select 
		customer_id,
		count(order_id) as count_orders
	from [sales].[orders] 
	group by customer_id

	)

select 
	first_name + ' ' + last_name as customer_name,
	coc.count_orders
from [sales].[customers] c
inner join customer_order_counts coc
	on c.customer_id = coc.customer_id
where coc.count_orders > 5


-- ================================================================================
-- SECTION C: ROW_NUMBER() and RANK() - EASY BEGINNER
-- ================================================================================

-- Q9: Use ROW_NUMBER() to number all products ordered by list_price from highest to lowest.
-- Show product_name, list_price, and row_number.

select 
	product_name,
	list_price,
	row_number() over (order by list_price desc) as RN
from [production].[products];

-- Q10: Use ROW_NUMBER() to rank products by price WITHIN each brand (partition by brand_id).
-- Show brand_id, product_name, list_price, and rank_in_brand.

select 
	brand_id,
	product_name,
	list_price,
	row_number() over (partition by brand_id order by list_price asc) as rank_in_brand

from [production].[products]

-- Q11: Use RANK() instead of ROW_NUMBER() on products ordered by list_price.
-- See what happens when multiple products have the same price.

select
	product_name,
	list_price,
	rank() over (order by list_price) as rak_num
from [production].[products]


-- ================================================================================
-- SECTION D: Window Functions - Running Totals and Averages
-- ================================================================================


-- Q12: Calculate a running total of daily orders (cumulative sum over time).
-- Show order_date, daily_order_count, and running_total.

with daily_orders as (
    select
        order_date,
        count(*) as daily_order_count
    from sales.orders
    group by order_date
)
select
    order_date,
    daily_order_count,
    sum(daily_order_count) over (
        order by order_date
        rows between unbounded preceding and current row
    ) as running_total
from daily_orders;

-- Q13: For each product, show its list_price and the average list_price of its brand.
-- Use AVG() OVER (PARTITION BY brand_id).

select
    product_name,
    brand_id,
    list_price,
    avg(list_price) over (
        partition by brand_id
    ) as brand_average
from production.products;

-- Q14: Calculate a running total of quantity sold for each product over time.
-- Show product_id, order_date, quantity, and cumulative_quantity for that product.

select
    oi.product_id,
    o.order_date,
    oi.quantity,
    sum(oi.quantity) over (
        partition by oi.product_id
        order by o.order_date
        rows between unbounded preceding and current row
    ) as cumulative_quantity
from sales.order_items as oi
inner join sales.orders as o
    on oi.order_id = o.order_id;


-- ================================================================================
-- SECTION E: LAG, LEAD (Previous and Next)
-- ================================================================================

-- Q15: For each customer, show their order date and the date of their previous order.
-- Use LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date).

select 
	customer_id,
	order_date,
	LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) as previous_order
from [sales].[orders];
 

-- Q16: Calculate the number of days between a customer's consecutive orders.
-- (Use LAG and DATEDIFF)

select
	customer_id,
	order_id,
	order_date,

    datediff(
		day,
		lag(order_date) over (
		    partition by customer_id 
			order by order_date
			), 
			order_date
			) 
			as day_between_orders

from [sales].[orders];


-- ================================================================================
-- SECTION F: PIVOT (Rows to Columns)
-- ================================================================================


-- Q17: Create a simple pivot showing the count of orders for each order_status (1,2,3,4) 
-- as separate columns. Only need store_id and the 4 status columns.

select
    store_id,
    [1] as pending,
    [2] as processing,
    [3] as rejected,
    [4] as completed
from (
    select
        store_id,
        order_status
    from sales.orders
) as source_table
pivot (
    count(order_status)
    for order_status in ([1], [2], [3], [4])
) as pivot_table;


-- ================================================================================
-- SECTION G: Mixed Practice (Putting It All Together)
-- ================================================================================

-- Q18: Use CASE to categorize customers by total spending:
-- Over $5000 = 'VIP'
-- $1000-$5000 = 'Regular'
-- Under $1000 = 'New'
-- Show customer_name and tier.

select
	concat(first_name ,' ' , last_name) as customer_name,
	sum(oi.quantity * p.list_price * (1 - oi.discount)) total_spending,

	case
		when sum(oi.quantity * p.list_price * (1 - oi.discount)) > 5000 then 'VIP'
		when sum(oi.quantity * p.list_price * (1 - oi.discount)) between 1000 and 5000 then 'REGULAR'
		when sum(oi.quantity * p.list_price * (1 - oi.discount)) < 1000 then 'NEW'
		end as tier

from [sales].[customers] c
inner join [sales].[orders] o
	on c.customer_id = o.customer_id
inner join [sales].[order_items] oi
	on o.order_id = oi.order_id
inner join [production].[products] p
	on oi.product_id = p.product_id

group by concat(first_name ,' ' , last_name) as customer_name 

-- Q19: Use ROW_NUMBER() and CASE together: Find top 3 products per category, 
-- and label them as 'Gold', 'Silver', 'Bronze'.

WITH categorie_detail AS
(
    SELECT
        product_name,
        category_id,
        list_price,

        ROW_NUMBER() OVER
        (
            PARTITION BY category_id
            ORDER BY list_price DESC
        ) AS rn

    FROM production.products
)

SELECT
    product_name,
    category_id,
    list_price,
    rn,

    CASE
        WHEN rn = 1 THEN 'Gold'
        WHEN rn = 2 THEN 'Silver'
        WHEN rn = 3 THEN 'Bronze'
    END AS medal

FROM categorie_detail
WHERE rn <= 3
ORDER BY category_id, rn;

-- Q20: Create a CTE that calculates monthly revenue, then use LAG to show month-over-month growth.

with monthly_revenue as (
    select
        year(o.order_date) as sales_year,
        month(o.order_date) as sales_month,
        sum(oi.quantity * oi.list_price * (1 - oi.discount)) as revenue
    from sales.orders as o
    inner join sales.order_items as oi
        on o.order_id = oi.order_id
    group by
        year(o.order_date),
        month(o.order_date)
)
select
    sales_year,
    sales_month,
    revenue,
    lag(revenue) over (
        order by sales_year, sales_month
    ) as previous_month_revenue,
    revenue - lag(revenue) over (
        order by sales_year, sales_month
    ) as mom_growth
from monthly_revenue;

-- Q21: Write a query that shows each product, its price, its rank in its brand, 
-- and a CASE that says 'Top Product' if rank = 1, else 'Other'.

with product_ranking as (
    select
        product_name,
        brand_id,
        list_price,
        rank() over (
            partition by brand_id
            order by list_price desc
        ) as product_rank
    from production.products
)
select
    product_name,
    list_price,
    product_rank,
    case
        when product_rank = 1 then 'Top Product'
        else 'Other'
    end as product_status
from product_ranking;

-- Q22: Create a pivot showing the count of customers by state and by customer tier 
-- (you'll need to create the tier using CASE first, then pivot).

-- END OF HOMEWORK