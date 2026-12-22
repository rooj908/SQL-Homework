-- Q1
-- Show all product names along with their brand name. Sort by brand name, then by product name alphabetically.

select 
	p.product_name,
	b.brand_name
from [production].[products] p
inner join [production].[brands] b
	on p.brand_id = b.brand_id;


-- Q2
-- List all products with their category name and list price. Sort by category name, then by price from cheapest to most expensive.

select
	p.product_name,
	c.category_name,
	p.list_price
from [production].[products] p 
inner join [production].[categories] c
	on p.category_id = c.category_id
order by list_price asc;


-- Q3
-- Show all orders with the customer's full name and order date. Sort by order date from newest to oldest.

select
	o.order_id,
	concat(c.first_name , ' ' , c.last_name) as customer_full_name,
	o.order_date
from [sales].[orders] o
inner join [sales].[customers] c
	on o.customer_id = c.customer_id
order by o.order_date desc;

-- Q4
-- Display each order item with the product name, quantity, unit price, and a computed column called "Line Total" (quantity × list_price). Sort by order ID.

select
	oi.order_id,
	p.product_name,
	oi.quantity,
	p.list_price,
	(oi.quantity * p.list_price) as [Line Total]    
from [sales].[order_items] oi
inner join [production].[products] p
	on oi.product_id = p.product_id
order by order_id asc;


-- Q5
-- Show each order along with the store name where it was placed and the order date. Sort by store name.

select
	o.order_id,
	s.store_name,
	o.order_date 
from [sales].[orders] o
inner join [sales].[stores] s
	on o.store_id = s.store_id
order by store_name asc;

-- Q6
-- Show each order with: order ID, customer full name, store name, and the staff member's full name who handled it.

select
	o.order_id,
	concat(c.first_name , ' ' , c.last_name) as customer_full_name,
	ss.store_name,
	concat(s.first_name , ' ' , s.last_name) as staff_member_full_name
from [sales].[orders] o
inner join [sales].[customers] c
	on o.customer_id = c.customer_id
inner join [sales].[staffs] s
	on o.staff_id = s.staff_id
inner join [sales].[stores] ss
	on o.store_id = ss.store_id;
	

-- Q7
-- List all products from the brand "Trek" along with their category name and price. Sort by price descending. (Use JOIN — do NOT filter by brand_id directly.)

select
	p.product_name,
	b.brand_name,
	c.category_name,
	p.list_price
from [production].[products] p
inner join [production].[brands] b
	on p.brand_id = b.brand_id
inner join [production].[categories] c
	on p.category_id = c.category_id
where b.brand_name = 'Trek'
order by list_price desc;

-- Q8
-- Find all customers from the state of "NY" who have placed at least one order. Show customer full name, city, and order date. (Use JOIN — do not use a subquery.)

select 
	concat(c.first_name , ' ' , c.last_name) as customer_full_name,
	c.city,
	o.order_date
from [sales].[customers] c
inner join [sales].[orders] o
	on c.customer_id = o.customer_id
where c.state = 'NY';
	

-- Q9
-- Show all completed orders (order_status = 4) from the store "Rowlett Bikes". Display order ID, customer full name, and order date.

select 
	o.order_id,
	concat(c.first_name , ' ' , c.last_name) as customer_full_name,
	o.order_date
from [sales].[orders] o 
inner join [sales].[customers] c
	on o.customer_id = c.customer_id
inner join [sales].[stores] s
	on o.store_id = s.store_id
where order_status = 4
and s.store_name = 'Rowlett Bikes';

-- Q10
-- List ALL customers and any orders they have placed. Include customers who have never placed an order (show NULL for order columns). Sort by customer ID.
