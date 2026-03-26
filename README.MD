# E-Gym Fitness — Base de Datos Relacional (Módulo 3)

Diseño e implementación de la base de datos relacional para la tienda E-Gym Fitness,
continuación del proyecto frontend del Módulo 2.

## Repositorio

https://github.com/yechua-silva/ecommerce-db-m3.git

## Tecnologías

- PostgreSQL
- psql (terminal)

## Estructura del proyecto

```
/sql
  schema.sql   — creación de tablas, restricciones e índices
  seed.sql     — datos de prueba
  queries.sql  — consultas y transacción demostrativa
/docs
  diagrama_ER_DB.png       — diagrama entidad-relación
/evidencia     — evidencia para validar funcionamiento
  evidencia_1.png
  evidencia_2.png
  evidencia_3.png
  evidencia_4.png
README.md
```

## Modelo de datos

El esquema contiene 7 tablas: `categories`, `products`, `inventory`,
`customers`, `orders`, `order_items` y `payments`.

![Diagrama ER](docs/diagrama_ER_DB.png)

## Cómo ejecutar

```sql
-- En psql, ejecutar en orden:
\i sql/schema.sql
\i sql/seed.sql
\i sql/queries.sql
```

## Evidencias

### 1. Top 5 productos por ingreso total

Consulta con JOIN entre `order_items`, `products` y `orders`,
agrupada por producto y ordenada por ingreso descendente.

![Evidencia 1](evidencia/evidencia_1.png)

### 2. Ventas por mes y categoría

Consulta con múltiples JOIN que agrupa por mes (`TO_CHAR`) y categoría,
filtrando solo órdenes con status `pagado`.

![Evidencia 2](evidencia/evidencia_2.png)

### 3. Clientes frecuentes

Consulta con `HAVING` que retorna clientes con 2 o más órdenes pagadas.

![Evidencia 3](evidencia/evidencia_3.png)

### 4. Transacción completa

Creación de una orden con sus ítems, recálculo del total, descuento de
stock y registro de pago en una sola transacción. Si cualquier paso
falla se ejecuta `ROLLBACK`; si todo resulta, `COMMIT`.

![Evidencia 4](evidencia/evidencia_4.png)
