Use superstore_db;

-- how many rows, orders, customers and products


select count(*) as total_rows,
       count(distinct order_id) as total_orders,
       count(distinct customer_id) as total_customers,
       count(distinct product_id) as total_products
from orders;

-- row id should be unique

select count(*) as total_rows,
       count(distinct row_id) as unique_row_ids
from orders;

-- same order, same product, same numbers = possible duplicate

select order_id, product_id, sales, quantity, discount, profit,
       count(*) as times_found
from orders
group by order_id, product_id, sales, quantity, discount, profit
having count(*) > 1;

-- see both rows fully before deciding

select *
from orders
where order_id = 'US-2014-150119'
  and product_id = 'FUR-CH-10002965';

-- smallest and biggest values

select min(sales), max(sales),
       min(profit), max(profit),
       min(discount), max(discount),
       min(quantity), max(quantity)
from orders;

-- how many rows are making a loss


select count(*) as loss_rows
from orders
where profit < 0;

-- what values are in each category column

select region, count(*) as row_count from orders group by region;
select category, count(*) as row_count from orders group by category;
select segment, count(*) as row_count from orders group by segment;
select ship_mode, count(*) as row_count from orders group by ship_mode;

