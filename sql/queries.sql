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
JOIN products ON order_items.product_id = products.id
JOIN orders ON order_items.order_id = orders.id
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
GROUP BY mes, categories.name
ORDER BY mes;



/*
#################################
4. Ticket promedio en rango de fechas
#################################
*/

-- promedio de compra entre febrero y marzo 2026
SELECT COUNT(id) AS total_ordenes, SUM(total) AS ingreso_total, ROUND(AVG(total), 2) AS ticket_promedio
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
FROM products
WHERE id NOT IN (
    SELECT order_items.product_id
    FROM order_items
    JOIN orders ON order_items.order_id = orders.id
    WHERE orders.status = 'pagado'
);



/*
#################################
7. Clientes frecuenta (con 2 o mas ordenes)
#################################
*/

-- clientes con al menos 2 comprar realizadas
SELECT customers.name, COUNT(orders.id) AS total_ordenes
FROM customers
JOIN orders ON customers.id = orders.customer_id
WHERE orders.status = 'pagado'
GROUP BY customers.name
HAVING COUNT(orders.id) >= 2
ORDER BY total_ordenes DESC;



/*
#################################
8. Transaccion: crear orden completa
#################################
*/

BEGIN; -- comienzo de transaccion


-- 1. crear orden
INSERT INTO orders (id, customer_id, status, total, created_at)
VALUES (9, 3, 'pendiente', 0, NOW());

-- 2. agregar producto a la order
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (9, 1, 1, 85000), (9, 17, 2, 25000);

-- 3. recalcular el total de la orden
UPDATE orders
SET total = (
    SELECT SUM(quantity * unit_price)
    FROM order_items
    WHERE order_id = 9
)
WHERE id = 9;

-- 4. registrar salida de stock
INSERT INTO inventory (product_id, quantity, movement, notes)
VALUES (1, 1, 'salida', 'Venta orden #9'), (17, 2, 'salida', 'Venta orden #9');

-- 5. confirmar pago
UPDATE orders SET status = 'pagado' WHERE id = 9;

INSERT INTO payments (order_id, method, amount, paid_at)
VALUES (9, 'tarjeta', (SELECT total FROM orders WHERE id = 9), NOW());


COMMIT; -- termino de transaccion