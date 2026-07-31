--Join the necessary tables to find the total quantity of each pizza category ordered.

SELECT pt.category,
SUM(od.quantity) AS total_quantity
FROM pizza_types pt
JOIN pizzas p
ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od
ON od.pizza_id = p.pizza_id
GROUP BY pt.category
ORDER BY total_quantity DESC

--Determine the distribution of orders by hour of the day.

SELECT COUNT(order_id) AS distributions,
DATEPART(HOUR,(time)) AS per_hour
FROM orders
GROUP BY  DATEPART(HOUR,(time))
ORDER BY distributions DESC

--Join relevant tables to find the category-wise distribution of pizzas.

SELECT COUNT(name) AS distributions,
category 
FROM pizza_types
GROUP BY category

--Group the orders by date and calculate the average number of pizzas ordered per day.

SELECT 
ROUND(AVG(quantity),0) AS avg_orders
FROM (SELECT o.date,
      SUM(od.quantity) AS quantity
      FROM orders o
      JOIN order_details od
      ON o.order_id = od.order_id
      GROUP BY o.date) AS order_quantity

--Determine the top 3 most ordered pizza types based on revenue.

SELECT TOP(3) pt.name,
SUM(od.quantity*p.price) AS revenue
FROM pizza_types pt
JOIN pizzas p
ON p.pizza_type_id = pt.pizza_type_id
JOIN order_details od
ON od.pizza_id = p.pizza_id
GROUP BY pt.name
ORDER BY revenue DESC 
