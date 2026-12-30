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
COMMIT;
