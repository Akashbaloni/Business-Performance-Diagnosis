drop database if exists superstore_db;
create database superstore_db;
use superstore_db;


create table orders (
    row_id        int,
    order_id      varchar(20),
    order_date    varchar(20),
    ship_date     varchar(20),
    ship_mode     varchar(30),
    customer_id   varchar(20),
    customer_name varchar(100),
    segment       varchar(30),
    country       varchar(50),
    city          varchar(50),
    state         varchar(50),
    postal_code   varchar(10),
    region        varchar(20),
    product_id    varchar(30),
    category      varchar(30),
    sub_category  varchar(30),
    product_name  varchar(255),
    sales         decimal(10,4),
    quantity      int,
    discount      decimal(4,2),
    profit        decimal(10,4)
);


-- load all rows from the csv into the table


load data infile 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Sample - Superstore.csv'
into table orders
character set latin1
fields terminated by ','
enclosed by '"'
lines terminated by '\r\n'
ignore 1 lines;

-- check total rows

select count(*) from orders;

-- look at first 5 rows

select * from orders limit 5;

