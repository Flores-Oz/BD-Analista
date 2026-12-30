-- Datos sintéticos. Solo se aplica cuando se inicializa el volumen de este proyecto.
USE academia_dba;
CREATE TABLE clientes (
  idCliente INT UNSIGNED NOT NULL PRIMARY KEY,
  codigo CHAR(8) NOT NULL,
  alias_cliente VARCHAR(50) NOT NULL,
  zona TINYINT UNSIGNED NOT NULL,
  UNIQUE KEY uq_codigo (codigo)
) ENGINE=InnoDB;
CREATE TABLE digito (n TINYINT UNSIGNED PRIMARY KEY);
INSERT INTO digito VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9);
INSERT INTO clientes (idCliente, codigo, alias_cliente, zona)
SELECT i, CONCAT('C',LPAD(i,7,'0')), CONCAT('Cliente ',i), MOD(i,20)
FROM (
  SELECT 1+a.n+10*b.n+100*c.n+1000*d.n+10000*e.n AS i
  FROM digito a CROSS JOIN digito b CROSS JOIN digito c
  CROSS JOIN digito d CROSS JOIN digito e
) AS serie
ORDER BY i;
CREATE TABLE ventas (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  idCliente INT NOT NULL,
  idSucursal INT NOT NULL,
  fecha DATETIME NOT NULL,
  estado TINYINT NOT NULL,
  total DECIMAL(12,2) NOT NULL,
  INDEX idx_cliente(idCliente),
  INDEX idx_fecha(fecha),
  INDEX idx_estado(estado)
) ENGINE=InnoDB;
INSERT INTO ventas (idCliente,idSucursal,fecha,estado,total) VALUES
 (1,15,'2025-09-30 23:59:59',1,2.00),
 (1,15,'2025-10-01 00:00:00',1,3.00),
 (1,15,'2025-10-31 00:00:00',1,5.00),
 (1,15,'2025-10-31 18:15:00',1,7.00),
 (1,15,'2025-11-01 00:00:00',1,11.00),
 (2,15,'2025-10-15 12:00:00',0,13.00),
 (2,16,'2025-10-15 12:00:00',1,17.00);
