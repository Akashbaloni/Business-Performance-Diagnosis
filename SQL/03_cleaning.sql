-- clean table: dates fixed, duplicate row removed

create table orders_clean as
select row_id,
       order_id,
       str_to_date(order_date, '%m/%d/%Y') as order_date,
       str_to_date(ship_date, '%m/%d/%Y') as ship_date,
       ship_mode, customer_id, customer_name, segment,
       country, city, state, postal_code, region,
       product_id, category, sub_category, product_name,
       sales, quantity, discount, profit
from orders
where row_id <> 3407;

-- row_id is unique, so make it the primary key

alter table orders_clean add primary key (row_id);

-- should be 9993 now (one duplicate removed)

select count(*) from orders_clean;

-- order_date should now be a date type

describe orders_clean;

-- first and last order date

select min(order_date), max(order_date) from orders_clean;

-- if str_to_date failed anywhere, the date would be null

select count(*) as bad_dates
from orders_clean
where order_date is null or ship_date is null;