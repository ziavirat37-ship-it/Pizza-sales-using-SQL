create database pizza_sales;
use pizza_sales;
#we have data of a pizza shop and we will analyse it taking out all the necessary details
select * from pizzas;
select * from pizza_types;
#we created a new table named orders_pizza.
create table orders_pizza (order_id int not null,
order_date date not null,
order_time time not null,
primary key (order_id)
);
#another table order_details was created
select * from orders_pizza;
create table order_details(
order_detail int not null,
order_id int not null, pizza_id text  not null, quantity int not null );
select * from order_details;
#Now we will analyze the data and answer the questions which are asked. 
#Retrieve the total number of orders placed.
#Calculate the total revenue generated from pizza sales.
#Identify the highest-priced pizza.

#List the top 5 most ordered pizza types along with their quantities.
-- #1. Total numbers of orders placed-- 
select count(order_id) from orders_pizza;
#2Calculate the total revenue generated from pizza sales.
-- To Calculate the total revenue we have to use two tables, so we will first use join and then find revenue 
-- We use price * quantity for total revenue, price is in pizza table and quantity is in order details and they both have a same column pizza_id
 SELECT 
    SUM(order_details.quantity * pizzas.price) AS total_revenue
FROM
    order_details
        JOIN
    pizzas ON pizzas.pizza_id = order_details.pizza_id;
-- Now we will find Identify the highest-priced pizzas.
select max(price) from pizzas;
-- now we will Identify the most common pizza size ordered.
-- for this we will again use join method as we have size in pizzas table and orders in order_details
SELECT 
    pizzas.size, COUNT(order_details.order_id)
FROM
    pizzas
        JOIN
    order_details ON pizzas.pizza_id = order_details.pizza_id
GROUP BY pizzas.size
ORDER BY size ASC;
-- #List the top 5 most ordered pizza types along with their quantities.
-- For this we will join three tables first we will join pizzas and pizzas type and then we will join with the third one. 
SELECT 
    pizza_types.name, SUM(order_details.quantity)
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
        JOIN
    order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.name
ORDER BY SUM(order_details.quantity) DESC
LIMIT 5;

-- Join the necessary tables to find the total quantity of each pizza category ordered.
SELECT pizza_types.category,
       SUM(order_details.quantity)   
FROM pizza_types
JOIN pizzas
    ON pizza_types.pizza_type_id = pizzas.pizza_type_id
JOIN order_details
    ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.category;

-- Determine the distribution of orders by hour of the day.
-- to find orders per hour, we will perform the following procedure
SELECT hour(order_time),count(order_id) FROM orders_pizza
group by hour(order_time) order by count(order_id) desc ;

-- Join relevant tables to find the category-wise distribution of pizzas-- 
-- we dont need many tables for this, one table pizza types will suffice
SELECT category, count(name) from pizza_types
group by category;

-- Group the orders by date and calculate the average number of pizzas ordered per day.
select avg(quantity) from
(select 
orders_pizza.order_date, sum(order_details.quantity) as quantity
from orders_pizza join order_details
on orders_pizza.order_id= order_details.order_id
group by order_date) as orders_day;

-- Determine the top 3 most ordered pizza types based on revenue.
-- To find top three pizzas by revenue, we will need three tables first one for revenue, one for quantity and one for pizza names.
select pizza_types.name,
sum(order_details.quantity * pizzas.price) as revenue
from pizza_types join pizzas
on pizza_types.pizza_type_id= pizzas.pizza_type_id
join order_details
on order_details.pizza_id= pizzas.pizza_id
group by name order by revenue desc;

-- Calculate the percentage contribution of each pizza type to total revenue.
select pizza_types.category,
sum(order_details.quantity * pizzas.price) /827450 *100 as revenue
from pizza_types join pizzas
on pizza_types.pizza_type_id= pizzas.pizza_type_id
join order_details
on order_details.pizza_id= pizzas.pizza_id
group by category order by revenue desc;

-- Analyze the cumulative revenue generated over time
select order_date,
sum(rev) over (order by order_date) as cum
from
(select orders_pizza.order_date,
sum(order_details.quantity * pizzas.price) as rev
from order_details join pizzas
on order_details.pizza_id= pizzas.pizza_id
join orders_pizza
on orders_pizza.order_id= order_details.order_id
group by orders_pizza.order_date) as sales;












































