-- Oscar Flores | Sesión 1 | PostgreSQL
-- Abre una conexión NUEVA en pgAdmin. Ejecuta el archivo completo una vez.
-- Solo se crean objetos temporales. Para repetir consultas, conserva la pestaña.
-- El conjunto de datos es el mismo del diagnóstico. Todas las cifras están en Q.

-- Base de prácticas. Ejecuta todo una vez en una sesión nueva y conserva la conexión.
BEGIN;
CREATE TEMP TABLE gastos (id integer, fecha date, agencia text, rubro text, estado text, monto_q integer) ON COMMIT PRESERVE ROWS;
INSERT INTO pg_temp.gastos VALUES
(1, '2026-09-02', 'XEL', 'Transporte', 'Pagado', 1400),
(2, '2026-09-14', 'XEL', 'Insumos', 'Pagado', 600),
(3, '2026-09-20', 'XEL', 'Insumos', 'Anulado', 300),
(4, '2026-09-05', 'TOT', 'Transporte', 'Pagado', 800),
(5, '2026-09-19', 'TOT', 'Insumos', 'Pagado', 700),
(6, '2026-09-29', 'GUA', 'Insumos', 'Pendiente', 900),
(7, '2026-10-03', 'XEL', 'Transporte', 'Pagado', 1900),
(8, '2026-10-15', 'XEL', 'Insumos', 'Pagado', 600),
(9, '2026-10-30', 'XEL', 'Transporte', 'Pendiente', 500),
(10, '2026-10-04', 'TOT', 'Transporte', 'Pagado', 1150),
(11, '2026-10-09', 'TOT', 'Insumos', 'Pagado', 650),
(12, '2026-10-10', 'TOT', 'Insumos', 'Anulado', 650),
(13, '2026-10-06', 'GUA', 'Insumos', 'Pagado', 850),
(14, '2026-10-06', 'GUA', 'Insumos', 'Pagado', 850),
(15, '2026-11-02', 'XEL', 'Transporte', 'Pagado', 2200),
(16, '2026-11-09', 'XEL', 'Insumos', 'Pagado', 700),
(17, '2026-11-25', 'XEL', 'Insumos', 'Pagado', 500),
(18, '2026-11-08', 'TOT', 'Transporte', 'Pagado', 800),
(19, '2026-11-11', 'TOT', 'Insumos', 'Pagado', 700),
(20, '2026-11-30', 'TOT', 'Insumos', 'Pendiente', 900),
(21, '2026-11-16', 'GUA', 'Insumos', 'Pagado', 950),
(22, '2026-11-27', 'GUA', 'Transporte', 'Pagado', 750),
(23, '2026-11-29', 'GUA', 'Transporte', 'Anulado', 500);
CREATE TEMP TABLE presupuestos (mes date, agencia text, presupuesto_q integer) ON COMMIT PRESERVE ROWS;
INSERT INTO pg_temp.presupuestos VALUES
('2026-09-01', 'XEL', 2300),
('2026-09-01', 'TOT', 1600),
('2026-09-01', 'GUA', 0),
('2026-10-01', 'XEL', 2500),
('2026-10-01', 'TOT', 2000),
('2026-10-01', 'GUA', 0),
('2026-11-01', 'XEL', 2800),
('2026-11-01', 'TOT', 1900),
('2026-11-01', 'GUA', 2000);
CREATE TEMP TABLE capturas (fila integer, evento text, fecha date, tienda text, titulo text, precio_raw text, disponible text) ON COMMIT PRESERVE ROWS;
INSERT INTO pg_temp.capturas VALUES
(1, 'e01', '2026-11-01', 'A', 'Atlas_500g', 'Q25.00', 'si'),
(2, 'e02', '2026-11-01', 'B', 'ATLAS_0.5kg', 'Q23.00', 'si'),
(3, 'e03', '2026-11-02', 'A', 'Atlas_500g', 'Q24.00', 'si'),
(4, 'e04', '2026-11-02', 'B', 'Atlas_2x500g', 'Q41.00', 'si'),
(5, 'e05', '2026-11-03', 'A', 'Atlas_500g', 'Q23.50', 'si'),
(6, 'e05', '2026-11-03', 'A', 'Atlas_500g', 'Q23.50', 'si'),
(7, 'e06', '2026-11-03', 'B', 'Atlas_500g', 'Q19.00', 'no'),
(8, 'e07', '2026-11-04', 'A', 'ATLAS_500g', 'N/D', 'si'),
(9, 'e08', '2026-11-04', 'B', 'Atlas_500g', 'Q22.00', 'si'),
(10, 'e09', '2026-11-05', 'A', 'Atlas_500g', 'Q0.00', 'si'),
(11, 'e10', '2026-11-05', 'B', 'Atlas_500g', 'Q22,50', 'si'),
(12, 'e11', '2026-11-06', 'A', 'Atlas_500g', 'Q24.00', 'si'),
(13, 'e12', '2026-11-06', 'B', 'ATLAS_500G', 'Q22.00', 'si');
COMMIT;

BEGIN;
-- 1. Contrato de datos. Un documento por id y un presupuesto por agencia y mes.
-- Si los datos incumplen esas reglas, detener la carga e investigar.
ALTER TABLE pg_temp.gastos ADD PRIMARY KEY (id);
ALTER TABLE pg_temp.presupuestos ADD PRIMARY KEY (agencia, mes);

-- 2. Reproduce el problema. El presupuesto se repite en cada fila del detalle.
SELECT p.agencia, p.mes, g.id, g.rubro, g.monto_q, p.presupuesto_q
FROM presupuestos p
JOIN gastos g ON g.agencia = p.agencia AND date_trunc('month',g.fecha)::date = p.mes
WHERE g.estado = 'Pagado' AND p.mes = DATE '2026-11-01' AND p.agencia = 'XEL'
ORDER BY g.id;

-- 3. Evidencia del error. Solo para diagnóstico, nunca como indicador.
SELECT p.agencia, p.mes, COUNT(*) AS pagos,
       SUM(p.presupuesto_q) AS suma_inflada, p.presupuesto_q AS presupuesto_real,
       SUM(g.monto_q) AS total_pagado
FROM presupuestos p
JOIN gastos g ON g.agencia = p.agencia AND date_trunc('month',g.fecha)::date = p.mes
WHERE g.estado = 'Pagado'
GROUP BY p.agencia, p.mes, p.presupuesto_q
ORDER BY p.mes, p.agencia;

-- 4. Solución. La vista permite reutilizar el mismo cierre en los controles.
-- Para obtener una única consulta, selecciona desde WITH hasta el punto y coma
-- de la vista. El orden de presentación se agrega después.
CREATE TEMP VIEW cierre_mensual AS
WITH pagos AS (
    SELECT agencia, date_trunc('month', fecha)::date AS mes, SUM(monto_q) AS gastado
    FROM gastos
    WHERE estado = 'Pagado'
    GROUP BY agencia, date_trunc('month', fecha)::date
), base AS (
    SELECT p.mes, p.agencia, p.presupuesto_q, COALESCE(g.gastado, 0) AS gastado
    FROM presupuestos p
    LEFT JOIN pagos g USING (agencia, mes)
), historia AS (
    SELECT b.*,
           LAG(mes) OVER w AS mes_previo,
           LAG(gastado) OVER w AS gasto_previo
    FROM base b
    WINDOW w AS (PARTITION BY agencia ORDER BY mes)
)
SELECT mes, agencia, presupuesto_q, gastado, gastado - presupuesto_q AS desviacion_q,
       ROUND(100.0 * gastado / NULLIF(presupuesto_q, 0), 2) AS ejecucion_pct,
       CASE WHEN mes_previo = (mes - INTERVAL '1 month')::date THEN
           ROUND(100.0 * (gastado - gasto_previo) / NULLIF(gasto_previo, 0), 2)
       END AS variacion_pct,
       DENSE_RANK() OVER (PARTITION BY mes ORDER BY gastado DESC) AS puesto
FROM historia;
COMMIT;

SELECT * FROM cierre_mensual ORDER BY mes, puesto, agencia;
-- El filtro va por fuera de la vista para conservar el historial del mes previo.
SELECT * FROM cierre_mensual WHERE mes = DATE '2026-11-01' ORDER BY puesto, agencia;

-- 5. Control independiente por clave contra AMBAS fuentes. Se esperan cero filas.
-- El universo incluye pagos sin presupuesto aunque no formen parte del informe.
WITH claves AS (
    SELECT agencia, mes FROM presupuestos
    UNION
    SELECT agencia, date_trunc('month',fecha)::date FROM gastos WHERE estado='Pagado'
    UNION
    SELECT agencia, mes FROM cierre_mensual
), control AS (
    SELECT k.*,
        (SELECT SUM(g.monto_q) FROM gastos g
         WHERE g.agencia=k.agencia AND g.estado='Pagado'
           AND g.fecha >= k.mes AND g.fecha < k.mes + INTERVAL '1 month') AS fuente_pago,
        (SELECT p.presupuesto_q FROM presupuestos p
         WHERE p.agencia=k.agencia AND p.mes=k.mes) AS fuente_presupuesto,
        (SELECT COUNT(*) FROM cierre_mensual c WHERE c.agencia=k.agencia AND c.mes=k.mes) AS filas
    FROM claves k
)
SELECT v.*, c.gastado, c.presupuesto_q
FROM control v LEFT JOIN cierre_mensual c USING (agencia,mes)
WHERE v.filas <> 1 OR v.fuente_presupuesto IS NULL
   OR c.gastado IS DISTINCT FROM COALESCE(v.fuente_pago,0)
   OR c.presupuesto_q IS DISTINCT FROM v.fuente_presupuesto;

-- 6. Cierre global. Suma primero los montos, luego calcula la razón.
SELECT mes, COUNT(*) AS agencias, SUM(gastado) AS pagado, SUM(presupuesto_q) AS presupuesto,
       SUM(desviacion_q) AS desviacion_q,
       ROUND(100.0 * SUM(gastado) / NULLIF(SUM(presupuesto_q),0),2) AS ejecucion_pct
FROM cierre_mensual GROUP BY mes ORDER BY mes;

-- 7. Análisis de la variación. NULL en rubro indica subtotal por agencia.
WITH movimientos AS (
    SELECT agencia, rubro,
       COALESCE(SUM(monto_q) FILTER (WHERE fecha < DATE '2026-11-01'),0) AS octubre,
       COALESCE(SUM(monto_q) FILTER (WHERE fecha >= DATE '2026-11-01'),0) AS noviembre
    FROM gastos
    WHERE estado='Pagado' AND fecha >= DATE '2026-10-01' AND fecha < DATE '2026-12-01'
    GROUP BY GROUPING SETS ((agencia,rubro),(agencia),())
)
SELECT agencia, rubro, octubre, noviembre, noviembre-octubre AS cambio_q
FROM movimientos ORDER BY agencia NULLS LAST, rubro NULLS LAST;

-- 8. Casos de prueba ficticios. ROLLBACK los retira al terminar.
-- Diciembre tiene gastos empatados. Febrero no tiene enero como mes previo.
BEGIN;
INSERT INTO pg_temp.presupuestos VALUES
('2026-12-01','XEL',3000), ('2026-12-01','TOT',2000), ('2026-12-01','GUA',2000),
('2027-02-01','XEL',3100);
INSERT INTO pg_temp.gastos VALUES
(24,'2026-12-12','XEL','Insumos','Pagado',1100),
(25,'2026-12-12','TOT','Transporte','Pagado',1100),
(26,'2027-02-02','XEL','Insumos','Pagado',1500);
SELECT * FROM cierre_mensual WHERE mes >= DATE '2026-12-01' ORDER BY mes,puesto,agencia;
ROLLBACK;
