use superstore_db;

-- customers table: one row per customer

create table customers as
select distinct customer_id, customer_name, segment
from orders_clean;

-- products table: one row per product
-- a few product ids have 2 names, so we keep just one with min()

create table products as
select product_id,
       min(product_name) as product_name,
       category,
       sub_category
from orders_clean
group by product_id, category, sub_category;

-- make the id columns primary keys

alter table customers add primary key (customer_id);
alter table products add primary key (product_id);

select count(*) from customers;  
select count(*) from products;    