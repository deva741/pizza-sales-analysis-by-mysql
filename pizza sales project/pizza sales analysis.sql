use pizza_sales;
select*from pizza_sales.pizzas;
select*from pizza_sales.pizza_types;
select*from pizza_sales.order_details;
select*from pizza_sales.orders;


-- Retrive the total number of orders placed.
select count(order_id) as total_orders
from orders;
-- calculate the total revenue generated from pizza sales.
select round(sum(   order_details.quantity *
pizzas.price),2) as total_sales 
from order_details join pizzas
on pizzas.pizza_id=order_details.pizza_id;

-- identify the highest-priced pizza. 
select pizza_types.name, pizzas.price
from pizza_types join pizzas on pizzas.pizza_type_id=pizzas.pizza_type_id
order by pizzas.price desc limit 3;

-- identify the most common pizza size ordered.
select pizzas.size,
count(order_details.order_details_id) as order_count
from pizzas 
join order_details on pizzas.pizza_id = order_details.pizza_id
group by pizzas.size
order by order_count desc;

-- list the top 5 most ordered pizza types along with their quantities. 
select 
 pizza_types.name, 
 sum(order_details.quantity) 
from 
pizza_types
join
pizzas on pizza_types.pizza_type_id = 
pizzas.pizza_type_id
join
 order_details on order_details.pizza_id =
 pizzas.pizza_id
group by pizza_types.name
order by quantity desc
limit 5;

-- 3) intermeditit:
-- join the necessary tables to find the total quantity of each pizza category ordered.
select pizza_types.category,
sum(order_details.quantity) as quantity 
from pizza_types 
join 
pizzas on pizza_types.pizza_type_id =
pizzas.pizza_id
join
order_details on order_details.pizza_id =
pizzas.pizza_type_id
group by pizza_types.category
order by quantity desc;

-- determine the distribution of orders by hour of the day. 
select
HOUR(time),count(order_id)
from 
 orders as order_count
group by
 hour (time);

-- join relevent tables to find the category-wise distribution of pizzas. 
select category,count(name)
from pizza_types
group by category;

-- group the orders by date and calculate the average number of pizzas ordered per day. 
select 
round(avg(quantity), 0) as
avg_pizza_ordered_per_day
from 
(select orders.date,
sum(order_details.quantity) as quantity
from orders
join order_details on orders.order_id = order_details.order_id
group by orders.date) as
order_quantity;

 -- determine the top 3 most ordered pizza types based on revenue. 
 select pizza_types.name,
 sum(order_details.quantity * pizzas.price) as revenue 
 from pizza_types
 join pizzas on pizzas.pizza_type_id = pizza_types.pizza_type_id
 join order_details on order_details.pizza_id = pizzas.pizza_id
 group by pizza_types.name 
 order by revenue desc
 limit 3;
 
 -- advanced 
 -- calculate the percentage contribution of each pizza type to total revenue. 
 select
 pizza_types.category,
 round(sum(order_details.quantity * pizzas.price)/ 
 (select round(sum(order_details.quantity * pizzas.price),2) as total_sales
 from 
 order_details
 join pizzas on pizza_types.pizza_type_id = pizzas.pizza_type_id)*100,2) as revenue 
 from pizza_types
 join pizzas on pizza_types.pizza_type_id = pizzas.pizza_type_id
 join order_details on order_details.pizza_id=pizzas.pizza_id
 group by pizza_types.category
 order by revenue desc;
 
 -- analyze the cumulative revenue generated oveer time. 
 select date,
 sum(revenue) over(order by date) as cum_revenue 
 from 
 (select orders.date,
 sum(order_details.quantity*pizzas.price) as revenue
 from order_details 
 join pizzas on order_details.pizza_id = pizzas.pizza_id
 join orders on orders.order_id = order_details.order_id
 group by orders.date) as sales;
 
 -- determine the top 3 most ordered pizza types based on revenue for each pizza category. 
 select name,revenue from
 (select
 category,name,revenue,rank()over(partition by category order by revenue desc) as rn 
 from 
 (select 
 pizza_types.category,pizza_types.name,
 sum((order_details.quantity)*pizzas.price) as revenue
 from pizza_types
 join pizzas on pizza_types.pizza_type_id = pizzas.pizza_type_id
 join order_details on order_details.pizza_id = pizzas.pizza_id
 group by pizza_types.category,pizza_type.name) as a) as b
 where rn<=3;

