select COLUMN_NAME,DATA_TYPE,IS_NULLABLE
from information_schema.COLUMNS
where Table_name='sales_data';


-- 1. 1NF(First Normal form) --------

CREATE TABLE sales_data_1NF (
row_id INT PRIMARY KEY,
order_id INT,
order_date DATE,
customer_id INT,
customer_name VARCHAR(100),
customer_email VARCHAR(100),
customer_phone VARCHAR(20),
customer_city VARCHAR(50),
customer_state VARCHAR(50),
customer_country VARCHAR(50),
product_id INT,
product_name VARCHAR(100),
product_category VARCHAR(50),
unit_price DECIMAL(10,2),
supplier_id INT,
supplier_name VARCHAR(100),
supplier_country VARCHAR(50),
employee_id INT,
employee_name VARCHAR(100),
employee_dept VARCHAR(50),
quantity INT,
discount_pct DECIMAL(5,2),
total_amount DECIMAL(10,2),
payment_method VARCHAR(30),
order_status VARCHAR(20),
shipping_date DATE NULL
);

-- check table exist or not

Select * from sales_data_1NF;
-- insert value
insert into sales_data_1NF
select * from sales_data;

-- table already in 1NF

-- 2NF(second Normal form)---

CREATE TABLE orders_2nf (
    order_id INT PRIMARY KEY,
    order_date DATE,
    customer_id INT,
    customer_name VARCHAR(100),
    customer_email VARCHAR(100),
    customer_phone VARCHAR(50),
    customer_city VARCHAR(50),
    customer_state VARCHAR(50),
    customer_country VARCHAR(50),
    employee_id INT,
    employee_name VARCHAR(100),
    employee_dept VARCHAR(50),
    payment_method VARCHAR(30),
    order_status VARCHAR(20)
);

CREATE TABLE products_2nf (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    product_category VARCHAR(50),
    unit_price DECIMAL(10,2),
    supplier_id INT,
    supplier_name VARCHAR(100),
    supplier_country VARCHAR(50)
);

CREATE TABLE order_items_2nf (
    row_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    discount_pct DECIMAL(5,2),
    total_amount DECIMAL(10,2),
    shipping_date DATE NULL,
    FOREIGN KEY (order_id) REFERENCES orders_2nf(order_id),
    FOREIGN KEY (product_id) REFERENCES products_2nf(product_id)
-- Insert Data to each 2nf table
ALTER TABLE sales_data_1NF MODIFY customer_country VARCHAR(100);
ALTER TABLE orders_2nf     MODIFY customer_country VARCHAR(100);

INSERT INTO orders_2nf
SELECT DISTINCT order_id, order_date, customer_id, customer_name, customer_email,
       customer_phone, customer_city, customer_state, customer_country,
       employee_id, employee_name, employee_dept,
       payment_method, order_status
FROM sales_data_1NF;

INSERT INTO products_2nf
SELECT DISTINCT product_id, product_name, product_category, unit_price,
       supplier_id, supplier_name, supplier_country
FROM sales_data_1NF;

-- create table order_items_2NF


);
-- insert into orders_2nf
INSERT INTO order_items_2nf (row_id, order_id, product_id, quantity, discount_pct, total_amount, shipping_date)
SELECT row_id, order_id, product_id, quantity, discount_pct, total_amount, shipping_date
FROM sales_data_1NF;

-- 3NF(Third Normal form)----

CREATE DATABASE sales_3nf;
USE sales_3nf;


CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    customer_email VARCHAR(100),
    customer_phone VARCHAR(50),
    customer_city VARCHAR(50),
    customer_state VARCHAR(50),
    customer_country VARCHAR(100)
);

CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100),
    employee_dept VARCHAR(50)
);

CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY,
    supplier_name VARCHAR(100),
    supplier_country VARCHAR(100)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    product_category VARCHAR(50),
    unit_price DECIMAL(10,2),
    supplier_id INT,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    order_date DATE,
    customer_id INT,
    employee_id INT,
    payment_method VARCHAR(30),
    order_status VARCHAR(20),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

CREATE TABLE order_items (
    row_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    discount_pct DECIMAL(5,2),
    total_amount DECIMAL(10,2),
    shipping_date DATE NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
-- insert data into 3nf tables
-- insert into suppliers

INSERT INTO suppliers
SELECT DISTINCT supplier_id, supplier_name, supplier_country
FROM learning_sql.sales_data;

-- insert into employees

INSERT INTO employees
SELECT DISTINCT employee_id, employee_name, employee_dept
FROM learning_sql.sales_data;

-- insert into customers

INSERT INTO customers
SELECT DISTINCT customer_id, customer_name, customer_email, customer_phone,
       customer_city, customer_state, customer_country
FROM learning_sql.sales_data;

-- insert into products

INSERT INTO products
SELECT DISTINCT product_id, product_name, product_category, unit_price, supplier_id
FROM learning_sql.sales_data;

-- insert orders

INSERT INTO orders (order_id, order_date, customer_id, employee_id, payment_method, order_status)
SELECT DISTINCT order_id, order_date, customer_id, employee_id, payment_method, order_status
FROM learning_sql.sales_data;


-- insert into order_items
INSERT INTO sales_3nf.order_items (row_id, order_id, product_id, quantity, discount_pct, total_amount, shipping_date)
SELECT row_id, order_id, product_id, quantity, discount_pct, total_amount, shipping_date
FROM learning_sql.sales_data;

--- check inserted data 
select * from sales_3nf.products;
select * from sales_3nf.order_items;
select * from sales_3nf.orders;
select * from sales_3nf.customers;
select * from sales_3nf.employees;
select * from sales_3nf.suppliers;










