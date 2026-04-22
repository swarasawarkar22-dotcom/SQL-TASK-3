--Table-1
CREATE TABLE CUSTOMERS (
customer_id	INT UNIQUE,
customer_name VARCHAR,
city VARCHAR,
phone_number BIGINT,	
email VARCHAR,
registration_date DATE
)
COPY CUSTOMERS FROM 'F:\joins excel files\SQL task 3\Table.1--customers.csv' DELIMITER ',' CSV HEADER

--Table-2
Create table ORDERS(
order_id int unique,
customer_id int references CUSTOMERS(customer_id),
order_date date,
order_amount int,
delivery_city varchar,
payment_mode varchar
)
copy ORDERS from 'F:\joins excel files\SQL task 3\Table.2--orders.csv' delimiter ',' csv header

--Table-3
create table PRODUCTS(
product_id int unique,
product_name varchar,
category varchar,
price int,
stock_quantity varchar,
supplier_name varchar,
supplier_city varchar,
supply_date date
)
copy PRODUCTS from 'F:\joins excel files\SQL task 3\Table.3--products.csv' delimiter ',' csv header

--Table-4
create table ORDER_ITEMS(
order_item_id int unique,
order_id int references ORDERS (order_id),
product_id int references PRODUCTS(product_id),
quantity int,
total_price int
)
COPY ORDER_ITEMS from 'F:\joins excel files\SQL task 3\Table.4--order_items.csv' delimiter ',' csv header

--------------------------------------------------------------------------------------------------------------------
--     TASKS:
--------------------------------------------------------------------------------------------------------------------
--1. JOINS
--------------------------------------------------------------------------------------------------------------------

--Task 1:Retrieve the customer_name, city, and order_date for each customer who
--    placed an order in 2023 by joining the customers and orders tables.
select customer_name, city, order_date from CUSTOMERS as c inner join ORDERS as o on c.customer_id = o.customer_id 

select customer_name, city, order_date from CUSTOMERS as c inner join ORDERS as o on 
c.customer_id = o.customer_id where order_date in (select order_date from ORDERS where order_date between '2022-12-31' and'2024-01-01' )


--Task 2:Get a list of all products (with product_name, category, and total_price)
--      ordered by customers living in Mumbai, by joining the customers, orders,order_items, and products tables.

select product_name, category,total_price from CUSTOMERS as c inner join ORDERS
as o on c.customer_id=o.customer_id inner join ORDER_ITEMS as oi on o.order_id = oi.order_id inner join
PRODUCTS as p on p.product_id=oi.product_id
where city= 'Mumbai'

-- Task 4: Display the product_name, category, and the total_price for all products ordered in the first half of 2023 (January - June)
--             by joining the orders,order_items, and products tables.
select product_name, category,total_price,order_date from ORDERS as o inner join ORDER_ITEMS as oi on o.order_id = oi.order_id 
inner join PRODUCTS as p on p.product_id=oi.product_id
where order_date between '2022-12-31' and '2023-07-01'

-- Task 5: Show the total number of products ordered by each customer, displaying customer_name and total products ordered, 
--            using joins between customers, orders, and order_items.

select c.customer_name,sum(quantity) as total_products
from CUSTOMERS as c inner join ORDERS
as o on c.customer_id=o.customer_id inner join ORDER_ITEMS as oi on o.order_id = oi.order_id 
group by c.customer_id,c.customer_name

---------------------------------------------------------------------------------------------------
-- 2. DISTINCT:
---------------------------------------------------------------------------------------------------
-- Task 1:Get a distinct list of cities where customers are located.
select distinct city from CUSTOMERS

-- Task 2:Retrieve distinct supplier_name from the products table.
select distinct supplier_name from PRODUCTS

-- Task 3:Find distinct payment methods used in the orders table.
select distinct payment_mode from ORDERS

-- Task 4:List all distinct product categories that have been ordered.
select distinct category from PRODUCTS

-- Task 5:Find distinct cities from which suppliers supply products by querying the products table.
SELECT DISTINCT supplier_city FROM PRODUCTS
----------------------------------------------------------------------------------------------------------------
--3. ORDER BY
----------------------------------------------------------------------------------------------------------------
-- Task 1: List all customers sorted by customer_name in ascending order. 
select customer_name from CUSTOMERS group by customer_name order by customer_name asc
 
-- Task 2: Display all orders sorted by total_price in descending order. 
select o.order_id,total_price from ORDERS as o inner join ORDER_ITEMS as oi on o.order_id=oi.order_id order by total_price desc

-- Task 3: Retrieve a list of products sorted by price in ascending order and then by category in descending order. 
select * from PRODUCTS order by price asc,category desc

-- Task 4: Sort all orders by order_date in descending order and display the order_id, customer_id, and order_date. 
select order_id, customer_id,order_date from ORDERS order by order_date desc

-- Task 5: Get the list of cities where orders were placed, sorted in alphabetical order, and display the total number of orders placed in each city. 
SELECT delivery_city, COUNT(order_id) AS total_orders
FROM ORDERS GROUP BY delivery_city ORDER BY delivery_city ASC

------------------------------------------------------------------------------------------------------------
4. LIMIT & OFFSET 
------------------------------------------------------------------------------------------------------------
-- Task 1: Retrieve the first 10 rows from the customers table ordered by customer_name. 
SELECT * FROM CUSTOMERS ORDER BY customer_name ASC LIMIT 10

-- Task 2: Display the top 5 most expensive products (sorted by price in descending order). 
select product_name,price,category from PRODUCTS order by price desc limit 5

-- Task 3:Get the orders for the 11th to 20th customers (using OFFSET and LIMIT), sorted by customer_id. 
select * from ORDERS order by customer_id offset 10 limit 10

-- Task 4: List the first 5 orders placed in 2023, displaying order_id, order_date, and customer_id. 
select order_id, order_date,customer_id from ORDERS where order_date between '2022-12-31' and '2023-12-31' order by order_date limit 5

-- Task 5: Fetch the next 10 distinct cities where orders were placed, using LIMIT and OFFSET.
select distinct delivery_city from ORDERS order by delivery_city limit 10 offset 10

------------------------------------------------------------------------------------------------------------
-- 5. AGGREGATE FUNCTIONS 
-------------------------------------------------------------------------------------------------------------

-- Task 1: Calculate the total number of orders placed by all customers. 
select count(order_amount) as total_orders from ORDERS

-- Task 2: Find the total revenue generated from orders paid via 'UPI' from the orders table. 
SELECT SUM(order_amount) AS total_revenue FROM ORDERS WHERE payment_mode = 'UPI'

-- Task 3: Get the average price of all products in the products table. 
select avg(price) as Avg_price from PRODUCTS

-- Task 4: Find the maximum and minimum total price of orders placed in 2023. 
SELECT MAX(order_amount) AS max_price FROM ORDERS WHERE order_date BETWEEN '2023-01-01' AND '2023-12-31'

SELECT MIN(order_amount) AS min_price FROM ORDERS WHERE order_date BETWEEN '2023-01-01' AND '2023-12-31'

-- Task 5: Calculate the total quantity of products ordered for each product_id using the order_items table.
SELECT product_id, SUM(quantity) AS total_quantity FROM ORDER_ITEMS GROUP BY product_id
-------------------------------------------------------------------------------------------------------------------
--6. SET OPERATIONS 
-------------------------------------------------------------------------------------------------------------------
-- Task 1: Get the list of customers who have placed orders in both 2022 and 2023 (use INTERSECT). 
select customer_id from CUSTOMERS 
intersect
select customer_id from ORDERS

-- Task 2: Find the products that were ordered in 2022 but not in 2023 (use EXCEPT). 
(select product_id from ORDER_ITEMS as oi inner join ORDERS as o on oi.order_id = o.order_id
where o.order_date between '2022-01-01' and '2022-12-31')
EXCEPT
(select product_id from ORDER_ITEMS as oi inner join ORDERS as o on oi.order_id = o.order_id
where o.order_date between '2023-01-01' and '2023-12-31')

-- Task 3: Display the list of supplier_city from the products table that do not match any customer_city in the customers table (use EXCEPT). 
select supplier_city from PRODUCTS
EXCEPT
select city from CUSTOMERS

-- Task 4: Show a combined list of supplier_city from products and city from customers (use UNION). 
select supplier_city from PRODUCTS
UNION
select city from CUSTOMERS

-- Task 5: Find the list of product_name from the products table that were ordered in 2023 (use INTERSECT with the orders and order_items tables).
select product_id from PRODUCTS
INTERSECT
select product_id from ORDER_ITEMS as oi inner join ORDERS as o on oi.order_id = o.order_id
where o.order_date between '2023-01-01' and '2023-12-31'


---------------------------------------------------------------------------------------------------------------------
-- 7. SUBQUERIES 
---------------------------------------------------------------------------------------------------------------------
-- Task 1: Find the names of customers who placed orders with a total price greater than the average total price of all orders. 
placed odrder with total price > avg (total price of all orders)

SELECT SUM(total_price) AS order_total FROM ORDER_ITEMS GROUP BY order_id
SELECT AVG(order_total)FROM (SELECT SUM(total_price) AS order_total FROM ORDER_ITEMS GROUP BY order_id))

SELECT DISTINCT customer_name
FROM CUSTOMERS c JOIN ORDERS o ON c.customer_id = o.customer_id JOIN ORDER_ITEMS oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.customer_name, o.order_id
HAVING SUM(oi.total_price) > ( SELECT AVG(order_total)FROM (SELECT SUM(total_price) AS order_total FROM ORDER_ITEMS GROUP BY order_id));


-- Task 2: Get a list of products that have been ordered more than once by any customer. 

SELECT product_name FROM PRODUCTS WHERE product_id IN 
( SELECT product_id FROM ORDER_ITEMS GROUP BY product_id HAVING COUNT(order_item_id) > 1)

-- Task 3: Retrieve the product names that were ordered by customers from Pune using a subquery. 
select product_name from PRODUCTS as p where product_id in 
( select product_id from ORDER_ITEMS as oi where order_id in 
    ( select order_id from ORDERS as o where customer_id in
	    (select customer_id from CUSTOMERS where city='Pune')))

-- Task 4: Find the top 3 most expensive orders using a subquery. 
select order_id,order_amount from ORDERS where order_amount in (select order_amount from ORDERS order by order_amount desc limit 3 ) 

-- Task 5: Get the customer names who placed orders for a product that costs more than ₹30,000 using a subquery.
select customer_name  from CUSTOMERS as c where customer_id in 
   (select customer_id from ORDERS  as o where order_id in 
     (select order_id from ORDER_ITEMS as oi where product_id in
	       (select product_id from PRODUCTS where price > 30000)))

select * from CUSTOMERS as c where customer_id in 
   (select customer_id from ORDERS  as o where order_id in 
     (select order_id from ORDER_ITEMS as oi where product_id in
	       (select product_id from PRODUCTS where price > 3500)))		   

