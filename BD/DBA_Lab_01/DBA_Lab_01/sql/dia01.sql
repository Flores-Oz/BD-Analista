-- Copia las sentencias desde tu editor al cliente MySQL del contenedor db.
-- Antes de pedir los planes, anota tus predicciones en evidencias/dia01.md.
SELECT VERSION(), @@version_comment, DATABASE(), @@default_storage_engine;
SELECT COUNT(*) AS clientes, MIN(idCliente), MAX(idCliente) FROM clientes;
SHOW INDEX FROM clientes;
SHOW GLOBAL STATUS LIKE 'Threads_connected';
SHOW GLOBAL STATUS LIKE 'Innodb_buffer_pool_read%';

-- A
EXPLAIN FORMAT=TRADITIONAL SELECT * FROM clientes WHERE idCliente = 1500;
-- B
EXPLAIN FORMAT=TRADITIONAL SELECT * FROM clientes WHERE codigo = 'C0001500';
-- C
EXPLAIN FORMAT=TRADITIONAL SELECT * FROM clientes WHERE alias_cliente = 'Cliente 1500';

-- Para medir, usa EXPLAIN ANALYZE solo sobre estos SELECT de laboratorio.
-- Ejemplo de sintaxis con otro predicado
EXPLAIN ANALYZE SELECT idCliente FROM clientes WHERE idCliente BETWEEN 10 AND 20;
