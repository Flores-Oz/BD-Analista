´´´sql
-- Total de Gastos Pagados
SELECT SUM(monto_q) 
FROM gastos
WHERE estado = 'Pagado';
´´´

´´´sql
-- Presupuesto Asignado
SELECT SUM(p.presupuesto_q), p.agencia 
FROM presupuestos p 
JOIN gastos g ON g.agencia = p.agencia
WHERE g.estado = 'Pagado'
GROUP BY p.agencia;
´´´

´´´sql
-- Desviacion Presupuestaria
SELECT p.mes,g.agencia, SUM(p.presupuesto_q) AS presupuesto ,SUM(g.monto_q) AS gastado, (SUM(p.presupuesto_q) - SUM(g.monto_q)) AS desviacion
FROM gastos g
JOIN presupuestos p ON g.agencia = p.agencia
WHERE estado = 'Pagado' AND DATE_TRUNC('month' ,g.fecha) = DATE_TRUNC('month',p.mes) 
GROUP BY p.mes, g.agencia
ORDER BY g.agencia;
´´´

´´´sql
-- Porcentaje de Ejecucion Presupuestaria
SELECT p.mes,g.agencia, SUM(p.presupuesto_q) AS presupuesto ,SUM(g.monto_q) AS gastado, (SUM(g.monto_q)*100.0/NULLIF(p.presupuesto_q,0))AS porcentajeEjecucionPresupestaria
FROM gastos g
JOIN presupuestos p ON g.agencia = p.agencia
WHERE estado = 'Pagado' AND DATE_TRUNC('month' ,g.fecha) = DATE_TRUNC('month',p.mes) 
GROUP BY p.mes, g.agencia, P.presupuesto_q
ORDER BY g.agencia;
´´´
´´´sql
-- Variacion Porcentual Respecto al Mes Anterior
-- Esta si la busque en un examen no la hubiera podido resolver
WITH gastos_mensuales AS (
    SELECT
        agencia,
        DATE_TRUNC('month', fecha) AS mes,
        SUM(monto_q) AS total
    FROM gastos
    WHERE estado = 'Pagado'
    GROUP BY agencia, DATE_TRUNC('month', fecha)
),
comparacion AS (
    SELECT
        *,
        LAG(total) OVER (
            PARTITION BY agencia
            ORDER BY mes
        ) AS total_anterior
    FROM gastos_mensuales
)
SELECT
    *,
    ROUND(
        (total - total_anterior) * 100.0
        / NULLIF(total_anterior, 0),
        2
    ) AS variacion_porcentual
FROM comparacion
ORDER BY agencia, mes;
´´´

´´´sql
-- Ranking
SELECT p.mes,g.agencia, SUM(p.presupuesto_q) AS presupuesto ,SUM(g.monto_q) AS totalgastado
FROM gastos g
JOIN presupuestos p ON g.agencia = p.agencia
WHERE estado = 'Pagado' AND DATE_TRUNC('month' ,g.fecha) = DATE_TRUNC('month',p.mes) 
GROUP BY p.mes, g.agencia 
ORDER BY p.mes, SUM(g.monto_q) DESC;
´´´

´´´sql
-- Agencias sin gastos pagados
SELECT g.id, g.monto_q , g.agencia 
FROM gastos g 
WHERE g.estado = 'Pendiente';
´´´

´´´sql
-- Presupuestos iguales a cero
SELECT *
FROM presupuestos 
WHERE p.presupuesto_q = 0;
´´´

´´´sql
-- Gastos anulados o pendientes
SELECT g.id, g.monto_q , g.agencia 
FROM gastos g 
WHERE g.estado IN ('Pendiente','Anulado');
´´´

-- Porque tienen las relaciones correctas y cumplen con las condiciones que estoy buscando
-- Los montos no estan duplicados porque en las consultas donde se realizan sumas 
y uniones estos estan unidos por la llave correcta 
-- Una desviacion presupuestaria se divide lo gastado del mes con el presupuesto
destinado para ese mes mientras que en la variacion mensual se comparan lo gastado  
este mes con el anterior 
-- la agencia en las dos tablas, uno compuesto de fecha y monto_q en gastos y otro de mes y agencia en presupuesto

