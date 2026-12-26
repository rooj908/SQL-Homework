-- SQL Server — Class 3 Homework

-- Q1: Count how many products each brand has in the catalog.
-- Show brand name and product count.
-- Sort by count descending.


select brand_name , count(product_name) as total_product
from [production].[products] p
inner join [production].[brands] b
	on p.brand_id = b.brand_id
group by brand_name
order by total_product desc;

-- Q2: For each category, show:
-- category name,
-- total number of products,
-- cheapest price,
-- most expensive price,
-- average price (rounded to 2 decimals).
-- Sort by average price descending.


select 
	category_name,
	count(product_name) as total_number_of_product,
	min(list_price) as cheapest_price,
	max(list_price) as most_expensive_price,
	round(avg(list_price),2) as average_price
from [production].[categories] c
inner join [production].[products] p
	on c.category_id = p.category_id
group by category_name
order by average_price desc;

-- Q3: Show the number of orders placed per order status.
-- Display the status value and order count.
-- Sort by order_status ascending.

select 
	order_status,
	count(order_id) as numbers_of_orders
from [sales].[orders]
group by order_status
order by order_status asc;

-- Q4: For each store, calculate total revenue:
-- (quantity × list_price × (1 – discount)) from order_items.
-- Show store name and total revenue.
-- Sort by revenue descending.

select 
	store_name,
	sum(quantity * list_price * (1 - discount)) as total_revenue
from [sales].[order_items] oi 
inner join [sales].[orders] o
	on oi.order_id = o.order_id
inner join [sales].[stores] s
	on o.store_id = s.store_id
group by store_name
order by total_revenue desc;

-- Q5: Show total number of products per brand per model year.
-- Display brand name, model year, and product count.
-- Sort by brand name then model year.

select 
	brand_name,
	model_year,
	count(product_name) as total_product
from [production].[products] p
inner join [production].[brands] b
	on p.brand_id = b.brand_id
group by brand_name , model_year
order by brand_name asc , model_year asc;


-- Q6: Find all brands that have more than 25 products in the catalog.
-- Show brand name and product count.

select 
	brand_name,
	count(product_name) as total_product
from [production].[products] p
inner join [production].[brands] b
	on p.brand_id = b.brand_id
group by brand_name
having count(product_name) > 25;


-- Q7: Among products from year 2018 only,
-- find categories whose average price is above $1500.
-- Show category name, product count, and average price.

select 
	category_name,
	count(product_name) as total_product,
	avg(list_price) as average_price
from [production].[categories] c
inner join [production].[products] p
	on c.category_id = p.category_id
where model_year = 2018
group by category_name
having avg(list_price) > 1500;


-- Q8: Find customers who have placed 3 or more orders.
-- Show customer full name and order count.
-- Sort by order count descending.

select 
	concat(c.first_name , ' ' , c.last_name) as customer_full_name,
	count(o.order_id) as total_orders
from [sales].[customers] c
inner join [sales].[orders] o
	on c.customer_id = o.customer_id
group by concat(c.first_name , ' ' , c.last_name)
having count(o.order_id) >= 3
order by total_orders desc;


-- Q9: Find all products whose list price is higher than
-- the average list price of all products.
-- Show product name and price.
-- Sort by price descending.

select
	product_name,
	list_price
from [production].[products]
where list_price >
(
	select
		avg(list_price)
		from [production].[products]
	)

order by list_price desc;


-- Q10: Find all orders placed by customers from state 'TX'.
-- Use a subquery (NOT a JOIN).
-- Show order ID, customer ID, and order date.

select
    order_id,
    customer_id,
    order_date
from sales.orders
where customer_id in (
    select customer_id
    from sales.customers
    where state = 'TX'
);

-- Q11: For each brand, show its average price,
-- but only for brands whose average price exceeds overall product average.
-- Use a subquery in FROM (derived table).
-- Show brand name and average price.

select
    b.brand_name,
    d.average_price
from production.brands as b
inner join (
    select
        brand_id,
        avg(list_price) as average_price
    from production.products
    group by brand_id
) as d
on b.brand_id = d.brand_id
where d.average_price > (
    select avg(list_price)
    from production.products
);


-- Q12: Using EXISTS:
-- Find all customers who have placed at least one order.
-- Show customer full name and email.

select
    c.first_name + ' ' + c.last_name as full_name,
    c.email
from sales.customers as c
where exists (
    select 1
    from sales.orders as o
    where o.customer_id = c.customer_id
);

-- Q13: Using NOT EXISTS:
-- Find all products that have never appeared in any order (order_items).
-- Show product name and list price.

select
    p.product_name,
    p.list_price
from production.products as p
where not exists (
    select 1
    from sales.order_items as oi
    where oi.product_id = p.product_id
);