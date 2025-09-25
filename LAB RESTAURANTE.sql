-- 1) Cantidad total que gastó cada cliente en el restaurante

SELECT s.customer_id,

       SUM(m.price) AS total_gastado

FROM sales s

JOIN menu m ON s.product_id = m.product_id

GROUP BY s.customer_id;
 
-- 2) Número de días que ha visitado cada cliente el restaurante

SELECT customer_id,

       COUNT(DISTINCT order_date) AS dias_visitados

FROM sales

GROUP BY customer_id;
 
-- 3) Primer artículo del menú comprado por cada cliente

SELECT s.customer_id,

       MIN(s.order_date) AS primera_fecha,

       m.product_name

FROM sales s

JOIN menu m ON s.product_id = m.product_id

WHERE s.order_date = (

    SELECT MIN(order_date)

    FROM sales

    WHERE customer_id = s.customer_id

)

GROUP BY s.customer_id, m.product_name;
 
-- 4) Artículo más comprado en el menú y cantidad total

SELECT m.product_name,

       COUNT(*) AS veces_comprado

FROM sales s

JOIN menu m ON s.product_id = m.product_id

GROUP BY m.product_name

ORDER BY veces_comprado DESC

LIMIT 1;
 
-- 5) Artículo más popular para cada cliente

SELECT customer_id, product_name, num_veces

FROM (

    SELECT s.customer_id, m.product_name,

           COUNT(*) AS num_veces,

           RANK() OVER (PARTITION BY s.customer_id ORDER BY COUNT(*) DESC) AS rnk

    FROM sales s

    JOIN menu m ON s.product_id = m.product_id

    GROUP BY s.customer_id, m.product_name

) t

WHERE rnk = 1;
 
-- 6) Primer artículo comprado después de convertirse en miembro

SELECT s.customer_id, m.product_name, s.order_date

FROM sales s

JOIN members mem ON s.customer_id = mem.customer_id

JOIN menu m ON s.product_id = m.product_id

WHERE s.order_date = (

    SELECT MIN(order_date)

    FROM sales

    WHERE customer_id = s.customer_id

      AND order_date >= mem.join_date

);
 
-- 7) Artículo comprado justo antes de convertirse en miembro

SELECT s.customer_id, m.product_name, s.order_date

FROM sales s

JOIN members mem ON s.customer_id = mem.customer_id

JOIN menu m ON s.product_id = m.product_id

WHERE s.order_date = (

    SELECT MAX(order_date)

    FROM sales

    WHERE customer_id = s.customer_id

      AND order_date < mem.join_date

);
 
-- 8) Total de artículos y cantidad gastada por cada miembro antes de unirse

SELECT s.customer_id,

       COUNT(*) AS total_articulos,

       SUM(m.price) AS gasto_total

FROM sales s

JOIN menu m ON s.product_id = m.product_id

JOIN members mem ON s.customer_id = mem.customer_id

WHERE s.order_date < mem.join_date

GROUP BY s.customer_id;
 
-- 9) Puntos por cliente (1$ = 10 puntos, sushi = 2x)

SELECT s.customer_id,

       SUM(

         CASE 

           WHEN m.product_name = 'sushi' THEN m.price * 10 * 2

           ELSE m.price * 10

         END

       ) AS puntos

FROM sales s

JOIN menu m ON s.product_id = m.product_id

GROUP BY s.customer_id;
 
-- 10) Puntos para A y B hasta fin de enero, suponiendo que solo cuentan órdenes desde fecha de ingreso y que durante la primera semana reciben doble puntos en todo

SELECT s.customer_id,

       SUM(

         CASE 

           WHEN s.order_date BETWEEN mem.join_date AND DATE_ADD(mem.join_date, INTERVAL 6 DAY)

             THEN m.price * 10 * 2   -- primera semana: doble en todo

           WHEN m.product_name = 'sushi'

             THEN m.price * 10 * 2   -- sushi: siempre doble

           ELSE m.price * 10         -- resto normal

         END

       ) AS puntos

FROM sales s

JOIN menu m ON s.product_id = m.product_id

JOIN members mem ON s.customer_id = mem.customer_id

WHERE s.order_date >= mem.join_date

  AND s.order_date <= '2021-01-31'

GROUP BY s.customer_id;
 
-- 11) Variante: si solo las órdenes de la primera semana dan +20 puntos fijos (en lugar de multiplicar)

SELECT s.customer_id,

       SUM(

         CASE 

           WHEN s.order_date BETWEEN mem.join_date AND DATE_ADD(mem.join_date, INTERVAL 6 DAY)

             THEN 20   -- +20 puntos fijos

           WHEN m.product_name = 'sushi'

             THEN m.price * 10 * 2

           ELSE m.price * 10

         END

       ) AS puntos

FROM sales s

JOIN menu m ON s.product_id = m.product_id

JOIN members mem ON s.customer_id = mem.customer_id

WHERE s.order_date >= mem.join_date

  AND s.order_date <= '2021-01-31'

GROUP BY s.customer_id;

 