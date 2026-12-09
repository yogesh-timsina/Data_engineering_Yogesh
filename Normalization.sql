-- column ko name ra data type herne (original table ko)
select column_name, data_type, is_nullable
from information_schema.columns
where table_name = 'sales_data';


-- ===================== 1nf (first normal form) =====================

-- 1nf ko table banaune
create table sales_data_1nf (
    row_id int primary key,
    order_id int,
    order_date date,
    customer_id int,
    customer_name varchar(100),
    customer_email varchar(100),
    customer_phone varchar(20),
    customer_city varchar(50),
    customer_state varchar(50),
    customer_country varchar(100),   -- 50 le pugena, tei vayera 100 gareko
    product_id int,
    product_name varchar(100),
    product_category varchar(50),
    unit_price decimal(10,2),
    supplier_id int,
    supplier_name varchar(100),
    supplier_country varchar(50),
    employee_id int,
    employee_name varchar(100),
    employee_dept varchar(50),
    quantity int,
    discount_pct decimal(5,2),
    total_amount decimal(10,2),
    payment_method varchar(30),
    order_status varchar(20),
    shipping_date date null
);

-- table bany ki nai check garne
select * from sales_data_1nf;

-- original table bata data halne
insert into sales_data_1nf
select * from sales_data;

-- table pehle nai 1nf ma cha (har column ma ek matra value, row_id primary key)
-- supplier_name ma comma cha tara tyo company ko naam ho, list haina


-- ===================== 2nf (second normal form) =====================

-- orders ko table (order ko details)
create table orders_2nf (
    order_id int primary key,
    order_date date,
    customer_id int,
    customer_name varchar(100),
    customer_email varchar(100),
    customer_phone varchar(50),
    customer_city varchar(50),
    customer_state varchar(50),
    customer_country varchar(100),
    employee_id int,
    employee_name varchar(100),
    employee_dept varchar(50),
    payment_method varchar(30),
    order_status varchar(20)
);

-- products ko table (product ra supplier ko details)
create table products_2nf (
    product_id int primary key,
    product_name varchar(100),
    product_category varchar(50),
    unit_price decimal(10,2),
    supplier_id int,
    supplier_name varchar(100),
    supplier_country varchar(50)
);

-- order_items ko table (ek order ma kun kun product kati kati)
create table order_items_2nf (
    row_id int primary key,
    order_id int,
    product_id int,
    quantity int,
    discount_pct decimal(5,2),
    total_amount decimal(10,2),
    shipping_date date null,
    foreign key (order_id) references orders_2nf(order_id),
    foreign key (product_id) references products_2nf(product_id)
);

-- ab 2nf ka table ma data halne

-- orders_2nf ma data
insert into orders_2nf
select distinct order_id, order_date, customer_id, customer_name, customer_email,
       customer_phone, customer_city, customer_state, customer_country,
       employee_id, employee_name, employee_dept,
       payment_method, order_status
from sales_data_1nf;

-- products_2nf ma data
insert into products_2nf
select distinct product_id, product_name, product_category, unit_price,
       supplier_id, supplier_name, supplier_country
from sales_data_1nf;

-- order_items_2nf ma data (yo sabse last ma, kina ki foreign key chha)
insert into order_items_2nf (row_id, order_id, product_id, quantity, discount_pct, total_amount, shipping_date)
select row_id, order_id, product_id, quantity, discount_pct, total_amount, shipping_date
from sales_data_1nf;


-- ===================== 3nf (third normal form) =====================

-- naya database banaune
create database sales_3nf;
use sales_3nf;

-- customers ko alag table
create table customers (
    customer_id int primary key,
    customer_name varchar(100),
    customer_email varchar(100),
    customer_phone varchar(50),
    customer_city varchar(50),
    customer_state varchar(50),
    customer_country varchar(100)
);

-- employees ko alag table
create table employees (
    employee_id int primary key,
    employee_name varchar(100),
    employee_dept varchar(50)
);

-- suppliers ko alag table
create table suppliers (
    supplier_id int primary key,
    supplier_name varchar(100),
    supplier_country varchar(100)
);

-- products (supplier_id matra rakhne, baki suppliers table ma cha)
create table products (
    product_id int primary key,
    product_name varchar(100),
    product_category varchar(50),
    unit_price decimal(10,2),
    supplier_id int,
    foreign key (supplier_id) references suppliers(supplier_id)
);

-- orders (customer ra employee ko id matra)
create table orders (
    order_id int primary key,
    order_date date,
    customer_id int,
    employee_id int,
    payment_method varchar(30),
    order_status varchar(20),
    foreign key (customer_id) references customers(customer_id),
    foreign key (employee_id) references employees(employee_id)
);

-- order_items
create table order_items (
    row_id int primary key,
    order_id int,
    product_id int,
    quantity int,
    discount_pct decimal(5,2),
    total_amount decimal(10,2),
    shipping_date date null,
    foreign key (order_id) references orders(order_id),
    foreign key (product_id) references products(product_id)
);

-- ab 3nf ka table ma data halne
-- pehle parent table (suppliers, employees, customers), pachi child table

-- suppliers ma data
insert into suppliers
select distinct supplier_id, supplier_name, supplier_country
from learning_sql.sales_data;

-- employees ma data
insert into employees
select distinct employee_id, employee_name, employee_dept
from learning_sql.sales_data;

-- customers ma data
insert into customers
select distinct customer_id, customer_name, customer_email, customer_phone,
       customer_city, customer_state, customer_country
from learning_sql.sales_data;

-- products ma data
insert into products
select distinct product_id, product_name, product_category, unit_price, supplier_id
from learning_sql.sales_data;

-- orders ma data
insert into orders (order_id, order_date, customer_id, employee_id, payment_method, order_status)
select distinct order_id, order_date, customer_id, employee_id, payment_method, order_status
from learning_sql.sales_data;

-- order_items ma data
insert into sales_3nf.order_items (row_id, order_id, product_id, quantity, discount_pct, total_amount, shipping_date)
select row_id, order_id, product_id, quantity, discount_pct, total_amount, shipping_date
from learning_sql.sales_data;

-- data sahi gayo ki nai check garne
select * from sales_3nf.products;
select * from sales_3nf.order_items;
select * from sales_3nf.orders;
select * from sales_3nf.customers;
select * from sales_3nf.employees;
select * from sales_3nf.suppliers;
