use superstore_db;

-- Q1: overall kpis

select round(sum(sales), 2) as total_sales,
       round(sum(profit), 2) as total_profit,
       round(sum(profit) / sum(sales) * 100, 2) as profit_margin_pct,
       count(distinct order_id) as total_orders,
       count(distinct customer_id) as total_customers,
       round(sum(sales) / count(distinct order_id), 2) as avg_order_value
from orders_clean;

-- Q2: yearly trend and growth

with yearly as (
    select year(order_date) as yr,
           round(sum(sales), 2) as sales,
           round(sum(profit), 2) as profit,
           count(distinct order_id) as orders
    from orders_clean
    group by year(order_date)
)
select yr, sales, profit,
       round(profit / sales * 100, 2) as margin_pct,
       orders,
       round((sales - lag(sales) over (order by yr))
             / lag(sales) over (order by yr) * 100, 2) as sales_growth_pct
from yearly
order by yr;

-- Q3(a): profit by category

select category,
       round(sum(sales), 2) as sales,
       round(sum(profit), 2) as profit,
       round(sum(profit) / sum(sales) * 100, 2) as margin_pct
from orders_clean
group by category
order by margin_pct;

-- Q3(b): profit by sub-category, worst first

select category, sub_category,
       round(sum(sales), 2) as sales,
       round(sum(profit), 2) as profit,
       round(sum(profit) / sum(sales) * 100, 2) as margin_pct
from orders_clean
group by category, sub_category
order by profit;

-- Q4: does discount kill profit?

select case when discount = 0 then '1. no discount'
            when discount <= 0.2 then '2. low (up to 20%)'
            when discount <= 0.4 then '3. medium (21-40%)'
            else '4. high (above 40%)'
       end as discount_band,
       count(*) as line_items,
       round(sum(sales), 2) as sales,
       round(sum(profit), 2) as profit,
       round(sum(profit) / sum(sales) * 100, 2) as margin_pct
from orders_clean
group by discount_band
order by discount_band;

-- Q4b: average discount vs margin by sub-category

select sub_category,
       round(avg(discount) * 100, 1) as avg_discount_pct,
       round(sum(profit) / sum(sales) * 100, 2) as margin_pct
from orders_clean
group by sub_category
order by avg_discount_pct desc;


-- q5a: performance by region
select region,
       round(sum(sales), 2) as sales,
       round(sum(profit), 2) as profit,
       round(sum(profit) / sum(sales) * 100, 2) as margin_pct,
       round(avg(discount) * 100, 1) as avg_discount_pct
from orders_clean
group by region
order by margin_pct;

-- Q5b: 5 states with the biggest losses

select state, region,
       round(sum(sales), 2) as sales,
       round(sum(profit), 2) as profit,
       round(avg(discount) * 100, 1) as avg_discount_pct
from orders_clean
group by state, region
order by profit
limit 5;

-- Q6(a): top 5 most profitable products

select product_name,
       round(sum(sales), 2) as sales,
       round(sum(profit), 2) as profit
from orders_clean
group by product_name
order by profit desc
limit 5;

-- Q6(b): 5 products with the biggest losses

select product_name,
       round(sum(sales), 2) as sales,
       round(sum(profit), 2) as profit,
       round(avg(discount) * 100, 1) as avg_discount_pct
from orders_clean
group by product_name
order by profit
limit 5;

-- Q7: performance by customer segment

 select segment,
       count(distinct customer_id) as customers,
       count(distinct order_id) as orders,
       round(sum(sales), 2) as sales,
       round(sum(profit), 2) as profit,
       round(sum(profit) / sum(sales) * 100, 2) as margin_pct,
       round(sum(sales) / count(distinct customer_id), 2) as sales_per_customer
from orders_clean
group by segment
order by profit desc;

-- Q8: top 10 customers and how they compare to their segment average

with customer_sales as (
    select customer_id, customer_name, segment,
           count(distinct order_id) as orders,
           round(sum(sales), 2) as sales,
           round(sum(profit), 2) as profit
    from orders_clean
    group by customer_id, customer_name, segment
),
segment_avg as (
    select segment, round(avg(sales), 2) as avg_sales
    from customer_sales
    group by segment
)
select c.customer_name, c.segment, c.orders, c.sales, c.profit,
       s.avg_sales as segment_avg_sales,
       rank() over (order by c.sales desc) as sales_rank
from customer_sales c
join segment_avg s on c.segment = s.segment
order by sales_rank
limit 10;

-- Q8(b): why is the top customer losing money?

select order_date, product_name, sales, discount, profit
from orders_clean
where customer_name = 'Sean Miller'
order by profit;

-- Q9: average days to ship and margin by ship mode

select ship_mode,
       count(distinct order_id) as orders,
       round(avg(datediff(ship_date, order_date)), 1) as avg_ship_days,
       round(sum(profit) / sum(sales) * 100, 2) as margin_pct
from orders_clean
group by ship_mode
order by avg_ship_days;

-- Q10: which months sell the most (all 4 years together)


select month(order_date) as month_no,
       monthname(order_date) as month_name,
       count(distinct order_id) as orders,
       round(sum(sales), 2) as sales,
       round(sum(profit), 2) as profit
from orders_clean
group by month_no, month_name
order by month_no;