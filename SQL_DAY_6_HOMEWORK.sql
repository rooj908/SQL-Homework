--  HOMEWORK: Indexes & Stored Procedures

-- ============================================================
--  PART A: INDEXES
-- ============================================================


-- Q1.
-- Write a query to create a non-clustered index on the
-- last_name column of sales.customers.
-- Then write a SELECT statement that would benefit from it.
-- Hint: Think about which queries filter by last name.

-- Your answer here:

create nonclustered index indx_last_name
on [sales].[customers] (last_name)

select *
from [sales].[customers]
where last_name = 'Fisher'

exec sp_helpindex '[sales].[customers]'

-- Q2.
-- Create a composite index on sales.orders using
-- customer_id and order_date.
-- Write a query that filters on both columns and benefits
-- from this index.
-- Hint: Composite indexes work best when you filter on both columns.

-- Your answer here:

create index indx_customer_id_order_date
on [sales].[orders] (customer_id , order_date)

select *
from [sales].[orders]
where customer_id = 1221
and order_date = '2016-01-04'

exec sp_helpindex '[sales].[orders]'


-- Q3.
-- A teammate suggests adding a unique index on
-- sales.customers(phone_number).
-- What could go wrong with this?
-- What assumption must be true for this to be safe?
-- Hint: Think about duplicate or missing (NULL) values.

-- Your answer here (write as a comment):

-- Humein phone numbers par UNIQUE INDEX nahi banana chahiye
-- agar phone numbers duplicate ho sakte hain ya ek se zyada NULL values ho sakti hain
-- Ye tab safe hai jab har phone number unique ho
-- aur NULL values ke rules bhi poore ho rahe hon

-- Q4.
-- Look at the columns below from a sales.orders table.
-- Decide which columns SHOULD have an index and which should NOT.
-- Explain your reasoning for each as a comment.
--
--   order_id     (Primary Key)
--   status       (only 3 values: Pending, Shipped, Delivered)
--   customer_id  (Foreign Key)
--   notes        (free text, rarely searched)

-- Your answer here (write as a comment):

-- order_id:
-- YES kyun ke ye Primary Key hai aur har order ko uniquely identify karti hai
-- Is par index hona chahiye

-- status:
-- NO kyun ke is mein sirf 3 values hain: Pending, Shipped, Delivered
-- Is liye is par index lagane se filtering mein zyada improvement nahi hogi

-- customer_id:
-- YES kyun ke ye Foreign Key hai aur JOIN queries mein aksar use hoti hai
-- Is par index queries ko fast karne mein madad kar sakta hai

-- notes:
-- NO kyun ke is mein free text hota hai aur isay rarely search kiya jata hai
-- Is liye is par index banana zaroori nahi

-- Q5.
-- Write the command to check existing indexes on production.products.
-- Then describe (as a comment) what the output columns tell you.
-- Hint: Use sp_helpindex.

-- Your answer here:

-- Check existing indexes on production.products

EXEC sp_helpindex 'production.products';

-- index_name:
-- Ye index ka naam batata hai

-- index_description:
-- Ye batata hai ke index kis type ka hai,
-- jaise clustered, nonclustered ya unique

-- index_keys:
-- Ye batata hai ke index kin columns par bana hua hai



-- ============================================================
--  PART B: STORED PROCEDURES
-- ============================================================


-- Q6.
-- Create a stored procedure called sp_GetCustomerOrders
-- that accepts a @CustomerID parameter and returns all orders
-- for that customer showing: order_id, order_date, order_status.
-- Test it using EXEC after you create it.

-- Your answer here:

create procedure sp_GetCustomerOrders
	@customer_id int

as
begin
	
	select
		order_id,
		order_date,
		order_status
	from [sales].[orders]
	where customer_id = @customer_id
end;

exec sp_GetCustomerOrders @customer_id = 1221;

-- Q7.
-- Modify sp_GetCustomerOrders from Q6 so that if no orders
-- are found for the given customer, it returns the message:
-- 'No orders found for this customer'
-- Hint: Use IF EXISTS or check @@ROWCOUNT.

-- Your answer here:

ALTER PROCEDURE sp_GetCustomerOrders
    @customer_id INT
AS
BEGIN
    IF EXISTS
    (
        SELECT 1
        FROM sales.orders
        WHERE customer_id = @customer_id
    )
    BEGIN
        SELECT
            order_id,
            order_date,
            order_status
        FROM sales.orders
        WHERE customer_id = @customer_id;
    END
    ELSE
    BEGIN
        SELECT 'No orders found for this customer' AS Message;
    END
END;

-- Test
EXEC sp_GetCustomerOrders @customer_id = 1221;

-- Q8.
-- Create a stored procedure sp_ProductsByCategory that accepts:
--   @CategoryID  INT
--   @MaxPrice    DECIMAL(10,2)  with a default value of 9999
-- It should return all matching products ordered by price (low to high).
-- Hint: Use a default parameter value like you saw with @threshold.

-- Your answer here:

CREATE PROCEDURE sp_ProductsByCategory
    @CategoryID INT,
    @MaxPrice DECIMAL(10,2) = 9999
AS
BEGIN
    SELECT
        product_name,
        list_price,
        category_id
    FROM production.products
    WHERE category_id = @CategoryID
      AND list_price <= @MaxPrice
    ORDER BY list_price ASC;
END;

-- testing 

-- Default price 9999 use hoga
EXEC sp_ProductsByCategory @CategoryID = 1;

-- Custom maximum price use hoga
EXEC sp_ProductsByCategory
    @CategoryID = 1,
    @MaxPrice = 2000;


-- ============================================================
--  PART C: MIXED / THINK QUESTIONS
-- ============================================================


-- Q9.
-- You have a sales.orders table with 2 million rows.
-- A stored procedure filters by store_id and order_date.
-- It runs very slowly.
-- What TWO things would you do to fix it, and why?
-- Hint: Think about both indexes and procedure logic.

-- Your answer here (write as a comment):

-- 1. store_id aur order_date par composite index banana chahiye
-- Is se SQL Server ko dono columns ke mutabiq records
-- jaldi search karne mein madad milegi

-- 2. Stored procedure ko optimize karna chahiye
-- SELECT * use nahi karna chahiye, sirf zaroori columns
-- select karne chahiye
-- Is se unnecessary data retrieve nahi hoga aur
-- query ki performance behtar ho sakti hai


-- Q10.
-- A junior developer creates indexes on EVERY column of a table
-- to "make everything faster".
-- Write a short explanation (3-5 sentences) of why this is
-- actually a bad idea.
-- Hint: Think about how INSERT, UPDATE, and DELETE are affected.

-- Your answer here (write as a comment):

-- Har column par index banana achi practice nahi hai
-- Zyada indexes se INSERT, UPDATE aur DELETE operations slow ho sakte hain,
-- kyun ke har data change ke saath indexes ko bhi update karna parta hai
-- Zyada indexes storage space bhi use karte hain
-- Is liye sirf un columns par index banana chahiye
-- jinhein queries mein frequently search, filter ya join kiya jata hai

-- ============================================================
--  END OF HOMEWORK
-- ============================================================