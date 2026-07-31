--Retrieve the total number of orders placed.

SELECT COUNT(order_id) as total_order
FROM orders

--Calculate the total revenue generated from pizza sales.

SELECT
ROUND(SUM(od.quantity * p.price),2) AS total_revenue
FROM order_details od
JOIN pizzas p
ON od.pizza_id = p.pizza_id

--Identify the highest-priced pizza.

SELECT TOP(1)
pt.name, ROUND(p.price,2)
FROM pizza_types pt
JOIN pizzas p
ON pt.pizza_type_id = p.pizza_type_id
ORDER BY  p.price DESC

--Identify the most common pizza size ordered.


SELECT p.size, COUNT(od.order_details_id) AS order_count
FROM pizzas p
JOIN order_details od
ON p.pizza_id = od.pizza_id
GROUP BY p.size
ORDER BY order_count DESC

--List the top 5 most ordered pizza types along with their quantities.
SELECT TOP(5)
pt.name,
SUM(od.quantity) AS quantity
FROM pizza_types pt
JOIN pizzas p
ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od
ON od.pizza_id = p.pizza_id
GROUP BY pt.name
ORDER BY quantity DESC