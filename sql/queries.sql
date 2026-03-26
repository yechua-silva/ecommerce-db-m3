/*
#################################
1. Busqueda por nombre y categoria
#################################
*/

-- buscar por el nombre
SELECT name, price
FROM products
WHERE name LIKE '%Protein%';

-- obtener productos por categoria
SELECT name, price
FROM products
WHERE category_id = 3;



/*
#################################
2. Top 5 productos mas vendidos
#################################
*/

-- productos con mas ingresos en ordenes pagadas
SELECT products.name, SUM(order_items.quantity * order_items.unit_price) AS ingreso_total
FROM order_items
JOIN products ON order_items.product_id = product_id
JOIN orders ON order_items.order_id = order_id
WHERE orders.status = 'pagado'
GROUP BY products.name
ORDER BY ingreso_total DESC
LIMIT 5;



/*
#################################
3. Ventas por mes y categoria
#################################
*/

-- total de ventas agrupado por mes y categoria
SELECT TO_CHAR(orders.created_at, 'YYYY-MM') AS mes, categories.name AS categoria, SUM(order_items.quantity * order_items.unit_price) AS total_ventas
FROM orders
JOIN order_items ON orders.id = order_items.order_id
JOIN products ON order_items.product_id = products.id
JOIN categories ON products.category_id = categories.id
WHERE orders.status = 'pagado'
GROUP BY mes, categoria.name
ORDER BY mes;



/*
#################################
4. Ticket promedio en rango de fechas
#################################
*/

-- promdio de compra entre febrero y marzo 2026
SELECT COUNT(id) AS total_ordenes, SUM(total) AS ingreso_total, ROUND(AVG(total), 2) AS ticker_promedio
FROM orders
WHERE status = 'pagado' 
AND created_at BETWEEN '2026-02-01' AND '2026-03-31';



/*
#################################
5. Stock bajo (umbral: menos de 20 unidades)
#################################
*/

-- productos con stock inicial bajo el umbral
SELECT products.name, inventory.quantity AS stock_actual
FROM inventory
JOIN products ON inventory.product_id = products.id
WHERE inventory.movement = 'entrada' 
AND inventory.quantity < 20
ORDER BY inventory.quantity ASC;



/*
#################################
6. Productos sin ventas
#################################
*/

-- productos que nunca aparecieron en una orden pagada
SELECT name
FROM productos
WHERE id NOT IN(
    SELECT order_items.product_id
    FROM order_items
    JOIN order_items ON order_items.id = orders.id
    WHERE orders.status = 
);



/*
#################################
7. Clientes frecuenta (con 2 o mas ordenes)
#################################
*/

-- clientes con al menos 2 comprar realizadas
SELECT customers.name COUNT(orders.id) AS total_ordenes
FROM customers
JOIN orders ON customers.id = orders.customer_id
WHERE orders.status = 'pagado'
GROUP BY customers.name
HAVING COUNT(orders.id) >= 2
ORDER BY total_ordenes DESC;