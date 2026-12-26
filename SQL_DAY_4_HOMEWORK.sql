-- HOMEWORK: CLASS 4 - MODIFYING DATA, DDL, DATA TYPES & CONSTRAINTS

-- SECTION A: DATA TYPES & CONSTRAINTS (Conceptual Questions)

-- Q1: What data type would you use for a product's weight (e.g., 2.5 kg)?

-- Answer: 
			-- weight decimal(5,3)

-- Q2: In the sales.stores table, the zip_code is VARCHAR(5). Why not use INT?

-- Answer:
			-- zip_code ke liye varchar use karte hain kyun ke starting zero preserve hota hai, jaise 01234

-- Q3: Look at sales.orders.order_status. The comment says 1=Pending,2=Processing,3=Rejected,4=Completed.
-- Is TINYINT a good choice? Why not use INT?

-- Answer:
	      -- yes tinyint is a good choice because order_status only stores small numbers (1 to 4)

-- Q4: If you add a CHECK constraint that rating must be BETWEEN 1 AND 5, what happens if you try to INSERT rating = 0?


-- Answer:
	      -- insert fail hoga because rating 0 check constraint ki condition violate karta h

-- Q5: Why does sales.staffs have UNIQUE constraint on email but not on phone?

-- Answer:
	      -- email unique hoti hai lekin phone number multiple people share kar sakte hain

-- SECTION B: DDL (CREATE, ALTER, DROP)

-- Q6: Create a new table called sales.loyalty_programs with the following columns:
--     - program_id (INT, auto-increment starting 1, PRIMARY KEY)
--     - program_name (VARCHAR(100), NOT NULL, UNIQUE)
--     - discount_rate (DECIMAL(3,2), NOT NULL, DEFAULT 0.05, CHECK between 0.00 and 0.50)
--     - start_date (DATE, NOT NULL, DEFAULT GETDATE())
--     - end_date (DATE, NULL)


create table sales.loyalty_programs (
    program_id int identity(1,1) primary key,
    program_name varchar(100) not null unique,
    discount_rate decimal(3,2) not null default 0.05
        check (discount_rate between 0.00 and 0.50),
    start_date date not null default getdate(),
    end_date date null
);

-- Q7: Add a new column 'loyalty_program_id' (INT, NULL) to the sales.customers table.

alter table sales.customers
add loyalty_program_id int null;

-- Q8: Add a FOREIGN KEY constraint to sales.customers.loyalty_program_id that references 
-- sales.loyalty_programs.program_id.

alter table sales.customers
add constraint fk_customers_loyalty
foreign key (loyalty_program_id)
references sales.loyalty_programs(program_id);


-- Q9: Change the data type of sales.customers.zip_code from VARCHAR(5) to VARCHAR(10).

alter table sales.customers
alter column zip_code varchar(10);

-- Q10: Drop the column 'birth_date' from sales.customers (first add it if it doesn't exist, then drop it).

alter table sales.customers
add birth_date date null;

alter table sales.customers
drop column birth_date;


-- Q11: Create a new table production.product_reviews with appropriate columns and constraints:
--      - review_id (PK, auto-increment)
--      - product_id (FK to production.products)
--      - customer_id (FK to sales.customers)
--      - rating (TINYINT, 1-5)
--      - review_text (VARCHAR(1000))
--      - review_date (DATE, default today)

create table production.product_reviews (
    review_id int identity(1,1) primary key,
    product_id int not null,
    customer_id int not null,
    rating tinyint check (rating between 1 and 5),
    review_text varchar(1000),
    review_date date default getdate(),

    foreign key (product_id)
        references production.products(product_id),

    foreign key (customer_id)
        references sales.customers(customer_id)
);

-- SECTION C: INSERT STATEMENTS

-- Q12: Insert a new brand called 'Santa Cruz' into production.brands.

insert into production.brands (brand_name)
values ('Santa Cruz');

-- Q13: Insert three new categories at once: 'Mountain', 'Road', 'Hybrid'.

insert into production.categories (category_name)
values ('Mountain'), ('Road'), ('Hybrid');

-- Q14: Insert a new product with the following details:
--  product_name = 'Santa Cruz Bronson'
--  brand_id = (the brand_id of 'Santa Cruz' from Q12)
--  category_id = (category_id of 'Mountain' from Q13)
--  model_year = 2025
--  list_price = 4299.99

insert into production.products
(product_name, brand_id, category_id, model_year, list_price)
values (
    'Santa Cruz Bronson',
    (select brand_id from production.brands
     where brand_name = 'Santa Cruz'),
    (select category_id from production.categories
     where category_name = 'Mountain'),
    2025,
    4299.99
);

-- Q15: Copy all customers from California (state = 'CA') into a new table called sales.ca_customers_backup.
-- (Create the table first with the same structure as sales.customers)

select *
into sales.ca_customers_backup
from sales.customers
where state = 'CA';

-- SECTION D: UPDATE STATEMENTS

-- Q16: Update the phone number of customer with customer_id = 10 to '(555) 123-4567'.

update sales.customers
set phone = '(555) 123-4567'
where customer_id = 10;


-- Q17: Increase the list price of all products in the 'Road' category by 8%.

update production.products
set list_price = list_price * 1.08
where category_id = (
    select category_id
    from production.categories
    where category_name = 'Road'
);

-- Q18: Mark all orders that have status = 4 (Completed) and shipped_date IS NULL 
--      to set shipped_date = order_date + 3 days.

update sales.orders
set shipped_date = dateadd(day, 3, order_date)
where order_status = 4
and shipped_date is null;

-- Q19: Set the manager_id of all staffs working at store_id = 1 to staff_id = 5 
--      (assume staff_id 5 is the manager of that store).

update sales.staffs
set manager_id = 5
where store_id = 1;

-- Q20: Update the discount for order_items where order_id = 100 and item_id = 2 to 0.15 (15%).

update sales.order_items
set discount = 0.15
where order_id = 100
and item_id = 2;

-- ================================================================================
-- SECTION E: DELETE STATEMENTS
-- ================================================================================

-- Q21: Delete the brand 'Santa Cruz' you inserted in Q12.

delete from production.brands
where brand_name = 'Santa Cruz';

-- Q22: Delete all order_items that have quantity = 0.

delete from sales.order_items
where quantity = 0;

-- Q23: Delete all customers who have never placed an order (use subquery with NOT EXISTS).

delete from sales.customers
where not exists (
    select 1
    from sales.orders
    where sales.orders.customer_id = sales.customers.customer_id
);

-- Q24: Delete all products that have list_price > 10000 and model_year < 2020.

delete from production.products
where list_price > 10000
and model_year < 2020;

-- Q25: Delete the loyalty_programs table you created in Q6 (clean up).

drop table sales.loyalty_programs;

-- ================================================================================
-- SECTION F: COMBINED & CHALLENGE QUESTIONS
-- ================================================================================

-- Q26: Write a single transaction that:
--      1. Creates a new store called 'Downtown LA'
--      2. Adds 3 new staff members to that store
--      3. Inserts 100 units of product_id = 1 into stocks for that store
--      (ROLLBACK if any step fails)

begin try
    begin transaction;

    insert into sales.stores (store_name, phone, email, street, city, state, zip_code)
    values ('Downtown LA', '555-1234', 'downtown@email.com',
            'Main Street', 'Los Angeles', 'CA', '90001');

    -- insert 3 staff members here using the new store_id

    -- insert 100 units into stocks using the new store_id

    commit transaction;
end try
begin catch
    if @@trancount > 0
        rollback transaction;

    throw;
end catch;

-- Q27: Change the schema of sales.order_items: add a new column 'tax_amount' DECIMAL(8,2) DEFAULT 0.00,
--      then update it to be (list_price * quantity * discount * 0.08) for all existing rows.

alter table sales.order_items
add tax_amount decimal(8,2) default 0.00;

update sales.order_items
set tax_amount = list_price * quantity * discount * 0.08;

-- Q28: Identify and delete duplicate email addresses in sales.customers (keeping the smallest customer_id).

with duplicates as (
    select *,
        row_number() over (
            partition by email
            order by customer_id
        ) as rn
    from sales.customers
)
delete from duplicates
where rn > 1;

-- Q29: Archive all orders from year 2020 or older: 
--      Insert them into a new table sales.orders_archive, then delete from sales.orders.

select *
into sales.orders_archive
from sales.orders
where order_date < '2021-01-01';

delete from sales.orders
where order_date < '2021-01-01';

-- Q30: Add a CHECK constraint to production.products ensuring list_price >= 0 AND model_year BETWEEN 1900 AND YEAR(GETDATE())+1.

alter table production.products
add constraint chk_product_price_year
check (
    list_price >= 0
    and model_year between 1900 and year(getdate()) + 1
);

-- END OF HOMEWORK QUESTIONS