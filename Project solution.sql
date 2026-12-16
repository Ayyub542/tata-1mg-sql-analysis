use tata1mg_db;

# 1 .  Total orders, delivered orders, revenue and AOV of oct 2026

select count(order_id) total_orders from orders
where year(order_datetime) = 2026 and month(order_datetime) = 10;

select count(order_id)  delivered_orders from orders
where order_status = "Delivered" and
year(order_datetime) = 2026 and month(order_datetime) = 10;

select sum(order_value) revenue from orders
where order_status = "Delivered" and 
 year(order_datetime) = 2026 and month(order_datetime) = 10;

select round(sum(order_value)/ count(order_id),2) AOV from orders
where year(order_datetime) = 2026 and month(order_datetime) = 10;


-- 2.  Top 10 cities by total orders, % share of the cities to total orders

select * from customers;
select * from cities;
select * from orders;
 
select cities.city_name,
count(orders.order_id) total_orders,
concat(round((count(orders.order_id) / (select count(order_id) from orders)) *100,2), "%")
 percent_of_total
from cities 
join customers
on cities.city_id = customers.city_id
join orders
on customers.customer_id = orders.customer_id
group by cities.city_name
order by total_orders desc
limit 10;

# 3.-- For each express cities find the percent of the express orders delivered after 60 mins

select * from orders; 

with cte1 as (select cities.city_name, timestampdiff(minute, orders.order_datetime, orders.delivered_datetime) minutes_taken
from cities join customers
using(city_id)
join orders
using(customer_id)
where orders.delivery_type = "Express")

select city_name,
count(minutes_taken) minutes_taken,
round((sum(minutes_taken > 60) / count(minutes_taken))* 100,2) percent_of_late_express_orders from cte1
group by city_name
order by percent_of_late_express_orders desc;


# 4.--- Compare fever and cold sales in sep - oct 2026 with
# sep - oct 2025 , YoY growth


select * from products;
select * from orders;
select * from order_items;
 
with cte1 as (select cities.region,
orders.order_datetime,
order_items.quantity*order_items.unit_price as sales
from cities join customers
using (city_id)
join orders
using(customer_id)
join order_items
using(order_id)
join products
using(product_id)
where products.category ="Fever & Cold"
and order_items.item_status = "fulfilled"
and orders.order_status = "Delivered"),

cte2025 as (select region, sum(sales) sales_25
from cte1
where order_datetime >="2025-09-01" and order_datetime <="2025-10-31"
group by region),

cte2026 as (select region, sum(sales) sales_26
from cte1
where order_datetime >="2026-09-01" and order_datetime <="2026-10-31"
group by region)

select cte2025.region, cte2025.sales_25, cte2026.sales_26,
round(((cte2026.sales_26-cte2025.sales_25)/cte2025.sales_25)*100,2) YoY
from cte2025 
join cte2026
using (region)
order by YoY desc;


# 5. Fever-panel bookings per city per week since Aug 2026, flag weeks with more than 50% jump over previous week

select * from lab_bookings;
select * from lab_tests;
select * from phlebotomists;

with weekly as (select cities.city_name,
yearweek(lab_bookings.booking_datetime, 3) year_week,
count(lab_bookings.booking_id) bookings
from lab_bookings join lab_tests
using (test_id)
join phlebotomists
using (phlebotomist_id)
join cities
using (city_id)
where lab_tests.test_category = "Fever Panel"
and lab_bookings.booking_datetime >= "2026-08-01"
group by cities.city_name, year_week),

cte2 as (select city_name, year_week, bookings,
lag(bookings) over (partition by city_name order by year_week) prev_week
from weekly)

select city_name, year_week, prev_week, bookings,
round(((bookings - prev_week)/prev_week)*100,1) wow_growth_pct,
case when (bookings - prev_week)/prev_week > 0.5 then "Spike" else "Normal" end flag
from cte2
where bookings >= 15
order by year_week, city_name;


# 6. Fever & Cold products marked Out of Stock in sep - oct 2026, orders affected and units lost, by city

select * from order_items;

select cities.city_name,
products.product_name,
count(distinct order_items.order_id) orders_affected,
sum(order_items.quantity) units_lost
from order_items join orders
using (order_id)
join products
using (product_id)
join customers
using (customer_id)
join cities
using (city_id)
where order_items.item_status = "Out of Stock"
and products.category = "Fever & Cold"
and orders.order_datetime >= "2026-09-01"
and orders.order_datetime < "2026-11-01"
group by cities.city_name, products.product_name
having orders_affected >= 5
order by orders_affected desc;


# 7. Top 3 phlebotomists in each city by completed collections (ties included)

with perf as (select cities.city_name,
phlebotomists.phlebotomist_name,
sum(lab_bookings.collection_status = "Collected") collected,
sum(lab_bookings.collection_status = "Missed") missed
from lab_bookings join phlebotomists
using (phlebotomist_id)
join cities
using (city_id)
group by cities.city_name, phlebotomists.phlebotomist_id, phlebotomists.phlebotomist_name),

ranked as (select *,
dense_rank() over (partition by city_name order by collected desc) rnk
from perf)

select city_name, rnk, phlebotomist_name, collected, missed
from ranked
where rnk <= 3
order by city_name, rnk;


# 8. By category - items switched to a cheaper generic, % switched and total customer savings

select * from products;

select bought.category,
count(*) total_items,
sum(order_items.substituted_from_product_id is not null) switched_items,
round((sum(order_items.substituted_from_product_id is not null)/count(*))*100,2) switched_pct,
round(sum((original.selling_price - order_items.unit_price) * order_items.quantity),2) customer_savings
from order_items join products bought
on bought.product_id = order_items.product_id
left join products original
on original.product_id = order_items.substituted_from_product_id
where order_items.item_status = "Fulfilled"
group by bought.category
order by customer_savings desc;











