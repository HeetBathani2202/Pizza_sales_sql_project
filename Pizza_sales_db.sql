select * from pizzas;
select * from pizza_types;
select * from orders;
select * from order_details;

Create table pizzas (
pizza_id varchar(50),
pizza_type_id varchar(50),
size varchar(10),
price numeric(10,2)
);

Create table pizza_types(
pizza_type_id varchar(50),
name varchar(100),
category varchar(20),
ingredients varchar(5000)
);

Create table orders(
order_id int,
date date ,
time time
);

Create table order_details(
order_details_id int,
order_id int,
pizza_id varchar(50),
quantity int
);

==== Basic questions ====

-- 1.Retrieve the total number of orders placed.
select count(order_id) as total_orders from orders;

-- 2.Calculate the total revenue generated from pizza sales.
select sum(p.price*od.quantity) as revenue from pizzas p join order_details od on p.pizza_id = od.pizza_id;

-- 3.Identify the highest-priced pizza.
select pizza_type,price from pizzas
order by price desc limit 1;

-- 4.Identify the most common pizza size ordered.
select p.size,sum(quantity) from pizzas p join order_details od on p.pizza_id=od.pizza_id 
group by p.size
order by sum(quantity) desc 
limit 1;

-- 5.List the top 5 most ordered pizza types along with their quantities.
select pt.name,sum(od.quantity) from pizza_types pt join pizzas p on pt.pizza_type_id = p.pizza_type_id
join order_details od on p.pizza_id = od.pizza_id
group by pt.name
order by sum(od.quantity) desc limit 5;

==== Intermediate Questions ====
-- 1.Join the necessary tables to find the total quantity of each pizza category ordered.
select pt.category,sum(od.quantity) as total from pizza_types pt join pizzas p on pt.pizza_type_id = p.pizza_type_id 
join order_details od on p.pizza_id = od.pizza_id
group by pt.category;

-- 2.Determine the distribution of orders by hour of the day.
select extract(hour from time),count(order_id) from orders
group by extract(hour from time);

-- 3.Join relevant tables to find the category-wise distribution of pizzas.
select category,count(name) from pizza_types
group by category;

-- 4.Group the orders by date and calculate the average number of pizzas ordered per day.
select avg(total_pizzas) from
(
select o.date,sum(quantity) as total_pizzas from orders o join order_details od on o.order_id = od.order_id
group by date
)as daily_orders;

-- 5.Determine the top 3 most ordered pizza types based on revenue.
select pt.name,sum(p.price*od.quantity) as revenue from order_details od join pizzas p on od.pizza_id = p.pizza_id
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id
group by pt.name
order by revenue desc limit 3;

==== Advanced Questions ====
-- 1.Calculate the percentage contribution of each pizza type to total revenue.
select pt.pizza_type_id,sum(od.quantity*p.price) as total_revenue,
Round(sum(od.quantity*p.price) * 100 / (select sum(od.quantity*p.price) from order_details od join pizzas p on od.pizza_id=p.pizza_id),2) as Percentage
from order_details od join pizzas p on od.pizza_id=p.pizza_id
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id
group by pt.pizza_type_id;

-- 2.Analyze the cumulative revenue generated over time.
select date,revenue,sum(revenue) over (order by date) as cumulative_revenue
from (select sum(od.quantity*p.price) as revenue, o.date from pizzas p join order_details od on p.pizza_id = od.pizza_id
join orders o on od.order_id = o.order_id
group by o.date
) as daily
order by date;

-- 3.Determine the top 3 most ordered pizza types based on revenue for each pizza category.
select * from
(
SELECT category, pizza_type_id, 
       RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rwr
FROM (
    SELECT SUM(od.quantity * p.price) AS revenue, 
           pt.pizza_type_id, pt.category 
    FROM pizza_types pt 
    JOIN pizzas p ON pt.pizza_type_id = p.pizza_type_id
    JOIN order_details od ON p.pizza_id = od.pizza_id
    GROUP BY pt.category, pt.pizza_type_id
) AS most
) as ranked
where rwr <=3;